// Engine checks: node tools/basic.test.js
const B = require('./basic.js');
let fails = 0;
function ok(name, cond, extra) { if (!cond) { fails++; console.log('FAIL', name, extra ?? ''); } else console.log('ok  ', name); }
function err(name, src, re, opts) {
  try { const m = B.create(src, opts); m.run(1e5); ok(name, false, 'no error'); }
  catch (e) { ok(name, re.test(e.message), e.message); }
}
// strings, functions, DATA, screen frame
let m = B.create([
  '10 WIDTH 80', '20 KEY OFF', '30 CLS',
  '40 READ A$, N, B$', '50 LET C$ = LEFT$(A$,2) + MID$(A$,3,1) + RIGHT$(A$,1)',
  '60 LOCATE 1,1', '70 PRINT C$; N; LEN(B$); ASC(B$); CHR$(65)',
  '80 PRINT MID$(B$,2)', '90 LOCATE 1,1', '100 LET K$ = INKEY$',
  '110 IF K$ = "" THEN 100', '120 PRINT "KEY "; K$;', '130 LOCATE 1,1', '140 END',
  '150 DATA ABCDE, 3.5, "x,y"',
].join('\n'), { strict: true });
let r = m.run(1e5);
let f = m.takeFrame();
ok('frame at LOCATE 1,1', r === 'frame' && f.rows.length === 25 && f.rows[0].length === 80, r);
ok('string ops', f.rows[0].startsWith('ABCE 3.5  3  120 A'), JSON.stringify(f.rows[0]));
ok('MID$ no length', f.rows[1].startsWith(',y'), JSON.stringify(f.rows[1]));
ok('stmt count', f.stmts > 5, f.stmts);
r = m.run(1000); ok('waits for key', r === 'budget');
m.press('w'); r = m.run(1000); f = m.takeFrame();
ok('INKEY$', r === 'frame' && f.rows[0].startsWith('KEY w'), JSON.stringify(f.rows[0]));
// key buffer limit
m = B.create('10 END'); for (let i = 0; i < 20; i++) m.press('a'); ok('15-key buffer', m.keys.length === 15);
// full last row with ; scrolls, 79 chars does not
m = B.create(['10 KEY OFF', '20 LOCATE 1,1', '30 PRINT "TOP";', '40 LOCATE 25,1', '50 PRINT STRING;', '60 LOCATE 1,1'].join('\n').replace('STRING', '"' + 'x'.repeat(80) + '"'));
m.run(1e4); f = m.takeFrame(); ok('80 chars on row 25 scrolls', !f.rows[0].startsWith('TOP'));
m = B.create(['10 KEY OFF', '20 LOCATE 1,1', '30 PRINT "TOP";', '40 LOCATE 25,1', '50 PRINT STRING;', '60 LOCATE 1,1'].join('\n').replace('STRING', '"' + 'x'.repeat(79) + '"'));
m.run(1e4); f = m.takeFrame(); ok('79 chars on row 25 stays', f.rows[0].startsWith('TOP') && f.rows[24].startsWith('xxx'));
// numbers print like GW-BASIC
m = B.create('10 PRINT .5; -.25; 1/3;\n20 LOCATE 1,1'); m.run(1e4); f = m.takeFrame();
ok('number format', f.rows[0].startsWith(' .5 -.25  .3333333'), JSON.stringify(f.rows[0]));
// string arrays
m = B.create('10 DIM A$(3)\n20 LET A$(2) = "HI"\n30 PRINT A$(2); A$(1); "!";\n40 LOCATE 1,1'); m.run(1e4); f = m.takeFrame();
ok('string array', f.rows[0].startsWith('HI!'));
// RESTORE n starts at that DATA line, in line order whatever the source order
m = B.create(['30 DATA C, D', '10 READ A$', '20 RESTORE 40', '25 READ B$', '26 RESTORE 30',
  '27 READ C$', '28 RESTORE', '29 READ D$', '31 PRINT A$; B$; C$; D$;', '32 LOCATE 1,1', '35 END',
  '40 DATA E', '5 DATA A, B'].join('\n'), { strict: true });
