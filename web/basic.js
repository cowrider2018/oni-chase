/*
 * TinyBasic - a small Dartmouth-style BASIC interpreter.
 *
 * Dialect: one statement per numbered line.
 *   LET  PRINT  GOTO  GOSUB  RETURN  IF..THEN <line>  ON..GOTO
 *   FOR..TO..STEP  NEXT  READ  DATA  RESTORE  DIM  REM  END  STOP
 *   Functions: INT ABS SGN SQR SIN COS TAN ATN EXP LOG RND, TAB() in PRINT.
 *   Variables: a letter plus an optional digit (A, A1). Numbers only.
 *
 * Output behaves like a teletype: the host receives finished lines in
 * groups of `frameLines`, which is how a program "flips" animation frames.
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.TinyBasic = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  function BasicError(line, msg) {
    const e = new Error((line != null ? 'LINE ' + line + ': ' : '') + msg);
    e.basicLine = line;
    return e;
  }

  // ---------- lexer ----------
  function lex(s, ln) {
    const toks = [];
    let i = 0;
    while (i < s.length) {
      const c = s[i];
      if (c === ' ' || c === '\t') { i++; continue; }
      if (c === '"') {
        const j = s.indexOf('"', i + 1);
        if (j < 0) throw BasicError(ln, 'UNTERMINATED STRING');
        toks.push({ t: 's', v: s.slice(i + 1, j) });
        i = j + 1;
        continue;
      }
      if (/[0-9.]/.test(c)) {
        const m = /^(\d+\.?\d*|\.\d+)(E[+-]?\d+)?/i.exec(s.slice(i));
        toks.push({ t: 'n', v: parseFloat(m[0]) });
        i += m[0].length;
        continue;
      }
      if (/[A-Za-z]/.test(c)) {
        const m = /^[A-Za-z][A-Za-z0-9]*/.exec(s.slice(i));
        toks.push({ t: 'i', v: m[0].toUpperCase() });
        i += m[0].length;
        continue;
      }
      const two = s.substr(i, 2);
      if (two === '<=' || two === '>=' || two === '<>') {
        toks.push({ t: 'o', v: two });
        i += 2;
        continue;
      }
      if ('+-*/^(),;=<>'.includes(c)) { toks.push({ t: 'o', v: c }); i++; continue; }
      throw BasicError(ln, 'BAD CHARACTER ' + c);
    }
    return toks;
  }

  const FUNCS = {
    INT: Math.floor, ABS: Math.abs, SGN: Math.sign, SQR: Math.sqrt,
    SIN: Math.sin, COS: Math.cos, TAN: Math.tan, ATN: Math.atan,
    EXP: Math.exp, LOG: Math.log, RND: () => Math.random(),
  };
  const VARNAME = /^[A-Z][0-9]?$/;

  // ---------- parser / compiler ----------
  function Parser(toks, ln) { this.t = toks; this.p = 0; this.ln = ln; }
  Parser.prototype = {
    peek() { return this.t[this.p]; },
    next() { return this.t[this.p++]; },
    end() { return this.p >= this.t.length; },
    isOp(v) { const k = this.t[this.p]; return k && k.t === 'o' && k.v === v; },
    isId(v) { const k = this.t[this.p]; return k && k.t === 'i' && k.v === v; },
    expectOp(v) { if (!this.isOp(v)) throw BasicError(this.ln, 'EXPECTED ' + v); this.p++; },
    expectId(v) { if (!this.isId(v)) throw BasicError(this.ln, 'EXPECTED ' + v); this.p++; },
    num() {
      const k = this.next();
      if (!k || k.t !== 'n') throw BasicError(this.ln, 'EXPECTED LINE NUMBER');
      return k.v;
    },
    varName() {
      const k = this.next();
      if (!k || k.t !== 'i' || !VARNAME.test(k.v)) throw BasicError(this.ln, 'BAD VARIABLE');
      return k.v;
    },

    expr() {
      let a = this.term();
      while (this.isOp('+') || this.isOp('-')) {
        const op = this.next().v, l = a, r = this.term();
        a = op === '+' ? (s) => l(s) + r(s) : (s) => l(s) - r(s);
      }
      return a;
    },
    term() {
      let a = this.unary();
      while (this.isOp('*') || this.isOp('/')) {
        const op = this.next().v, l = a, r = this.unary();
        const ln = this.ln;
        a = op === '*' ? (s) => l(s) * r(s) : (s) => {
          const d = r(s);
          if (d === 0) throw BasicError(ln, 'DIVISION BY ZERO');
          return l(s) / d;
        };
      }
      return a;
    },
    unary() {
      if (this.isOp('-')) { this.p++; const u = this.unary(); return (s) => -u(s); }
      if (this.isOp('+')) { this.p++; return this.unary(); }
      return this.power();
    },
    power() {
      const b = this.primary();
      if (this.isOp('^')) { this.p++; const e = this.unary(); return (s) => Math.pow(b(s), e(s)); }
      return b;
    },
    primary() {
      const k = this.next();
      if (!k) throw BasicError(this.ln, 'MISSING OPERAND');
      if (k.t === 'n') { const v = k.v; return () => v; }
      if (k.t === 'o' && k.v === '(') { const e = this.expr(); this.expectOp(')'); return e; }
      if (k.t === 'i') {
        if (FUNCS[k.v] && this.isOp('(')) {
          this.p++;
          const f = FUNCS[k.v], a = this.expr();
          this.expectOp(')');
          return (s) => f(a(s));
        }
        if (!VARNAME.test(k.v)) throw BasicError(this.ln, 'BAD NAME ' + k.v);
        const name = k.v;
        if (this.isOp('(')) {
          const idx = this.indices();
          const ln = this.ln;
          return (s) => s.arrGet(name, idx, ln);
        }
        return (s) => s.v[name] || 0;
      }
      throw BasicError(this.ln, 'SYNTAX ERROR');
    },
    indices() {
      this.expectOp('(');
      const idx = [this.expr()];
      while (this.isOp(',')) { this.p++; idx.push(this.expr()); }
      this.expectOp(')');
      return idx;
    },
    target() {
      const name = this.varName();
      if (this.isOp('(')) {
        const idx = this.indices(), ln = this.ln;
        return (s, val) => s.arrSet(name, idx, val, ln);
      }
      return (s, val) => { s.v[name] = val; };
    },
  };

  function parseData(text, ln) {
    const out = [];
    const re = /\s*("([^"]*)"|[^,]*)\s*(,|$)/g;
    let m;
    while ((m = re.exec(text)) && m[0].length) {
      if (m[2] !== undefined) out.push(m[2]);
      else {
        const t = m[1].trim();
        if (t === '') continue;
        const n = Number(t);
        if (Number.isNaN(n)) throw BasicError(ln, 'BAD DATA ' + t);
        out.push(n);
      }
    }
    return out;
  }

  function compileLine(ln, body, prog) {
    const kwm = /^\s*([A-Za-z]+)/.exec(body);
    if (!kwm) throw BasicError(ln, 'MISSING STATEMENT');
    const kw = kwm[1].toUpperCase();
    const rest = body.slice(kwm[0].length);
    if (kw === 'REM') return { kw, run: null };
    if (kw === 'DATA') { prog.data.push(...parseData(rest, ln)); return { kw, run: null }; }

    const P = new Parser(lex(rest, ln), ln);
    let st;
    switch (kw) {
      case 'LET': {
        const tgt = P.target(); P.expectOp('='); const e = P.expr();
        st = { run: (s) => { tgt(s, e(s)); } };
        break;
      }
      case 'PRINT': {
        const items = [];
        let trailing = false;
        while (!P.end()) {
          trailing = false;
          if (P.isOp(';')) { P.p++; trailing = true; continue; }
          if (P.isOp(',')) { P.p++; trailing = true; items.push({ k: 'zone' }); continue; }
          const k = P.peek();
          if (k.t === 's') { P.p++; items.push({ k: 'str', v: k.v }); continue; }
          if (k.t === 'i' && k.v === 'TAB') {
            P.p++; P.expectOp('('); const e = P.expr(); P.expectOp(')');
            items.push({ k: 'tab', e });
            continue;
          }
          items.push({ k: 'num', e: P.expr() });
        }
        st = { run: (s) => s.print(items, !trailing) };
        break;
      }
      case 'GOTO': { const t = P.num(); st = { jump: t, run: null }; break; }
      case 'GOSUB': { const t = P.num(); st = { gosub: t, run: null }; break; }
      case 'RETURN': st = { ret: true, run: null }; break;
      case 'END': case 'STOP': st = { halt: true, run: null }; break;
      case 'RESTORE': st = { run: (s) => { s.dp = 0; } }; break;
      case 'IF': {
        const a = P.expr();
        const k = P.next();
        if (!k || k.t !== 'o' || !['=', '<>', '<', '>', '<=', '>='].includes(k.v))
          throw BasicError(ln, 'EXPECTED RELATION');
        const b = P.expr();
        P.expectId('THEN');
        const t = P.num();
        const rel = {
          '=': (x, y) => x === y, '<>': (x, y) => x !== y, '<': (x, y) => x < y,
          '>': (x, y) => x > y, '<=': (x, y) => x <= y, '>=': (x, y) => x >= y,
        }[k.v];
        st = { cond: (s) => rel(a(s), b(s)), jump: t, run: null };
        break;
      }
      case 'ON': {
        const e = P.expr(); P.expectId('GOTO');
        const list = [P.num()];
        while (P.isOp(',')) { P.p++; list.push(P.num()); }
        st = { on: e, list, run: null };
        break;
      }
      case 'FOR': {
        const name = P.varName(); P.expectOp('=');
        const a = P.expr(); P.expectId('TO'); const b = P.expr();
        let c = () => 1;
        if (P.isId('STEP')) { P.p++; c = P.expr(); }
        st = { forVar: name, from: a, to: b, step: c, run: null };
        break;
      }
      case 'NEXT': st = { nextVar: P.varName(), run: null }; break;
      case 'READ': {
        const tg = [P.target()];
        while (P.isOp(',')) { P.p++; tg.push(P.target()); }
        st = {
          run: (s) => {
            for (const t of tg) {
              if (s.dp >= prog.data.length) throw BasicError(ln, 'OUT OF DATA');
              const v = prog.data[s.dp++];
              if (typeof v !== 'number') throw BasicError(ln, 'STRING IN NUMERIC READ');
              t(s, v);
            }
          },
        };
        break;
      }
      case 'DIM': {
        const decl = [];
        do {
          if (P.isOp(',')) P.p++;
          const name = P.varName(); P.expectOp('(');
          const dims = [P.num()];
          while (P.isOp(',')) { P.p++; dims.push(P.num()); }
          P.expectOp(')');
          decl.push({ name, dims });
        } while (P.isOp(','));
        st = { run: (s) => { for (const d of decl) s.dim(d.name, d.dims); } };
        break;
      }
      default:
        throw BasicError(ln, 'UNKNOWN STATEMENT ' + kw);
    }
    if (!P.end()) throw BasicError(ln, 'EXTRA TEXT AFTER STATEMENT');
    st.kw = kw;
    return st;
  }

  function compile(src) {
    const prog = { stmts: [], data: [], index: new Map() };
    const seen = new Set();
    for (const raw of src.split(/\r?\n/)) {
      const line = raw.trim();
      if (!line) continue;
      const m = /^(\d+)\s*(.*)$/.exec(line);
      if (!m) throw BasicError(null, 'LINE WITHOUT NUMBER: ' + line);
      const ln = +m[1];
      if (seen.has(ln)) throw BasicError(ln, 'DUPLICATE LINE NUMBER');
      seen.add(ln);
      const st = compileLine(ln, m[2], prog);
      st.ln = ln;
      prog.stmts.push(st);
    }
    prog.stmts.sort((a, b) => a.ln - b.ln);
    prog.stmts.forEach((st, i) => prog.index.set(st.ln, i));
    const resolve = (ln, t) => {
      if (!prog.index.has(t)) throw BasicError(ln, 'UNDEFINED LINE ' + t);
      return prog.index.get(t);
    };
    prog.stmts.forEach((st, i) => {
      if (st.jump != null) st.target = resolve(st.ln, st.jump);
      if (st.gosub != null) st.target = resolve(st.ln, st.gosub);
      if (st.list) st.targets = st.list.map((t) => resolve(st.ln, t));
      if (st.forVar) {
        let j = i + 1;
        while (j < prog.stmts.length && prog.stmts[j].nextVar !== st.forVar) j++;
        if (j >= prog.stmts.length) throw BasicError(st.ln, 'FOR WITHOUT NEXT');
        st.after = j + 1;
      }
    });
    return prog;
  }

  // ---------- machine ----------
  function Machine(src, opts) {
    opts = opts || {};
    this.prog = compile(src);
    this.frameLines = opts.frameLines || 24;
    this.v = Object.create(null);
    this.a = Object.create(null);
    this.pc = 0;
    this.dp = 0;
    this.forStack = [];
    this.subStack = [];
    this.cur = '';
    this.lines = [];
    this.halted = false;
  }

  Machine.prototype.dim = function (name, dims) {
    const size = dims.map((d) => d + 1);
    this.a[name] = { size, data: new Float64Array(size.reduce((x, y) => x * y, 1)) };
  };
  Machine.prototype.offset = function (name, idx, ln) {
    let arr = this.a[name];
    if (!arr) { this.dim(name, idx.map(() => 10)); arr = this.a[name]; }
    if (idx.length !== arr.size.length) throw BasicError(ln, 'WRONG DIMENSIONS FOR ' + name);
    let off = 0;
    for (let k = 0; k < idx.length; k++) {
      const i = Math.floor(idx[k](this) + 1e-9);
      if (i < 0 || i >= arr.size[k]) throw BasicError(ln, 'SUBSCRIPT OUT OF RANGE ' + name + '(' + i + ')');
      off = off * arr.size[k] + i;
    }
    return { arr, off };
  };
  Machine.prototype.arrGet = function (name, idx, ln) {
    const r = this.offset(name, idx, ln);
    return r.arr.data[r.off];
  };
  Machine.prototype.arrSet = function (name, idx, val, ln) {
    const r = this.offset(name, idx, ln);
    r.arr.data[r.off] = val;
  };

  function fmtNum(n) {
    let s = Number.isInteger(n) ? String(n) : String(+n.toPrecision(6));
    return (n < 0 ? '' : ' ') + s + ' ';
  }
  Machine.prototype.print = function (items, newline) {
    for (const it of items) {
      if (it.k === 'str') this.cur += it.v;
      else if (it.k === 'num') this.cur += fmtNum(it.e(this));
      else if (it.k === 'tab') {
        const c = Math.floor(it.e(this));
        while (this.cur.length < c) this.cur += ' ';
      } else if (it.k === 'zone') {
        do this.cur += ' '; while (this.cur.length % 15);
      }
    }
    if (newline) { this.lines.push(this.cur); this.cur = ''; }
  };

  // Runs up to `budget` statements. Returns 'frame' | 'budget' | 'done'.
  Machine.prototype.run = function (budget) {
    const stmts = this.prog.stmts;
    while (budget-- > 0) {
      if (this.lines.length >= this.frameLines) return 'frame';
      if (this.halted || this.pc >= stmts.length) { this.halted = true; return 'done'; }
      const st = stmts[this.pc];
      let next = this.pc + 1;
      if (st.run) st.run(this);
      else if (st.cond) { if (st.cond(this)) next = st.target; }
      else if (st.jump != null) next = st.target;
      else if (st.on) {
        const k = Math.floor(st.on(this));
        if (k >= 1 && k <= st.targets.length) next = st.targets[k - 1];
      } else if (st.gosub != null) { this.subStack.push(next); next = st.target; }
      else if (st.ret) {
        if (!this.subStack.length) throw BasicError(st.ln, 'RETURN WITHOUT GOSUB');
        next = this.subStack.pop();
      } else if (st.forVar) {
        const fs = this.forStack;
        for (let k = fs.length - 1; k >= 0; k--) if (fs[k].v === st.forVar) { fs.length = k; break; }
        const start = st.from(this), lim = st.to(this), step = st.step(this);
        this.v[st.forVar] = start;
        if (step >= 0 ? start > lim : start < lim) next = st.after;
        else fs.push({ v: st.forVar, lim, step, body: next });
      } else if (st.nextVar) {
        const fs = this.forStack;
        let k = fs.length - 1;
        while (k >= 0 && fs[k].v !== st.nextVar) k--;
        if (k < 0) throw BasicError(st.ln, 'NEXT WITHOUT FOR');
        fs.length = k + 1;
        const f = fs[k];
        const val = (this.v[f.v] || 0) + f.step;
        this.v[f.v] = val;
        if (f.step >= 0 ? val <= f.lim : val >= f.lim) next = f.body;
        else fs.length = k;
      } else if (st.halt) { this.halted = true; return 'done'; }
      this.pc = next;
    }
    return this.lines.length >= this.frameLines ? 'frame' : 'budget';
  };

  Machine.prototype.takeFrame = function () {
    return this.lines.splice(0, this.frameLines);
  };

  return { compile, Machine, create: (src, opts) => new Machine(src, opts) };
});
