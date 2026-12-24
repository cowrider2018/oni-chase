10 REM ONI CHASE - a BASIC game for the Jam for All BASIC Dialects #8
20 REM theme: chasing. Run after the oni across the
25 REM land. Lines 9000 and up are the art (ART.BAS, made by tools/cli.js pack).
30 WIDTH 480, 150
40 KEY OFF
50 CLS
60 DIM V$(150, 2), K(10), M(10), A$(40), Y$(127), P$(15), L$(19), D$(4), N$(7, 12), K6(64), K7(64)
61 DIM W1(2, 40), W2(2, 40), W3(2, 40), W4(2), W5(2)
62 DIM I2(31), I3(31), I5(39), I6(39), I7(39)
70 DIM L1(4), L2(4), L3(4), L4(4), L5(4)
71 DIM G5(4), G6(4), Y7(127), Q$(7, 15)
80 REM what is printed over the screen in colour (6030): B1 pieces, each at
81 REM row B2(), column B3(), in colour B4(), F$() the text; B5 the colour 6000
82 REM lays in, 7 (plain) but while art of another colour is drawn
84 DIM B2(250), B3(250), B4(250), F$(250)
85 DIM S5(31), S6(31), E8$(31, 10)
86 LET B5 = 7
89 REM grey blocks, j paler
90 LET B$ = ""
105 LET I1$ = ""
110 FOR I = 1 TO 160
120 LET B$ = B$ + " "
135 LET I1$ = I1$ + "j"
140 NEXT I
141 REM the ground's stone, 8 by 8 pixels (16 columns by 8 rows, img/stone.png,
142 REM packed at 9990): P$(r) is row r (0 the top) of a cell's 16, row r of
143 REM the stone twice down, 192 columns; O$ the outline, 192 columns of l
144 RESTORE 9990
145 FOR I = 0 TO 7
146 READ Z$
147 LET P$(I) = ""
148 FOR J = 1 TO 8
149 LET P$(I) = P$(I) + MID$(Z$, J, 1) + MID$(Z$, J, 1)
150 NEXT J
151 LET P$(I) = P$(I) + P$(I) + P$(I)
152 LET P$(I) = P$(I) + P$(I) + P$(I) + P$(I)
153 LET P$(I + 8) = P$(I)
154 NEXT I
155 LET O$ = ""
156 FOR I = 1 TO 192
157 LET O$ = O$ + "l"
158 NEXT I
159 REM keys, by their numbers K(1) to K(10): A D W space S F, then the arrows up left right down
160 LET C$ = "ADW SF" + CHR$(30) + CHR$(29) + CHR$(28) + CHR$(31)
161 LET B0$ = "00000000000000000000"
162 FOR I = 0 TO 127
163 LET Y$(I) = B0$
164 NEXT I
165 LET G3$ = "11111111111111111111"
166 REM the hero's jump: its speed and fall per tick (about 41 rows high, two
167 REM blocks up but not three; about 30 ticks in the air). The rocks' fall per
168 REM tick and bounce (24 rows high); D9 the rows of a cell (16 columns wide)
169 LET D9 = 8
170 LET J8 = 6
171 LET F7 = .4
172 LET F8 = .56
173 LET J9 = 5.5
174 REM the kinds of piece the land is made of (3100, numbered 1 to 9 there),
175 REM each piece one of those listed here at random: leave out a number to
176 REM leave that kind out
177 LET T0$ = "12457"
178 REM the oni slides down a wall at most H4 a tick; its kick off a wall H5
179 REM away and H6 up; its jump J7 up, to .9 of the hero's height
180 LET H4 = 1.2
181 LET H5 = 3.6
182 LET H6 = 5.6
183 LET J7 = J8 * SQR(.9)
184 GOSUB 3500
185 GOSUB 7000
186 LET W = 1
187 GOSUB 191
188 GOSUB 300
189 GOSUB 3510
190 GOTO 400
191 REM ---- L$(r), row r of the ground as 4040 draws it (3430), 128 columns of
192 REM 0 at first; E$ a row on screen with no cell (31 of 0, then the 9 that
193 REM ends the last run)
194 LET Z$ = "0000000000000000"
195 LET Z$ = Z$ + Z$ + Z$ + Z$ + Z$ + Z$ + Z$ + Z$
196 FOR I = 0 TO 19
197 LET L$(I) = Z$
198 NEXT I
199 LET E$ = LEFT$(Z$, 31) + "9"
200 REM D$(k): kind k twice, for 6800 to step through a run 2 columns at a time
201 FOR I = 0 TO 4
202 LET D$(I) = CHR$(48 + I) + CHR$(48 + I)
203 NEXT I
204 REM N$(r, k): row r (0 to 7) of a run of kind k, as 4040 draws it: the
205 REM stone, the outline O$ on the top row of 2 and 4, the bottom of 3 and 4;
206 REM k + 4 with its first 2 columns outline, k + 8 its last 2 (192 columns)
207 FOR I = 0 TO 7
208 FOR J = 1 TO 4
209 LET N$(I, J) = P$(I)
210 NEXT J
211 NEXT I
212 LET N$(0, 2) = O$
213 LET N$(0, 4) = O$
214 LET N$(7, 3) = O$
215 LET N$(7, 4) = O$
216 FOR I = 0 TO 7
217 FOR J = 1 TO 4
218 LET N$(I, J + 4) = "ll" + MID$(N$(I, J), 3)
219 LET N$(I, J + 8) = LEFT$(N$(I, J), 190) + "ll"
220 NEXT J
221 NEXT I
222 REM Q$(r, k): row r of a falling cell (5300), of kind k - 4 INT(k / 4) + 1, its first 2 columns outline if INT(k / 4) is odd, its last 2 if k > 7
223 REM (corners left square)
224 FOR I = 0 TO 7
225 FOR J = 0 TO 15
226 LET Z$ = LEFT$(N$(I, J - 4 * INT(J / 4) + 1), 16)
227 IF INT(J / 4) = 2 * INT(J / 8) THEN 229
228 LET Z$ = "ll" + MID$(Z$, 3)
229 IF J < 8 THEN 231
230 LET Z$ = LEFT$(Z$, 14) + "ll"
231 LET Q$(I, J) = Z$
232 NEXT J
233 NEXT I
234 RETURN
300 REM ---- start a chase: the hero standing at column 100 on the ground, the
301 REM oni at its place O5 on the right of the screen. World row 0 (the
302 REM ground) is screen row 125
310 LET X = 100
312 LET Y = 0
316 LET V = 0
317 LET U2 = 0
318 LET G = 1
320 LET U5 = 0
321 LET Q1 = 0
322 LET F1 = 1
324 LET A = 0
326 LET A1 = 0
328 LET H = 0
332 LET R = 0
333 LET R1 = 0
334 LET C1 = 123
335 LET R2 = 1
336 LET P9 = 3.2
337 LET R5 = 0
338 LET S8 = 0
339 LET R7 = 0
340 LET Q3 = 0
341 LET P3 = 0
342 LET O5 = 400
344 LET O1 = O5
345 LET S0 = 0
346 LET O2 = 0
347 LET V3 = 0
348 LET O3 = 1
349 LET O4 = 2 * P9
350 LET O6 = 16
351 GOSUB 3180
352 LET O8 = 0
353 LET O9 = 36
354 LET E = 0
355 LET K1 = 0
356 LET U7 = 0
357 LET N7 = 0
358 LET G8 = 0
359 LET Q8 = 0
360 LET U4 = -8
361 LET Q7 = 100
362 GOSUB 2990
363 REM the land from world column -128 on (3000): its first piece 56 cells
364 REM of solid ground on row 14 (to cell 48), no trees; H1 the row of the
365 REM top it ends on. 42 columns made now, the rest 2 a tick (U0)
366 LET U4 = -8
367 LET X5 = -8
368 LET G1$ = ""
369 LET G2$ = ""
370 LET G4$ = ""
371 LET W9 = 0
372 LET H1 = 14
373 FOR I = 0 TO 31
374 LET I2(I) = -9999
375 NEXT I
376 LET Z5 = 56
378 GOSUB 3140
381 LET I4 = 0
382 LET F6 = -8
383 LET F5 = 0
384 GOSUB 3690
385 LET U0 = 42
386 GOSUB 3000
387 LET X4 = 40
388 GOSUB 3430
390 RETURN
400 REM ---- one frame: read every key the shell sent (it sends each held key
402 REM once a frame), then play one tick (24 a second). M() holds the keys of
404 REM the last tick played
410 LOCATE 1, 1
420 FOR I = 1 TO 10
424 LET K(I) = 0
426 NEXT I
428 LET Y8 = 0
429 REM Y8 the keys read; once lost (W 3) those held since the last tick do not count
430 LET K$ = INKEY$
432 IF K$ = "" THEN 480
434 LET Y8 = Y8 + 1
436 IF ASC(K$) < 97 THEN 440
438 LET K$ = CHR$(ASC(K$) - 32)
440 FOR I = 1 TO 10
442 IF MID$(C$, I, 1) <> K$ THEN 446
444 LET K(I) = 1
445 LET Y8 = Y8 - M(I) * INT(W / 3)
446 NEXT I
448 GOTO 430
480 IF W = 0 THEN 510
482 REM the title (W 1), the end (2) or the chase lost (3, 700): wait for a key
484 LET Z = RND
485 GOSUB 700
486 IF Y9 = 0 THEN 492
488 LET Y9 = Y9 - 1
490 GOTO 580
492 IF Y8 = 0 THEN 580
494 IF W = 1 THEN 498
496 GOSUB 300
498 LET W = 0
499 GOTO 580
510 LET S9 = S9 + 1
530 GOSUB 1000
532 GOSUB 1070
540 GOSUB 2000
550 GOSUB 2500
554 LET U0 = 2
555 GOSUB 3000
556 LET X4 = 4
557 GOSUB 3430
558 GOSUB 3600
560 GOSUB 2700
580 FOR I = 1 TO 10
582 LET M(I) = K(I)
584 NEXT I
600 GOSUB 4000
610 GOTO 400
700 REM ---- the chase lost (W 3, 1710), a tick of it: U7 counts them, U9 the columns
702 REM moved. In 72 ticks (3 seconds) all goes 960 left, in whole pixels (2 columns): the
704 REM land as it was, nothing on it moving, and joined to it a wall of stone as wide as the
706 REM screen, which covers it all on tick 36 (4860); then what is past the wall (4200),
708 REM which runs on at 6 a tick for good
710 IF W <> 3 THEN 734
712 LET Q8 = 0
714 LET V3 = 0
716 LET U7 = U7 + 1
718 IF U7 <= 72 THEN 724
720 LET U9 = U9 + 6
722 RETURN
724 LET Z = 2 * INT(20 * U7 / 3) - U9
726 LET U9 = U9 + Z
728 IF U7 > 36 THEN 734
730 GOSUB 1382
732 LET Q3 = S8
734 RETURN
1000 REM ---- the hero: X the middle of the feet (on screen), Y the row it
1001 REM stands on (up is +), U2 and V its speed across and up; G 0 in the air,
1002 REM 1 on the blocks. Its box is 24 columns (12 either side) by world rows Y
1003 REM to Y + 14. Cells are solid from the sides and from below: its head stops
1004 REM at them (1330); only S drops it through the one it stands on
1005 REM (1430): passing through (F2 1) it is not pushed and does not cling,
1006 REM until clear of them. A jump pressed is kept 3 ticks; one is allowed
1007 REM 2 ticks after leaving an edge. The action: A 1 strike, 2 hurt; A1
1008 REM counts its ticks
1010 IF H = 0 THEN 1012
1011 LET H = H - 1
1012 LET E2 = Y
1013 IF A = 0 THEN 1100
1014 LET A1 = A1 + 1
1016 ON A GOTO 1020, 1040
1020 REM strike: the blow lands on tick 2, the swing ends after tick 6
1022 IF A1 <> 2 THEN 1026
1024 GOSUB 1600
1026 IF A1 < 6 THEN 1100
1028 LET A = 0
1030 GOTO 1100
1040 REM hurt: no control for 10 ticks
1042 IF A1 < 10 THEN 1130
1044 LET A = 0
1070 REM ---- the hero's steps, one every 6 ticks of its run (two to a round of s_run), the six of them in turn
1072 IF G = 0 THEN 1079
1074 IF R - 6 * INT(R / 6) <> 1 THEN 1079
1076 LET Z = INT(R / 6)
1078 ON Z - 6 * INT(Z / 6) + 1 GOTO 1080, 1082, 1084, 1086, 1088, 1090
1079 RETURN
1080 PLAY "s_run_1.wav"
1081 RETURN
1082 PLAY "s_run_2.wav"
1083 RETURN
1084 PLAY "s_run_3.wav"
1085 RETURN
1086 PLAY "s_run_4.wav"
1087 RETURN
1088 PLAY "s_run_5.wav"
1089 RETURN
1090 PLAY "s_run_6.wav"
1091 RETURN
1100 REM ---- a press of W, of space or of up, each on its own whatever the others do, is kept for 3 ticks (Q1); F strikes
1101 GOSUB 1430
1110 IF K(3) > M(3) THEN 1114
1111 IF K(4) > M(4) THEN 1114
1112 IF K(7) <= M(7) THEN 1116
1114 LET Q1 = 3
1116 IF K(6) = 0 THEN 1130
1118 IF M(6) = 1 THEN 1130
1120 IF A > 0 THEN 1130
1122 LET A = 1
1124 LET A1 = 0
1126 PLAY "s_attack.wav"
1130 REM ---- A or left, D or right (U1 the way held, F1 the way faced): the hero moves P9 a
1131 REM tick the way held this tick, on the blocks or in the air, and stops at
1132 REM once with neither. Not while hurt; for Q2 ticks after a kick off a wall
1133 REM it keeps the kick's speed away from the wall
1134 LET Z = 0
1136 IF A = 2 THEN 1146
1138 IF K(1) + K(8) = 0 THEN 1142
1140 LET Z = Z - 1
1142 IF K(2) + K(9) = 0 THEN 1146
1144 LET Z = Z + 1
1146 LET U1 = Z
1148 IF Z = 0 THEN 1152
1150 LET F1 = Z
1152 IF Q2 = 0 THEN 1158
1154 LET Q2 = Q2 - 1
1156 GOTO 1200
1158 LET U2 = Z * P9
1200 REM ---- the jump kept in Q1: on the blocks, or within U5 ticks of leaving
1201 REM them, a jump (J8 up); else beside a wall (U3 the side it is on) a kick
1202 REM off it: H6 up, H5 away, facing away, the keys left alone for 3 ticks
1204 IF U5 = 0 THEN 1208
1206 LET U5 = U5 - 1
1208 IF Q1 = 0 THEN 1240
1210 LET Q1 = Q1 - 1
1212 IF G > 0 THEN 1218
1214 IF U5 > 0 THEN 1218
1216 GOTO 1228
1218 LET V = J8
1220 LET G = 0
1222 LET Q1 = 0
1224 LET U5 = 0
1225 PLAY "s_jump.wav"
1226 GOTO 1240
1228 IF U3 = 0 THEN 1240
1230 LET V = H6
1232 LET U2 = -U3 * H5
1234 LET F1 = -U3
1236 LET Q2 = 3
1238 LET Q1 = 0
1239 PLAY "s_jump.wav"
1240 REM ---- move across: the box is kept out of the blocks (1360) unless it
1241 REM is passing through them (F2), and on the screen (12 at least); past
1242 REM column 100 the camera follows, and back under column 60 (1500).
1243 REM Then F2 ends once clear of them (1420); U3 the side a wall is on (1460)
1244 LET X = X + U2
1246 IF X >= 12 THEN 1251
1248 LET X = 12
1250 LET U2 = 0
1251 IF F2 = 1 THEN 1254
1252 GOSUB 1360
1254 GOSUB 1500
1259 GOSUB 1420
1260 GOSUB 1460
1261 IF G = 2 THEN 1346
1262 REM ---- stand on the highest block top under the box (its sides and middle: a pillar is narrower than it) at or below the feet
1264 LET Z3 = Y
1265 LET Z4 = S8 + X - 12
1266 GOSUB 1950
1267 LET Q6 = Z
1268 LET P1 = Z
1269 LET Z4 = S8 + X
1270 GOSUB 1950
1271 IF Z <= P1 THEN 1273
1272 LET P1 = Z
1273 LET Z4 = S8 + X + 12
1274 GOSUB 1950
1280 IF Z <= P1 THEN 1282
1281 LET P1 = Z
1282 IF G = 0 THEN 1300
1283 REM a top sunk 1.5 rows at most (a column falling, 3600) is ridden down; lower, off an edge: falling, a jump still allowed for 2 ticks
1284 IF P1 < Y - 1.5 THEN 1287
1285 LET Y = P1
1286 GOTO 1290
1287 LET G = 0
1288 LET V = 0
1289 LET U5 = 2
1290 IF G = 0 THEN 1300
1291 REM standing: the run counts on while moving; a spot with blocks under
1292 REM both sides of the box is kept to come back to (Q7, Q5)
1293 LET R = R + 1
1294 IF ABS(U2) > .5 THEN 1296
1295 LET R = 0
1296 IF Q6 <> Z THEN 1490
1297 LET Q7 = S8 + X
1298 LET Q5 = Y
1299 GOTO 1490
1300 REM ---- in the air: falling at most 6 a tick, or H4 sliding down a wall
1301 REM held toward
1302 LET V = V - F7
1304 IF U3 = 0 THEN 1310
1305 IF U1 <> U3 THEN 1310
1306 IF V >= -H4 THEN 1310
1308 LET V = -H4
1310 IF V >= -6 THEN 1314
1312 LET V = -6
1314 LET Z2 = Y
1316 LET Y = Y + V
1318 IF V > 0 THEN 1330
1320 IF Z2 < P1 - .5 THEN 1342
1322 IF Y > P1 THEN 1342
1324 LET Y = P1
1326 LET V = 0
1328 LET G = 1
1329 GOTO 1490
1330 REM going up: a cell the head (row Y + 14) comes into, or one falling on it (2 rows in at most), stops it
1331 REM right under it. Deeper in one already (knocked there), it passes out of it (F2 1)
1332 IF F2 = 1 THEN 1490
1333 LET Z9 = S8 + X
1334 LET Z6 = Z2 + 14
1335 LET Z7 = Y + 14
1336 GOSUB 1934
1337 IF Z = 0 THEN 1490
1338 LET Z = D9 * INT((Z7 + Y7(Z5)) / D9) - Y7(Z5) - 14
1339 IF Z < Z2 - 2 THEN 1454
1340 LET Y = Z - .01
1341 LET V = 0
1342 IF Y >= -40 THEN 1490
1344 GOTO 1710
1345 REM ---- on rock Q4, which carries it (2553); off its ends it falls
1346 IF L5(Q4) <> 1 THEN 1352
1348 IF ABS(L1(Q4) - X) > 36 THEN 1352
1350 LET R = 0
1351 RETURN
1352 LET G = 0
1354 LET V = 0
1356 LET U5 = 2
1358 GOTO 1300
1360 REM ---- the hero's box against the blocks: a block at a side of it, or in its middle (a pillar is narrower), from half a row
1361 REM over its feet (as far as 1950 lands it on a top) to its head pushes it back out and stops it
1362 LET Z6 = Y + .5
1363 LET Z7 = Y + 14
1364 LET Z4 = S8 + X + 12
1365 GOSUB 1970
1366 IF Z = 0 THEN 1370
1367 LET X = 16 * INT(Z4 / 16) - S8 - 12.01
1368 LET U2 = 0
1369 RETURN
1370 LET Z4 = S8 + X - 12
1371 GOSUB 1970
1372 IF Z = 0 THEN 1377
1374 LET X = 16 * INT(Z4 / 16) + 16 - S8 + 12.01
1375 LET U2 = 0
1376 RETURN
1377 LET Z4 = S8 + X
1378 GOSUB 1970
1379 ON Z * (1 + INT(Z4 / 8) - 2 * INT(Z4 / 16)) GOTO 1367, 1374
1380 RETURN
1381 REM ---- the camera moves Z columns on: everything on screen Z back
1382 LET S8 = S8 + Z
1384 LET X = X - Z
1386 LET O1 = O1 - Z
1392 FOR I = 1 TO 4
1394 LET L1(I) = L1(I) - Z
1398 NEXT I
1399 RETURN
1400 REM ---- fallen out of the world, not lost (1710): back where it last stood on both feet
1401 REM (Q7, Q5; on the screen, ahead of the falling edge F6), else on the
1402 REM nearest block top to it (1560); blinking and safe
1403 LET Z4 = S8 + 12
1404 IF Z4 >= 16 * F6 + 12 THEN 1406
1405 LET Z4 = 16 * F6 + 12
1406 IF Z4 >= Q7 THEN 1408
1407 LET Z4 = Q7
1408 LET Z3 = Q5 + 1
1409 GOSUB 1950
1410 IF Z >= Q5 - .5 THEN 1415
1411 LET D1 = Z4
1412 GOSUB 1560
1413 LET Z4 = D4
1414 LET Z = D5
1415 LET X = Z4 - S8
1416 LET Y = Z
1417 LET V = 0
1418 LET U2 = 0
1419 GOTO 1700
1420 REM ---- passing through (F2 1) ends once the box holds no cell (1930)
1421 IF F2 = 0 THEN 1429
1422 LET Z9 = S8 + X
1423 LET Z3 = Y
1424 GOSUB 1930
1425 IF Z = 1 THEN 1429
1426 LET F2 = 0
1429 RETURN
1430 REM ---- S or down pressed on the blocks: drop through them to the next top below
1431 REM under the box (its sides and middle), if there is one; a cell right under the
1432 REM one stood on (solid ground) does not count
1433 IF K(5) > M(5) THEN 1435
1434 IF K(10) <= M(10) THEN 1449
1435 IF G <> 1 THEN 1449
1436 IF A = 2 THEN 1449
1437 LET Z3 = Y - 1
1438 LET Z9 = -999
1439 FOR K0 = -12 TO 12 STEP 12
1440 LET Z4 = S8 + X + K0
1441 GOSUB 1950
1442 LET Z9 = (Z9 + Z + ABS(Z9 - Z)) / 2
1443 NEXT K0
1445 IF Z9 = -999 THEN 1449
1446 IF Z9 > Y - D9 - .5 THEN 1449
1447 LET Y = Y - 1
1448 GOTO 1450
1449 RETURN
1450 LET G = 0
1451 LET V = 0
1452 LET U5 = 0
1453 LET Q1 = 0
1454 LET F2 = 1
1455 RETURN
1460 REM ---- U3: 1 if a block is within 3 columns right of the box (between
1461 REM the rows 2 above its feet and 1 below its head), -1 if left, else 0;
1462 LET U3 = 0
1463 IF F2 = 1 THEN 1490
1464 LET Z6 = Y + 2
1466 LET Z7 = Y + 13
1468 LET Z4 = S8 + X + 15
1470 GOSUB 1970
1472 IF Z = 0 THEN 1478
1474 LET U3 = 1
1476 RETURN
1478 LET Z4 = S8 + X - 15
1480 GOSUB 1970
1482 IF Z = 0 THEN 1490
1484 LET U3 = -1
1490 RETURN
1500 REM ---- the camera follows the hero (1382): on past column 100 (1522), back
1501 REM under column 60, but never so far back as to show more than 2 cell
1502 REM columns behind the falling edge F6 (3600), nor left of world column 0
1503 IF X <= 100 THEN 1507
1504 LET Z = X - 100
1505 GOSUB 1522
1506 RETURN
1507 IF X >= 60 THEN 1520
1508 LET Z1 = 16 * F6 - 32
1509 IF Z1 >= 0 THEN 1511
1510 LET Z1 = 0
1511 LET Z = X - 60
1512 IF S8 + Z >= Z1 THEN 1514
1513 LET Z = Z1 - S8
1514 IF Z >= 0 THEN 1520
1516 GOSUB 1382
1520 RETURN
1522 REM ---- on past column 100: Z columns on, 8 a tick at most, and never so far that the oni leaves column 24 of the screen (it is
1523 REM never left behind, nor its land gone); the hero walks on up to column 456 meanwhile
1524 IF Z <= 8 THEN 1526
1525 LET Z = 8
1526 IF Z <= O1 - 24 THEN 1530
1527 LET Z = O1 - 24
1528 IF Z >= 0 THEN 1530
1529 LET Z = 0
1530 IF X - Z <= 456 THEN 1532
1531 LET X = 456 + Z
1532 GOSUB 1382
1533 RETURN
1540 REM ---- the hero pushed Z0 columns (knocked, or by a log): 8 at a time at most,
1541 REM out of the blocks after each (1360), so never through one
1542 LET Z9 = INT((ABS(Z0) + 7.99) / 8)
1543 IF Z9 = 0 THEN 1552
1544 LET Z2 = Z0 / Z9
1545 LET X = X + Z2
1546 IF F2 = 1 THEN 1548
1547 GOSUB 1360
1548 LET Z9 = Z9 - 1
1549 IF Z9 > 0 THEN 1545
1552 RETURN
1560 REM ---- D4, D5: the middle of the cell column nearest to world column D1
1561 REM with a top to land on, on the screen and not falling (F6, 3600):
1562 REM its highest cell, D5 its top. Columns out from D1's, ahead first;
1563 REM else the spot it last stood on
1564 LET E6 = 0
1566 LET E7 = INT((E6 + 1) / 2)
1568 IF E6 - INT(E6 / 2) * 2 = 0 THEN 1572
1570 LET E7 = -E7
1572 LET Z4 = 16 * (INT(D1 / 16) - E7) + 8
1574 IF Z4 < S8 + 12 THEN 1584
1575 IF Z4 < 16 * F6 THEN 1584
1576 IF Z4 > S8 + 468 THEN 1584
1578 LET Z3 = 999
1580 GOSUB 1950
1582 IF Z > -999 THEN 1592
1584 LET E6 = E6 + 1
1586 IF E6 <= 48 THEN 1566
1588 LET Z4 = Q7
1590 LET Z = Q5
1592 LET D4 = Z4
1594 LET D5 = Z
1596 RETURN
1600 REM ---- the blow (tick 2 of a strike): on the oni within reach (Q8 1,
1601 REM 2400), or on the log locked (Q8 2): struck away (L5 2, 2560) at 16
1602 REM columns a tick (a row 2.4) along the line from the hero's middle (7.5
1603 REM up) to the log's (4 up); the hero on it drops off
1604 IF Q8 = 2 THEN 1610
1605 IF Q8 <> 1 THEN 1690
1606 GOSUB 2400
1607 PLAY "s_hit.wav"
1608 GOTO 1690
1610 IF L5(H9) <> 1 THEN 1690
1611 PLAY "s_hit.wav"
1612 LET L5(H9) = 2
1614 LET L3(H9) = 16
1616 LET L4(H9) = 0
1618 LET Z1 = L1(H9) - X
1620 LET Z2 = (L2(H9) - 3.5 - Y) * 2.4
1622 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1624 IF Z3 < 1 THEN 1690
1626 LET L3(H9) = 16 * Z1 / Z3
1628 LET L4(H9) = 16 * Z2 / Z3 / 2.4
1690 RETURN
1700 REM ---- the end of 1400
1701 LET G = 1
1702 LET H = 36
1703 RETURN
1710 REM ---- fallen out of the world. Any of the box over land that has fallen (left of F6,
1712 REM 3600): the fall has caught up, the chase is lost (W 3, 700), no key taken for its 72
1714 REM ticks (Y9). Else, or with the oni caught already (N7), back on the land (1400)
1716 IF N7 > 0 THEN 1400
1718 IF S8 + X - 12 >= 16 * F6 THEN 1400
1720 LET W = 3
1722 LET U7 = 0
1724 LET U9 = 0
1726 LET Y9 = 72
1728 RETURN
1930 REM ---- Z = 1 if the hero's box with its feet at world column Z9, row
1931 REM Z3 (its sides and middle, rows Z3 to Z3 + 14) holds a cell
1932 LET Z6 = Z3
1933 LET Z7 = Z3 + 14
1934 LET Z4 = Z9 - 12
1935 GOSUB 1970
1936 IF Z = 1 THEN 1942
1937 LET Z4 = Z9
1938 GOSUB 1970
1939 IF Z = 1 THEN 1942
1940 LET Z4 = Z9 + 12
1941 GOSUB 1970
1942 RETURN
1950 REM ---- Z = the top (world row) of the highest cell at world column Z4
1951 REM whose top is at or below row Z3 (half a row of slack), -999 if none.
1952 REM Row R (0 to 19) tops at world row 8(14 - R), Y7() lower while falling
1953 LET Z5 = INT(Z4 / 16)
1954 LET Z5 = Z5 - INT(Z5 / 128) * 128
1955 LET Z = -999
1956 LET Z8 = 14 - INT((Z3 + Y7(Z5) + .5) / D9)
1957 IF Z8 >= 0 THEN 1960
1958 LET Z8 = 0
1960 IF Z8 > 19 THEN 1966
1961 IF MID$(Y$(Z5), Z8 + 1, 1) <> "0" THEN 1964
1962 LET Z8 = Z8 + 1
1963 GOTO 1960
1964 LET Z = D9 * (14 - Z8) - Y7(Z5)
1966 RETURN
1970 REM ---- Z = 1 if a cell at world column Z4 holds any of world rows Z6 to
1971 REM Z7 (Z6 the lower), else 0. Below row 19 is row 19; Y7() as in 1950
1972 LET Z5 = INT(Z4 / 16)
1973 LET Z5 = Z5 - INT(Z5 / 128) * 128
1974 LET Z = 0
1975 LET Z8 = 13 - INT((Z7 + Y7(Z5)) / D9)
1976 LET Z1 = 13 - INT((Z6 + Y7(Z5)) / D9)
1977 IF Z8 >= 0 THEN 1979
1978 LET Z8 = 0
1979 IF Z1 <= 19 THEN 1981
1980 LET Z1 = 19
1981 IF Z8 > Z1 THEN 1989
1982 IF MID$(Y$(Z5), Z8 + 1, 1) = "0" THEN 1985
1983 LET Z = 1
1984 RETURN
1985 LET Z8 = Z8 + 1
1986 GOTO 1981
1989 RETURN
2000 REM ---- the oni keeps to its place O5 on the right of the screen (O1 its column, O2 its row,
2001 REM O3 its facing): it walks right toward it (2100), O4 a tick at most (twice the hero's
2002 REM speed), and stands once there or past it; where it cannot walk on it leaps, planned
2003 REM before take-off so it never falls (2200), and with no leap to make it stops for good.
2004 REM Every O9 ticks it stops to lift a rock (O8 ticks, thrown with 3 to go) or leaps in to
2005 REM swing its club (2305). N7 1 once it is caught (2400): it is knocked off the screen
2006 REM (2080) and the chase is won
2007 LET E = E + 1
2008 IF N7 > 0 THEN 2080
2009 LET V3 = V3 - SGN(V3)
2010 IF K1 > 0 THEN 2305
2011 LET R9 = O5
2012 LET R0 = O4
2013 LET Q9 = 1
2018 IF O8 > 0 THEN 2020
2019 GOSUB 2100
2020 IF O8 = 0 THEN 2030
2022 LET O8 = O8 - 1
2024 IF O8 <> 3 THEN 2028
2026 GOSUB 2600
2028 RETURN
2030 LET O9 = O9 - 1
2032 IF O9 > 0 THEN 2028
2033 IF R2 = 0 THEN 2028
2034 REM time for an act, once on the ground: a card from a bag of three (one leap in, two
2035 REM rocks), filled again once empty (G8 cards left, G9 1 while the leap is in it);
2036 REM stopped (R7 1) it throws, drawing none. O9 ticks to the next
2037 LET O9 = 36 + INT(RND * 48)
2038 IF R7 > 0 THEN 2050
2039 IF G8 > 0 THEN 2042
2040 LET G8 = 3
2041 LET G9 = 1
2042 LET Z = G9 / G8
2043 LET G8 = G8 - 1
2044 IF RND >= Z THEN 2050
2045 LET G9 = 0
2046 GOSUB 2452
2047 RETURN
2050 LET O8 = 12
2052 RETURN
2080 REM caught (2413): knocked R6 across a tick for R5 ticks and R1 up, less F7 a tick, then
2081 REM straight down, through the land; once under the screen (row -60) the chase is won
2082 LET R1 = R1 - F7
2083 LET O2 = O2 + R1
2084 IF R5 = 0 THEN 2087
2085 LET R5 = R5 - 1
2086 LET O1 = O1 + R6
2087 IF O2 > -60 THEN 2099
2088 LET W = 2
2089 LET Y9 = 36
2090 LET U8 = 0
2099 RETURN
2100 REM ---- the oni moves. In a leap (R5 ticks left) it flies R6 a tick across and R1 up,
2101 REM less F7 a tick (no fall limit, so the leap is one parabola), and lands on row C4 when
2102 REM R5 runs out. On the blocks it walks right toward column R9 on the screen, R0 a tick
2103 REM at most, while no cell is in its body O6 ahead (16: it stops a cell short of a wall, so a leap has room to rise; 0 once none was found there, till it lands) and its box still stands on row O2 (either
2104 REM side or the middle); else, if Q9 1, it plans a leap (2200); none: it stops (R7 1),
2105 REM for good until a leap it is made to take (2367)
2110 IF R5 = 0 THEN 2130
2111 LET R5 = R5 - 1
2112 LET O1 = O1 + R6
2113 LET R1 = R1 - F7
2114 LET O2 = O2 + R1
2115 IF R5 > 0 THEN 2198
2116 LET O2 = C4
2117 LET R1 = 0
2118 LET R2 = 1
2119 LET R7 = 0
2120 LET P3 = 0
2121 LET O6 = 16
2122 RETURN
2130 IF R7 > 0 THEN 2198
2131 LET Z9 = R9 - O1
2132 IF Z9 <= 0 THEN 2198
2133 IF Z9 <= R0 THEN 2136
2134 LET Z9 = R0
2136 LET Z4 = S8 + O1 + Z9 + 12 + O6
2137 LET Z6 = O2 + 1
2138 LET Z7 = O2 + 14
2139 GOSUB 1970
2140 IF Z = 1 THEN 2160
2141 LET H7 = 0
2142 FOR K0 = -12 TO 12 STEP 12
2143 LET Z4 = S8 + O1 + Z9 + K0
2144 LET Z3 = O2
2145 GOSUB 1950
2146 IF Z < O2 - .5 THEN 2148
2147 LET H7 = 1
2148 NEXT K0
2149 IF H7 = 0 THEN 2160
2150 LET O1 = O1 + Z9
2151 RETURN
2160 IF Q9 = 0 THEN 2198
2161 IF P3 = 1 THEN 2167
2162 LET M1 = 0
2163 LET M2 = INT((S8 + O1 + Z9 + 12) / 16)
2164 LET M3 = 8
2165 LET M4 = 96
2167 GOSUB 2200
2168 IF R5 > 0 THEN 2198
2169 IF P3 = 1 THEN 2198
2170 IF O6 > 0 THEN 2173
2171 LET R7 = 1
2172 RETURN
2173 LET O6 = 0
2174 RETURN
2198 RETURN
2200 REM ---- the leap search, over ticks (P3 1 meanwhile, 0 starts it afresh; none after 16 ticks from O7; a tick checks leaps worth 14 at most, P0: 2 an arc
2201 REM and 1 a cell column looked up, one more starting while under it): M3 cell columns from M2 (P4 counts them), by M1: 0 the farthest of 8 ahead first
2202 REM (the chase), 1 the nearest ahead first (knocked back), 2 the nearest either way first (the leap in, the leap back)
2203 REM In each, the top M4 rows up at most with room above (else the next top down there); tries D0 0 to 14: landing at the middle (M5 in), 4.1 left
2204 REM or right, each up just enough (below 5), 5, 7, 9, a squeeze (just clearing a row, the chase 2.5 R0 across), the chase R0 a tick across at most (others 5 P9), clear of cells all the way (2263)
2205 IF P3 = 1 THEN 2211
2206 LET P4 = 0
2207 LET D0 = 0
2208 LET P3 = 1
2210 LET O7 = E
2211 LET P0 = 0
2212 IF E - O7 >= 16 THEN 2260
2213 IF P4 >= M3 THEN 2260
2214 LET M6 = M2 + P4
2215 IF M1 <> 0 THEN 2217
2216 LET M6 = M2 + 7 - P4
2217 IF INT(M1) <> 2 THEN 2219
2218 LET M6 = M2 + INT((P4 + 1) / 2) * (2 * (P4 - 2 * INT(P4 / 2)) - 1)
2219 LET M5 = 8
2220 LET Z4 = 16 * M6 + 8
2221 LET Z3 = O2 + M4
2223 GOSUB 1950
2224 IF Z = -999 THEN 2255
2225 LET C4 = Z
2226 LET Z6 = Z + 1
2227 LET Z7 = Z + 14
2228 GOSUB 1970
2229 IF Z = 0 THEN 2232
2230 LET Z3 = C4 - 9
2231 GOTO 2223
2232 LET Z = INT(D0 / 5)
2233 LET Q0 = 16 * M6 + M5 + 4.1 * (Z - 3 * INT(Z / 2))
2235 LET H3 = 1 + 4 * SGN(D0 - 5 * Z) + 2 * (D0 - 5 * Z - 1) * SGN(D0 - 5 * Z) - 10.5 * INT((D0 - 5 * Z) / 4)
2236 GOSUB 2845
2237 GOSUB 2367
2238 LET D0 = D0 + 1
2239 IF C3 > 9 + 10 * (M1 - INT(M1)) THEN 2251
2240 LET N6 = R0 * (1 + 1.5 * (1 - SGN(INT(H3))))
2241 IF ABS(R6) > N6 + SGN(M1) * (5 * P9 - N6) THEN 2251
2242 IF H3 = 5 THEN 2244
2243 IF C3 > H3 + .001 + (4.998 - H3) * (1 - SGN(INT(H3 / 5))) THEN 2251
2244 IF P0 < 14 THEN 2248
2245 LET D0 = D0 - 1
2246 LET P0 = 14
2247 GOTO 2251
2248 LET P0 = P0 + 2
2249 GOSUB 2263
2250 IF Z = 0 THEN 2260
2251 LET R5 = 0
2252 LET R2 = 1
2253 LET R1 = 0
2254 IF D0 < 15 THEN 2257
2255 LET P4 = P4 + 1
2256 LET D0 = 0
2257 IF P0 >= 14 THEN 2261
2258 IF D0 = 0 THEN 2213
2259 GOTO 2232
2260 LET P3 = 0
2261 RETURN
2263 REM ---- Z 1 if the leap set up by 2367 meets a cell on its way, going up too, either way across, take-off to the last tick (R5 on Q0, C4); per cell column G7 the box sweeps, its feet D8 up to H8 there (2840)
2264 LET C5 = S8 + O1
2265 LET C6 = 2.5 * C3 - .5
2266 LET M7 = C5
2267 LET M8 = (M7 + Q0 + ABS(M7 - Q0)) / 2
2268 LET M7 = M7 + Q0 - M8
2271 LET Z = 0
2272 FOR G7 = INT((M7 - 12) / 16) TO INT((M8 + 12) / 16)
2273 LET D6 = 0
2274 LET D7 = R5
2275 IF ABS(R6) < .001 THEN 2286
2276 LET H8 = (16 * G7 - 12 - C5) / R6
2277 LET D8 = (16 * G7 + 28 - C5) / R6
2278 IF H8 <= D8 THEN 2282
2279 LET M9 = H8
2280 LET H8 = D8
2281 LET D8 = M9
2282 IF H8 <= D6 THEN 2284
2283 LET D6 = H8
2284 IF D8 >= D7 THEN 2286
2285 LET D7 = D8
2286 IF D6 >= D7 THEN 2303
2287 LET N0 = D6
2288 GOSUB 2840
2289 LET H8 = N5
2290 LET N0 = D7
2291 GOSUB 2840
2292 LET D8 = (H8 + N5 - ABS(H8 - N5)) / 2
2293 LET H8 = H8 + N5 - D8
2294 IF C6 <= D6 THEN 2297
2295 IF C6 >= D7 THEN 2297
2296 LET H8 = C3 * C6 - .2 * C6 * (C6 + 1)
2297 LET Z4 = 16 * G7 + 8
2298 LET Z6 = O2 + D8 + .5
2299 LET Z7 = O2 + H8 + 14
2300 LET P0 = P0 + 1
2301 GOSUB 1970
2302 LET G7 = G7 + 99999 * Z
2303 NEXT G7
2304 RETURN
2305 REM ---- the acts: K1 1 the leap in, which comes down on Q0 (2452: J0 past 40 beyond the hero's right side),
2306 REM then 2 swings where it stands, the club coming down on tick 10 of 18; 3 a leap (knocked back by a log,
2307 REM the leap back) that ends in the chase (K1 0), which runs it back to its place; 4 knocked back by a
2308 REM counter, then the leap back; 5 a leap searched for (2466) where it stands. K2 counts the ticks; K4 0
2310 LET K2 = K2 + 1
2312 LET K4 = 0
2313 LET Q9 = 0
2314 ON K1 GOTO 2316, 2340, 2356, 2332, 2468
2316 LET R9 = O1
2317 GOSUB 2100
2318 IF R2 = 0 THEN 2331
2319 LET K1 = 2
2320 LET K2 = 0
2331 RETURN
2332 REM K1 4: knocked back by a counter (2400); landed, the leap back (2382) to where
2333 REM the hero is plus its lead before the leap in (G0) plus J0
2334 LET R9 = O1
2335 GOSUB 2100
2336 IF R2 = 0 THEN 2398
2338 GOSUB 2382
2339 RETURN
2340 GOSUB 2724
2341 IF K2 = 9 THEN 2351
2342 IF K2 <> 10 THEN 2346
2344 GOSUB 2900
2346 IF K2 < 18 THEN 2398
2348 GOSUB 2746
2349 RETURN
2350 REM the swing's sound, loudest a tick on, as the club comes down
2351 PLAY "m_attack.wav"
2354 RETURN
2356 LET R9 = O1
2358 GOSUB 2100
2360 IF R2 = 0 THEN 2398
2362 LET K1 = 0
2363 LET K2 = 0
2366 RETURN
2367 REM ---- a leap to world column Q0, landing on row C4: up C3 (H0 at least, 1 at least, else just enough to clear 4 rows, 1 if H0 < 1,
2368 REM over C4; H0 back to 0), C7 the time it lands at, R5 ticks, R6 across a tick. Landed, a stop is over (2119)
2369 LET C8 = C4 - O2
2370 LET C3 = 1
2371 IF C8 + 1 + 3 * SGN(INT(H0)) <= .8 THEN 2373
2372 LET C3 = .2 + SQR(.8 * (C8 + 1 + 3 * SGN(INT(H0))))
2373 IF C3 >= H0 THEN 2375
2374 LET C3 = H0
2375 LET H0 = 0
2376 LET C7 = (C3 - .2 + SQR((C3 - .2) * (C3 - .2) - .8 * C8)) / .4
2377 LET R5 = INT(C7) + 1
2378 LET R6 = (Q0 - S8 - O1) / R5
2379 LET R1 = C3
2380 LET R2 = 0
2381 RETURN
2382 REM ---- the leap back to its place: a search (K1 5) for the cell column nearest the hero plus its lead before the leap in (G0) plus J0,
2383 REM a top 96 rows up at most, 8 cells either way; K1 3 on the leap (2356). S3 0 the usual arcs; 1 none of them clear (the pit of a wall
2384 REM shaft): high ones over the pillars (M1 2.5, 2845), 110 columns on for the hero runs on meanwhile; 2 the same after a hop (2494)
2385 LET K2 = 0
2386 LET O3 = 1
2387 LET M1 = 2 + SGN(S3) / 2
2388 LET M2 = INT((S8 + X + G0 + J0 + 110 * SGN(S3)) / 16)
2389 LET M3 = 17
2390 LET M4 = 96
2391 LET S1 = 3
2392 LET S2 = 0
2393 LET S0 = 1
2394 LET K1 = 5
2398 RETURN
2400 REM ---- a blow lands on the oni, unless it is blinking. In an act (K1 > 0: the leap
2401 REM in, the swing, the leaps back) it is a counter: across speed O4 times .8, blinking
2402 REM 48 ticks (V3), not to be hit, knocked back (2440) and then the leap back (K1 4).
2403 REM Chasing (K1 0, lifting a rock too) it is caught (N7 1): knocked 2 cells (32 columns
2404 REM in 13 ticks) away from the hero and 1 (8 rows) up, whatever is there, and down (2080)
2406 IF V3 > 0 THEN 2424
2407 IF K1 = 0 THEN 2413
2408 LET O4 = O4 * .8
2409 LET V3 = 48
2410 LET S1 = 4
2411 LET S2 = 4
2412 GOTO 2440
2413 LET N7 = 1
2414 LET R2 = 0
2415 LET O8 = 0
2416 LET R5 = 13
2417 LET R1 = 2.7333
2418 LET R6 = 32 / 13
2419 IF O1 >= X THEN 2421
2420 LET R6 = -R6
2421 IF G <> 2 THEN 2424
2422 LET G = 0
2423 LET V = 0
2424 RETURN
2440 REM ---- knocked back: a search (K1 5) for a leap to the first top ahead with room above, 56 rows up at
2441 REM most, its cell column a cell or more past the box's front, 7 cells at most; then K1 S1 on the leap, S2 with none (set by the caller)
2442 LET S3 = 0
2443 LET K2 = 0
2444 LET O3 = 1
2445 LET M1 = 1
2446 LET M2 = INT((S8 + O1 + 28) / 16) + 1
2447 LET M3 = 7
2448 LET M4 = 56
2449 LET S0 = 1
2450 LET K1 = 5
2451 RETURN
2452 REM ---- the leap in: a search (K1 5) for the top nearest J0 (how far the hero can run in the leap, 3180)
2453 REM past 40 beyond the hero's right side (X + 52), 40 rows up at most, 6 cells either way; K1 1 on the
2454 REM leap, a rock with none. G0 its lead now (52 at least, in front of the hero), for the leap back
2455 LET G0 = (O1 - X + 52 + ABS(O1 - X - 52)) / 2
2456 LET O3 = -1
2457 LET K2 = 0
2458 LET M1 = 2
2459 LET M2 = INT((S8 + X + 52 + J0) / 16)
2460 LET M3 = 13
2461 LET M4 = 40
2462 LET S1 = 1
2463 LET S2 = -1
2464 LET S0 = 1
2465 LET K1 = 5
2466 RETURN
2467 REM ---- K1 5: once a leap it is on is down, a leap searched for (2200) where it stands (S0 1: afresh). No leap back: high arcs (S3 1); none: a hop to 3 cells left or near (S3 2), then high arcs again; then the chase
2468 IF R5 = 0 THEN 2473
2469 LET R9 = O1
2470 GOSUB 2100
2471 RETURN
2472 REM K1 S1 on the leap, S2 with none (-1: it lifts a rock instead). Knocked back, its cells ahead counted from where it stands then
2473 IF S0 = 0 THEN 2478
2474 LET S0 = 0
2475 LET P3 = 0
2476 IF M1 <> 1 THEN 2478
2477 LET M2 = INT((S8 + O1 + 28) / 16) + 1
2478 GOSUB 2200
2479 IF P3 = 1 THEN 2487
2480 LET K1 = S1
2481 IF R5 > 0 THEN 2487
2482 LET K1 = S2
2483 IF K1 >= 0 THEN 2488
2484 LET K1 = 0
2485 LET O8 = 12
2486 LET O3 = 1
2487 RETURN
2488 IF S1 <> 3 THEN 2487
2489 IF M1 < 2 THEN 2487
2490 IF S3 = 2 THEN 2487
2491 IF S3 = 1 THEN 2494
2492 LET S3 = 1
2493 GOTO 2382
2494 LET S3 = 2
2495 GOSUB 2382
2496 LET M1 = 2
2497 LET M2 = INT((S8 + O1) / 16) - 3
2498 LET S1 = 4
2499 RETURN
2500 REM ---- the rocks: bricks 3 cells wide and 1 high (48 columns by 8
2501 REM rows). L5 0 none, 1 bouncing. L1 the middle of its bottom (on
2502 REM screen), L2 the row under it (its top is 8 above), L3 and L4 its
2503 REM speed; it bounces 24 rows high off the top of a block under its left
2504 REM end, middle or right end, and is lost against a block's side. The
2505 REM rock the hero stands on (Q4) carries it, up to a block over its head (1333): there it falls off
2506 FOR I = 1 TO 4
2507 IF L5(I) = 0 THEN 2590
2508 IF L5(I) = 2 THEN 2560
2510 LET L4(I) = L4(I) - F8
2511 IF L4(I) >= -6 THEN 2513
2512 LET L4(I) = -6
2513 LET L1(I) = L1(I) + L3(I)
2514 LET E1 = L2(I)
2515 LET L2(I) = L2(I) + L4(I)
2516 LET Z6 = L2(I)
2517 LET Z7 = Z6
2518 LET Z4 = S8 + L1(I) - 22
2519 GOSUB 1970
2520 IF Z = 1 THEN 2526
2521 LET Z4 = Z4 + 22
2522 GOSUB 1970
2523 IF Z = 1 THEN 2526
2524 LET Z4 = Z4 + 22
2525 GOSUB 1970
2526 IF Z = 0 THEN 2536
2527 REM in a block: come down on its top (a bounce), or into its side (lost)
2528 LET Z = D9 * INT(L2(I) / D9) + D9
2529 IF E1 < Z THEN 2534
2530 LET L2(I) = Z
2531 LET L4(I) = J9
2532 PLAY "log.wav"
2533 GOTO 2536
2534 LET L5(I) = 0
2536 IF L1(I) < -40 THEN 2539
2538 IF L2(I) > -40 THEN 2540
2539 LET L5(I) = 0
2540 IF G <> 2 THEN 2550
2541 IF Q4 <> I THEN 2550
2542 IF L5(I) = 1 THEN 2553
2543 LET G = 0
2544 LET V = 0
2545 GOTO 2590
2546 GOSUB 1360
2547 GOTO 2590
2550 GOSUB 2850
2552 GOTO 2590
2553 LET X = (X + L3(I) + 12 + ABS(X + L3(I) - 12)) / 2
2554 LET Z2 = Y
2555 LET Y = L2(I) + 8
2556 IF Y <= Z2 THEN 2546
2557 GOSUB 1333
2558 IF Y < L2(I) + 8 THEN 2543
2559 GOTO 2546
2560 REM struck back: straight on (L3, L4), through anything; meeting the oni
2561 REM (boxes overlapping: 36 columns apart at most, rows overlapping) while
2562 REM it can be hit, a blow (2650); off the screen, gone
2563 LET L1(I) = L1(I) + L3(I)
2564 LET L2(I) = L2(I) + L4(I)
2567 IF V3 > 0 THEN 2576
2568 IF N7 > 0 THEN 2576
2569 IF ABS(L1(I) - O1) >= 36 THEN 2576
2570 IF L2(I) >= O2 + 14 THEN 2576
2571 IF L2(I) + 8 <= O2 THEN 2576
2572 LET L5(I) = 0
2573 GOSUB 2650
2574 GOTO 2590
2576 IF ABS(L1(I) - 240) > 280 THEN 2582
2578 IF ABS(L2(I) - 40) > 120 THEN 2582
2580 GOTO 2590
2582 LET L5(I) = 0
2584 GOTO 2590
2590 NEXT I
2592 RETURN
2600 REM ---- a rock leaves the oni's hands above its head, back at the hero:
2601 REM there in about 80 ticks, 1 column a tick at least
2603 LET Z2 = 0
2604 FOR Z1 = 4 TO 1 STEP -1
2606 IF L5(Z1) <> 0 THEN 2610
2608 LET Z2 = Z1
2610 NEXT Z1
2612 IF Z2 = 0 THEN 2640
2614 LET L1(Z2) = O1
2616 LET L2(Z2) = O2 + 13
2618 LET Z1 = (O1 - X) / 80
2620 IF Z1 >= 1 THEN 2624
2622 LET Z1 = 1
2624 LET L3(Z2) = -Z1
2626 LET L4(Z2) = 2
2628 LET L5(Z2) = 1
2630 PLAY "log_throw.wav"
2640 RETURN
2650 REM ---- a log struck back meets the oni: across speed O4 times .8, it stops what it
2651 REM does, blinks 48 ticks (V3), not to be hit, and is knocked back (2440), then chases
2652 LET O4 = O4 * .8
2653 LET O8 = 0
2654 LET V3 = 48
2655 LET S1 = 3
2656 LET S2 = 0
2657 GOTO 2440
2700 REM ---- H9 the nearest bouncing log (2762, its arrow always shown); then
2701 REM the lock (Q8): 1 on the oni within 48 columns and 32 rows whatever it
2702 REM does, unless it blinks (F strikes it, 2400), else 2 on log H9 within
2703 REM as much, else 0
2708 LET Q8 = 0
2709 GOSUB 2762
2710 IF N7 > 0 THEN 2722
2711 IF V3 > 0 THEN 2718
2714 IF ABS(O2 - Y) > 32 THEN 2718
2715 IF ABS(O1 - X) > 48 THEN 2718
2716 LET Q8 = 1
2717 RETURN
2718 IF H9 = 0 THEN 2722
2719 IF ABS(L1(H9) - X) > 48 THEN 2722
2720 IF ABS(L2(H9) - 3.5 - Y) > 32 THEN 2722
2721 LET Q8 = 2
2722 RETURN
2724 REM ---- in the swing, the leap back (2382) searched for meanwhile (S0 2), to where the hero will be at its end (17 ticks on at P9)
2725 REM plus G0 plus J0; a leap found is kept for the end (V0 its ticks, R3 across, R4 its row, V1 up), V0 0 none
2726 IF K2 > 1 THEN 2735
2727 LET M1 = 2
2728 LET M2 = INT((S8 + X + G0 + J0 + 17 * P9) / 16)
2729 LET M3 = 17
2730 LET M4 = 96
2731 LET P3 = 0
2732 LET S0 = 2
2733 LET V0 = 0
2735 IF S0 <> 2 THEN 2745
2736 GOSUB 2200
2737 IF P3 = 1 THEN 2745
2738 LET S0 = 0
2739 LET V0 = R5
2740 LET R3 = R6
2741 LET R4 = C4
2742 LET V1 = C3
2743 LET R5 = 0
2744 LET R2 = 1
2745 RETURN
2746 REM ---- the swing over: the leap kept (2724) at once, K1 3; else a search (2382), afresh if it was still on, of the high arcs if it found none
2747 LET K2 = 0
2748 LET O3 = 1
2749 IF V0 = 0 THEN 2757
2750 LET R5 = V0
2751 LET R6 = R3
2752 LET C4 = R4
2753 LET R1 = V1
2754 LET R2 = 0
2755 LET K1 = 3
2756 RETURN
2757 LET S3 = 1 - S0 / 2
2758 GOSUB 2382
2759 RETURN
2762 REM ---- H9: the nearest bouncing log, columns and rows apart added (its
2763 REM middle to the hero's); 0 none
2766 LET H9 = 0
2767 LET Z9 = 9999
2768 FOR Z0 = 1 TO 4
2770 IF L5(Z0) <> 1 THEN 2780
2772 LET Z = ABS(L1(Z0) - X) + ABS(L2(Z0) - 3.5 - Y)
2775 IF Z >= Z9 THEN 2780
2778 LET Z9 = Z
2779 LET H9 = Z0
2780 NEXT Z0
2790 RETURN
2840 REM ---- N5: the feet N0 ticks into the leap set up by 2367, over where it took off: on the parabola, on C4 past C7
2841 LET N5 = C8
2842 IF N0 > C7 THEN 2844
2843 LET N5 = C3 * N0 - .2 * N0 * (N0 + 1)
2844 RETURN
2845 REM ---- H3, H0 the speed up a leap searched for tries: as in 2235, but 10 to 14 for the high arcs (M1 2.5)
2846 IF M1 <> 2.5 THEN 2848
2847 LET H3 = 10 + D0 - 5 * Z
2848 LET H0 = H3
2849 RETURN
2850 REM ---- bouncing rock I meets the hero's box. Landed on from above (the
2851 REM hero's feet, E2 before it moved, not below the rock's top, E1 + 8
2852 REM before it moved, and overlapping by 5 columns or more) it is stood on.
2853 REM Come down on the hero from above (its bottom, E1, not below the top of
2854 REM the hero's head, E2 + 14, before) it hurts, unless the hero is safe.
2855 REM Anything else, from the side or below, only pushes the hero out to the
2856 REM side nearer it. Once the oni is caught (N7) it goes through the hero (2421: who drops off it)
2857 IF L5(I) <> 1 THEN 2898
2858 IF ABS(L1(I) - X) > 36 THEN 2898
2859 IF N7 > 0 THEN 2898
2860 IF L2(I) + 8 < Y THEN 2898
2862 IF L2(I) > Y + 14 THEN 2898
2866 IF E2 < E1 + 7 THEN 2880
2868 IF ABS(L1(I) - X) > 31 THEN 2880
2870 LET Y = L2(I) + 8
2872 LET V = 0
2874 LET G = 2
2876 LET Q4 = I
2877 LET U5 = 0
2878 RETURN
2880 IF E1 < E2 + 13 THEN 2886
2882 IF H > 0 THEN 2898
2884 GOSUB 2960
2885 RETURN
2886 LET Z = L1(I) + 36.01
2887 IF X >= L1(I) THEN 2889
2888 LET Z = L1(I) - 36.01
2889 LET Z0 = Z - X
2890 GOSUB 1540
2891 IF X >= 12 THEN 2898
2892 LET X = 12
2898 RETURN
2900 REM ---- the club comes down: it hits the hero ahead of the oni (up to 40
2901 REM columns, the hero's box half 12 more) unless it is 12 rows up or more
2902 IF H > 0 THEN 2928
2904 IF (X - O1) * O3 < -12 THEN 2928
2906 IF (X - O1) * O3 > 52 THEN 2928
2908 IF ABS(Y - O2) > 12 THEN 2928
2912 GOSUB 2960
2928 RETURN
2960 REM ---- the hero is hit: no control for 10 ticks, knocked 24 columns back,
2961 REM 1.5 seconds blinking and safe
2962 LET A = 2
2964 LET A1 = 0
2966 LET H = 36
2968 LET Z0 = -24
2969 GOSUB 1540
2970 LET U2 = 0
2972 LET V = 3
2974 LET G = 0
2976 PLAY "s_hit.wav"
2980 RETURN
2990 REM ---- no rocks
2992 FOR I = 1 TO 4
2994 LET L5(I) = 0
2995 NEXT I
2998 RETURN
3000 REM ---- the ground, a column of 20 cells at a time (screen column X is
3001 REM world column S8 + X; cell column K is columns 16K to 16K + 15):
3002 REM Y$(K mod 128) holds the last 128 round, a character a cell from the top
3003 REM (row 0) down, 0 empty. Row R's top is world row 8(14 - R). U4 is the
3004 REM next column, made while it is less than 1120 ahead, U0 at most. The
3005 REM columns still to make are G1$, G2$ and G4$, a letter each, put there a
3006 REM piece at a time (3100): in G1$ A + the row of its ground's top, cells
3007 REM from there to the bottom (U for none); in G2$ and G4$ A + the rows of
3008 REM the first and last of a run of cells more (A for none), or in G2$ t for a
3009 REM dead tree on the ground: I2() its middle, I3() its foot, a ring of 32 (I4)
3014 IF 16 * U4 >= S8 + 1120 THEN 3098
3015 IF U0 <= 0 THEN 3098
3016 IF G1$ <> "" THEN 3020
3018 GOSUB 3100
3020 LET Z1 = ASC(G1$) - 65
3022 LET Z2 = ASC(G2$) - 65
3023 LET Z3 = ASC(G4$) - 65
3024 LET G1$ = MID$(G1$, 2)
3025 LET G2$ = MID$(G2$, 2)
3026 LET G4$ = MID$(G4$, 2)
3028 LET Z$ = LEFT$(B0$, Z1) + LEFT$(G3$, 20 - Z1)
3030 IF Z2 = 0 THEN 3068
3032 IF Z2 > 19 THEN 3060
3034 LET Z$ = LEFT$(Z$, Z2) + LEFT$(G3$, Z3 - Z2 + 1) + MID$(Z$, Z3 + 2)
3036 GOTO 3068
3060 LET I2(I4) = 16 * U4 + 8
3062 LET I3(I4) = D9 * (14 - Z1)
3064 LET I4 = I4 + 1 - 32 * INT((I4 + 1) / 32)
3068 GOSUB 3400
3069 LET U0 = U0 - 1
3070 GOTO 3014
3098 RETURN
3100 REM ---- the next piece of land, of a kind picked from T0$ at random, after
3101 REM coparkour's pieces: 1 flat, 2 stairs, 4 a big gap, 5 the high road, 7 a
3102 REM wall shaft (3, 6, 8 and 9 taken out: flat if listed). Solid
3103 REM ground (to the bottom) where it is flat or lowest, blocks a cell thick
3104 REM elsewhere. H1 the row of the top a piece ends on
3106 LET Z = ASC(MID$(T0$, INT(RND * LEN(T0$)) + 1, 1)) - 48
3107 ON Z GOTO 3200, 3224, 3200, 3290, 3320, 3200, 3730, 3200, 3200
3108 RETURN
3110 REM ---- Z5 columns more: the ground's top on row Z6 (20 none), cells on
3111 REM rows Z7 to Z8 too (Z7 0 none, 51 a dead tree on the ground)
3112 IF Z5 <= 0 THEN 3119
3113 LET G1$ = G1$ + CHR$(65 + Z6)
3114 LET G2$ = G2$ + CHR$(65 + Z7)
3115 LET G4$ = G4$ + CHR$(65 + Z8)
3116 LET Z5 = Z5 - 1
3117 GOTO 3112
3119 RETURN
3120 REM ---- a gap of Z5 columns
3122 LET Z6 = 20
3123 LET Z7 = 0
3124 GOTO 3112
3130 REM ---- a block a cell thick, Z5 wide, on row H1
3132 LET Z6 = 20
3133 LET Z7 = H1
3134 LET Z8 = H1
3135 GOTO 3112
3140 REM ---- solid ground Z5 wide, its top on row H1
3142 LET Z6 = H1
3143 LET Z7 = 0
3144 GOTO 3112
3150 REM ---- H1 kept to rows Z3 (the highest) to Z4
3152 IF H1 >= Z3 THEN 3155
3153 LET H1 = Z3
3155 IF H1 <= Z4 THEN 3159
3156 LET H1 = Z4
3159 RETURN
3160 REM ---- a gap of 2 to 3, the run up to most pieces
3162 LET Z5 = 2 + INT(RND * 2)
3164 GOTO 3122
3180 REM ---- J0: how far the hero can run (P9 a tick) while the oni's leap is
3181 REM in the air, ground to ground at one height: the leap's ticks (5 up,
3182 REM falling as 2100 falls: 24) but the first, when the hero has already
3183 REM moved as it is aimed, times P9: 73.6. Worked out once (2452)
3184 LET Z1 = 5
3185 LET Z3 = 0
3186 LET Z2 = 0
3187 LET Z1 = Z1 - F7
3188 IF Z1 >= -6 THEN 3190
3189 LET Z1 = -6
3190 LET Z3 = Z3 + Z1
3191 LET Z2 = Z2 + 1
3192 IF Z1 > 0 THEN 3187
3193 IF Z3 > 0 THEN 3187
3194 LET J0 = (Z2 - 1) * P9
3196 RETURN
3200 REM ---- 1 flat: a gap of 2 to 3, then solid ground 8 to 16 wide, a row up
3201 REM or down at most (rows 10 to 15). A dead tree, 7 in 100, on a cell of
3202 REM it but its first and last, 10 cells or more of flat (W9) from the last
3203 GOSUB 3160
3204 LET H1 = H1 + INT(RND * 3) - 1
3205 LET Z3 = 10
3206 LET Z4 = 15
3207 GOSUB 3150
3208 LET Z9 = 8 + INT(RND * 9)
3209 FOR Z1 = 1 TO Z9
3210 LET W9 = W9 + 1
3211 LET Z7 = 0
3212 IF Z1 < 2 THEN 3218
3213 IF Z1 >= Z9 THEN 3218
3214 IF W9 < 10 THEN 3218
3215 IF RND >= .07 THEN 3218
3216 LET Z7 = 51
3217 LET W9 = 0
3218 LET Z5 = 1
3219 LET Z6 = H1
3220 GOSUB 3112
3221 NEXT Z1
3222 RETURN
3224 REM ---- 2 stairs: 3 to 4 blocks 2 to 3 wide, a gap of 1 to 2 before each,
3225 REM each 1 to 2 rows up or down (rows 8 to 15): up from row 13 or lower,
3226 REM down from row 10 or higher, else up 55 in 100
3227 LET Z2 = 1
3228 IF H1 >= 13 THEN 3235
3229 IF H1 <= 10 THEN 3234
3230 IF RND < .55 THEN 3235
3234 LET Z2 = -1
3235 LET Z9 = 3 + INT(RND * 2)
3236 FOR Z1 = 1 TO Z9
3237 LET Z5 = 1 + INT(RND * 2)
3238 GOSUB 3120
3239 LET H1 = H1 - Z2 * (1 + INT(RND * 2))
3240 LET Z3 = 8
3241 LET Z4 = 15
3242 GOSUB 3150
3243 LET Z5 = 2 + INT(RND * 2)
3244 GOSUB 3130
3245 NEXT Z1
3246 RETURN
3290 REM ---- 4 a big gap: 4 wide (5 half the time when not landing higher),
3291 REM then solid ground 10 to 14 wide, a row up or down at most (rows 10 to 15)
3292 LET Z2 = INT(RND * 3) - 1
3293 LET H1 = H1 + Z2
3294 LET Z3 = 10
3295 LET Z4 = 15
3296 GOSUB 3150
3297 LET Z5 = 4
3298 IF Z2 < 0 THEN 3301
3299 IF RND < .5 THEN 3301
3300 LET Z5 = 5
3301 GOSUB 3120
3302 LET Z5 = 10 + INT(RND * 5)
3303 GOSUB 3140
3304 RETURN
3320 REM ---- 5 the high road: 2 to 3 blocks 4 to 7 wide, a gap of 2 to 3 before
3321 REM each, the first 3 rows up, the rest a row up or down at most (rows 7
3322 REM to 15)
3323 LET Z9 = 2 + INT(RND * 2)
3324 FOR Z1 = 1 TO Z9
3325 GOSUB 3160
3326 LET Z2 = INT(RND * 3) - 1
3327 IF Z1 > 1 THEN 3329
3328 LET Z2 = -3
3329 LET H1 = H1 + Z2
3330 LET Z3 = 7
3331 LET Z4 = 15
3332 GOSUB 3150
3333 LET Z5 = 4 + INT(RND * 4)
3334 GOSUB 3130
3335 NEXT Z1
3336 RETURN
3400 REM ---- column U4 is Z$; U4 on to the next
3402 LET Y$(U4 - INT(U4 / 128) * 128) = Z$
3404 LET U4 = U4 + 1
3406 RETURN
3410 REM ---- Z1 columns of Z$
3412 IF Z1 <= 0 THEN 3420
3414 GOSUB 3400
3416 LET Z1 = Z1 - 1
3418 GOTO 3412
3420 RETURN
3430 REM ---- L$ for at most X4 more columns, from X5 on up to the last made
3431 REM (U4 - 1): row r of column K is character K mod 128 + 1 of L$(r), for
3432 REM rows 6 to 17 (those on screen): 0 no cell, 1 a cell, 2 one with none
3433 REM above, 3 none below, 4 neither
3434 IF X5 >= U4 THEN 3450
3435 IF X4 <= 0 THEN 3450
3436 LET X6 = X5 - INT(X5 / 128) * 128
3437 GOSUB 3460
3444 LET X5 = X5 + 1
3445 LET X4 = X4 - 1
3446 GOTO 3434
3450 RETURN
3460 REM ---- column X6 (0 to 127) of L$ from Y$(X6), as 3430 says; from
3461 REM 3463, from X$ instead
3462 LET X$ = Y$(X6)
3463 FOR X3 = 6 TO 17
3464 LET T$ = "0"
3465 IF MID$(X$, X3 + 1, 1) = "0" THEN 3467
3466 LET T$ = CHR$(196 - ASC(MID$(X$, X3, 1)) - 2 * ASC(MID$(X$, X3 + 2, 1)))
3467 LET L$(X3) = LEFT$(L$(X3), X6) + T$ + MID$(L$(X3), X6 + 2)
3468 NEXT X3
3469 RETURN
3500 REM ---- the dead tree, 10 pixels by 14 rows of bark (b), as I8 runs
3501 REM (DATA 3590: row from its top, column from its middle, length): I5(),
3502 REM I6(), I7(); I9$ the bark
3503 RESTORE 3590
3504 READ I8
3505 FOR Z0 = 0 TO I8 - 1
3506 READ I5(Z0), I6(Z0), I7(Z0)
3507 NEXT Z0
3508 LET I9$ = "bbbbbbbbbbbbbbbbbbbb"
3509 RETURN
3510 REM ---- the words drawn in pixels (6500): no letter over 5 by 5: word I is S5(I) pixels by S6(I) rows,
3511 REM and E8$(I, r) the runs of its row r, two letters each: the column the run
3512 REM starts at (A the first), its length (A 1)
3513 RESTORE 3792
3514 FOR I = 1 TO 31
3515 READ S5(I), S6(I)
3516 FOR J = 0 TO S6(I) - 1
3517 READ E8$(I, J)
3518 NEXT J
3519 NEXT I
3521 RETURN
3589 REM the tree: b.....b... .b.b..b..b ..bb.b..b. ...bbb.b.. ....bbb... ....bb.... ....bb.... ....bb.... ....bb.... ....bb.... ....bb.... ....bb.... ...bbbb... ..bbbbbb..
3590 DATA 21, 0,-10,2, 0,2,2, 1,-8,2, 1,-4,2, 1,2,2, 1,8,2, 2,-6,4
3591 DATA 2,0,2, 2,6,2, 3,-4,6, 3,4,2, 4,-2,6, 5,-2,4, 6,-2,4, 7,-2,4
3592 DATA 8,-2,4, 9,-2,4, 10,-2,4, 11,-2,4, 12,-4,8, 13,-6,12
3600 REM ---- the land falls behind the hero: every 24 ticks (a second) cell
3601 REM column F6 starts to fall (3700), and F6 is the next. A falling column
3602 REM (G5(), 4 slots, -9999 empty) slides down a row a tick as one, its
3603 REM trees with it (Y7() rows down, drawn by 5300), and is gone once its
3604 REM top is below the screen (G6() rows down). A column more than 8 cells
3605 REM left of the screen is gone at once: F6 is at least INT(S8 / 16) - 8
3607 LET F5 = F5 + 1
3608 IF F5 < 24 THEN 3620
3609 LET F5 = 0
3610 LET F4 = 1
3611 IF G5(F4) = -9999 THEN 3615
3612 LET F4 = F4 + 1
3613 IF F4 <= 4 THEN 3611
3614 GOTO 3620
3615 GOSUB 3700
3618 LET F6 = F6 + 1
3620 IF F6 >= INT(S8 / 16) - 8 THEN 3630
3622 LET F3 = F6
3624 GOSUB 3680
3626 LET F6 = F6 + 1
3628 GOTO 3620
3630 FOR F4 = 1 TO 4
3632 IF G5(F4) = -9999 THEN 3658
3634 LET F3 = G5(F4)
3636 IF F3 < INT(S8 / 16) - 8 THEN 3654
3638 LET X6 = F3 - INT(F3 / 128) * 128
3640 LET Y7(X6) = Y7(X6) + 1
3642 FOR Z0 = 0 TO 31
3644 IF INT(I2(Z0) / 16) <> F3 THEN 3648
3646 LET I3(Z0) = I3(Z0) - 1
3648 NEXT Z0
3650 IF Y7(X6) < G6(F4) THEN 3658
3654 GOSUB 3680
3656 LET G5(F4) = -9999
3658 NEXT F4
3660 RETURN
3680 REM ---- cell column F3 gone: no cells, no trees
3681 LET X6 = F3 - INT(F3 / 128) * 128
3682 LET Y$(X6) = B0$
3683 LET Y7(X6) = 0
3684 GOSUB 3460
3685 FOR Z0 = 0 TO 31
3686 IF INT(I2(Z0) / 16) <> F3 THEN 3688
3687 LET I2(Z0) = -9999
3688 NEXT Z0
3689 RETURN
3690 REM ---- no column falling (3600)
3691 FOR F4 = 1 TO 4
3692 IF G5(F4) = -9999 THEN 3696
3693 LET X6 = G5(F4) - INT(G5(F4) / 128) * 128
3694 LET Y7(X6) = 0
3695 LET G5(F4) = -9999
3696 NEXT F4
3698 RETURN
3700 REM ---- column F6 starts to fall in slot F4: not drawn in the layers (L$)
3701 REM any more but by 5300; G6() the rows down that take the top of its
3702 REM highest cell (row Z8, at screen row 13 + 8 Z8) below the screen
3704 LET G5(F4) = F6
3706 LET X6 = F6 - INT(F6 / 128) * 128
3708 LET Y7(X6) = 0
3710 LET Z8 = 0
3712 IF Z8 > 19 THEN 3720
3714 IF MID$(Y$(X6), Z8 + 1, 1) <> "0" THEN 3720
3716 LET Z8 = Z8 + 1
3718 GOTO 3712
3720 LET G6(F4) = 138 - D9 * Z8
3722 LET X$ = B0$
3724 GOSUB 3463
3726 RETURN
3730 REM ---- 7 a wall shaft: a gap of 2 to 3, solid ground 3 wide on row 14 or
3731 REM 15 (so nothing past it is in reach from higher land), a gap of 2 to 3
3732 REM down to a floor of solid ground on row 16, 7 to 8 wide (too far to jump from that ground into the shaft); a pillar a cell
3733 REM wide on rows 7 to 9 over its last cell, a gap of 2, a pillar on rows 10
3734 REM to 12 over the chasm, its top 6 up from the floor (a jump goes 5). Kick
3735 REM from the low one to the high one and out to a block on row 6, 4 to 6
3736 REM wide, past them; then a gap of 2 and a block on row 9, 4 to 6 wide
3737 GOSUB 3160
3738 LET Z3 = 14
3739 LET Z4 = 15
3740 GOSUB 3150
3741 LET Z5 = 3
3742 GOSUB 3140
3743 GOSUB 3160
3744 LET H1 = 16
3745 LET Z5 = 6 + INT(RND * 2)
3746 GOSUB 3140
3747 LET Z5 = 1
3748 LET Z6 = 16
3749 LET Z7 = 7
3750 LET Z8 = 9
3751 GOSUB 3112
3752 LET Z5 = 2
3753 GOSUB 3120
3754 LET Z5 = 1
3755 LET Z6 = 20
3756 LET Z7 = 10
3757 LET Z8 = 12
3758 GOSUB 3112
3759 LET H1 = 6
3760 LET Z5 = 4 + INT(RND * 3)
3761 GOSUB 3130
3762 LET Z5 = 2
3763 GOSUB 3120
3764 LET H1 = 9
3765 LET Z5 = 4 + INT(RND * 3)
3766 GOSUB 3130
3767 RETURN
3779 REM ---- the words (3510), 1 to 31: drawn here, then as runs
3780 REM F over a button, up
3781 REM #####
3782 REM #....
3783 REM ####.
3784 REM #....
3785 REM #....
3786 REM .....
3787 REM .....
3788 REM .###.
3789 REM .###.
3790 REM .###.
3791 REM #####
3792 DATA 5, 11
3793 DATA "AE","AA","AD","AA","AA","","","BC","BC","BC","AE"
3808 REM PRESS
3809 REM ####..####..#####..####..####
3810 REM #...#.#...#.#.....#.....#....
3811 REM ####..####..####...###...###.
3812 REM #.....#..#..#.........#.....#
3813 REM #.....#...#.#####.####..####.
3814 DATA 29, 5
3815 DATA "ADGDMETDZD","AAEAGAKAMASAYA","ADGDMDTCZC","AAGAJAMAWA]A","AAGAKAMESDYD"
3816 REM ANY
3817 REM .###..#...#.#...#
3818 REM #...#.##..#..#.#.
3819 REM #####.#.#.#...#..
3820 REM #...#.#..##...#..
3821 REM #...#.#...#...#..
3822 DATA 17, 5
3823 DATA "BCGAKAMAQA","AAEAGBKANAPA","AEGAIAKAOA","AAEAGAJBOA","AAEAGAKAOA"
3824 REM KEY
3825 REM #...#.#####.#...#
3826 REM #..#..#......#.#.
3827 REM ###...####....#..
3828 REM #..#..#.......#..
3829 REM #...#.#####...#..
3830 DATA 17, 5
3831 DATA "AAEAGEMAQA","AADAGANAPA","ACGDOA","AADAGAOA","AAEAGEOA"
3860 REM F over the button, pressed
3861 REM #####
3862 REM #....
3863 REM ####.
3864 REM #....
3865 REM #....
3866 REM .....
3867 REM .....
3868 REM .....
3869 REM .....
3870 REM .###.
3871 REM #####
3872 DATA 5, 11
3873 DATA "AE","AA","AD","AA","AA","","","","","BC","AE"
3874 REM The sword, up
3875 REM .......
3876 REM .#.....
3877 REM .#.....
3878 REM .#.....
3879 REM ###....
3880 REM .#.....
3881 REM .......
3882 DATA 7, 7
3883 DATA "","BA","BA","BA","AC","BA",""
3884 REM The sword, coming down
3885 REM .......
3886 REM .......
3887 REM ....#..
3888 REM ...#...
3889 REM #.#....
3890 REM .#.....
3891 REM #.#....
3892 DATA 7, 7
3893 DATA "","","EA","DA","AACA","BA","AACA"
3894 REM The sword, down, and its sweep
3895 REM ..###..
3896 REM .....#.
3897 REM ......#
3898 REM ......#
3899 REM .#....#
3900 REM #####..
3901 REM .#.....
3902 DATA 7, 7
3903 DATA "CC","FA","GA","GA","BAGA","AE","BA"
3904 REM The sword, down
3905 REM .......
3906 REM .......
3907 REM .......
3908 REM .......
3909 REM .#.....
3910 REM #####..
3911 REM .#.....
3912 DATA 7, 7
3913 DATA "","","","","BA","AE","BA"
3914 REM Thanks For Playing: drawn a word at a time, then a letter a word (10 to 25), for each to hop alone (4840)
3915 REM #####.#..............#.......
3916 REM ..#...#.....###.###..#..#..##
3917 REM ..#...###..#..#.#..#.###..#..
3918 REM ..#...#..#.#..#.#..#.#.#....#
3919 REM ..#...#..#..###.#..#.#..#.##.
3920 DATA 5, 5, "AE", "CA", "CA", "CA", "CA"
3921 DATA 4, 5, "AA", "AA", "AC", "AADA", "AADA"
3922 DATA 4, 5, "", "BC", "AADA", "AADA", "BC"
3923 DATA 4, 5, "", "AC", "AADA", "AADA", "AADA"
3924 DATA 4, 5, "AA", "AADA", "AC", "AACA", "AADA"
3925 DATA 3, 5, "", "BB", "AA", "CA", "AB"
3926 REM #####.........
3927 REM #......##..#.#
3928 REM ####..#..#.##.
3929 REM #.....#..#.#..
3930 REM #......##..#..
3931 DATA 5, 5, "AE", "AA", "AD", "AA", "AA"
3932 DATA 4, 5, "", "BB", "AADA", "AADA", "BB"
3933 DATA 3, 5, "", "AACA", "AB", "AA", "AA"
3934 REM ####..#...........#..........
3935 REM #...#.#..###.#..#...###...###
3936 REM ####..#.#..#.#..#.#.#..#.#..#
3937 REM #.....#.#..#..###.#.#..#..###
3938 REM #.....#..###....#.#.#..#....#
3939 REM .............###.........###.
3940 DATA 5, 6, "AD", "AAEA", "AD", "AA", "AA", ""
3941 DATA 1, 6, "AA", "AA", "AA", "AA", "AA", ""
3942 DATA 4, 6, "", "BC", "AADA", "AADA", "BC", ""
3943 DATA 4, 6, "", "AADA", "AADA", "BC", "DA", "AC"
3944 DATA 1, 6, "AA", "", "AA", "AA", "AA", ""
3945 DATA 4, 6, "", "AC", "AADA", "AADA", "AADA", ""
3946 DATA 4, 6, "", "BC", "AADA", "BC", "DA", "AC"
3947 REM Press Any Key / To Try Again (4254): words 26 to 31
3948 REM ####.......................###...............#...#..........
3949 REM #...#.#.#..##...##..##....#...#.###..#..#....#..#...##..#..#
3950 REM ####..##..####.#...#......#####.#..#.#..#....###...####.#..#
3951 REM #.....#...#......#...#....#...#.#..#..###....#..#..#.....###
3952 REM #.....#....###.##..##.....#...#.#..#....#....#...#..###....#
3953 REM .....................................###................###.
3954 REM #####.........#####..............###............#.....
3955 REM ..#....##.......#...#.#.#..#....#...#..###..###...###.
3956 REM ..#...#..#......#...##..#..#....#####.#..#.#..#.#.#..#
3957 REM ..#...#..#......#...#....###....#...#..###.#..#.#.#..#
3958 REM ..#....##.......#...#......#....#...#....#..###.#.#..#
3959 REM ........................###...........###.............
3960 DATA 22, 6, "AD", "AAEAGAIALBQBUB", "ADGBKDPATA", "AAGAKARAVA", "AAGALCPBTB", ""
3961 DATA 15, 6, "BC", "AAEAGCLAOA", "AEGAJALAOA", "AAEAGAJAMC", "AAEAGAJAOA", "LC"
3962 DATA 15, 6, "AAEA", "AADAHBLAOA", "ACGDLAOA", "AADAGAMC", "AAEAHCOA", "LC"
3963 DATA 10, 6, "AE", "CAHB", "CAGAJA", "CAGAJA", "CAHB", ""
3964 DATA 14, 6, "AE", "CAGAIAKANA", "CAGBKANA", "CAGALC", "CAGANA", "KC"
3965 DATA 22, 6, "BCQA", "AAEAHCMCSC", "AEGAJALAOAQASAVA", "AAEAHCLAOAQASAVA", "AAEAJAMCQASAVA", "GC"
4000 REM ---- draw. Screen row J shows world row C1 - J + 2: rows 1 to 84 sky,
4001 REM 85 to 124 the mountains (A$, passing at a third of the run), then the
4002 REM ground. A row is three strings of 160: V$(J, 0) to V$(J, 2)
4003 IF U7 > 36 THEN 4200
4004 LET Z = INT(S8 / 3)
4006 LET Z1 = Z - INT(Z / 160) * 160
4008 LET Z2 = Z1 + 80 - INT((Z1 + 80) / 160) * 160
4012 FOR J = 1 TO 84
4014 LET V$(J, 0) = B$
4016 LET V$(J, 1) = B$
4018 LET V$(J, 2) = B$
4020 NEXT J
4022 FOR J = 85 TO 124
4024 LET Z$ = MID$(A$(125 - J), Z1 + 1, 80) + MID$(A$(125 - J), Z2 + 1, 80)
4026 LET V$(J, 0) = Z$
4028 LET V$(J, 1) = Z$
4030 LET V$(J, 2) = Z$
4032 NEXT J
4034 FOR J = 125 TO 150
4036 LET V$(J, 0) = B$
4037 LET V$(J, 1) = B$
4038 LET V$(J, 2) = B$
4039 NEXT J
4040 REM the ground, a row of cells B9 at a time (6 to 17, the rows it can
4041 REM fill on screen; row R's 8 screen rows start at 13 + 8R, row 14 the
4042 REM ground's top at 125): W$, what the 31 cell columns on screen hold there
4043 REM (L$, column 0 starting at screen column P6: 0 nothing, 1 a cell, 2 one
4044 REM with none above, 3 none below, 4 neither; a row with none is skipped),
4045 REM then each third of the screen as pieces (6800), then its 8 rows made of
4046 REM them: row P5 of a piece of kind t is cut from N$(P5, t), what was there
4047 REM for kind 0 (put in N$(P5, 0), 4085). A row the same as the last one split (F0$) keeps its pieces
4048 LET S7 = INT(S8)
4050 LET P2 = INT(S7 / 16)
4052 LET P6 = 16 * P2 - S7
4053 LET F0$ = ""
4054 LET X2 = P2 - INT(P2 / 128) * 128
4055 FOR B9 = 6 TO 17
4056 IF X2 > 97 THEN 4059
4057 LET W$ = MID$(L$(B9), X2 + 1, 31) + "9"
4058 GOTO 4061
4059 LET W$ = MID$(L$(B9), X2 + 1) + LEFT$(L$(B9), X2 - 97) + "9"
4061 IF W$ = E$ THEN 4118
4062 IF W$ = F0$ THEN 4065
4063 GOSUB 6800
4064 LET F0$ = W$
4065 LET Z7 = 13 + D9 * B9
4066 FOR P5 = 0 TO 7
4068 LET J = Z7 + P5
4070 IF J > 150 THEN 4118
4071 LET X7 = K8 * INT(ABS(P5 - 3.5) / 2.5)
4082 FOR P7 = 0 TO 2
4084 IF W5(P7) = 0 THEN 4114
4085 LET N$(P5, 0) = V$(J, P7)
4086 LET Z$ = MID$(N$(P5, W3(P7, 1)), W1(P7, 1), W2(P7, 1))
4088 FOR P8 = 2 TO W4(P7)
4092 LET Z$ = Z$ + MID$(N$(P5, W3(P7, P8)), W1(P7, P8), W2(P7, P8))
4098 NEXT P8
4100 IF X7 = 0 THEN 4104
4102 GOSUB 6950
4104 LET V$(J, P7) = Z$
4114 NEXT P7
4116 NEXT P5
4118 NEXT B9
4120 REM the trees
4121 GOSUB 5300
4122 GOSUB 5100
4124 GOTO 4300
4200 REM ---- past the wall (700): level ground, solid, its top on row 91 (60 rows, 40 in 100
4202 REM of the screen), the mountains behind it as in 4022, the oni running on it in the middle
4204 REM (m_run, 4 ticks a picture), the words, and over them what is left of the wall
4206 LET Z = INT(U9 / 3)
4208 LET Z1 = Z - INT(Z / 160) * 160
4210 LET Z2 = Z1 + 80 - INT((Z1 + 80) / 160) * 160
4212 LET P = U9 - 16 * INT(U9 / 16) + 1
4214 FOR J = 1 TO 150
4216 LET Z$ = B$
4218 IF J < 51 THEN 4232
4220 IF J > 90 THEN 4226
4222 LET Z$ = MID$(A$(91 - J), Z1 + 1, 80) + MID$(A$(91 - J), Z2 + 1, 80)
4224 GOTO 4232
4226 LET Z$ = MID$(P$(J - 91 - 8 * INT((J - 91) / 8)), P, 160)
4228 IF J > 91 THEN 4232
4230 LET Z$ = LEFT$(O$, 160)
4232 LET V$(J, 0) = Z$
4234 LET V$(J, 1) = Z$
4236 LET V$(J, 2) = Z$
4242 NEXT J
4244 LET A9 = 4
4246 LET F9 = INT(U7 / 4) - 3 * INT(U7 / 12) + 1
4248 LET Z6 = 240
4250 LET Z7 = 34
4252 GOSUB 6200
4254 REM Press Any Key To Try Again (words 26 to 31, 4 pixels between them)
4256 LET P0$ = O$
4258 LET D3 = 36
4260 LET D2 = 123
4262 FOR I = 26 TO 31
4264 GOSUB 6500
4266 LET D2 = D2 + 2 * S5(I) + 8
4268 NEXT I
4270 IF U9 >= 960 THEN 4900
4272 REM the wall, to column 960 - U9: its last 2 outline, down to the ground's top
4274 LET T0 = INT((959 - U9) / 160)
4276 LET T1 = 960 - U9 - 160 * T0
4278 FOR J = 1 TO 91
4280 LET Z$ = MID$(P$(J + 5 - 8 * INT((J + 5) / 8)), P, 160)
4282 IF T0 = 0 THEN 4288
4284 LET V$(J, 0) = Z$
4286 LET V$(J, T0 - 1) = Z$
4288 LET V$(J, T0) = LEFT$(Z$, T1 - 2) + "ll" + MID$(V$(J, T0), T1 + 1)
4290 NEXT J
4292 GOTO 4900
4300 REM the logs: clip 7 (log_1 and log_2, 48 columns by 8 rows), its picture
4301 REM changed every 12 ticks (half a second); its bottom row on world row
4302 REM L2 + 1, its middle at L1
4303 FOR I = 1 TO 4
4304 IF L5(I) = 0 THEN 4330
4306 LET A9 = 7
4308 LET F9 = INT(S9 / 12) - INT(S9 / 24) * 2 + 1
4310 LET Z6 = L1(I)
4312 LET Z7 = L2(I)
4314 GOSUB 6200
4330 NEXT I
4400 REM the oni: m_run running on with the camera (3 pictures, 4 ticks each),
4401 REM m_drop lifting the rock (thrown at the end of frame 3), m_attack
4402 REM swinging (drawn facing left, never mirrored), m_jump in the air (R2 0:
4403 REM picture 2 flying left, 1 right or straight up, by R6,
4404 REM never mirrored), m_stand otherwise. Seeing stars when beaten
4406 IF V3 - INT(V3 / 4) * 4 >= 2 THEN 4470
4410 LET A9 = 3
4411 LET F9 = 1
4412 IF N7 > 0 THEN 4427
4414 IF K1 = 2 THEN 4440
4415 IF K1 > 0 THEN 4427
4416 IF R2 = 0 THEN 4450
4417 IF O8 < 4 THEN 4420
4418 LET A9 = 6
4419 LET F9 = INT((12 - O8) / 3) + 1
4420 IF O8 > 0 THEN 4430
4421 IF S8 <= Q3 THEN 4430
4422 LET A9 = 4
4423 LET F9 = INT((E - 1) / 4) - INT((E - 1) / 12) * 3 + 1
4425 GOTO 4430
4427 IF R2 = 0 THEN 4450
4430 IF O3 > 0 THEN 4460
4432 LET A9 = A9 + 10
4433 GOTO 4460
4440 LET A9 = 5
4442 LET F9 = INT(K2 / 3) + 1
4444 IF F9 <= 4 THEN 4460
4446 LET F9 = 4
4448 GOTO 4460
4450 LET A9 = 10
4452 IF R6 >= 0 THEN 4460
4454 LET F9 = 2
4460 LET Z6 = O1
4462 LET Z7 = O2 + K4
4464 GOSUB 6200
4470 LET Q3 = S8
4471 IF N7 = 0 THEN 4500
4472 REM four stars in a row over it, every other one big (3 by 3 pixels), turn about every 3 ticks
4473 LET J = C1 - INT(O2 + .5) - 17
4474 LET Z1 = INT(O1 + .5) - 18
4475 LET Z2 = INT(S9 / 3)
4476 GOSUB 6400
4500 REM the hero: s_run while running (3 pictures, a frame every 4 ticks),
4502 REM s_jump in the air, s_attack striking (1 on tick 1, 2 on ticks 2-3, 3
4503 REM on ticks 4-6), s_stand otherwise; blinking while it is safe after a
4504 REM hit
4505 IF H - INT(H / 2) * 2 = 1 THEN 4600
4506 LET A9 = 1
4508 LET F9 = 1
4510 IF A = 2 THEN 4570
4512 IF A = 0 THEN 4520
4513 LET A9 = 9
4514 IF A1 < 2 THEN 4570
4515 LET F9 = 2
4516 IF A1 < 4 THEN 4570
4517 LET F9 = 3
4518 GOTO 4570
4520 IF G > 0 THEN 4524
4521 LET A9 = 8
4522 GOTO 4570
4524 IF R = 0 THEN 4570
4526 LET A9 = 2
4528 LET F9 = INT((R - 1) / 4) - INT((R - 1) / 12) * 3 + 1
4529 GOTO 4570
4570 IF F1 > 0 THEN 4580
4572 LET A9 = A9 + 10
4580 LET Z6 = X
4582 LET Z7 = Y
4584 GOSUB 6200
4600 REM the arrow round the hero (5000), at what F is for: what a strike would reach
4601 REM (Q8: 1 the oni, 2 log H9); with nothing in reach, the first of them
4602 REM within 4 times that (2715: 192 columns, 128 rows); farther, no arrow
4605 LET Z8 = Q8
4606 IF Z8 > 0 THEN 4626
4607 IF W + N7 > 0 THEN 4650
4608 IF V3 > 0 THEN 4616
4609 IF ABS(O2 - Y) > 128 THEN 4616
4610 IF ABS(O1 - X) > 192 THEN 4616
4611 LET Z8 = 1
4612 GOTO 4626
4616 IF H9 = 0 THEN 4650
4617 IF ABS(L1(H9) - X) > 192 THEN 4650
4618 IF ABS(L2(H9) - 3.5 - Y) > 128 THEN 4650
4619 LET Z8 = 2
4626 IF Z8 = 2 THEN 4640
4630 LET Z1 = O1 - X
4632 LET Z2 = (O2 + K4 - Y) * 2.4
4634 GOTO 4646
4640 LET Z1 = L1(H9) - X
4642 LET Z2 = (L2(H9) - 3.5 - Y) * 2.4
4646 GOSUB 5000
4650 REM the key to press, always there in play, at the top middle of the screen in the
4651 REM mountains' colour (j): F over a button going up and down (words 1 and 5, 6 ticks
4652 REM each), and right of their middle a sword (words 6 to 9) that strikes as the
4653 REM button goes down: up 6 ticks, then coming down, its sweep, and down, 2 ticks each
4654 IF W > 0 THEN 4800
4655 LET Z2 = S9 - 12 * INT(S9 / 12)
4656 LET P0$ = I1$
4657 LET D3 = 36
4658 LET D2 = 227
4660 LET I = 1 + 4 * INT(Z2 / 6)
4662 GOSUB 6500
4664 LET D3 = 38
4666 LET D2 = 241
4668 LET I = 6
4670 IF Z2 < 6 THEN 4674
4672 LET I = 4 + INT(Z2 / 2)
4674 GOSUB 6500
4800 REM the words of the title and the end, or the wall once lost, in the grey of the ground's outline (l)
4802 IF W = 0 THEN 4900
4804 LET P0$ = O$
4806 IF W = 3 THEN 4860
4808 LET D3 = 36
4810 IF W = 2 THEN 4840
4812 REM PRESS ANY KEY
4814 LET I = 2
4816 LET D2 = 170
4818 GOSUB 6500
4820 LET I = 3
4822 LET D2 = 236
4824 GOSUB 6500
4826 LET I = 4
4828 LET D2 = 278
4830 GOSUB 6500
4832 GOTO 4900
4840 REM Thanks For Playing, a letter at a time (words 10 to 25, a pixel between them, 4 between
4841 REM words), each in its turn a row higher for 2 ticks, left to right; then 16 ticks still (U8 counts)
4842 LET D2 = 161
4843 LET Z8 = 10 + INT(U8 / 2)
4844 LET U8 = U8 + 1 - 48 * INT((U8 + 1) / 48)
4845 FOR I = 10 TO 25
4846 LET D3 = 36
4847 IF I <> Z8 THEN 4849
4848 LET D3 = 35
4849 GOSUB 6500
4850 LET D2 = D2 + 2 * S5(I) + 2
4851 IF I <> 15 THEN 4853
4852 LET D2 = D2 + 6
4853 IF I <> 18 THEN 4855
4854 LET D2 = D2 + 6
4855 NEXT I
4856 GOTO 4900
4860 REM the wall coming in (700): from column 481 - U9 to the right edge, over all, its
4862 REM first 2 columns outline; its stone in step with the ground past it (4226)
4864 IF U9 = 0 THEN 4900
4866 LET T0 = INT((480 - U9) / 160)
4868 LET T1 = 481 - U9 - 160 * T0
4870 LET P = U9 - 16 * INT(U9 / 16) + 1
4872 FOR J = 1 TO 150
4874 LET Z = J + 5 - 8 * INT((J + 5) / 8)
4876 LET V$(J, T0) = LEFT$(V$(J, T0), T1 - 1) + "ll" + MID$(P$(Z), 3, 159 - T1)
4878 IF T0 = 2 THEN 4886
4880 LET Z$ = MID$(P$(Z), P, 160)
4882 LET V$(J, T0 + 1) = Z$
4884 LET V$(J, 2) = Z$
4886 NEXT J
4900 REM print the 150 rows, each in its three pieces; the last one short of
4901 REM the corner, or the screen scrolls
4902 FOR J = 1 TO 149
4903 PRINT V$(J, 0); V$(J, 1); V$(J, 2);
4906 NEXT J
4907 PRINT V$(150, 0);
4908 PRINT V$(150, 1);
4909 PRINT LEFT$(V$(150, 2), 159);
4912 IF B1 = 0 THEN 4930
4913 REM then each piece laid in colour, and all laid after one, over them
4914 FOR J = 1 TO B1
4916 LOCATE B2(J), B3(J)
4918 COLOR B4(J)
4920 PRINT F$(J);
4922 NEXT J
4924 COLOR 7
4926 LET B1 = 0
4930 RETURN
5000 REM ---- the arrowhead that goes round the hero, Z1 columns and Z2 (a row is 2.4) from
5001 REM the hero's middle to its target's, in the mountains' colour, clear over a
5002 REM mountain (6740): a right-pointing head (rows 1, 2, 3, 2, 1 pixels, flat at the
5003 REM back) turned to point exactly that way (a log's: the way it would fly), its
5004 REM middle 36 columns out from the hero's.
5005 REM Each pixel near there (on even columns) is turned back about the
5006 REM middle and drawn if it lands on one of the head's 9 (Z5 along, K0 across)
5014 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
5016 IF Z3 < 1 THEN 5098
5018 LET Z1 = Z1 / Z3
5020 LET Z2 = Z2 / Z3
5022 LET E0 = X + 36 * Z1
5024 LET Z7 = (Y + 7.5) * 2.4 + 36 * Z2
5026 FOR Z8 = INT(Z7 / 2.4) - 3 TO INT(Z7 / 2.4) + 3
5028 FOR Z9 = 2 * INT((E0 - 7) / 2) TO E0 + 6 STEP 2
5030 LET Z3 = Z9 + 1 - E0
5032 LET Z4 = Z8 * 2.4 - Z7
5034 LET K0 = INT((Z4 * Z1 - Z3 * Z2) / 2.4 + .5)
5036 IF ABS(K0) > 2 THEN 5048
5038 LET Z5 = INT((Z3 * Z1 + Z4 * Z2 + 2) / 2 + .5)
5040 IF Z5 < 0 THEN 5048
5042 IF Z5 > 2 - ABS(K0) THEN 5048
5044 LET Z6 = 2
5045 LET C = Z9
5046 LET J = C1 - Z8 + 2
5047 GOSUB 6740
5048 NEXT Z9
5050 NEXT Z8
5098 RETURN
5100 REM ---- the trees: each 14 rows on world row I3() (its foot on I3() +
5101 REM 1), its middle at world column I2(); past a cut they slide with the land (4140)
5108 FOR Z0 = 0 TO 31
5110 LET Z1 = INT(I2(Z0) - S8)
5112 IF Z1 < -12 THEN 5130
5114 IF Z1 > 492 THEN 5130
5116 LET Z2 = C1 - I3(Z0) - 12
5118 FOR Z3 = 0 TO I8 - 1
5120 LET J = Z2 + I5(Z3)
5123 LET C = Z1 + I6(Z3)
5124 LET Z$ = LEFT$(I9$, I7(Z3))
5125 GOSUB 6000
5127 NEXT Z3
5130 NEXT Z0
5132 RETURN
5300 REM ---- the falling columns (3600), Y7() rows down: each cell 16 columns
5301 REM of stone, row P5 from Q$(P5, k) (224): kind W8 + 1, outline on top
5302 REM with no cell above, at the bottom with none below; a side outlined on
5303 REM each row where the column beside is air (5400), so the edge steps down
5304 REM as they fall apart. Then the left side of F6 (5420). Rows are laid into
5305 REM V$() here (5360), or by 6000 while anything is kept in colour (6026)
5306 FOR F4 = 1 TO 4
5307 IF G5(F4) = -9999 THEN 5350
5308 LET F3 = G5(F4)
5309 IF 16 * F3 - S7 < -14 THEN 5350
5310 IF 16 * F3 - S7 > 480 THEN 5350
5311 LET X6 = F3 - INT(F3 / 128) * 128
5312 GOSUB 5360
5313 GOSUB 5400
5316 FOR Z8 = 6 TO 17
5317 IF MID$(Y$(X6), Z8 + 1, 1) = "0" THEN 5348
5318 LET W8 = 147 - ASC(MID$(Y$(X6), Z8, 1)) - 2 * ASC(MID$(Y$(X6), Z8 + 2, 1))
5319 LET V8 = 49 - ASC(MID$(H$, Z8 + V4, 1))
5320 LET V9 = 49 - ASC(MID$(H$, Z8 + V4 + 1, 1))
5321 LET W6 = 49 - ASC(MID$(I$, Z8 + V6, 1))
5322 LET W7 = 49 - ASC(MID$(I$, Z8 + V6 + 1, 1))
5323 LET T3 = 13 + D9 * Z8 + Y7(X6)
5326 FOR P5 = 0 TO 7
5327 LET J = T3 + P5
5328 IF J > 150 THEN 5350
5329 LET X0 = W8 + 2 * (V8 + V9 + (V9 - V8) * SGN(P5 - V5 + .5)) + 4 * (W6 + W7 + (W7 - W6) * SGN(P5 - V7 + .5))
5330 IF T2 = 0 THEN 5343
5331 LET V$(J, T0) = LEFT$(V$(J, T0), T1 - 1) + MID$(Q$(P5, X0), T4, T5) + MID$(V$(J, T0), T1 + T5)
5332 IF U6 = 0 THEN 5346
5333 LET V$(J, T0 + 1) = MID$(Q$(P5, X0), T4 + T5, U6) + MID$(V$(J, T0 + 1), U6 + 1)
5334 GOTO 5346
5343 LET C = 16 * F3 - S7
5344 LET Z$ = Q$(P5, X0)
5345 GOSUB 6000
5346 NEXT P5
5348 NEXT Z8
5350 NEXT F4
5351 GOSUB 5430
5352 RETURN
5360 REM ---- T2 1 if column F3's rows are laid in by 5300: from character T4
5361 REM of a row, T5 into third T0 at column T1, the next U6 into third T0 + 1
5362 LET T2 = 0
5363 IF B1 > 0 THEN 5380
5364 IF B5 <> 7 THEN 5380
5365 LET C = 16 * F3 - S7
5366 LET T4 = 1
5367 IF C >= 1 THEN 5370
5368 LET T4 = 2 - C
5369 LET C = 1
5370 LET T0 = INT((C - 1) / 160)
5371 LET T1 = C - 160 * T0
5372 LET T5 = 17 - T4
5373 IF C + T5 <= 481 THEN 5375
5374 LET T5 = 481 - C
5375 LET U6 = 0
5376 IF T1 + T5 <= 161 THEN 5379
5377 LET U6 = T1 + T5 - 161
5378 LET T5 = 161 - T1
5379 LET T2 = 1
5380 RETURN
5400 REM ---- the columns beside F3 (slot X6): H$ the left one's rows, its row
5401 REM n at character n + 21. It is Y7() lower by 8 (20 - V4) + V5, so row Z8
5402 REM of F3 has beside it on rows P5 below V5 character Z8 + V4 of H$, on
5403 REM the rest Z8 + V4 + 1 (1 cell, 0 air); I$, V6 and V7 the right one's
5404 LET Z5 = F3 - 1 - INT((F3 - 1) / 128) * 128
5405 LET H$ = Y$(Z5)
5406 IF LEN(H$) = 20 THEN 5408
5407 LET H$ = B0$
5408 LET H$ = B0$ + H$ + B0$
5409 LET Z = Y7(Z5) - Y7(X6)
5410 LET V4 = 20 - INT(Z / 8)
5411 LET V5 = Z - 8 * INT(Z / 8)
5412 LET Z5 = F3 + 1 - INT((F3 + 1) / 128) * 128
5413 LET I$ = Y$(Z5)
5414 IF LEN(I$) = 20 THEN 5416
5415 LET I$ = B0$
5416 LET I$ = B0$ + I$ + B0$
5417 LET Z = Y7(Z5) - Y7(X6)
5418 LET V6 = 20 - INT(Z / 8)
5419 LET V7 = Z - 8 * INT(Z / 8)
5420 RETURN
5430 REM ---- the left side of F6, the first column standing (4040 leaves it
5431 REM bare, 6859): outlined on each row where the column left of it, falling
5432 REM or gone, is air (5400); the loop stops at the screen bottom (row 150)
5433 LET F3 = F6
5434 LET C = 16 * F3 - S7
5435 IF C < -1 THEN 5470
5436 IF C > 480 THEN 5470
5437 LET X6 = F3 - INT(F3 / 128) * 128
5438 GOSUB 5400
5439 LET T2 = 0
5440 IF C < 1 THEN 5447
5441 LET T0 = INT((C - 1) / 160)
5442 LET T1 = C - 160 * T0
5443 IF T1 > 159 THEN 5447
5444 IF B1 > 0 THEN 5447
5445 IF B5 <> 7 THEN 5447
5446 LET T2 = 1
5447 FOR Z8 = 6 TO 17
5448 IF MID$(Y$(X6), Z8 + 1, 1) = "0" THEN 5468
5449 LET V8 = 49 - ASC(MID$(H$, Z8 + V4, 1))
5450 LET V9 = 49 - ASC(MID$(H$, Z8 + V4 + 1, 1))
5451 LET T3 = 13 + D9 * Z8
5452 LET Z = 7 - (8 - V5) * (1 - V9)
5453 FOR P5 = V5 * (1 - V8) TO (Z + 150 - T3 - ABS(Z - 150 + T3)) / 2
5454 LET J = T3 + P5
5455 IF T2 = 0 THEN 5458
5456 LET V$(J, T0) = LEFT$(V$(J, T0), T1 - 1) + "ll" + MID$(V$(J, T0), T1 + 2)
5457 GOTO 5466
5458 LET C = 16 * F3 - S7
5459 LET Z$ = "ll"
5460 GOSUB 6000
5466 NEXT P5
5468 NEXT Z8
5470 RETURN
6000 REM ---- lay Z$ into screen row J at column C, cut to the screen: a row is
6001 REM V$(J, 0) to V$(J, 2), 160 columns each (a string holds 255 at most). In
6002 REM a colour B5 other than 7, or after anything was, keep it for 4910 too
6003 IF ABS(J - 75.5) > 75 THEN 6029
6006 IF C >= 1 THEN 6012
6008 IF C + LEN(Z$) <= 1 THEN 6029
6010 LET Z$ = MID$(Z$, 2 - C)
6011 LET C = 1
6012 IF C > 480 THEN 6029
6013 IF C + LEN(Z$) <= 481 THEN 6015
6014 LET Z$ = LEFT$(Z$, 481 - C)
6015 LET Y5 = INT((C - 1) / 160)
6016 LET Y6 = C - 160 * Y5
6017 IF LEN(Z$) > 161 - Y6 THEN 6020
6018 LET V$(J, Y5) = LEFT$(V$(J, Y5), Y6 - 1) + Z$ + MID$(V$(J, Y5), Y6 + LEN(Z$))
6019 GOTO 6028
6020 LET V$(J, Y5) = LEFT$(V$(J, Y5), Y6 - 1) + LEFT$(Z$, 161 - Y6)
6021 LET Y2$ = MID$(Z$, 162 - Y6)
6022 LET Y5 = Y5 + 1
6023 IF LEN(Y2$) <= 160 THEN 6027
6024 LET V$(J, Y5) = LEFT$(Y2$, 160)
6025 LET Y2$ = MID$(Y2$, 161)
6026 GOTO 6022
6027 LET V$(J, Y5) = Y2$ + MID$(V$(J, Y5), LEN(Y2$) + 1)
6028 IF B1 + ABS(B5 - 7) > 0 THEN 6030
6029 RETURN
6030 REM keep it; on the last row short of the corner, or the screen scrolls
6032 IF B1 >= 250 THEN 6029
6034 LET B1 = B1 + 1
6036 LET B2(B1) = J
6038 LET B3(B1) = C
6040 LET B4(B1) = B5
6042 LET F$(B1) = Z$
6044 IF J < 150 THEN 6029
6045 IF C + LEN(Z$) <= 480 THEN 6029
6046 LET F$(B1) = LEFT$(Z$, 480 - C)
6048 GOTO 6029
6200 REM ---- draw frame F9 of clip A9 with its feet at column Z6 on world row Z7
6201 REM (the canvas is 24 rows; its row 24 is world row Z7 + 1). A row is its
6202 REM run count, then each run: its colour, its column, its text. White in
6203 REM the picture is not drawn
6204 GOSUB 9000
6206 READ T7, T8, T6
6208 LET Z8 = C1 - INT(Z7 + .5) - 23 + T7
6210 FOR Z5 = 1 TO T8
6212 READ S$
6214 LET J = Z8 + Z5 - 1
6216 LET B6 = ASC(S$) - 65
6218 IF B6 = 0 THEN 6240
6220 FOR B8 = 1 TO B6
6222 READ S$
6224 LET B5 = ASC(S$) - 97
6226 LET C = INT(Z6 + .5) + T6 + ASC(MID$(S$, 2)) - 65
6228 LET Z$ = MID$(S$, 3)
6230 GOSUB 6000
6232 NEXT B8
6240 NEXT Z5
6242 LET B5 = 7
6244 RETURN
6400 REM ---- the stars: four from column Z1, 10 columns apart, their middles on row
6401 REM J, each big (a cross of 5 pixels) or 1 pixel by turns with Z2
6402 LET Z5 = J
6404 FOR Z6 = 0 TO 3
6406 LET C = Z1 + 10 * Z6 + 2
6408 LET Z$ = "bb"
6410 IF Z6 + Z2 = 2 * INT((Z6 + Z2) / 2) THEN 6428
6412 LET J = Z5 - 1
6414 GOSUB 6000
6416 LET C = Z1 + 10 * Z6 + 2
6417 LET Z$ = "bb"
6418 LET J = Z5 + 1
6420 GOSUB 6000
6422 LET C = Z1 + 10 * Z6
6424 LET Z$ = "bbbbbb"
6428 LET J = Z5
6430 GOSUB 6000
6432 NEXT Z6
6434 RETURN
6500 REM ---- word I (3510) with its top left at column D2, row D3, all of it on the
6501 REM screen: a pixel is 2 columns by 1 row, as in the pictures, of P0$'s letter; what is between
6502 REM shows through. Each row is taken out of V$() whole (160 columns at most, over
6503 REM one or two thirds), the runs laid in it, and put back by 6000
6504 LET Z7 = 2 * S5(I)
6506 LET T0 = INT((D2 - 1) / 160)
6508 LET T1 = D2 - 160 * T0
6510 FOR Z5 = 0 TO S6(I) - 1
6512 LET S$ = E8$(I, Z5)
6513 IF S$ = "" THEN 6536
6514 LET J = D3 + Z5
6516 LET Z$ = MID$(V$(J, T0), T1, Z7)
6518 IF LEN(Z$) = Z7 THEN 6522
6520 LET Z$ = Z$ + LEFT$(V$(J, T0 + 1), Z7 - LEN(Z$))
6522 FOR Z6 = 1 TO LEN(S$) STEP 2
6524 LET Z3 = 2 * ASC(MID$(S$, Z6, 1)) - 130
6526 LET Z4 = 2 * ASC(MID$(S$, Z6 + 1, 1)) - 128
6528 LET Z$ = LEFT$(Z$, Z3) + LEFT$(P0$, Z4) + MID$(Z$, Z3 + Z4 + 1)
6530 NEXT Z6
6532 LET C = D2
6534 GOSUB 6000
6536 NEXT Z5
6538 RETURN
6600 REM ---- lay N2 columns of R$, from its column Z3 + 1 on, at screen column
6601 REM C2 of row J, 160 at a time (R$ repeats every 32, or is all one letter)
6602 LET Z4 = 0
6604 LET C = C2 + Z4
6606 LET Z = N2 - Z4
6608 IF Z <= 160 THEN 6612
6610 LET Z = 160
6612 LET Z$ = MID$(R$, Z3 + 1, Z)
6614 GOSUB 6000
6616 LET Z4 = Z4 + 160
6618 IF Z4 < N2 THEN 6604
6620 RETURN
6740 REM ---- Z6 columns from C of row J in the mountains' colour (j), but clear where a mountain is
6742 IF J < 1 THEN 6766
6744 IF J > 150 THEN 6766
6746 LET Z$ = ""
6748 FOR Z5 = C TO C + Z6 - 1
6750 LET T$ = "j"
6752 IF ABS(Z5 - 240.5) > 240 THEN 6760
6754 LET T0 = INT((Z5 - 1) / 160)
6756 IF MID$(V$(J, T0), Z5 - 160 * T0, 1) <> "j" THEN 6760
6758 LET T$ = " "
6760 LET Z$ = Z$ + T$
6762 NEXT Z5
6764 GOSUB 6000
6766 RETURN
6800 REM ---- one layer of cells, each third P7 of the screen as W4(P7) pieces:
6801 REM piece P8 is W2 columns cut from N$ at W1, of kind W3 (4040's W$ kinds;
6802 REM 4 more with its first 2 columns outline, there being nothing left of the
6803 REM run, 8 more with its last 2, nothing right of it), or of kind 0, what was
6804 REM there (W1 its column in the third); W5(P7) 1 if any are cells. Where an
6805 REM outlined side meets an outlined top or bottom is a corner (K8 of them: K6
6806 REM its 2 outer columns, K7 1 top left, 2 top right, 3 bottom left, 4 bottom
6807 REM right). W$ ends in 9, ending the last run
6808 LET K8 = 0
6810 FOR P7 = 0 TO 2
6812 LET W4(P7) = 0
6814 LET W5(P7) = 0
6816 LET Z1 = 160 * P7 + 1
6818 LET Z2 = 160 * P7 + 160
6820 LET Z6 = INT((Z1 - P6) / 16)
6822 LET Z7 = Z6
6824 LET Z3 = ASC(MID$(W$, Z6 + 1, 1)) - 48
6825 IF MID$(W$, Z6 + 2, 2) <> D$(Z3) THEN 6828
6826 LET Z6 = Z6 + 2
6827 GOTO 6825
6828 IF MID$(W$, Z6 + 2, 1) <> LEFT$(D$(Z3), 1) THEN 6832
6830 LET Z6 = Z6 + 1
6832 LET Z4 = P6 + 16 * Z6 + 15
6834 IF Z4 <= Z2 THEN 6838
6836 LET Z4 = Z2
6838 LET N8 = Z1
6840 LET N9 = Z4
6842 LET T9 = Z3
6844 IF Z3 > 0 THEN 6856
6846 GOSUB 6906
6848 LET Z1 = Z4 + 1
6850 IF Z1 <= Z2 THEN 6820
6852 NEXT P7
6854 RETURN
6856 LET W5(P7) = 1
6857 LET X1 = 0
6858 IF Z1 <> P6 + 16 * Z7 THEN 6865
6859 IF Z7 * (P2 + Z7 - F6) = 0 THEN 6865
6860 IF MID$(W$, Z7, 1) <> "0" THEN 6865
6861 LET X1 = 4
6862 LET X9 = Z1
6863 LET X8 = 1
6864 GOSUB 6920
6865 LET T9 = Z3 + X1
6866 IF Z4 <> P6 + 16 * Z6 + 15 THEN 6846
6867 IF MID$(W$, Z6 + 2, 1) <> "0" THEN 6846
6868 LET X9 = Z4 - 1
6869 LET X8 = 2
6870 GOSUB 6920
6871 IF X1 = 0 THEN 6876
6872 LET N9 = N8 + 7
6873 GOSUB 6900
6874 LET N8 = N9 + 1
6875 LET N9 = Z4
6876 LET T9 = Z3 + 8
6877 GOTO 6846
6900 REM add columns N8 to N9 (cut at Z4) as a piece of kind T9, if any: kinds
6901 REM 9 to 12 are cut from the end of N$, so its outline is their last 2
6902 IF N9 <= Z4 THEN 6906
6904 LET N9 = Z4
6906 IF N8 > N9 THEN 6918
6908 LET W4(P7) = W4(P7) + 1
6910 LET Z5 = W4(P7)
6911 LET W2(P7, Z5) = N9 - N8 + 1
6912 LET W3(P7, Z5) = T9
6913 LET W1(P7, Z5) = N8 - 160 * P7
6914 IF T9 = 0 THEN 6918
6915 LET W1(P7, Z5) = N8 - P6 - 16 * INT((N8 - P6) / 16) + 1
6916 IF T9 < 9 THEN 6918
6917 LET W1(P7, Z5) = 193 - W2(P7, Z5)
6918 RETURN
6920 REM the corners of a side at columns X9, X9 + 1 (X8 1 left, 2 right) of a
6921 REM run of kind Z3: at the top if 2 or 4, at the bottom if 3 or 4
6922 IF Z3 = 1 THEN 6918
6924 IF Z3 = 3 THEN 6932
6926 LET K8 = K8 + 1
6928 LET K6(K8) = X9
6930 LET K7(K8) = X8
6932 IF Z3 = 2 THEN 6918
6934 LET K8 = K8 + 1
6936 LET K6(K8) = X9
6938 LET K7(K8) = X8 + 2
6940 RETURN
6942 REM column Z of the third gets U$ (what was there if it is empty)
6943 IF Z < 1 THEN 6949
6944 IF Z > 160 THEN 6949
6945 LET T$ = U$
6946 IF U$ <> "" THEN 6948
6947 LET T$ = MID$(V$(J, P7), Z, 1)
6948 LET Z$ = LEFT$(Z$, Z - 1) + T$ + MID$(Z$, Z + 1)
6949 RETURN
6950 REM ---- round the corners in Z$, third P7 of row P5 of a layer (4040):
6951 REM a corner's 2 outer columns show what was there on the outline row (0
6952 REM or 7) and the 2 within (2 further in) are outline on the next row in;
6953 REM only rows 0, 1, 6 and 7 come here (4071)
6960 FOR K9 = 1 TO K8
6961 LET X9 = K6(K9)
6962 IF ABS(X9 - 160 * P7 - 80) > 84 THEN 6995
6963 LET X8 = K7(K9)
6964 IF X8 > 2 THEN 6968
6965 IF P5 = 0 THEN 6976
6966 IF P5 = 1 THEN 6972
6967 GOTO 6995
6968 IF P5 = 7 THEN 6976
6969 IF P5 <> 6 THEN 6995
6972 LET X9 = X9 - 2 + 4 * (X8 - 2 * INT(X8 / 2))
6973 LET U$ = "ll"
6974 GOTO 6978
6976 LET U$ = ""
6978 LET Z = X9 - 160 * P7
6979 IF Z < 1 THEN 6987
6980 IF Z > 159 THEN 6987
6981 LET T$ = U$
6982 IF U$ <> "" THEN 6984
6983 LET T$ = MID$(V$(J, P7), Z, 2)
6984 LET Z$ = LEFT$(Z$, Z - 1) + T$ + MID$(Z$, Z + 2)
6985 GOTO 6995
6987 LET U$ = LEFT$(U$, 1)
6988 GOSUB 6942
6989 LET Z = Z + 1
6990 GOSUB 6942
6995 NEXT K9
6996 RETURN
7000 REM ---- the mountains, made once: A$(K) is the row K rows above the ground,
7001 REM 160 columns that repeat and their first 80 again (so any 160 can be cut
7002 REM out of it in two halves of 80). Two peaks, filled with j: at column 60,
7003 REM 40 high, 1.8 columns wider each row down; at column 140, 22 high, 2.2
7004 FOR K = 1 TO 40
7006 LET Z$ = B$
7008 LET Z6 = 60
7010 LET Z7 = 40
7012 LET Z8 = 1.8
7014 GOSUB 7050
7016 LET Z6 = 140
7018 LET Z7 = 22
7020 LET Z8 = 2.2
7022 GOSUB 7050
7024 LET A$(K) = Z$ + LEFT$(Z$, 80)
7026 NEXT K
7028 RETURN
7050 REM ---- peak Z6 (column, from 0), Z7 high, Z8 wider a row: its row K laid
7051 REM in Z$, round the 160 columns
7052 IF K > Z7 THEN 7090
7054 LET Z1 = INT(Z6 - (Z7 - K) * Z8 + .5)
7056 LET Z2 = INT(Z6 + (Z7 - K) * Z8 + .5)
7058 FOR Z5 = -160 TO 160 STEP 160
7060 LET Z3 = Z1 + Z5
7062 LET Z4 = Z2 + Z5
7064 IF Z3 >= 0 THEN 7068
7066 LET Z3 = 0
7068 IF Z4 <= 159 THEN 7072
7070 LET Z4 = 159
7072 IF Z4 < Z3 THEN 7080
7074 LET Z$ = LEFT$(Z$, Z3) + LEFT$(I1$, Z4 - Z3 + 1) + MID$(Z$, Z4 + 2)
7080 NEXT Z5
7090 RETURN
