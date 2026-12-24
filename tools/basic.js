/*
 * TinyBasic - the engine that runs ONICHASE.BAS (the utilitarian route).
 *
 * Dialect: a GW-BASIC subset, one statement per numbered line.
 *   LET  PRINT  GOTO  GOSUB  RETURN  IF..THEN <line>  ON..GOTO
 *   FOR..TO..STEP  NEXT  READ  DATA  RESTORE [line]  DIM  REM  END  STOP
 *   WIDTH 40|80|480,150  KEY OFF  CLS  LOCATE row[,col]  COLOR fg (0-15)
 *   PLAY "file"  (a sound file's name, for the host to play: takeFrame().sounds)
 *   Numeric functions: INT ABS SGN SQR SIN COS TAN ATN EXP LOG RND
 *   String functions:  LEFT$ RIGHT$ MID$ LEN CHR$ ASC INKEY$, TAB() in PRINT
 *   Variables: a letter plus an optional digit (A, A1), with $ for strings.
 *
 * Output has two modes:
 *   - screen (default): a text screen of 25 rows (150 after WIDTH 480,150). `LOCATE 1,1` after
 *     something was printed closes a frame; the host reads it with takeFrame().
 *     A frame carries each cell's colour too: what PRINT wrote it in, as set
 *     by COLOR (GW-BASIC's 16 foreground colours; 7, the default, is plain).
 *   - teletype (opts.frameLines): finished lines are handed over in groups.
 * Input: the host calls press(ch); INKEY$ takes one key from a 15-key buffer.
 * Strict mode (opts.strict) also rejects lines longer than 255 characters.
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.TinyBasic = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  const KEY_BUFFER = 15, MAX_STR = 255, MAX_LINE = 255, PLAIN = 7;
  // Screen sizes WIDTH accepts: columns -> allowed row counts (first is the default).
  const SCREENS = { 40: [25], 80: [25], 480: [150] };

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
        let j = s.indexOf('"', i + 1);
        if (j < 0) j = s.length; // GW-BASIC lets a string run to the end of the line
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
        const m = /^[A-Za-z][A-Za-z0-9]*\$?/.exec(s.slice(i));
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

  // Every compiled expression is a function of the machine, tagged with its
  // type: 'n' (number) or 's' (string). Types are checked at compile time.
  function typed(f, t) { f.t = t; return f; }
  const num = (f) => typed(f, 'n');
  const str = (f) => typed(f, 's');

  function illegal(ln) { return BasicError(ln, 'ILLEGAL FUNCTION CALL'); }
  function checkLen(s, ln) {
    if (s.length > MAX_STR) throw BasicError(ln, 'STRING TOO LONG');
    return s;
  }
  function byte(n, ln) {
    const k = Math.floor(n);
    if (k < 0 || k > 255) throw illegal(ln);
    return k;
  }

  // name: [argument types, result type, implementation(args, machine, line)]
  const FUNCS = {
    INT: ['n', 'n', (a) => Math.floor(a[0])],
    ABS: ['n', 'n', (a) => Math.abs(a[0])],
    SGN: ['n', 'n', (a) => Math.sign(a[0])],
    SQR: ['n', 'n', (a, s, ln) => { if (a[0] < 0) throw illegal(ln); return Math.sqrt(a[0]); }],
    SIN: ['n', 'n', (a) => Math.sin(a[0])],
    COS: ['n', 'n', (a) => Math.cos(a[0])],
    TAN: ['n', 'n', (a) => Math.tan(a[0])],
    ATN: ['n', 'n', (a) => Math.atan(a[0])],
    EXP: ['n', 'n', (a) => Math.exp(a[0])],
    LOG: ['n', 'n', (a, s, ln) => { if (a[0] <= 0) throw illegal(ln); return Math.log(a[0]); }],
    RND: ['n', 'n', (a, s) => s.rnd(a[0])],
    LEN: ['s', 'n', (a) => a[0].length],
    ASC: ['s', 'n', (a, s, ln) => { if (!a[0].length) throw illegal(ln); return a[0].charCodeAt(0); }],
    CHR$: ['n', 's', (a, s, ln) => String.fromCharCode(byte(a[0], ln))],
    LEFT$: ['sn', 's', (a, s, ln) => a[0].slice(0, byte(a[1], ln))],
    RIGHT$: ['sn', 's', (a, s, ln) => { const k = byte(a[1], ln); return k ? a[0].slice(-k) : ''; }],
    MID$: ['snn', 's', (a, s, ln) => {
      const p = byte(a[1], ln);
      if (p < 1) throw illegal(ln);
      return a.length > 2 ? a[0].substr(p - 1, byte(a[2], ln)) : a[0].slice(p - 1);
    }],
  };
  const OPTIONAL_LAST = { MID$: true, RND: true };
  const VARNAME = /^[A-Z][0-9]?\$?$/;
  const isStr = (name) => name.endsWith('$');
  const RELS = {
    '=': (x, y) => x === y, '<>': (x, y) => x !== y, '<': (x, y) => x < y,
    '>': (x, y) => x > y, '<=': (x, y) => x <= y, '>=': (x, y) => x >= y,
  };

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
    mismatch() { return BasicError(this.ln, 'TYPE MISMATCH'); },
    want(e, t) { if (e.t !== t) throw this.mismatch(); return e; },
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
        const op = this.next().v, l = a, r = this.term(), ln = this.ln;
        if (l.t !== r.t) throw this.mismatch();
        if (l.t === 's') {
          if (op === '-') throw this.mismatch();
          a = str((s) => checkLen(l(s) + r(s), ln));
        } else a = op === '+' ? num((s) => l(s) + r(s)) : num((s) => l(s) - r(s));
      }
      return a;
    },
    term() {
      let a = this.unary();
      while (this.isOp('*') || this.isOp('/')) {
        const op = this.next().v, l = this.want(a, 'n'), r = this.want(this.unary(), 'n');
        const ln = this.ln;
        a = op === '*' ? num((s) => l(s) * r(s)) : num((s) => {
          const d = r(s);
          if (d === 0) throw BasicError(ln, 'DIVISION BY ZERO');
          return l(s) / d;
        });
      }
      return a;
    },
    unary() {
      if (this.isOp('-')) { this.p++; const u = this.want(this.unary(), 'n'); return num((s) => -u(s)); }
      if (this.isOp('+')) { this.p++; return this.want(this.unary(), 'n'); }
      return this.power();
    },
    power() {
      const b = this.primary();
      if (this.isOp('^')) {
        this.p++;
        this.want(b, 'n');
        const e = this.want(this.unary(), 'n');
        return num((s) => Math.pow(b(s), e(s)));
      }
      return b;
    },
    primary() {
      const k = this.next();
      if (!k) throw BasicError(this.ln, 'MISSING OPERAND');
      if (k.t === 'n') { const v = k.v; return num(() => v); }
      if (k.t === 's') { const v = k.v; return str(() => v); }
      if (k.t === 'o' && k.v === '(') { const e = this.expr(); this.expectOp(')'); return e; }
      if (k.t === 'i') {
        if (k.v === 'INKEY$') return str((s) => s.inkey());
        if (FUNCS[k.v]) return this.call(k.v);
        if (!VARNAME.test(k.v)) throw BasicError(this.ln, 'BAD NAME ' + k.v);
        const name = k.v, t = isStr(name) ? 's' : 'n';
        if (this.isOp('(')) {
          const idx = this.indices();
          const ln = this.ln;
          return typed((s) => s.arrGet(name, idx, ln), t);
        }
        return t === 's' ? str((s) => s.v[name] ?? '') : num((s) => s.v[name] || 0);
      }
      throw BasicError(this.ln, 'SYNTAX ERROR');
    },
    call(name) {
      const [argt, rt, f] = FUNCS[name], ln = this.ln;
      const args = [];
      if (name === 'RND' && !this.isOp('(')) return num((s) => f([1], s, ln));
      this.expectOp('(');
      for (let i = 0; i < argt.length; i++) {
        if (i) {
          if (!this.isOp(',') && OPTIONAL_LAST[name] && i === argt.length - 1) break;
          this.expectOp(',');
        }
        args.push(this.want(this.expr(), argt[i]));
      }
      this.expectOp(')');
      const n = args.length;
      if (n === 1) { const a0 = args[0]; return typed((s) => f([a0(s)], s, ln), rt); }
      return typed((s) => { const v = new Array(n); for (let i = 0; i < n; i++) v[i] = args[i](s); return f(v, s, ln); }, rt);
    },
    indices() {
      this.expectOp('(');
      const idx = [this.want(this.expr(), 'n')];
      while (this.isOp(',')) { this.p++; idx.push(this.want(this.expr(), 'n')); }
      this.expectOp(')');
      return idx;
    },
    target() {
      const name = this.varName(), t = isStr(name) ? 's' : 'n';
      if (this.isOp('(')) {
        const idx = this.indices(), ln = this.ln;
        return typed((s, val) => s.arrSet(name, idx, val, ln), t);
      }
      return typed((s, val) => { s.v[name] = val; }, t);
    },
  };

  // DATA items keep their text; READ decides whether it is a number or a string.
  function parseData(text, ln) {
    const out = [];
    const re = /\s*("([^"]*)"?|[^,]*)\s*(,|$)/g;
    let m;
    while ((m = re.exec(text)) && m[0].length) {
      if (m[2] !== undefined) out.push({ s: m[2], q: true, ln });
      else out.push({ s: m[1].trim(), q: false, ln });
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
        const tgt = P.target(); P.expectOp('='); const e = P.want(P.expr(), tgt.t);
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
          if (k.t === 'i' && k.v === 'TAB') {
            P.p++; P.expectOp('('); const e = P.want(P.expr(), 'n'); P.expectOp(')');
            items.push({ k: 'tab', e });
            continue;
          }
          const e = P.expr();
          items.push({ k: e.t === 's' ? 'str' : 'num', e });
        }
        st = { run: (s) => s.print(items, !trailing) };
        break;
      }
      case 'GOTO': { const t = P.num(); st = { jump: t, run: null }; break; }
      case 'GOSUB': { const t = P.num(); st = { gosub: t, run: null }; break; }
      case 'RETURN': st = { ret: true, run: null }; break;
      case 'END': case 'STOP': st = { halt: true, run: null }; break;
      case 'RESTORE': {
        // RESTORE n takes a literal line number, as in GW-BASIC.
        if (P.end()) { st = { run: (s) => { s.dp = 0; } }; break; }
        const t = P.num();
        st = { restore: t, run: (s) => { s.dp = st.dataAt; } };
        break;
      }
      case 'IF': {
        const a = P.expr();
        const k = P.next();
        if (!k || k.t !== 'o' || !RELS[k.v]) throw BasicError(ln, 'EXPECTED RELATION');
        const b = P.want(P.expr(), a.t);
        P.expectId('THEN');
        const t = P.num();
        const rel = RELS[k.v];
        st = { cond: (s) => rel(a(s), b(s)), jump: t, run: null };
        break;
      }
      case 'ON': {
        const e = P.want(P.expr(), 'n'); P.expectId('GOTO');
        const list = [P.num()];
        while (P.isOp(',')) { P.p++; list.push(P.num()); }
        st = { on: e, list, run: null };
        break;
      }
      case 'FOR': {
        const name = P.varName(); P.expectOp('=');
        if (isStr(name)) throw P.mismatch();
        const a = P.want(P.expr(), 'n'); P.expectId('TO'); const b = P.want(P.expr(), 'n');
        let c = () => 1;
        if (P.isId('STEP')) { P.p++; c = P.want(P.expr(), 'n'); }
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
              const d = prog.data[s.dp++];
              if (t.t === 's') t(s, d.s);
              else {
                const n = d.q ? NaN : d.s === '' ? 0 : Number(d.s);
                if (Number.isNaN(n)) throw BasicError(d.ln, 'SYNTAX ERROR');
                t(s, n);
              }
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
        st = { run: (s) => { for (const d of decl) s.dim(d.name, d.dims, ln); } };
        break;
      }
      case 'WIDTH': {
        // WIDTH cols[,rows]: 40 and 80 as in GW-BASIC (25 rows); 480,150 is
        // this engine's own large screen, which the original does not have.
        const w = P.num();
        let h = SCREENS[w] ? SCREENS[w][0] : 0;
        if (P.isOp(',')) { P.p++; h = P.num(); }
        if (!SCREENS[w] || !SCREENS[w].includes(h)) throw illegal(ln);
        st = { run: (s) => s.width(w, h) };
        break;
      }
      case 'KEY': {
        P.expectId('OFF');
        st = { run: (s) => { s.keyOff = true; } };
        break;
      }
      case 'CLS': st = { run: (s) => s.cls() }; break;
      case 'COLOR': {
        // COLOR fg: the foreground for what PRINT writes next. The background
        // stays the paper, so GW-BASIC's ",background" is not taken.
        const c = P.want(P.expr(), 'n');
        st = { run: (s) => s.color(c(s), ln) };
        break;
      }
      case 'PLAY': {
        // PLAY string, as in GW-BASIC, but the string names a sound file
        // instead of notes: the next frame hands the name to the host.
        const f = P.want(P.expr(), 's');
        st = { run: (s) => { s.sounds.push(f(s)); } };
        break;
      }
      case 'LOCATE': {
        const r = P.want(P.expr(), 'n');
        let c = null;
        if (P.isOp(',')) { P.p++; c = P.want(P.expr(), 'n'); }
        st = { run: (s) => s.locate(r(s), c ? c(s) : null, ln) };
        break;
      }
      default:
        throw BasicError(ln, 'UNKNOWN STATEMENT ' + kw);
    }
    if (!P.end()) throw BasicError(ln, 'EXTRA TEXT AFTER STATEMENT');
    st.kw = kw;
    return st;
  }

  function compile(src, opts) {
    opts = opts || {};
    const prog = { stmts: [], data: [], index: new Map() };
    const seen = new Set();
    for (const raw of src.split(/\r?\n/)) {
      const line = raw.trim();
      if (!line) continue;
      const m = /^(\d+)\s*(.*)$/.exec(line);
      if (!m) throw BasicError(null, 'LINE WITHOUT NUMBER: ' + line);
      const ln = +m[1];
      if (opts.strict && raw.replace(/\s+$/, '').length > MAX_LINE) throw BasicError(ln, 'LINE LONGER THAN ' + MAX_LINE);
      if (seen.has(ln)) throw BasicError(ln, 'DUPLICATE LINE NUMBER');
      seen.add(ln);
      const st = compileLine(ln, m[2], prog);
      st.ln = ln;
      prog.stmts.push(st);
    }
    prog.stmts.sort((a, b) => a.ln - b.ln);
    prog.stmts.forEach((st, i) => prog.index.set(st.ln, i));
    // DATA is read in line-number order, whatever order the source was in.
    prog.data.sort((a, b) => a.ln - b.ln);
    const resolve = (ln, t) => {
      if (!prog.index.has(t)) throw BasicError(ln, 'UNDEFINED LINE ' + t);
      return prog.index.get(t);
    };
    prog.stmts.forEach((st, i) => {
      if (st.jump != null) st.target = resolve(st.ln, st.jump);
      if (st.gosub != null) st.target = resolve(st.ln, st.gosub);
      if (st.restore != null) {
        resolve(st.ln, st.restore);
        // The first item of the first DATA line at or after the target.
        let k = prog.data.findIndex((d) => d.ln >= st.restore);
        st.dataAt = k < 0 ? prog.data.length : k;
      }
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
    this.prog = compile(src, opts);
    this.frameLines = opts.frameLines || 0; // teletype mode when set
    this.random = opts.random || Math.random;
    this.v = Object.create(null);
    this.a = Object.create(null);
    this.pc = 0;
    this.dp = 0;
    this.forStack = [];
    this.subStack = [];
    this.cur = '';
    this.lines = [];
    this.keys = [];
    this.halted = false;
    this.count = 0;      // statements executed in total
    this.frameStart = 0; // value of count when the current frame began
    this.frames = [];    // finished screen frames (Frame)
    this.sounds = [];    // what PLAY named since the last frame
    this.lastRnd = 0;
    this.keyOff = false;
    this.fg = PLAIN;
    this.width(80);
  }

  // ----- arrays -----
  Machine.prototype.dim = function (name, dims, ln) {
    if (this.a[name]) throw BasicError(ln, 'DUPLICATE DEFINITION');
    const size = dims.map((d) => d + 1);
    const n = size.reduce((x, y) => x * y, 1);
    this.a[name] = { size, data: isStr(name) ? new Array(n).fill('') : new Float64Array(n) };
  };
  Machine.prototype.offset = function (name, idx, ln) {
    let arr = this.a[name];
    if (!arr) { this.dim(name, idx.map(() => 10), ln); arr = this.a[name]; }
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

  // ----- numbers and input -----
  // RND(x): x = 0 repeats the last number; any other x gives the next one.
  Machine.prototype.rnd = function (x) {
    if (x === 0) return this.lastRnd;
    this.lastRnd = this.random();
    return this.lastRnd;
  };
  Machine.prototype.press = function (ch) {
    if (this.keys.length < KEY_BUFFER) this.keys.push(ch);
  };
  Machine.prototype.inkey = function () {
    return this.keys.length ? this.keys.shift() : '';
  };

  // ----- screen -----
  // The screen is two flat buffers, row by row: each cell's character code
  // (chars) and the COLOR it was printed in (inks).
  const SPACE = 32;
  Machine.prototype.width = function (w, h) {
    this.cols = w;
    this.rows = h || 25;
    this.chars = new Uint16Array(this.cols * this.rows);
    this.inks = new Uint8Array(this.cols * this.rows);
    this.cls();
  };
  Machine.prototype.cls = function () {
    this.chars.fill(SPACE);
    this.inks.fill(this.fg);
    this.row = 0;
    this.col = 0;
    this.dirty = false;
  };
  Machine.prototype.bottom = function () { return this.keyOff ? this.rows - 1 : this.rows - 2; };
  Machine.prototype.newline = function () {
    this.col = 0;
    if (this.row < this.bottom()) { this.row++; return; }
    // Scroll the text window (rows 1 to bottom) up by one row.
    const w = this.cols, b = this.bottom() * w;
    this.chars.copyWithin(0, w, b + w); this.chars.fill(SPACE, b, b + w);
    this.inks.copyWithin(0, w, b + w); this.inks.fill(this.fg, b, b + w);
  };
  Machine.prototype.put = function (text) {
    let i = 0;
    while (i < text.length) {
      if (this.col >= this.cols) this.newline();
      const n = Math.min(text.length - i, this.cols - this.col);
      const at = this.row * this.cols + this.col;
      for (let k = 0; k < n; k++) this.chars[at + k] = text.charCodeAt(i + k);
      this.inks.fill(this.fg, at, at + n);
      this.col += n;
      i += n;
    }
    // Filling the last column moves the cursor to the next line at once.
    if (this.col >= this.cols) this.newline();
    this.dirty = true;
  };
  Machine.prototype.locate = function (r, c, ln) {
    r = Math.floor(r);
    c = c == null ? this.col + 1 : Math.floor(c);
    if (r < 1 || r > this.rows || c < 1 || c > this.cols) throw illegal(ln);
    if (r === this.rows && !this.keyOff) throw illegal(ln);
    if (r === 1 && c === 1 && this.dirty) this.closeFrame();
    this.row = r - 1;
    this.col = c - 1;
  };
  Machine.prototype.color = function (c, ln) {
    c = Math.floor(c);
    if (c < 0 || c > 15) throw illegal(ln);
    this.fg = c;
  };
  // A frame: copies of the two screen buffers, its size, its statement count
  // and the sounds played in it. rows and colors (one string a row; a colour is a hex digit) are
  // made only when asked for.
  function Frame(m) {
    this.cols = m.cols;
    this.height = m.rows;
    this.chars = m.chars.slice();
    this.inks = m.inks.slice();
    this.stmts = m.count - m.frameStart;
    this.sounds = m.sounds;
  }
  Object.defineProperties(Frame.prototype, {
    rows: { get() {
      const out = [];
      for (let r = 0; r < this.height; r++) out.push(String.fromCharCode.apply(null, this.chars.subarray(r * this.cols, (r + 1) * this.cols)));
      return out;
    } },
    colors: { get() {
      const out = [];
      for (let r = 0; r < this.height; r++) {
        let s = '';
        for (let c = r * this.cols; c < (r + 1) * this.cols; c++) s += this.inks[c].toString(16);
        out.push(s);
      }
      return out;
    } },
  });
  Machine.prototype.closeFrame = function () {
    this.frames.push(new Frame(this));
    this.sounds = [];
    this.frameStart = this.count;
    this.dirty = false;
  };
  Machine.prototype.screenText = function () { return new Frame(this).rows; };

  function fmtNum(n) {
    let s = Number.isInteger(n) ? String(n) : String(+n.toPrecision(7));
    if (s.startsWith('0.')) s = s.slice(1);
    else if (s.startsWith('-0.')) s = '-' + s.slice(2);
    return (n < 0 ? '' : ' ') + s + ' ';
  }

  Machine.prototype.print = function (items, newline) {
    if (this.frameLines) return this.printTeletype(items, newline);
    for (const it of items) {
      if (it.k === 'str') this.put(it.e(this));
      else if (it.k === 'num') this.put(fmtNum(it.e(this)));
      else if (it.k === 'tab') {
        const c = Math.floor(it.e(this)) - 1;
        if (c < this.col) this.newline();
        if (c > this.col) this.put(' '.repeat(Math.min(c, this.cols) - this.col));
      } else if (it.k === 'zone') {
        this.put(' '.repeat(14 - (this.col % 14)));
      }
    }
    if (newline) { this.newline(); this.dirty = true; }
  };
  Machine.prototype.printTeletype = function (items, newline) {
    for (const it of items) {
      if (it.k === 'str') this.cur += it.e(this);
      else if (it.k === 'num') this.cur += fmtNum(it.e(this));
      else if (it.k === 'tab') {
        const c = Math.floor(it.e(this)) - 1;
        while (this.cur.length < c) this.cur += ' ';
      } else if (it.k === 'zone') {
        do this.cur += ' '; while (this.cur.length % 14);
      }
    }
    if (newline) { this.lines.push(this.cur); this.cur = ''; }
  };

  // Runs up to `budget` statements. Returns 'frame' | 'budget' | 'done'.
  Machine.prototype.ready = function () {
    return this.frameLines ? this.lines.length >= this.frameLines : this.frames.length > 0;
  };
  Machine.prototype.run = function (budget) {
    const stmts = this.prog.stmts;
    while (budget-- > 0) {
      if (this.ready()) return 'frame';
      if (this.halted || this.pc >= stmts.length) { this.halted = true; return 'done'; }
      const st = stmts[this.pc];
      let next = this.pc + 1;
      this.count++;
      try {
        if (st.run) st.run(this);
        else if (st.cond) { if (st.cond(this)) next = st.target; }
        else if (st.jump != null) next = st.target;
        else if (st.on) {
          const k = Math.floor(st.on(this));
          if (k < 0 || k > 255) throw illegal(st.ln);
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
      } catch (e) {
        if (e.basicLine === undefined) throw BasicError(st.ln, e.message);
        throw e;
      }
      this.pc = next;
    }
    return this.ready() ? 'frame' : 'budget';
  };

  // Teletype mode: the next group of lines. Screen mode: the next frame's rows.
  Machine.prototype.takeFrame = function () {
    if (this.frameLines) return this.lines.splice(0, this.frameLines);
    return this.frames.shift();
  };

  return { compile, Machine, create: (src, opts) => new Machine(src, opts) };
});