m.run(1e4); f = m.takeFrame(); ok('RESTORE line', f.rows[0].startsWith('AECA'), JSON.stringify(f.rows[0]));
m = B.create('10 RESTORE 15\n15 REM\n20 READ A$\n30 PRINT A$;\n40 LOCATE 1,1\n50 DATA X'); m.run(1e4);
ok('RESTORE non-DATA line', m.takeFrame().rows[0].startsWith('X'));
// errors
err('RESTORE undefined line', '10 RESTORE 99', /UNDEFINED LINE 99/);
err('RESTORE expression', '10 RESTORE A', /EXPECTED LINE NUMBER/);
err('type mismatch LET', '10 LET A = "X"', /TYPE MISMATCH/);
err('type mismatch +', '10 LET A$ = "X" + 1', /TYPE MISMATCH/);
err('type mismatch IF', '10 IF A$ = 1 THEN 10', /TYPE MISMATCH/);
err('colon rejected', '10 PRINT 1: PRINT 2', /BAD CHARACTER/);
err('ELSE rejected', '10 IF A = 1 THEN 10 ELSE 10', /EXTRA TEXT/);
err('long name rejected', '10 LET AB = 1', /BAD VARIABLE/);
err('strict line length', '10 REM ' + 'x'.repeat(255), /LONGER THAN 255/, { strict: true });
err('string too long', '10 LET A$ = "x"\n20 LET A$ = A$ + A$\n30 GOTO 20', /STRING TOO LONG/);
err('bad numeric DATA', '10 READ A\n20 DATA HELLO', /SYNTAX ERROR/);
err('MID$ start 0', '10 LET A$ = MID$("AB",0,1)', /ILLEGAL FUNCTION CALL/);
err('LOCATE 25 with keys on', '10 LOCATE 25,1', /ILLEGAL FUNCTION CALL/);
err('WIDTH 60', '10 WIDTH 60', /ILLEGAL FUNCTION CALL/);
err('WIDTH 480 needs 150 rows', '10 WIDTH 480, 100', /ILLEGAL FUNCTION CALL/);
err('WIDTH 640 is gone', '10 WIDTH 640, 200', /ILLEGAL FUNCTION CALL/);
// the 480 x 150 screen: 150 rows of 480, and 479 chars on the last row do not scroll
m = B.create(['10 WIDTH 480, 150', '20 KEY OFF', '30 LOCATE 1,1', '40 PRINT "TOP";', '50 LOCATE 150,1', '60 PRINT S$;', '61 PRINT S$;', '63 PRINT LEFT$(S$, 159);', '70 LOCATE 1,1'].join('\n'));
m.v['S$'] = 'x'.repeat(159) + 'y'; m.run(1e4); f = m.takeFrame();
ok('480x150 screen', f.rows.length === 150 && f.rows[0].length === 480 && f.rows[0].startsWith('TOP') && f.rows[149].startsWith('xxx') && f.rows[149][319] === 'y');
// COLOR: each cell keeps the colour it was printed in; 7 until COLOR says
// otherwise; overprinting takes the new colour; scrolling moves colours too
m = B.create(['10 LOCATE 1,1', '20 PRINT "AB";', '30 COLOR 4', '40 PRINT "CD";', '50 LOCATE 1,2', '60 COLOR 14',
  '70 PRINT "X";', '80 COLOR 7', '90 LOCATE 1,1'].join('\n'), { strict: true });
m.run(1e4); f = m.takeFrame();
ok('COLOR per cell', f.rows[0].startsWith('AXCD') && f.colors[0].startsWith('7e44') && f.colors[1] === '7'.repeat(80),
  JSON.stringify([f.rows[0].slice(0, 4), f.colors[0].slice(0, 4)]));
m = B.create(['10 KEY OFF', '20 COLOR 2', '30 LOCATE 25,1', '40 PRINT "G"', '50 LOCATE 1,1'].join('\n'));
m.run(1e4); f = m.takeFrame();
ok('colours scroll with the text', f.rows[23].startsWith('G') && f.colors[23][0] === '2', JSON.stringify(f.colors[23].slice(0, 2)));
err('COLOR 16', '10 COLOR 16', /ILLEGAL FUNCTION CALL/);
err('COLOR with a background', '10 COLOR 4, 1', /EXTRA TEXT/);
m = B.create(['10 PLAY "a.wav"', '20 PLAY "b" + ".wav"', '30 PRINT "X"', '40 LOCATE 1,1', '50 PRINT "Y"', '60 LOCATE 1,1'].join('\n'), { strict: true });
const heard = () => { m.run(1e4); return m.takeFrame().sounds; };
ok('PLAY names go with their frame', JSON.stringify([heard(), heard()]) === '[["a.wav","b.wav"],[]]');
err('PLAY a number', '10 PLAY 1', /TYPE MISMATCH/);
m = B.create(['10 PLAY "m.wav", .5', '20 PRINT "X"', '30 LOCATE 1,1', '40 PRINT "Y"', '50 LOCATE 1,1'].join('\n'), { strict: true });
const tune = () => { m.run(1e4); const t = m.takeFrame(); return [t.music, t.sounds]; };
ok('PLAY with a fade is the music of its frame', JSON.stringify([tune(), tune()]) === '[[{"name":"m.wav","fade":0.5},[]],[null,[]]]');
m = B.create(['10 PLAY "", .5', '20 PRINT "X"', '30 LOCATE 1,1'].join('\n'), { strict: true });
ok('PLAY "" with a fade ends the music', JSON.stringify(tune()) === '[{"name":"","fade":0.5},[]]');
err('PLAY with a string for the fade', '10 PLAY "a", "b"', /TYPE MISMATCH/);
err('PLAY with a fade under 0', '10 PLAY "a", -1', /ILLEGAL FUNCTION CALL/);
console.log(fails ? fails + ' failed' : 'all passed');
process.exitCode = fails ? 1 : 0;
