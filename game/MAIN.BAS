10 REM ONI CHASE - a BASIC game for the Jam for All BASIC Dialects #8
20 REM themes: chasing, bouncing, dots and lines. Run after the oni across the
25 REM land. Lines 9000 and up are the art (ART.BAS, made by tools/cli.js pack).
30 WIDTH 480, 150
40 KEY OFF
50 CLS
60 DIM V$(150, 2), K(9), M(9), A$(40), P$(15), L$(63), D$(4), N$(7, 12), K6(64), K7(64)
61 DIM W1(2, 40), W2(2, 40), W3(2, 40), W4(2), W5(2), W6(2, 40)
62 DIM I2(31), I3(31), I5(39), I6(39), I7(39)
70 DIM L1(4), L2(4), L3(4), L4(4), L5(4)
71 DIM Y7(63), T4(31), H$(63), J$(63), Q$(191, 2), G$(23), G4(23, 2)
72 DIM V0(7), V1(7), V2(7)
73 DIM X0$(511, 11), X3(63)
74 DIM A3$(63), A4(60), A5(60), A6(60), A7(60), A8(60), H1(40), H2(40)
80 REM what is printed over the screen in colour (6030): B1 pieces, each at
81 REM row B2(), column B3(), in colour B4(), F$() the text; B5 the colour 6000
82 REM lays in, 7 (plain) but while art of another colour is drawn
84 DIM B2(250), B3(250), B4(250), F$(250)
86 LET B5 = 7
89 REM grey blocks, j paler
90 LET B$ = ""
105 LET I1$ = ""
110 FOR I = 1 TO 160
120 LET B$ = B$ + " "
135 LET I1$ = I1$ + "j"
136 LET R0$ = R0$ + "a"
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
159 REM keys, by their numbers K(1) to K(9); the space bar (4) jumps like W (3), each its own press
160 LET C$ = "ADW SUJIK"
166 REM the hero's jump: its speed and fall per tick (about 41 rows high, two
167 REM blocks up but not three; about 30 ticks in the air). The rocks' fall per
168 REM tick and bounce (24 rows high); D9 the rows of a cell (16 columns wide)
169 LET D9 = 8
170 LET J8 = 6
171 LET F7 = .4
172 LET F8 = .56
173 LET J9 = 5.5
178 REM the oni slides down a wall at most H4 a tick; its kick off a wall H5
179 REM away and H6 up; its jump J7 up, as high as the hero's
180 LET H4 = 1.2
181 LET H5 = 3.6
182 LET H6 = 5.6
183 LET J7 = J8
184 GOSUB 3500
185 GOSUB 7000
186 LET W = 1
187 GOSUB 191
188 GOSUB 300
189 PRINT " ";
190 GOTO 400
191 REM ---- E0$: 128 columns of 0 (a row of no cells; L$, the land's rows, is
192 REM read at 3000); E$ a row on screen with no cell (31 of 0, then the 9
193 REM that ends the last run)
194 LET E0$ = "0000000000000000"
195 LET E0$ = E0$ + E0$ + E0$ + E0$ + E0$ + E0$ + E0$ + E0$
199 LET E$ = LEFT$(E0$, 31) + "9"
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
222 RETURN
300 REM ---- start a chase: the land as drawn (img/level.png, read at 3000),
301 REM the hero on its start, the oni at its place O5 on the right of the
302 REM screen; the camera at the left end, down at the ground (C1 123: world
303 REM row 0 on screen row 125)
304 GOSUB 3000
310 LET X = S0
312 LET Y = S1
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
341 LET R8 = 0
342 LET O5 = 400
343 LET N0 = 0
344 LET O1 = O5
345 LET N5 = 0
347 LET V3 = 0
348 LET O3 = 1
349 LET O4 = 508
350 LET O6 = 0
351 GOSUB 3180
352 LET O8 = 0
353 LET O9 = 36
354 LET E = 0
355 LET K1 = 0
356 LET N6 = 3
357 LET N7 = 0
358 LET Q5 = S1
359 LET Q8 = 0
361 LET Q7 = S0
362 GOSUB 2990
364 REM the oni on the highest top at its place, no more than 40 rows over the start
365 LET Z4 = O5
366 LET Z3 = S1 + 40
367 GOSUB 1950
368 LET O2 = Z
369 LET E8 = 0
371 LET V6 = 0
372 LET M8 = 0
373 LET P0 = 60
374 LET M9 = 0
377 LET M0 = 0
390 RETURN
400 REM ---- one frame: read every key the shell sent (it sends each held key
402 REM once a frame), then play one tick (24 a second). M() holds the keys of
404 REM the last tick played
410 LOCATE 1, 1
420 FOR I = 1 TO 9
424 LET K(I) = 0
426 NEXT I
428 LET Y8 = 0
430 LET K$ = INKEY$
432 IF K$ = "" THEN 480
434 LET Y8 = 1
436 IF ASC(K$) < 97 THEN 440
438 LET K$ = CHR$(ASC(K$) - 32)
440 FOR I = 1 TO 9
442 IF MID$(C$, I, 1) <> K$ THEN 446
444 LET K(I) = 1
446 NEXT I
448 GOTO 430
480 IF W = 0 THEN 510
482 REM the title, or the end: wait for a key
484 LET Z = RND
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
532 GOSUB 1530
540 GOSUB 2000
550 GOSUB 2500
558 GOSUB 3600
560 GOSUB 2700
580 FOR I = 1 TO 9
582 LET M(I) = K(I)
584 NEXT I
600 GOSUB 4000
610 GOTO 400
1000 REM ---- the hero: X the middle of the feet (on screen), Y the row it
1001 REM stands on (up is +), U2 and V its speed across and up; G 0 in the air,
1002 REM 1 on the blocks. Its box is 24 columns (12 either side) by world rows Y
1003 REM to Y + 14. Cells are solid from the sides; it jumps up into them only
1004 REM from right under them, and S drops it through the one it stands on
1005 REM (1430): passing through (F2 1) it is not pushed and does not cling,
1006 REM until clear of them. A jump pressed is kept 3 ticks; one is allowed
1007 REM 2 ticks after leaving an edge. The action: A 1 strike, 2 hurt, 3
1008 REM swinging on a dead tree (1850); A1 counts its ticks
1010 IF H = 0 THEN 1012
1011 LET H = H - 1
1012 LET E2 = Y
1013 IF A = 0 THEN 1100
1014 LET A1 = A1 + 1
1016 ON A GOTO 1020, 1040, 1050
1020 REM strike: the blow lands on tick 2, the swing ends after tick 6
1022 IF A1 <> 2 THEN 1026
1024 GOSUB 1600
1026 IF A1 < 6 THEN 1100
1028 LET A = 0
1030 GOTO 1100
1040 REM hurt: no control for 10 ticks
1042 IF A1 < 10 THEN 1130
1044 LET A = 0
1050 GOTO 1850
1100 REM ---- a press of W or of space, each on its own, is kept for 3 ticks (Q1); U strikes
1101 GOSUB 1430
1110 IF K(3) = 0 THEN 1112
1111 IF M(3) = 0 THEN 1114
1112 IF K(4) = 0 THEN 1116
1113 IF M(4) = 1 THEN 1116
1114 LET Q1 = 3
1115 LET O6 = 1
1116 IF K(6) = 0 THEN 1130
1118 IF M(6) = 1 THEN 1130
1120 IF A > 0 THEN 1130
1121 IF Q8 = 3 THEN 1800
1122 IF V6 = 0 THEN 1130
1123 LET A = 1
1124 LET A1 = 0
1125 LET V6 = 0
1130 REM ---- A and D (U1 the way held, F1 the way faced): the hero moves P9 a
1131 REM tick the way held this tick, on the blocks or in the air, and stops at
1132 REM once with neither. Not while hurt; for Q2 ticks after a kick off a wall
1133 REM it keeps the kick's speed away from the wall
1134 LET Z = 0
1136 IF A = 2 THEN 1146
1138 IF K(1) = 0 THEN 1142
1140 LET Z = Z - 1
1142 IF K(2) = 0 THEN 1146
1144 LET Z = Z + 1
1146 LET U1 = Z
1148 IF Z = 0 THEN 1152
1150 LET F1 = Z
1151 LET O6 = 1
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
1226 GOTO 1240
1228 IF U3 = 0 THEN 1240
1230 LET V = H6
1232 LET U2 = -U3 * H5
1234 LET F1 = -U3
1236 LET Q2 = 3
1238 LET Q1 = 0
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
1255 IF X <= 468 THEN 1259
1256 LET X = 468
1257 LET U2 = 0
1259 GOSUB 1420
1260 GOSUB 1460
1261 IF G = 2 THEN 1346
1262 REM ---- stand on the highest block top under the box (its feet, 12 either side, and its middle, 1910) at or below the feet
1264 LET Z4 = S8 + X - 12
1266 LET Z3 = Y
1268 GOSUB 1950
1270 LET P1 = Z
1272 LET Q6 = Z
1273 GOSUB 1911
1274 LET Z4 = S8 + X + 12
1276 LET Z3 = Y
1278 GOSUB 1950
1280 IF Z <= P1 THEN 1282
1281 LET P1 = Z
1282 IF G = 0 THEN 1300
1283 REM a top sunk 1.5 rows at most (a row falling, 3600) is ridden down (below world row -40, out of the world: 1400); lower, off an edge: falling, a jump still allowed for 2 ticks
1284 IF P1 < Y - 1.5 THEN 1287
1285 LET Y = P1
1286 GOTO 1290
1287 LET G = 0
1288 LET V = 0
1289 LET U5 = 2
1290 IF G = 0 THEN 1300
1291 IF Y < -40 THEN 1400
1292 REM standing: the run counts on while moving; a spot with blocks under both sides of the box, not falling (Z8 the row 1950 found), is kept to come back to (Q7, Q5)
1293 LET R = R + 1
1294 IF ABS(U2) > .5 THEN 1296
1295 LET R = 0
1296 IF Q6 <> Z THEN 1490
1297 IF Y7(Z8) > 0 THEN 1490
1298 GOSUB 1550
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
1320 IF Z2 < P1 THEN 1342
1322 IF Y > P1 THEN 1342
1323 IF F2 = 1 THEN 1900
1324 LET Y = P1
1326 LET V = 0
1327 LET Q2 = 0
1328 LET G = 1
1329 GOTO 1490
1330 REM going up: the head (row Y + 14) in a block at either side stops under it, as the oni (2180)
1331 IF F2 = 1 THEN 1490
1332 LET Z6 = Y + 14
1333 LET Z7 = Z6
1334 LET Z4 = S8 + X - 12
1335 GOSUB 1970
1336 IF Z = 1 THEN 1340
1337 LET Z4 = S8 + X + 12
1338 GOSUB 1970
1339 IF Z = 0 THEN 1490
1340 LET Y = D9 * INT(Z6 / D9) - 15
1341 LET V = 0
1342 IF Y >= -40 THEN 1490
1344 GOTO 1400
1345 REM ---- on rock Q4, which carries it (2553); off its ends it falls
1346 IF L5(Q4) <> 1 THEN 1352
1348 IF ABS(L1(Q4) - X) > 36 THEN 1352
1350 LET R = 0
1351 RETURN
1352 LET G = 0
1354 LET V = 0
1356 LET U5 = 2
1358 GOTO 1300
1360 REM ---- the hero's box against the blocks: a block beside it between the
1361 REM rows of its feet and head pushes it back out and stops it
1362 LET Z6 = Y + 1
1363 LET Z7 = Y + 14
1364 LET Z4 = S8 + X + 12
1365 GOSUB 1970
1366 IF Z = 0 THEN 1370
1367 LET X = 16 * INT(Z4 / 16) - S8 - 12.01
1368 GOTO 1375
1370 LET Z4 = S8 + X - 12
1371 GOSUB 1970
1372 IF Z = 0 THEN 1377
1374 LET X = 16 * INT(Z4 / 16) + 16 - S8 + 12.01
1375 LET U2 = 0
1376 LET Q2 = 0
1377 RETURN
1380 REM ---- the camera moves Z columns on: everything on screen Z back
1382 LET S8 = S8 + Z
1384 LET X = X - Z
1386 LET O1 = O1 - Z
1392 FOR I = 1 TO 4
1394 LET L1(I) = L1(I) - Z
1398 NEXT I
1399 RETURN
1400 REM ---- fallen out of the world: back on the floor last stood on
1401 REM (Q7, Q5, 1550), else on the nearest block top to it (1560);
1402 REM blinking and safe, the camera brought round to it (1700)
1403 LET Z4 = Q7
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
1430 REM ---- S pressed on the blocks: drop through them to the next top below
1431 REM under either side of the box, if there is one; a cell right under the
1432 REM one stood on (solid ground) does not count
1433 IF K(5) = 0 THEN 1449
1434 IF M(5) = 1 THEN 1449
1435 IF G <> 1 THEN 1449
1436 IF A = 2 THEN 1449
1437 LET Z3 = Y - 1
1438 LET Z4 = S8 + X - 12
1439 GOSUB 1950
1440 LET Z9 = Z
1441 LET Z4 = S8 + X + 12
1442 GOSUB 1950
1443 IF Z9 > Z THEN 1445
1444 LET Z9 = Z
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
1500 REM ---- the camera follows the hero (1380), keeping it in columns P0 to
1501 REM P0 + 40 but no further than the land's ends (S8 from 0 to S2), so the
1502 REM hero may come up to either edge of the screen. The levels go right,
1503 REM left, right: on a level kept as the M9th (1740), M0 1 on the odd ones,
1504 REM P0 goes to 316 (the hero 30% in from the right), else to 60, over 2
1505 REM seconds; with it the oni's place (O5) and where it runs on to (O4)
1506 LET M0 = M9 - 2 * INT(M9 / 2)
1507 LET O5 = 400 - 320 * M0
1508 LET O4 = 508 - 536 * M0
1509 LET Z = 60 + 256 * M0
1510 IF ABS(Z - P0) <= 256 / 48 THEN 1512
1511 LET Z = P0 + 256 / 48 * SGN(Z - P0)
1512 LET P0 = Z
1513 LET Z = 0
1514 IF X <= P0 + 40 THEN 1516
1515 LET Z = X - P0 - 40
1516 IF X >= P0 THEN 1518
1517 LET Z = X - P0
1518 IF S8 + Z <= S2 THEN 1521
1519 LET Z = S2 - S8
1521 IF S8 + Z >= 0 THEN 1523
1522 LET Z = -S8
1523 IF Z = 0 THEN 1525
1524 GOSUB 1380
1525 RETURN
1530 REM ---- the camera up and down: C1 (world row 0 is screen row C1 + 2)
1531 REM keeps the hero's feet (screen row C1 - Y + 1) on rows 60 to 110, C1
1532 REM from 123 (the ground on row 125) to 8 D6 + 10 (the land's top, world
1533 REM row 8 D6, on row 12). Then the goal reached ends the chase (W 2, E8 1)
1534 LET Z = INT(Y + .5)
1535 IF C1 - Z + 1 <= 110 THEN 1537
1536 LET C1 = Z + 109
1537 IF C1 - Z + 1 >= 60 THEN 1539
1538 LET C1 = Z + 59
1539 IF C1 >= 123 THEN 1541
1540 LET C1 = 123
1541 IF C1 <= D9 * D6 + 10 THEN 1543
1542 LET C1 = D9 * D6 + 10
1543 IF ABS(S8 + X - (G7 + G8) / 2) > (G8 - G7) / 2 + 12 THEN 1549
1544 IF Y < G9 - 4 THEN 1549
1545 IF Y > G9 + H0 THEN 1549
1546 LET W = 2
1547 LET Y9 = 36
1548 LET E8 = 1
1549 GOTO 1720
1550 REM ---- a floor stood on (both feet, not falling, not in an area falling: rows B7 down): kept to come back to (1740)
1551 IF Z8 < B7 THEN 1740
1552 RETURN
1560 REM ---- D4, D5: the middle of the cell column nearest to world column D1
1561 REM with a top to land on at most 16 rows over Q5 (the spot kept), in the land, not falling (Y7() of the row 1950 found, Z8) and not in an area falling (rows B7 down):
1562 REM 1950 found, Z8): its highest cell, D5 its top. Columns out from D1's, ahead first;
1563 REM else the spot it last stood on
1564 LET E6 = 0
1566 LET E7 = INT((E6 + 1) / 2)
1568 IF E6 - INT(E6 / 2) * 2 = 0 THEN 1572
1570 LET E7 = -E7
1572 LET Z4 = 16 * (INT(D1 / 16) - E7) + 8
1574 IF Z4 < 0 THEN 1584
1576 IF Z4 > 16 * W6 THEN 1584
1578 LET Z3 = Q5 + 16
1580 GOSUB 1950
1582 IF Z = -999 THEN 1586
1583 IF Y7(Z8) > 0 THEN 1586
1584 IF Z8 < B7 THEN 1594
1586 LET E6 = E6 + 1
1588 IF E6 <= 48 THEN 1566
1590 LET Z4 = Q7
1592 LET Z = Q5
1594 LET D4 = Z4
1595 LET D5 = Z
1596 RETURN
1600 REM ---- the blow (tick 2 of a strike): on the oni within reach (Q8 1,
1601 REM 2400), or on the log locked (Q8 2): struck away (L5 2, 2560) at 16
1602 REM columns a tick (a row 2.4) along the line from the hero's middle (7.5
1603 REM up) to the log's (4 up); the hero on it drops off
1604 IF Q8 = 2 THEN 1610
1605 IF Q8 <> 1 THEN 1690
1606 GOSUB 2400
1608 GOTO 1690
1610 IF L5(H9) <> 1 THEN 1690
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
1700 REM ---- the end of 1400: standing, blinking 36 ticks; the camera put with
1701 REM the hero in the middle of the screen (as far as the land's ends let
1702 REM it)
1703 LET G = 1
1704 LET H = 36
1705 LET Z = X - P0 - 20
1706 IF S8 + Z <= S2 THEN 1708
1707 LET Z = S2 - S8
1708 IF S8 + Z >= 0 THEN 1710
1709 LET Z = -S8
1710 GOSUB 1380
1711 RETURN
1720 REM ---- a sword picked up (V6 1, one at a time): the hero's middle within
1721 REM 16 columns and its feet within 12 rows of where it stands (V1(), V2(),
1722 REM the row under it as it falls, Y7); gone with that row. U strikes once with it
1723 FOR Z0 = 0 TO V5 - 1
1724 IF V6 = 1 THEN 1732
1725 IF V1(Z0) = -9999 THEN 1732
1726 IF ABS(S8 + X - V1(Z0)) > 16 THEN 1732
1727 LET Z8 = D6 - INT(V2(Z0) / D9 + .5)
1728 IF Y7(Z8) >= 200 THEN 1732
1729 IF ABS(Y - V2(Z0) + Y7(Z8)) > 12 THEN 1732
1730 LET V6 = 1
1731 LET V1(Z0) = -9999
1732 NEXT Z0
1733 RETURN
1740 REM ---- the floor last stood on (both feet, not falling) is kept to come back to after a fall (Q7, Q5); M9 the highest level stood on yet
1741 REM (how many areas' tops it stands at or above): the areas below it fall (3600), and the camera and the oni go by it
1745 LET Z0 = 0
1746 IF Z0 >= D8 THEN 1750
1747 IF Y < D9 * (D6 - V0(Z0)) THEN 1750
1748 LET Z0 = Z0 + 1
1749 GOTO 1746
1750 IF Z0 <= M9 THEN 1761
1752 LET M9 = Z0
1761 LET Q7 = S8 + X
1762 LET Q5 = Y
1769 RETURN
1800 REM ---- U with a dead tree locked (Q8 3, tree H7, 2670): the swing (A 3)
1801 REM round its knot (P3 its middle; P4 12 rows up its trunk, in columns: a
1802 REM row is 2.4), the rope (H8) as long as from there to the hero's middle,
1803 REM 24 at least (else straight under the knot). The hero's middle is M1, M2
1804 REM from the knot, M3, M4 its speed: 3 a tick along the rope's circle, on
1805 REM toward the knot's other side (the way it faces when right under it)
1806 LET A = 3
1807 LET A1 = 0
1808 LET P3 = I2(H7)
1809 LET P4 = (I3(H7) + 12) * 2.4
1810 LET M1 = S8 + X - P3
1811 LET M2 = (Y + 7.5) * 2.4 - P4
1812 LET H8 = SQR(M1 * M1 + M2 * M2)
1813 IF H8 >= 24 THEN 1817
1814 LET M1 = 0
1815 LET M2 = -24
1816 LET H8 = 24
1817 LET Z = -SGN(M1)
1818 IF Z <> 0 THEN 1820
1819 LET Z = F1
1820 LET M3 = -M2 / H8 * 3
1821 LET M4 = M1 / H8 * 3
1822 IF M3 * Z >= 0 THEN 1825
1823 LET M3 = -M3
1824 LET M4 = -M4
1825 LET F1 = Z
1826 LET Q8 = 0
1827 GOTO 1855
1850 REM ---- swinging (A 3): W, A, S, D or space pressed lets go (1880); else
1851 REM it moves on at its speed, falls .96 a tick (F7, a row 2.4), is put back
1852 REM on the rope's circle, its speed what it moved; through the blocks, not to be hurt (2850, 2903), facing the way it goes
1853 LET Z = K(1) * (1 - M(1)) + K(2) * (1 - M(2)) + K(3) * (1 - M(3)) + K(4) * (1 - M(4)) + K(5) * (1 - M(5))
1854 IF Z > 0 THEN 1880
1855 LET Z1 = M1 + M3
1856 LET Z2 = M2 + M4 - 2.4 * F7
1857 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1858 LET Z1 = Z1 * H8 / Z3
1859 LET Z2 = Z2 * H8 / Z3
1860 LET M3 = Z1 - M1
1861 LET M4 = Z2 - M2
1862 LET M1 = Z1
1863 LET M2 = Z2
1864 LET X = P3 + M1 - S8
1865 LET Y = (P4 + M2) / 2.4 - 7.5
1866 LET V = M4 / 2.4
1867 LET G = 0
1868 IF ABS(M3) < .1 THEN 1870
1869 LET F1 = SGN(M3)
1870 GOSUB 1500
1871 RETURN
1880 REM let go: off at the speed it had (U2 across, V up), not steered (Q2)
1881 REM till it lands or meets a wall, a second at most; in a block it passes
1882 REM through (F2) till clear
1883 LET A = 0
1884 LET U2 = M3
1885 LET V = M4 / 2.4
1886 LET G = 0
1887 LET Q2 = 24
1888 LET Q1 = 0
1889 LET U5 = 0
1890 LET Z9 = S8 + X
1891 LET Z3 = Y
1892 GOSUB 1930
1893 LET F2 = Z
1894 RETURN
1900 REM ---- passing through (F2) and come down to a top: not stood on while the box there would still hold a cell (inside a wall or a thick platform); it falls on to the next
1901 LET Z9 = S8 + X
1902 LET Z3 = P1
1903 GOSUB 1930
1904 IF Z = 0 THEN 1324
1905 GOTO 1342
1910 REM ---- the top under the middle of the box too (as the oni always had): on a top one cell wide the box stands anywhere over it, never on neither foot
1911 LET Z4 = S8 + X
1912 LET Z3 = Y
1913 GOSUB 1950
1914 IF Z <= P1 THEN 1916
1915 LET P1 = Z
1916 RETURN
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
1943 REM ---- Z = the top (world row) of the highest cell at world column Z4
1944 REM whose top is at or below row Z3 (half a row of slack), -999 if none.
1945 REM Row R (0 to D7) tops at world row 8(D6 - R), Y7(R) lower: rows from
1946 REM F6 down are falling (3600), each lower than the one above it
1947 REM 1970: Z = 1 if a cell at world column Z4 holds any of world rows Z6 to
1948 REM Z7 (Z6 the lower), else 0: rows above F6 where they are, then the
1949 REM falling ones (1950), Y7() lower
1950 LET Z5 = INT(Z4 / 16)
1955 LET Z5 = Z5 - INT(Z5 / 128) * 128 + 1
1956 LET Z = -999
1957 LET Z8 = D6 - INT((Z3 + .5) / D9)
1958 IF Z8 <= F6 THEN 1960
1959 LET Z8 = F6
1960 IF Z8 >= 0 THEN 1962
1961 LET Z8 = 0
1962 IF Z8 > D7 THEN 1969
1963 IF MID$(L$(Z8), Z5, 1) = "0" THEN 1967
1964 LET Z = D9 * (D6 - Z8) - Y7(Z8)
1965 IF Z <= Z3 + .5 THEN 1969
1966 LET Z = -999
1967 LET Z8 = Z8 + 1
1968 GOTO 1962
1969 RETURN
1970 LET Z5 = INT(Z4 / 16)
1974 LET Z5 = Z5 - INT(Z5 / 128) * 128 + 1
1975 LET Z = 0
1976 LET Z8 = D6 - 1 - INT(Z7 / D9)
1977 LET Z1 = D6 - 1 - INT(Z6 / D9)
1978 IF Z8 >= 0 THEN 1980
1979 LET Z8 = 0
1980 IF Z1 < F6 THEN 1982
1981 LET Z1 = F6 - 1
1982 IF Z8 > Z1 THEN 1987
1983 IF MID$(L$(Z8), Z5, 1) = "0" THEN 1986
1984 LET Z = 1
1985 RETURN
1986 LET Z8 = Z8 + 1
1987 IF Z8 <= Z1 THEN 1983
1988 LET Z8 = F6
1989 IF Z8 > D7 THEN 1999
1990 LET Z1 = D9 * (D6 - 1 - Z8) - Y7(Z8)
1991 IF Z1 + 7 < Z6 THEN 1999
1992 IF Z1 > Z7 THEN 1996
1993 IF MID$(L$(Z8), Z5, 1) = "0" THEN 1996
1994 LET Z = 1
1995 RETURN
1996 LET Z8 = Z8 + 1
1997 GOTO 1989
1999 RETURN
2000 REM ---- the oni keeps to its place O5 on the right of the screen (O1 its column, O2 its row,
2001 REM O3 its facing): it runs there as the hero runs (2100), as fast, back after leaps.
2002 REM Once the hero has moved (O6 1) it runs on past O5 toward
2003 REM O4, off the screen's right edge and hidden.
2004 REM Every O9 ticks it stops to lift a rock (O8 ticks, thrown with 3 to go) or leaps in to
2005 REM swing its club (2300); cut, it is gone until the hero comes to new land. N7 1 once its
2006 REM lives are gone: then it stands still until the hero reaches it
2007 LET E = E + 1
2008 IF N7 > 0 THEN 2080
2009 LET V3 = V3 - SGN(V3)
2010 IF K1 > 0 THEN 2300
2011 LET R9 = O5
2012 LET R0 = P9
2013 LET Q9 = 1
2014 IF O6 = 0 THEN 2018
2015 LET R9 = O4
2016 IF S8 + R9 <= G1 THEN 2018
2017 LET R9 = G1 - S8
2018 GOSUB 3250
2019 GOSUB 2100
2020 IF O8 = 0 THEN 2030
2022 LET O8 = O8 - 1
2024 IF O8 <> 3 THEN 2028
2026 GOSUB 2600
2028 RETURN
2030 LET O9 = O9 - 1
2032 IF O9 > 0 THEN 2028
2033 IF R2 = 0 THEN 2028
2034 REM time for an act, once on the ground: a leap in (1 in 3, from 120 or
2035 REM more ahead), else a rock
2036 LET O9 = 36 + INT(RND * 48)
2037 IF M8 = 1 THEN 2050
2038 IF O1 - X - 999 * M0 < 120 THEN 2050
2040 IF RND >= .35 THEN 2050
2042 LET K1 = 1
2044 LET K2 = 0
2046 LET O3 = -1
2048 RETURN
2050 LET O8 = 12
2052 RETURN
2080 REM beaten: it stands where the last blow left it (the camera moves it
2081 REM back); reached by the hero, the chase is won
2082 LET R9 = O1
2083 LET Q9 = 0
2084 GOSUB 2100
2086 IF ABS(O1 - X) > 40 THEN 2098
2088 LET W = 2
2090 LET Y9 = 36
2098 RETURN
2100 REM ---- the oni runs by the hero's rules (its box, fall, jump, slide
2101 REM down a wall and kick off it), steered as coparkour's bot steers, with
2102 REM the way to go and the jump only: toward column R9 on the screen, R0 a
2103 REM tick at most; Q9 1 lets it jump (2200 on the blocks, 2260 in the
2104 REM air). R1 its speed up, R2 1 on the blocks, R3 the side a wall is on
2105 REM (2280), R4 the way it heads; for R5 ticks after a kick it keeps the
2106 REM kick's speed R6; R7 1 climbing (kicking off walls toward K3 until it
2107 REM stands); R8 ticks before it may kick again; N0 1: it stops over world
2108 REM column Q0 (where it means to land), 2 over a hole: runs on past it (2492); N5 1 a jump this tick
2110 LET R4 = 0
2111 LET Z9 = R9 - O1
2112 IF ABS(Z9) <= 2 THEN 2116
2113 LET R4 = SGN(Z9)
2114 IF ABS(Z9) <= R0 THEN 2116
2115 LET Z9 = R4 * R0
2116 IF R8 = 0 THEN 2118
2117 LET R8 = R8 - 1
2118 IF R2 = 0 THEN 2124
2119 LET R7 = 0
2120 LET N0 = 0
2121 IF Q9 = 0 THEN 2130
2122 GOSUB 3170
2123 GOTO 2130
2124 IF Q9 = 0 THEN 2130
2125 GOSUB 2260
2130 IF R5 = 0 THEN 2134
2131 LET R5 = R5 - 1
2132 LET Z9 = R6
2133 GOTO 2140
2134 IF N0 <> 1 THEN 2140
2136 IF (S8 + O1 - Q0) * SGN(Z9) < 0 THEN 2140
2137 LET Z9 = 0
2140 IF N5 = 0 THEN 2146
2141 LET N5 = 0
2142 LET R1 = J7 - J5
2143 LET R2 = 0
2144 LET J5 = 0
2145 GOSUB 3160
2146 LET O1 = O1 + Z9
2147 GOSUB 2244
2148 GOSUB 2280
2149 REM the highest block top under its box (either side or the middle), at
2150 REM or below its feet: stood on (ridden down 1.5 a tick at most, a row falling), or come down on
2151 LET Z2 = -999
2152 LET Z3 = O2
2153 FOR K0 = -12 TO 12 STEP 12
2154 LET Z4 = S8 + O1 + K0
2155 GOSUB 1950
2156 IF Z <= Z2 THEN 2158
2157 LET Z2 = Z
2158 NEXT K0
2159 IF R2 = 0 THEN 2163
2160 IF Z2 >= O2 - 1.5 THEN 2192
2161 LET R2 = 0
2162 LET R1 = 0
2163 LET R1 = R1 - F7
2164 IF R3 = 0 THEN 2168
2165 IF R4 <> R3 THEN 2168
2166 IF R1 >= -H4 THEN 2168
2167 LET R1 = -H4
2168 IF R1 >= -6 THEN 2170
2169 LET R1 = -6
2170 LET Z3 = O2
2171 LET O2 = O2 + R1
2172 IF R1 > 0 THEN 2180
2173 IF Z3 < Z2 THEN 2194
2174 IF O2 > Z2 THEN 2194
2175 LET O2 = Z2
2176 LET R1 = 0
2177 LET R2 = 1
2178 GOTO 3165
2180 REM going up: the head (row O2 + 14) in a block stops under it
2181 LET Z6 = O2 + 14
2182 LET Z7 = Z6
2183 LET Z4 = S8 + O1 - 12
2184 GOSUB 1970
2185 IF Z = 1 THEN 2188
2186 LET Z4 = S8 + O1 + 12
2187 GOSUB 1970
2188 IF Z = 0 THEN 2198
2189 LET O2 = D9 * INT(Z6 / D9) - 15
2190 LET R1 = 0
2191 GOTO 3150
2192 LET O2 = Z2
2193 GOTO 2194
2194 IF O2 >= -40 THEN 2198
2195 REM below world row -40 (fallen, or ridden down): back from the sky (2730)
2197 GOSUB 2730
2198 RETURN
2200 REM ---- on the blocks, heading R4, as fast as it can: a block ahead (within
2201 REM 8 columns of the box) between its feet and head: a jump, over it or onto
2202 REM it. Within 4 of an edge: a log gap (3200) it leaps over; else a drop to blocks below is walked off, running
2203 REM on as it falls (2488); over a hole it jumps to the farthest top it can
2204 REM reach in the next 7 cell columns (2800), passing what lies between, to
2205 REM come down past its near end (Q0) and run on; none, but a wall: it jumps
2206 REM at the wall to climb it (K3); neither: it waits at the edge
2207 IF R4 = 0 THEN 2239
2208 LET Z6 = O2 + 1
2209 LET Z7 = O2 + 14
2210 LET Z4 = S8 + O1 + R4 * 20
2211 GOSUB 1970
2212 IF Z = 0 THEN 2215
2213 LET N5 = 1
2214 RETURN
2215 LET Z4 = S8 + O1 + R4 * 4
2216 LET Z3 = O2
2217 GOSUB 1950
2218 IF Z >= O2 - .5 THEN 2239
2219 LET T0 = Z
2220 GOSUB 3200
2221 IF T1 = -9999 THEN 3100
2222 LET Q0 = T1
2223 LET N0 = 2
2224 LET K3 = R4
2225 LET R5 = INT(T2)
2226 LET R6 = (T1 - S8 - O1) / T2
2227 GOTO 2241
2229 IF T0 > -999 THEN 2488
2230 GOSUB 2800
2231 IF T1 = -9999 THEN 2236
2232 LET Q0 = T1
2233 LET N0 = 2
2234 LET K3 = R4
2235 GOTO 2241
2236 IF R7 = 0 THEN 2238
2237 GOTO 2240
2238 LET Z9 = 0
2239 RETURN
2240 LET K3 = R4
2241 LET N5 = 1
2242 RETURN
2244 REM ---- the oni's box against the blocks (as 1360 for the hero)
2245 LET Z6 = O2 + 1
2246 LET Z7 = O2 + 14
2247 LET Z4 = S8 + O1 + 12
2248 GOSUB 1970
2249 IF Z = 0 THEN 2252
2250 LET O1 = 16 * INT(Z4 / 16) - S8 - 12.01
2251 RETURN
2252 LET Z4 = S8 + O1 - 12
2253 GOSUB 1970
2254 IF Z = 0 THEN 2256
2255 LET O1 = 16 * INT(Z4 / 16) + 16 - S8 + 12.01
2256 RETURN
2260 REM ---- in the air: a jump meant to come down over Q0 heads there (2492);
2261 REM on a wall it heads into (any, climbing), once slow, it kicks off (2440)
2262 IF R7 + 1 - SGN(N0) <> 0 THEN 2264
2263 GOSUB 2492
2264 IF R3 = 0 THEN 2276
2265 IF R7 = 1 THEN 2267
2266 IF R3 <> R4 THEN 2276
2267 IF R8 > 0 THEN 2276
2268 IF R1 > .5 THEN 2276
2269 LET R7 = 1
2270 LET R1 = H6
2271 LET R6 = -R3 * H5
2272 LET R5 = 3
2273 LET R8 = 8
2274 GOSUB 2440
2276 IF R7 = 0 THEN 2279
2277 LET R4 = K3
2278 LET Z9 = K3 * R0
2279 RETURN
2280 REM ---- R3: 1 if a block is within 3 columns right of the oni's box
2281 REM (between the rows 2 above its feet and 1 below its head), -1 if
2282 REM left, else 0 (as 1460 for the hero)
2283 LET R3 = 0
2284 LET Z6 = O2 + 2
2285 LET Z7 = O2 + 13
2286 LET Z4 = S8 + O1 + 15
2287 GOSUB 1970
2288 IF Z = 0 THEN 2291
2289 LET R3 = 1
2290 RETURN
2291 LET Z4 = S8 + O1 - 15
2292 GOSUB 1970
2293 IF Z = 0 THEN 2296
2294 LET R3 = -1
2296 RETURN
2300 REM ---- the leap: K1 1 the oni leaps in, one jump (5 up) that comes
2301 REM down on Q0 (2464: J0 past 40 beyond the hero's right side), and swings
2302 REM at once; 2 swings where it stands, the club coming down on tick 10 of
2303 REM 18; 3 knocked back a little by a blow (2400, 2356); 4 runs back to
2304 REM its place (48 ticks at most); 5 runs back fast after a blow. K2 counts the ticks; K4 0
2310 LET K2 = K2 + 1
2312 LET K4 = 0
2313 LET Q9 = 0
2314 ON K1 GOTO 2320, 2340, 2356, 2382, 2392
2320 IF K2 > 1 THEN 2323
2321 GOSUB 2464
2322 IF K1 = 0 THEN 2331
2323 LET R9 = O1
2326 GOSUB 2100
2327 IF R2 = 0 THEN 2331
2328 LET K1 = 2
2329 LET K2 = 0
2331 RETURN
2340 LET R9 = O1
2341 GOSUB 2100
2342 IF K2 <> 10 THEN 2346
2344 GOSUB 2900
2346 IF K2 < 18 THEN 2398
2348 LET K1 = 4
2350 LET K2 = 0
2352 LET O3 = 1
2354 RETURN
2356 LET R9 = O1
2358 GOSUB 2100
2360 IF R2 = 0 THEN 2398
2362 LET K1 = 5 * SGN(N6)
2363 LET K2 = 0
2364 IF N6 > 0 THEN 2398
2365 LET N7 = 1
2366 RETURN
2367 REM ---- the leap to Q0: Z2 ticks up 5 and falling as 2100 falls, to the top Z there; R6 across a tick for R5 ticks
2368 LET Z1 = 5
2369 LET Z3 = O2
2370 LET Z2 = 0
2371 LET Z1 = Z1 - F7
2372 IF Z1 >= -6 THEN 2374
2373 LET Z1 = -6
2374 LET Z3 = Z3 + Z1
2375 LET Z2 = Z2 + 1
2376 IF Z1 > 0 THEN 2371
2377 IF Z3 > Z THEN 2371
2378 LET R5 = Z2
2379 LET R6 = (Q0 - S8 - O1) / Z2
2380 RETURN
2382 LET R9 = O5
2383 LET R0 = 6
2384 LET Q9 = 1
2385 GOSUB 2100
2386 IF K2 >= 48 THEN 2389
2387 IF R2 = 0 THEN 2398
2388 IF ABS(O1 - O5) > 4 THEN 2398
2389 LET R7 = 0
2390 LET K1 = 0
2391 RETURN
2392 LET R9 = O5
2393 LET R0 = 3.2 * P9
2394 LET Q9 = 1
2395 GOSUB 2100
2396 IF ABS(O1 - O5) > 2 THEN 2398
2397 LET K1 = 0
2398 RETURN
2400 REM ---- a blow lands on the oni, whatever it does, unless it is blinking:
2401 REM it loses a life and is knocked back a little (K1 3): a low hop (3 up)
2402 REM 3 columns a tick away from the hero for 8 ticks; blinking 48 ticks
2403 REM (V3), not to be hit. Landed, it runs back to its place at 4 times its
2404 REM speed across (K1 5, 2392) and runs on as before once there; with no
2405 REM lives left it stands still (N7 1, 2356)
2407 IF V3 > 0 THEN 2424
2408 LET N6 = N6 - 1
2409 LET K1 = 3
2410 LET K2 = 0
2411 LET O8 = 0
2412 LET V3 = 48
2413 LET O3 = 1
2414 LET R6 = 3 * SGN(O1 - X + .5)
2415 LET R5 = 8
2416 LET R1 = 3
2417 LET R2 = 0
2418 LET N0 = 0
2419 LET R7 = 0
2424 RETURN
2425 REM ---- Q0: the middle of the cell column nearest world column Z9 with a
2426 REM top, 8 cells either way (0, +1, -1, ...); Z its top, -999 when none
2428 LET Z2 = INT(Z9 / 16)
2429 LET Q0 = 16 * Z2 + 8
2430 FOR K0 = 0 TO 16
2431 LET Z4 = 16 * (Z2 + INT((K0 + 1) / 2) * (2 * (K0 - 2 * INT(K0 / 2)) - 1)) + 8
2432 LET Z3 = 999
2433 GOSUB 1950
2434 IF Z = -999 THEN 2437
2435 LET Q0 = Z4
2436 LET K0 = 16
2437 NEXT K0
2439 RETURN
2440 REM ---- where to after a kick off the wall on side R3: toward a wall on
2441 REM the other side within 5 cells, reaching above its head (2 walls),
2442 REM else back to the same one (K3), to come down over that wall (Q0)
2443 LET K3 = R3
2444 LET Q0 = 16 * INT((S8 + O1 + 15 * R3) / 16) + 8
2445 LET N0 = 1
2446 LET Z6 = O2 + 16
2447 LET Z7 = O2 + 40
2448 FOR K0 = 1 TO 5
2449 LET Z4 = S8 + O1 - R3 * 16 * K0
2450 GOSUB 1970
2451 IF Z = 0 THEN 2455
2452 LET K3 = -R3
2453 LET Q0 = 16 * INT(Z4 / 16) + 8
2454 LET K0 = 5
2455 NEXT K0
2456 RETURN
2457 REM ---- heading for Q0, where it means to come down, R0 a tick at most
2458 LET Z = Q0 - S8 - O1
2459 LET R4 = SGN(Z)
2460 LET Z9 = Z
2461 IF ABS(Z) <= R0 THEN 2463
2462 LET Z9 = R4 * R0
2463 RETURN
2464 REM ---- the leap's landing, fixed at take-off: Z9, J0 (how far the hero can run in the leap, 3180) past 40 beyond the hero's right side (X + 52);
2465 REM if its cell column has no top 20 rows up at most, the nearest middle of one that has, 6 cells either way. Q0 there, and the jump down there (2368). None: a rock
2466 LET N0 = 0
2467 LET Z9 = S8 + X + 52 + J0
2468 LET Z2 = INT(Z9 / 16)
2469 FOR K0 = 0 TO 12
2470 LET Z4 = 16 * (Z2 + INT((K0 + 1) / 2) * (2 * (K0 - 2 * INT(K0 / 2)) - 1)) + 8
2471 LET Z3 = O2 + 20
2472 GOSUB 1950
2473 IF Z = -999 THEN 2477
2474 LET Q0 = Z4 + (Z9 - Z4) * (1 - SGN(K0))
2475 LET N0 = 1
2476 LET K0 = 12
2477 NEXT K0
2478 IF N0 = 1 THEN 2483
2479 LET K1 = 0
2480 LET O8 = 12
2481 LET O3 = 1
2482 RETURN
2483 GOSUB 2368
2484 LET R1 = 5
2485 LET R2 = 0
2486 LET N0 = 0
2487 RETURN
2488 LET Q0 = 16 * INT(Z4 / 16) + 8 + 6 * R4
2489 LET N0 = 2
2490 LET K3 = R4
2491 RETURN
2492 REM ---- in the air, a jump meant for Q0: N0 1 heads there (2458); N0 2 (over a hole, K3 the way) too until past it, then runs on as 2110 steers, unless no top is ahead
2493 IF N0 = 1 THEN 2458
2494 IF (Q0 - S8 - O1) * K3 > 0 THEN 2458
2495 LET Z4 = S8 + O1 + R4 * 16
2496 LET Z3 = O2
2497 GOSUB 1950
2498 LET Z9 = Z9 * SGN(Z + 999)
2499 RETURN
2500 REM ---- the rocks: bricks 3 cells wide and 1 high (48 columns by 8
2501 REM rows). L5 0 none, 1 bouncing. L1 the middle of its bottom (on
2502 REM screen), L2 the row under it (its top is 8 above), L3 and L4 its
2503 REM speed; it bounces 24 rows high off the top of a block under its left
2504 REM end, middle or right end, and is lost against a block's side. The
2505 REM rock the hero stands on (Q4) carries it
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
2532 GOTO 2536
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
2550 GOSUB 2850
2552 GOTO 2590
2553 LET X = X + L3(I)
2554 LET Y = L2(I) + 8
2555 IF X >= 12 THEN 2558
2556 LET X = 12
2558 GOTO 2590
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
2578 IF ABS(L2(I) - C1 + 83) > 120 THEN 2582
2580 GOTO 2590
2582 LET L5(I) = 0
2584 GOTO 2590
2590 NEXT I
2592 RETURN
2600 REM ---- a rock leaves the oni's hands above its head, back at the hero:
2601 REM there in about 80 ticks, 1 column a tick at least. By a log gap (M8
2602 REM 1) it is lobbed (J9 up) to come down on the near side, 24 short of it
2603 LET Z2 = 0
2604 FOR Z1 = 4 TO 1 STEP -1
2606 IF L5(Z1) <> 0 THEN 2610
2608 LET Z2 = Z1
2610 NEXT Z1
2612 IF Z2 = 0 THEN 2640
2614 LET L1(Z2) = O1
2616 LET L2(Z2) = O2 + 13
2618 LET Z1 = ABS(O1 - X) / 80
2620 IF Z1 >= 1 THEN 2624
2622 LET Z1 = 1
2624 LET L3(Z2) = -Z1 * SGN(O1 - X + .01)
2626 LET L4(Z2) = 2
2628 LET L5(Z2) = 1
2629 IF M8 = 0 THEN 2640
2630 LET Z = O2 + 13 - M7
2631 IF Z >= -20 THEN 2633
2632 LET Z = -20
2633 LET Z = (J9 + SQR(J9 * J9 + 4 * F8 / 2 * Z)) / F8
2634 LET L3(Z2) = (M5 - 24 * U6 - S8 - O1) / Z
2635 LET L4(Z2) = J9
2640 RETURN
2650 REM ---- a log struck back meets the oni: it loses a life, stops what it
2651 REM does (K1 0) and blinks 48 ticks, not to be hit; with no lives left it
2652 REM stands still (N7 1)
2653 LET N6 = N6 - 1
2654 LET K1 = 0
2655 LET K2 = 0
2656 LET O8 = 0
2657 LET R5 = 0
2658 LET V3 = 48
2659 LET O3 = 1
2660 IF N6 > 0 THEN 2662
2661 LET N7 = 1
2662 RETURN
2670 REM ---- the dead tree to swing on (Q8 3, H7 the tree): the nearest one
2671 REM (columns and rows added, its knot to the hero's middle) whose knot (12
2672 REM rows up its trunk) is within 112 columns and 4 to 64 rows above the
2673 REM hero's middle, if nearer than what is locked (E4)
2674 FOR Z0 = 0 TO I0 - 1
2675 IF I2(Z0) = -9999 THEN 2686
2676 LET Z1 = I2(Z0) - S8 - X
2677 LET Z2 = I3(Z0) + 12 - Y - 7.5
2678 IF ABS(Z1) > 112 THEN 2686
2679 IF Z2 < 4 THEN 2686
2680 IF Z2 > 64 THEN 2686
2681 LET Z3 = ABS(Z1) + Z2
2682 IF Z3 >= E4 THEN 2686
2683 LET E4 = Z3
2684 LET Q8 = 3
2685 LET H7 = Z0
2686 NEXT Z0
2687 RETURN
2700 REM ---- H9 the nearest bouncing log (2762, its arrow always shown); then
2701 REM the lock (Q8) on the nearest (columns and rows added, E4) of what U
2702 REM would act on, none while swinging: with a sword (V6 1), 1 the oni within 48 columns and 32
2703 REM rows whatever it does, unless it blinks (U strikes it, 2400); 2 log H9
2704 REM within as much (U strikes it back, 1610); 3 a dead tree (U swings, 2670)
2708 LET Q8 = 0
2709 GOSUB 2762
2710 IF A = 3 THEN 2729
2711 LET E4 = 9999
2712 IF V6 = 0 THEN 2728
2713 IF N7 > 0 THEN 2719
2714 IF V3 > 0 THEN 2719
2715 IF ABS(O2 - Y) > 32 THEN 2719
2716 IF ABS(O1 - X) > 48 THEN 2719
2717 LET Q8 = 1
2718 LET E4 = ABS(O1 - X) + ABS(O2 - Y)
2719 IF H9 = 0 THEN 2728
2720 IF ABS(L1(H9) - X) > 48 THEN 2728
2721 IF ABS(L2(H9) - 3.5 - Y) > 32 THEN 2728
2722 IF Z9 >= E4 THEN 2728
2723 LET Q8 = 2
2724 LET E4 = Z9
2728 GOSUB 2670
2729 RETURN
2730 REM ---- the oni drops back from the top of the screen over the cell
2731 REM column nearest its place with a top (2425, Q0), blinking 48 ticks
2732 REM (V3), after a fall out of the world. With no lives left (N7 1) it
2733 REM stands still where it comes down
2734 IF N6 > 0 THEN 2738
2735 LET N7 = 1
2738 LET K1 = 0
2739 LET Z9 = S8 + O5
2740 GOSUB 2425
2750 LET O1 = Q0 - S8
2751 LET O2 = C1 - 27
2752 LET R1 = 0
2753 LET R2 = 0
2754 LET R5 = 0
2755 LET R7 = 0
2756 LET N0 = 1
2757 LET V3 = 48
2758 LET O3 = 1
2760 LET O8 = 0
2761 RETURN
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
2800 REM ---- over a hole, heading R4: T1 where to come down (6 past the near
2801 REM end of a cell column) for the farthest top in the next 7 it can jump to:
2802 REM 36 rows up at most, with room above, and its near end within reach of
2803 REM the box's front (12 past its middle, 4 to spare) in the time it takes to
2804 REM come down to it (T2 ticks: up at J7, less .4 a tick, falling 6 at most) at
2805 REM .95 of R0; none in reach: the nearest top (E3), -9999 none. A top with no
2806 REM room above is a wall: none past it is tried; R7 1 if no top before it
2807 LET T1 = -9999
2808 LET E3 = -9999
2809 LET Z2 = INT((S8 + O1 + R4 * 4) / 16)
2810 FOR K0 = 1 TO 7
2811 LET Z4 = 16 * (Z2 + K0 * R4) + 8
2812 LET Z3 = O2 + 36
2813 GOSUB 1950
2814 IF Z = -999 THEN 2826
2815 LET T3 = Z - O2
2816 LET Z6 = Z + 1
2817 LET Z7 = Z + 14
2818 GOSUB 1970
2819 IF Z = 1 THEN 2834
2820 IF E3 > -9999 THEN 2822
2821 LET E3 = Z4 + 6 * R4
2822 LET T2 = J7 / .2 - T3 / 6
2823 IF T3 < 0 THEN 2825
2824 LET T2 = (J7 + SQR(J7 * J7 - .8 * T3)) / .4
2825 IF ABS(Z4 - 8 * R4 - S8 - O1) - 8 <= .95 * R0 * T2 THEN 2830
2826 NEXT K0
2827 IF T1 > -9999 THEN 2829
2828 LET T1 = E3
2829 RETURN
2830 LET T1 = Z4 + 6 * R4
2831 GOTO 2826
2834 IF E3 > -9999 THEN 2836
2835 LET R7 = 1
2836 LET K0 = 7
2837 GOTO 2826
2850 REM ---- bouncing rock I meets the hero's box. Landed on from above (the
2851 REM hero's feet, E2 before it moved, not below the rock's top, E1 + 8
2852 REM before it moved, and overlapping by 5 columns or more) it is stood on.
2853 REM Come down on the hero from above (its bottom, E1, not below the top of
2854 REM the hero's head, E2 + 14, before) it hurts, unless the hero is safe.
2855 REM Anything else, from the side or below, only pushes the hero out to the
2856 IF A = 3 THEN 2898
2857 IF L5(I) <> 1 THEN 2898
2858 IF ABS(L1(I) - X) > 36 THEN 2898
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
2889 LET X = Z
2891 IF X >= 12 THEN 2898
2892 LET X = 12
2898 RETURN
2900 REM ---- the club comes down: it hits the hero ahead of the oni (up to 40
2901 REM columns, the hero's box half 12 more) unless it is 12 rows up or more
2902 IF H > 0 THEN 2928
2903 IF A = 3 THEN 2928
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
2968 LET X = X - 24
2969 LET U2 = 0
2972 LET V = 3
2974 LET G = 0
2980 RETURN
2990 REM ---- no rocks
2992 FOR I = 1 TO 4
2994 LET L5(I) = 0
2995 NEXT I
2998 RETURN
3000 REM ---- the land as drawn (img/level.png, packed at 9800): W6 cell
3001 REM columns (world columns 0 to 16 W6 - 1; the camera's S8 goes to S2, the
3002 REM oni to G1), rows 0 (the top) to D7, row D6 (the last but one) topping
3003 REM at world row 0; D8 areas that fall (3600), V0() the top row of each,
3004 REM the lowest first; the start (S0, S1: the world column of its middle,
3005 REM the row stood on), the goal (world columns G7 to G8, standing on row
3006 REM G9, H0 rows high), I0 dead trees (I2() the middle, I3() the row stood
3007 REM on, T4() the cell row under it; -9999 none), V5 swords (V1() the
3008 REM middle, V2() the row stood on). L$(r) is row r of cells (its top on
3009 REM world row 8(D6 - r)), 128 columns, cell column K at character K mod
3010 REM 128 + 1: 0 no cell, 1 a cell, 2 one with none above, 3 none below, 4
3011 REM neither. F6 the first row falling (D7 + 1 none), Y7() how far down
3012 REM each row is (3600)
3013 RESTORE 9800
3014 READ W6, D7, D8
3015 FOR I = 0 TO D8 - 1
3016 READ V0(I)
3017 NEXT I
3018 READ S0, S1, G7, G8, G9, H0, I0
3019 FOR I = 0 TO 31
3020 LET I2(I) = -9999
3021 IF I >= I0 THEN 3023
3022 READ I2(I), I3(I), T4(I)
3023 NEXT I
3024 READ V5
3025 FOR I = 0 TO V5 - 1
3026 READ V1(I), V2(I)
3027 NEXT I
3028 FOR I = 0 TO D7
3029 READ Z$
3030 LET L$(I) = Z$ + MID$(E0$, W6 + 1)
3031 LET Y7(I) = 0
3032 NEXT I
3033 FOR I = 0 TO D7
3034 READ Z$, T$
3035 LET H$(I) = Z$ + MID$(E0$, W6 + 1)
3036 LET J$(I) = T$ + MID$(E0$, W6 + 1)
3037 NEXT I
3038 LET S2 = 16 * W6 - 480
3039 LET G1 = 16 * W6 - 40
3040 LET D6 = D7 - 1
3041 LET F6 = D7 + 1
3042 LET F3 = D7
3043 LET E9 = 0
3044 LET F5 = 0
3045 LET B7 = D7 + 1
3046 FOR I = 0 TO D7
3047 LET X3(I) = 0
3048 NEXT I
3049 LET X4 = 0
3050 LET X5 = 0
3051 LET X6 = 2
3052 RETURN
3100 REM ---- a tree gap: a dead tree (its middle in the next 12 cell columns, its foot within 80 rows of the oni's), which the oni cannot swing on: it leaps at a fixed speed (as a log gap, 2222, but throws no logs)
3101 REM to the first top in those columns within 40 rows of its feet, with room above (T1, T2 as 3200); the jump as high as the cells over the way between let it (J6 up, at most its own; J5 less than J7); none: on as before (2229)
3102 LET T1 = -9999
3103 FOR K0 = 0 TO I0 - 1
3104 LET Z = (I2(K0) - S8 - O1) * R4
3105 IF Z <= 0 THEN 3109
3106 IF Z >= 192 THEN 3109
3107 IF ABS(I3(K0) - O2) > 80 THEN 3109
3108 LET T1 = 0
3109 NEXT K0
3110 IF T1 = -9999 THEN 2229
3111 LET T1 = -9999
3112 LET Z2 = INT((S8 + O1 + R4 * 4) / 16)
3113 FOR K0 = 1 TO 12
3114 LET Z4 = 16 * (Z2 + K0 * R4) + 8
3115 LET Z3 = O2 + 40
3116 GOSUB 1950
3117 IF Z < O2 - 40 THEN 3126
3118 LET T3 = Z - O2
3119 LET Z6 = Z + 1
3120 LET Z7 = Z + 14
3121 GOSUB 1970
3122 IF Z = 1 THEN 3126
3123 LET T1 = Z4 + 6 * R4
3124 LET T5 = K0
3125 LET K0 = 12
3126 NEXT K0
3127 IF T1 = -9999 THEN 2229
3128 REM the highest its head may go over the way (J6 rows over its feet), 8 less a try, no lower than 4 over where it lands
3129 LET J6 = J7 * J7 / .8
3130 LET Z6 = O2 + 16
3131 LET Z7 = O2 + J6 + 14
3132 LET Z = 0
3133 FOR K0 = 1 TO T5 - 1
3134 LET Z4 = 16 * (Z2 + K0 * R4) + 8
3135 GOSUB 1970
3136 IF Z = 0 THEN 3138
3137 LET K0 = 99
3138 NEXT K0
3139 IF Z = 0 THEN 3144
3140 IF J6 - 8 < T3 + 4 THEN 3144
3141 IF J6 - 8 < 4 THEN 3144
3142 LET J6 = J6 - 8
3143 GOTO 3131
3144 LET J5 = J7 - SQR(.8 * J6)
3145 LET T2 = (J7 - J5 + SQR((J7 - J5) ^ 2 - .8 * T3)) / .4
3146 GOTO 2222
3150 REM ---- its head knocked (2189): no climbing nor kicking off a wall till it stands (R8, cleared on landing, 3165), so it comes down where it was heading; W9 counts the knocks from the take-off (3170)
3151 LET R7 = 0
3152 LET R8 = 999
3153 LET W9 = W9 + 1
3154 RETURN
3160 REM ---- a jump from the blocks: where it took off (W7, W8)
3161 LET W7 = S8 + O1
3162 LET W8 = O2
3163 RETURN
3165 LET R8 = 0
3166 RETURN
3167 REM ---- on the blocks, before 2200: its head knocked twice (W9) jumping from about where it stands (16 columns of the take-off W7, the same row W8),
3170 REM it stands there and takes no jump, not to knock it over and over; moved off it, the knocks are counted afresh
3171 IF W9 = 0 THEN 2200
3172 IF ABS(S8 + O1 - W7) > 16 THEN 3177
3173 IF ABS(O2 - W8) > 1 THEN 3177
3174 IF W9 < 2 THEN 2200
3175 LET Z9 = 0
3176 RETURN
3177 LET W9 = 0
3178 GOTO 2200
3180 REM ---- J0: how far the hero can run (P9 a tick) while the oni's leap is
3181 REM in the air, ground to ground at one height: the leap's ticks (5 up,
3182 REM falling as 2100 falls: 24) but the first, when the hero has already
3183 REM moved as it is aimed, times P9: 73.6. Worked out once (2464)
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
3200 REM ---- a log gap: within 4 of an edge, the first top in the next 12 cell
3201 REM columns within 16 rows of the oni's feet, with room above, is out of
3202 REM its jump's reach (as 2800 works it out): T1 where to come down (as
3203 REM (-9999: none). M8 1: the gap, the way U6, from world column M5 (the
3204 REM near end) to M6 (the far end), its top M7; past it the oni waits and
3205 REM past it the oni waits and throws logs back over it till the hero is
3206 REM over too (3240, 2600)
3207 LET T1 = -9999
3208 LET Z2 = INT((S8 + O1 + R4 * 4) / 16)
3209 FOR K0 = 1 TO 12
3210 LET Z4 = 16 * (Z2 + K0 * R4) + 8
3211 LET Z3 = O2 + 16
3212 GOSUB 1950
3213 IF Z < O2 - 16 THEN 3223
3214 LET T3 = Z - O2
3215 LET Z6 = Z + 1
3216 LET Z7 = Z + 14
3217 GOSUB 1970
3218 LET K0 = 12
3219 IF Z = 1 THEN 3223
3220 LET T2 = (J7 + SQR(J7 * J7 - .8 * T3)) / .4
3221 IF ABS(Z4 - 8 * R4 - S8 - O1) - 8 <= .95 * R0 * T2 THEN 3223
3222 LET T1 = Z4 + 6 * R4
3223 NEXT K0
3224 IF T1 = -9999 THEN 3238
3227 LET M5 = 16 * Z2 + 8 - 8 * R4
3228 LET M6 = Z4 - 8 * R4
3229 LET M7 = O2 + T3
3230 LET M8 = 1
3231 LET U6 = R4
3238 RETURN
3240 REM ---- past a log gap (M8 1): the oni stands 20 into the far side (R9)
3241 REM till the hero's middle is 8 into it, then the gap is done (M8 0)
3242 IF M8 = 0 THEN 3248
3243 IF (S8 + X - M6) * U6 < 8 THEN 3246
3244 LET M8 = 0
3245 RETURN
3246 LET R9 = M6 + 20 * U6 - S8
3248 RETURN
3250 REM ---- on a level that goes left (M0 1) the oni runs on no further left
3251 REM than world column 40, facing left; then a log gap (3240)
3252 IF M0 = 0 THEN 3240
3253 LET O3 = -1
3254 IF S8 + R9 >= 40 THEN 3240
3255 LET R9 = 40 - S8
3256 GOTO 3240
3300 REM ---- A3$(r) the runs of cells of row r (X4), 3 characters each: its
3301 REM first cell column + 32, its length + 32, 48 + its corners (1 top left,
3302 REM 2 bottom left, 4 top right, 8 bottom right: an end cell with no cell
3303 REM above it, or below; L$ kinds 2 and 4 none above, 3 and 4 none below)
3304 LET A3$(X4) = ""
3305 LET Z1 = -1
3306 FOR Z0 = 0 TO W6
3307 LET Z = ASC(MID$(L$(X4), Z0 + 1, 1)) - 48
3308 IF Z = 0 THEN 3314
3309 LET Z3 = Z
3310 IF Z1 >= 0 THEN 3317
3311 LET Z1 = Z0
3312 LET Z2 = 1 - Z + 2 * INT(Z / 2) + 2 * INT(Z / 3)
3313 GOTO 3317
3314 IF Z1 < 0 THEN 3317
3315 LET A3$(X4) = A3$(X4) + CHR$(32 + Z1) + CHR$(32 + Z0 - Z1) + CHR$(48 + Z2 + 4 * (1 - Z3 + 2 * INT(Z3 / 2)) + 8 * INT(Z3 / 3))
3316 LET Z1 = -1
3317 NEXT Z0
3318 RETURN
3350 REM ---- a layer of a row made into strips (4200) over the mountains: only
3351 REM its runs of cells (A3$) laid from the strips over what is there, in
3352 REM pieces each in one third of the screen and one strip (K5 of them: A4()
3353 REM the third, A5() the column in it, A6() the strip, A7() the column in
3354 REM it, A8() the length); on its top and bottom rows the 2 outer columns of
3355 REM a rounded corner (G0 of them: H1() the world column, H2() 1 top, 2
3356 REM bottom) get back what was there (kept in V$(1), the status row)
3357 LET K5 = 0
3358 LET G0 = 0
3359 FOR Z0 = 1 TO LEN(A3$(B9)) STEP 3
3360 LET Z1 = 16 * (ASC(MID$(A3$(B9), Z0, 1)) - 32)
3361 LET Z2 = Z1 + 16 * (ASC(MID$(A3$(B9), Z0 + 1, 1)) - 32) - 1
3362 LET Z3 = ASC(MID$(A3$(B9), Z0 + 2, 1)) - 48
3363 IF Z2 < S7 + 1 THEN 3389
3364 IF Z1 > S7 + 480 THEN 3389
3365 IF Z3 = 0 THEN 3374
3366 FOR Z4 = 0 TO 3
3367 IF INT(Z3 / 2 ^ Z4) - 2 * INT(Z3 / 2 ^ (Z4 + 1)) = 0 THEN 3373
3368 LET G0 = G0 + 1
3369 LET H1(G0) = Z1
3370 IF Z4 < 2 THEN 3372
3371 LET H1(G0) = Z2 - 1
3372 LET H2(G0) = Z4 - 2 * INT(Z4 / 2) + 1
3373 NEXT Z4
3374 IF Z1 >= S7 + 1 THEN 3376
3375 LET Z1 = S7 + 1
3376 IF Z2 <= S7 + 480 THEN 3378
3377 LET Z2 = S7 + 480
3378 LET Z4 = INT((Z1 - S7 - 1) / 160)
3379 LET Z5 = INT(Z1 / 160)
3380 LET Z6 = Z2
3381 IF Z6 <= S7 + 160 * Z4 + 160 THEN 3383
3382 LET Z6 = S7 + 160 * Z4 + 160
3383 IF Z6 <= 160 * Z5 + 159 THEN 3385
3384 LET Z6 = 160 * Z5 + 159
3385 LET K5 = K5 + 1
3386 LET A4(K5) = Z4
3387 LET A5(K5) = Z1 - S7 - 160 * Z4
3388 GOTO 3392
3389 NEXT Z0
3390 GOTO 3400
3392 LET A6(K5) = Z5
3393 LET A7(K5) = Z1 - 160 * Z5 + 1
3394 LET A8(K5) = Z6 - Z1 + 1
3395 LET Z1 = Z6 + 1
3396 IF Z1 <= Z2 THEN 3378
3397 GOTO 3389
3400 FOR P5 = 0 TO 7
3401 LET J = Z7 + P5
3402 IF J > 150 THEN 4118
3403 IF J < 2 THEN 3438
3404 LET Z3 = 8 * B9 + P5
3405 LET Z5 = 0
3406 IF G0 = 0 THEN 3414
3407 IF P5 = 0 THEN 3410
3408 IF P5 <> 7 THEN 3414
3409 LET Z5 = 1
3410 LET Z5 = Z5 + 1
3411 FOR P7 = 0 TO 2
3412 LET V$(1, P7) = V$(J, P7)
3413 NEXT P7
3414 FOR Z0 = 1 TO K5
3415 LET Z4 = A4(Z0)
3416 LET V$(J, Z4) = LEFT$(V$(J, Z4), A5(Z0) - 1) + MID$(X0$(Z3, A6(Z0)), A7(Z0), A8(Z0)) + MID$(V$(J, Z4), A5(Z0) + A8(Z0))
3417 NEXT Z0
3418 IF Z5 = 0 THEN 3438
3419 FOR Z0 = 1 TO G0
3420 IF H2(Z0) <> Z5 THEN 3436
3421 FOR Z6 = H1(Z0) - S7 TO H1(Z0) - S7 + 1
3422 IF Z6 < 1 THEN 3435
3423 IF Z6 > 480 THEN 3435
3424 LET Z4 = INT((Z6 - 1) / 160)
3425 LET Z1 = Z6 - 160 * Z4
3426 LET V$(J, Z4) = LEFT$(V$(J, Z4), Z1 - 1) + MID$(V$(1, Z4), Z1, 1) + MID$(V$(J, Z4), Z1 + 1)
3435 NEXT Z6
3436 NEXT Z0
3438 NEXT P5
3439 GOTO 4118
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
3589 REM the tree: b.....b... .b.b..b..b ..bb.b..b. ...bbb.b.. ....bbb... ....bb.... ....bb.... ....bb.... ....bb.... ....bb.... ....bb.... ....bb.... ...bbbb... ..bbbbbb..
3590 DATA 21, 0,-10,2, 0,2,2, 1,-8,2, 1,-4,2, 1,2,2, 1,8,2, 2,-6,4
3591 DATA 2,0,2, 2,6,2, 3,-4,6, 3,4,2, 4,-2,6, 5,-2,4, 6,-2,4, 7,-2,4
3592 DATA 8,-2,4, 9,-2,4, 10,-2,4, 11,-2,4, 12,-4,8, 13,-6,12
3600 REM ---- the land inside the blue falls once the hero has left it: from
3601 REM the tick a spot kept to come back to is at or above an area's top
3602 REM (M9, 1740; V0(E9) the next area up; B7 the top of the highest left,
3603 REM E9 how many), a row a second (F5 counting), from the bottom (row D7)
3604 REM up to B7, a row with no cell gone at once (3700). A falling row (from
3605 REM F6 down) slides down a row a tick as one (Y7()), its trees with it,
3606 REM and is gone once 200 down
3607 IF E9 >= M9 THEN 3614
3608 LET B7 = V0(E9)
3609 IF E9 > 0 THEN 3611
3610 LET F5 = 23
3611 LET E9 = E9 + 1
3612 GOTO 3607
3614 IF E9 = 0 THEN 3650
3615 LET F5 = F5 + 1
3616 IF F5 < 24 THEN 3630
3618 LET F5 = 0
3620 IF F3 < B7 THEN 3630
3622 GOSUB 3700
3630 FOR F4 = F6 TO D7
3632 IF Y7(F4) >= 200 THEN 3648
3634 LET Y7(F4) = Y7(F4) + 1
3636 FOR Z0 = 0 TO I0 - 1
3638 IF T4(Z0) <> F4 THEN 3642
3640 LET I3(Z0) = I3(Z0) - 1
3642 NEXT Z0
3644 IF Y7(F4) < 200 THEN 3648
3646 GOSUB 3680
3648 NEXT F4
3650 RETURN
3680 REM ---- row F4 gone: no cells, no trees on it
3682 LET L$(F4) = E0$
3683 LET X3(F4) = 0
3684 FOR Z0 = 0 TO I0 - 1
3686 IF T4(Z0) <> F4 THEN 3690
3688 LET I2(Z0) = -9999
3690 NEXT Z0
3692 RETURN
3700 REM ---- row F3 starts to fall (F6 F3), drawn apart from the rows round it
3701 REM (H$; the row above gets its bottom outline, J$); then F3 the next up.
3702 REM A row with no cell is gone at once, the next tried
3704 IF L$(F3) <> E0$ THEN 3712
3706 LET F3 = F3 - 1
3708 IF F3 >= B7 THEN 3704
3710 RETURN
3712 LET F6 = F3
3714 LET L$(F3) = H$(F3)
3715 LET X3(F3) = 0
3716 IF F3 = 0 THEN 3720
3717 LET X6 = 1
3718 LET L$(F3 - 1) = J$(F3 - 1)
3719 LET X3(F3 - 1) = 0
3720 LET F3 = F3 - 1
3722 RETURN
4000 REM ---- draw. Screen row J shows world row C1 - J + 2 (C1 follows the
4001 REM hero up and down, 1530): the sky, the mountains (A$(K), K rows above
4002 REM world row 0, passing at a third of the run), the land. A row is three
4003 REM strings of 160: V$(J, 0) to V$(J, 2)
4004 LET Z = INT(S8 / 3)
4006 LET Z1 = Z - INT(Z / 160) * 160
4008 LET Z2 = Z1 + 80 - INT((Z1 + 80) / 160) * 160
4012 FOR J = 2 TO 150
4014 LET V$(J, 0) = B$
4016 LET V$(J, 1) = B$
4018 LET V$(J, 2) = B$
4020 NEXT J
4022 FOR K = 1 TO 40
4023 LET J = C1 + 2 - K
4024 IF J > 150 THEN 4032
4025 IF J < 2 THEN 4032
4026 LET Z$ = MID$(A$(K), Z1 + 1, 80) + MID$(A$(K), Z2 + 1, 80)
4028 LET V$(J, 0) = Z$
4029 LET V$(J, 1) = Z$
4030 LET V$(J, 2) = Z$
4032 NEXT K
4034 GOSUB 4197
4040 REM the land, a row of cells B9 at a time (0 to D7; row R's 8 screen rows
4041 REM start at C1 + 2 - 8(D6 - R), Y7(R) lower while it falls; rows off the
4042 REM screen are skipped): W$, what the 31 cell columns on screen hold there
4043 REM (L$, column 0 starting at screen column P6: 0 nothing, 1 a cell, 2 one
4044 REM with none above, 3 none below, 4 neither; a row with none is skipped),
4045 REM then each third of the screen as pieces (6800), then its 8 rows made of
4046 REM them: row P5 of a piece of kind t is cut from N$(P5, t), what was there
4047 REM for kind 0. A row the same as the last one split (F0$) keeps its pieces
4048 LET S7 = INT(S8)
4049 LET P2 = INT(S7 / 16)
4050 LET P6 = 16 * P2 - S7
4051 LET F0$ = ""
4052 LET X2 = P2 - INT(P2 / 128) * 128
4053 IF P6 = C8 THEN 4055
4054 GOSUB 4160
4055 FOR B9 = 0 TO D7
4056 LET Z7 = C1 + 2 - D9 * (D6 - B9) + Y7(B9)
4057 IF Z7 > 150 THEN 4118
4058 IF Z7 < -6 THEN 4118
4059 IF X2 > 97 THEN 4062
4060 LET W$ = MID$(L$(B9), X2 + 1, 31) + "9"
4061 GOTO 4063
4062 LET W$ = MID$(L$(B9), X2 + 1) + LEFT$(L$(B9), X2 - 97) + "9"
4063 IF W$ = E$ THEN 4118
4064 IF X3(B9) <> 1 THEN 4067
4065 IF Z7 > C1 + 1 THEN 4270
4066 GOTO 4266
4067 LET C5 = -1
4068 IF Z7 > C1 + 1 THEN 4070
4069 IF Z7 > C1 - 46 THEN 4078
4070 GOSUB 4180
4071 IF C6 >= 0 THEN 4130
4072 GOTO 4075
4075 IF Z7 < 2 THEN 4078
4076 IF Z7 > 143 THEN 4078
4077 GOSUB 4170
4078 IF W$ = F0$ THEN 4081
4079 GOSUB 6808
4080 LET F0$ = W$
4081 LET Z7 = C1 + 2 - D9 * (D6 - B9) + Y7(B9)
4083 FOR P5 = 0 TO 7
4084 LET J = Z7 + P5
4085 IF J > 150 THEN 4118
4086 IF J < 2 THEN 4116
4087 LET X7 = K8 * INT(ABS(P5 - 3.5) / 2.5)
4088 FOR P7 = 0 TO 2
4089 IF W5(P7) = 0 THEN 4114
4090 LET Z$ = V$(J, P7)
4091 FOR P8 = 1 TO W4(P7)
4092 LET Z = W6(P7, P8)
4093 LET Z$ = LEFT$(Z$, Z - 1) + MID$(N$(P5, W3(P7, P8)), W1(P7, P8), W2(P7, P8)) + MID$(Z$, Z + W2(P7, P8))
4098 NEXT P8
4100 IF X7 = 0 THEN 4104
4102 GOSUB 6960
4104 LET V$(J, P7) = Z$
4106 IF C5 < 0 THEN 4114
4108 LET Q$(8 * C5 + P5, P7) = Z$
4114 NEXT P7
4116 NEXT P5
4117 IF C5 >= 0 THEN 4150
4118 NEXT B9
4120 REM the trees, the goal's flag, the swords
4121 GOSUB 5300
4122 GOSUB 5100
4123 GOSUB 5500
4124 GOTO 4300
4125 REM over blank sky (clear of the mountains, screen rows C1 - 38 to C1 + 1)
4126 REM a layer made before (G$() its W$) is laid as it was made (4130); one
4127 REM wholly on the screen is kept as it is made (C5 the slot, 4150, 4170)
4130 REM a layer kept in slot C6: its rows laid as they were made
4131 FOR P5 = 0 TO 7
4132 LET J = Z7 + P5
4133 IF J > 150 THEN 4118
4134 IF J < 2 THEN 4141
4135 FOR P7 = 0 TO 2
4136 IF G4(C6, P7) = 0 THEN 4138
4137 LET V$(J, P7) = Q$(8 * C6 + P5, P7)
4138 NEXT P7
4141 NEXT P5
4142 GOTO 4118
4150 REM a layer made into slot C5: kept under its W$, with the thirds it fills
4151 LET G$(C5) = W$
4152 FOR P7 = 0 TO 2
4153 LET G4(C5, P7) = W5(P7)
4154 NEXT P7
4155 GOTO 4118
4160 REM ---- the kept layers (C9 of them, C4 the slot after the last one found) hold for one P6 (where the cells start on the screen)
4161 LET C8 = P6
4162 LET C9 = 0
4163 RETURN
4170 REM ---- C5 the slot to keep a layer in (the next of 24, then round, C7), empty till it is made
4171 IF C9 >= 24 THEN 4175
4172 LET C5 = C9
4173 LET C9 = C9 + 1
4174 GOTO 4177
4175 LET C5 = C7
4176 LET C7 = C7 + 1 - 24 * INT((C7 + 1) / 24)
4177 LET G$(C5) = ""
4178 LET C4 = C5 + 1
4179 RETURN
4180 REM ---- C6 the kept layer made as W$ (-1 none), looked for from slot C4
4181 REM round: the layers come in the same order each tick, so mostly at once
4182 LET C6 = -1
4183 LET C3 = C9
4184 LET Z = C4
4185 IF C3 <= 0 THEN 4196
4186 IF Z < C9 THEN 4188
4187 LET Z = 0
4188 IF G$(Z) = W$ THEN 4194
4189 LET Z = Z + 1
4190 LET C3 = C3 - 1
4191 GOTO 4185
4194 LET C6 = Z
4195 LET C4 = Z + 1
4196 RETURN
4197 IF X6 < 2 THEN 4200
4198 LET X6 = 1
4199 RETURN
4200 LET I4 = 0
4201 REM ---- the land as strips: X0$(8 r + P5, k), row P5 of cell row r over blank sky, world columns 160 k to 160 k + 159 (a screen column C
4202 REM shows world column S7 + C). A third of a window of 30 cells is made a tick (X5
4203 REM the next, of row X4; A2 the window, A0 its third), as 4040 makes a layer with the screen starting
4204 REM at world column 480 A2 - 1 (P6 -15), the cells but that third and one either side left out, into V$(1) (the status row, made
4205 REM later) for the corners. X3(r): 0 to be made (at the start, and once a
4206 REM row changes as it falls, 3680, 3700), 2 being made, 1 made; X6 1 while
4207 REM any may be left; 2 at the start, when the first tick is left out
4208 IF X6 = 0 THEN 4259
4209 LET Z0 = 0
4210 IF X3(X4) = 0 THEN 4219
4211 IF X3(X4) = 2 THEN 4223
4212 LET X4 = X4 + 1
4213 IF X4 <= D7 THEN 4215
4214 LET X4 = 0
4215 LET Z0 = Z0 + 1
4216 IF Z0 <= D7 THEN 4210
4217 LET X6 = 0
4218 GOTO 4259
4219 GOSUB 3300
4220 LET X3(X4) = 2
4221 LET X5 = 0
4222 IF L$(X4) = E0$ THEN 4252
4223 LET A2 = INT(X5 / 3)
4224 LET A0 = X5 - 3 * A2
4225 LET W$ = MID$("0" + L$(X4), 30 * A2 + 1, 32)
4226 LET W$ = LEFT$(E0$, 10 * A0) + MID$(W$, 10 * A0 + 1, 12) + LEFT$(E0$, 20 - 10 * A0) + "9"
4227 IF W$ = LEFT$(E0$, 32) + "9" THEN 4290
4228 LET P6 = -15
4229 GOSUB 6808
4230 LET P7 = A0
4231 FOR P5 = 0 TO 7
4232 LET X7 = K8 * INT(ABS(P5 - 3.5) / 2.5)
4233 LET Z$ = B$
4234 IF W5(P7) = 0 THEN 4245
4235 FOR P8 = 1 TO W4(P7)
4236 LET Z = W6(P7, P8)
4237 LET Z$ = LEFT$(Z$, Z - 1) + MID$(N$(P5, W3(P7, P8)), W1(P7, P8), W2(P7, P8)) + MID$(Z$, Z + W2(P7, P8))
4238 NEXT P8
4239 IF X7 = 0 THEN 4245
4240 LET J = 1
4241 LET V$(1, P7) = B$
4242 GOSUB 6960
4245 LET X0$(8 * X4 + P5, X5) = Z$
4247 NEXT P5
4248 LET X5 = X5 + 1
4249 IF 10 * X5 <= W6 + 10 THEN 4259
4252 IF X3(X4) <> 2 THEN 4255
4253 LET X3(X4) = 1
4255 LET X4 = X4 + 1
4256 IF X4 <= D7 THEN 4259
4257 LET X4 = 0
4259 RETURN
4266 IF Z7 <= C1 - 46 THEN 4270
4267 GOTO 3350
4268 REM a layer of a row made into strips (4200), over blank sky: each
4269 REM third of each of its rows cut from them
4270 FOR P5 = 0 TO 7
4271 LET J = Z7 + P5
4272 IF J > 150 THEN 4118
4273 IF J < 2 THEN 4283
4274 LET Z3 = 8 * B9 + P5
4275 FOR P7 = 0 TO 2
4276 LET Z = S7 + 160 * P7 + 1
4277 LET Z1 = INT(Z / 160)
4278 LET Z2 = Z - 160 * Z1
4279 IF Z2 = 0 THEN 4286
4281 LET V$(J, P7) = MID$(X0$(Z3, Z1), Z2 + 1) + LEFT$(X0$(Z3, Z1 + 1), Z2)
4282 NEXT P7
4283 NEXT P5
4284 GOTO 4118
4286 LET V$(J, P7) = X0$(Z3, Z1)
4287 GOTO 4282
4288 REM an empty third: blank, and on to the next this tick (6 at most, I4)
4290 FOR P5 = 0 TO 7
4291 LET X0$(8 * X4 + P5, X5) = B$
4292 NEXT P5
4293 LET X5 = X5 + 1
4294 IF 10 * X5 > W6 + 10 THEN 4252
4295 LET I4 = I4 + 1
4296 IF I4 < 6 THEN 4223
4297 GOTO 4259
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
4400 REM the oni: m_walk running on with the camera (a frame every 4 ticks),
4401 REM m_drop lifting the rock (thrown at the end of frame 3), m_attack
4402 REM swinging (drawn facing left, never mirrored), m_stand otherwise.
4403 REM Seeing stars when beaten
4404 IF V3 - INT(V3 / 4) * 4 >= 2 THEN 4470
4410 LET A9 = 3
4411 LET F9 = 1
4412 IF N7 > 0 THEN 4430
4413 IF K1 = 5 THEN 4422
4414 IF K1 = 2 THEN 4440
4415 IF K1 > 0 THEN 4430
4417 IF O8 < 4 THEN 4420
4418 LET A9 = 6
4419 LET F9 = INT((12 - O8) / 3) + 1
4420 IF O8 > 0 THEN 4430
4421 IF S8 <= Q3 THEN 4430
4422 LET A9 = 4
4423 LET F9 = INT((E - 1) / 4) - INT((E - 1) / 16) * 4 + 1
4430 IF O3 > 0 THEN 4460
4432 LET A9 = A9 + 9
4433 GOTO 4460
4440 LET A9 = 5
4442 LET F9 = INT(K2 / 3) + 1
4444 IF F9 <= 4 THEN 4460
4446 LET F9 = 4
4448 GOTO 4460
4460 LET Z6 = O1
4462 LET Z7 = O2 + K4
4464 GOSUB 6200
4466 GOSUB 5200
4470 LET Q3 = S8
4471 IF N7 = 0 THEN 4500
4473 LET J = C1 - INT(O2 + .5) - 17
4474 LET C = INT(O1 + .5) - 5
4476 LET Z$ = MID$("*  .  *  .  *  .  ", 1 + INT(S9 / 3) - INT(S9 / 9) * 3, 11)
4478 GOSUB 6000
4500 REM the rope while swinging (5400); the hero: s_run while running (3
4501 IF A <> 3 THEN 4505
4502 GOSUB 5400
4503 REM pictures, a frame every 4 ticks), s_jump in the air and swinging, s_attack striking (1 on tick 1,
4504 REM 2 on ticks 2-3, 3 on ticks 4-6), s_stand otherwise; blinking while it is safe after a hit
4505 IF H - INT(H / 2) * 2 = 1 THEN 4600
4506 LET A9 = 1
4508 LET F9 = 1
4510 IF A = 2 THEN 4570
4511 IF A = 3 THEN 4521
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
4572 LET A9 = A9 + 9
4580 LET Z6 = X
4582 LET Z7 = Y
4584 GOSUB 6200
4600 REM the arrow from the nearest log, with a sword (5000); the lock: four corners round
4601 REM the oni, when a strike would reach it (Q8 1), round the log it would
4602 REM strike back (Q8 2), or round the dead tree it would swing on (Q8 3)
4603 IF H9 * V6 = 0 THEN 4605
4604 GOSUB 5000
4605 IF Q8 = 0 THEN 4800
4606 IF Q8 = 2 THEN 4640
4607 IF Q8 = 3 THEN 4660
4630 LET N1 = INT(O1 + .5) - 17
4632 LET N2 = N1 + 34
4633 LET N3 = C1 - INT(O2 + K4 + .5) - 15
4634 LET N4 = N3 + 17
4635 GOSUB 6700
4636 GOTO 4800
4640 LET N1 = INT(L1(H9) + .5) - 27
4642 LET N2 = N1 + 54
4644 LET N3 = C1 - INT(L2(H9) + .5) - 8
4646 LET N4 = N3 + 11
4648 GOSUB 6700
4650 GOTO 4800
4660 LET N1 = INT(I2(H7) - S7 + .5) - 13
4662 LET N2 = N1 + 26
4664 LET N3 = C1 - INT(I3(H7) + .5) - 14
4666 LET N4 = N3 + 17
4668 GOSUB 6700
4670 GOTO 4800
4800 REM the status row, and the messages of the title and the end
4802 LET Z = N6
4804 GOSUB 6300
4806 LET M$ = " ONI CHASE   |   ONI LIFE " + Z$ + "   TIME "
4820 GOSUB 6400
4821 LET Z$ = Z$ + LEFT$("   SWORD IN HAND", 16 * V6)
4822 LET M$ = M$ + Z$ + "   |   A/D RUN   W/SPACE JUMP (KICK OFF WALLS)   S DROP DOWN   U SWING ON A DEAD TREE (W/A/S/D LETS GO), OR STRIKE ONCE WITH A SWORD PICKED UP"
4824 LET V$(1, 0) = LEFT$(M$, 160)
4825 LET V$(1, 0) = V$(1, 0) + LEFT$(B$, 160 - LEN(V$(1, 0)))
4826 LET V$(1, 1) = B$
4827 IF LEN(M$) <= 160 THEN 4830
4828 LET V$(1, 1) = MID$(M$, 161) + LEFT$(B$, 320 - LEN(M$))
4830 LET V$(1, 2) = B$
4832 ON W + 1 GOTO 4900, 4840, 4870
4840 LET M$ = "THE ONI IS RUNNING AWAY!"
4842 LET J = 30
4844 GOSUB 6500
4846 LET M$ = "RUN WITH A AND D. W OR SPACE JUMPS, OR KICKS OFF A WALL. LEAP THE CLIFFS AND THE BOUNCING LOGS; THEY HURT ONLY FROM ABOVE."
4848 LET J = 39
4850 GOSUB 6500
4852 LET M$ = "PICK UP A SWORD STUCK IN THE GROUND: U THEN STRIKES ONCE, THE ONI OR A LOG IN REACH. BY A DEAD TREE, U SWINGS ON A ROPE; W, A, S OR D LETS GO."
4854 LET J = 45
4856 GOSUB 6500
4858 LET M$ = "HIT IT THREE TIMES, BY BLADE OR LOG, THEN CATCH IT; OR CLIMB TO THE GREEN FLAG AT THE TOP."
4860 LET J = 51
4862 GOSUB 6500
4864 LET M$ = "PRESS ANY KEY TO GIVE CHASE"
4866 LET J = 60
4868 GOTO 4898
4870 LET M$ = "*   YOU CAUGHT THE ONI!   *"
4871 IF E8 = 0 THEN 4873
4872 LET M$ = "*   YOU REACHED THE FLAG!   *"
4873 LET J = 36
4874 GOSUB 6500
4876 GOSUB 6400
4878 LET M$ = "TIME " + Z$
4886 LET J = 45
4888 GOSUB 6500
4890 IF Y9 > 0 THEN 4900
4892 LET M$ = "PRESS ANY KEY TO CHASE AGAIN"
4894 LET J = 54
4898 GOSUB 6500
4900 REM print the 150 rows, each in its three pieces; the last one short of
4901 REM the corner, or the screen scrolls
4902 FOR J = 1 TO 149
4903 PRINT V$(J, 0);
4904 PRINT V$(J, 1);
4905 PRINT V$(J, 2);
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
5000 REM ---- the arrowhead of the nearest log (none once struck), in red
5001 REM pixels (s): the old right-pointing head (rows 1, 2, 3, 2, 1 pixels,
5002 REM flat at the back) turned to point exactly the way the log would fly
5003 REM (from the hero's middle through its own; a row is 2.4 columns), its
5004 REM middle 40 columns out, so it goes round the log as the hero moves.
5005 REM Each pixel near there (on even columns) is turned back about the
5006 REM middle and drawn if it lands on one of the head's 9 (Z5 along, K0 across)
5008 IF L5(H9) <> 1 THEN 5098
5010 LET Z1 = L1(H9) - X
5012 LET Z2 = (L2(H9) - 3.5 - Y) * 2.4
5014 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
5016 IF Z3 < 1 THEN 5098
5018 LET Z1 = Z1 / Z3
5020 LET Z2 = Z2 / Z3
5022 LET Z6 = L1(H9) + 40 * Z1
5024 LET Z7 = (L2(H9) + 4) * 2.4 + 40 * Z2
5026 FOR Z8 = INT(Z7 / 2.4) - 3 TO INT(Z7 / 2.4) + 3
5028 FOR Z9 = 2 * INT((Z6 - 9) / 2) TO Z6 + 9 STEP 2
5030 LET Z3 = Z9 + 1 - Z6
5032 LET Z4 = Z8 * 2.4 - Z7
5034 LET K0 = INT((Z4 * Z1 - Z3 * Z2) / 2.4 + .5)
5036 IF ABS(K0) > 2 THEN 5048
5038 LET Z5 = INT((Z3 * Z1 + Z4 * Z2 + 2) / 2 + .5)
5040 IF Z5 < 0 THEN 5048
5042 IF Z5 > 2 - ABS(K0) THEN 5048
5044 LET Z$ = "ss"
5045 LET C = Z9
5046 LET J = C1 - Z8 + 2
5047 GOSUB 6000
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
5200 REM ---- the oni's lives (N6) as hearts of red pixels (s) over its head:
5201 REM each 5 pixels across (10 columns) by 4 rows, a pixel apart, the bottom
5202 REM row 3 rows above the lock's top. Centred on its head, which in clip A9
5203 REM is 5 columns behind its middle (O1, the middle of the figure with the
5204 REM club), but on it when lifting the rock (6, 15)
5205 IF N6 <= 0 THEN 5298
5207 LET Z1 = INT(O1 + .5) - 6 * N6 + 1
5209 IF A9 = 6 THEN 5219
5211 IF A9 = 15 THEN 5219
5213 LET Z1 = Z1 + 5
5215 IF A9 > 9 THEN 5219
5217 LET Z1 = Z1 - 10
5219 LET Z2 = C1 - INT(O2 + K4 + .5) - 21
5221 FOR Z0 = 1 TO N6
5223 LET J = Z2
5225 LET C = Z1 + 2
5227 LET Z$ = "ss"
5229 GOSUB 6000
5231 LET C = Z1 + 6
5233 LET Z$ = "ss"
5235 GOSUB 6000
5237 LET J = Z2 + 1
5239 LET C = Z1
5241 LET Z$ = "ssssssssss"
5243 GOSUB 6000
5245 LET J = Z2 + 2
5247 LET C = Z1 + 2
5249 LET Z$ = "ssssss"
5251 GOSUB 6000
5253 LET J = Z2 + 3
5255 LET C = Z1 + 4
5257 LET Z$ = "ss"
5259 GOSUB 6000
5261 LET Z1 = Z1 + 12
5263 NEXT Z0
5298 RETURN
5300 REM ---- the goal's flag: a pole of a (2 columns) up from the row it
5301 REM stands on (G9), H0 rows, 6 columns in from its left (G7); a green
5302 REM pennant (t) on its top 5 rows, narrowing from 14 columns to 2
5304 LET C = G7 + 6 - S7
5306 IF C < -20 THEN 5352
5308 IF C > 482 THEN 5352
5310 LET Z1 = C1 - G9 + 1
5312 FOR Z0 = 0 TO H0 - 1
5314 LET J = Z1 - Z0
5316 LET C = G7 + 6 - S7
5318 LET Z$ = "aa"
5320 GOSUB 6000
5322 NEXT Z0
5324 FOR Z0 = 0 TO 4
5326 LET J = Z1 - H0 + 1 + Z0
5328 LET C = G7 + 8 - S7
5330 LET Z$ = LEFT$("tttttttttttttt", 2 * INT((14 - 3 * Z0) / 2))
5332 GOSUB 6000
5334 NEXT Z0
5352 RETURN
5400 REM ---- the rope (dark, a) from the knot (P3, P4) to the hero's middle,
5401 REM a row at a time: each row's piece from where the line crosses it to
5402 REM where it crosses the next (at least 2 columns)
5404 LET Z1 = P3 - S7
5406 LET Z2 = INT(C1 - P4 / 2.4 + 2.5)
5408 LET Z4 = INT(C1 - Y - 7.5 + 2.5)
5410 LET Z5 = 1
5412 IF Z4 >= Z2 THEN 5416
5414 LET Z5 = -1
5416 LET Z6 = (X - Z1) / (ABS(Z4 - Z2) + 1)
5418 LET Z8 = Z1
5420 FOR J = Z2 TO Z4 STEP Z5
5422 LET Z7 = Z8 + Z6
5424 LET C = INT(Z8 + .5)
5426 LET Z9 = INT(Z7 + .5)
5428 IF Z9 >= C THEN 5434
5430 LET C = Z9
5432 LET Z9 = INT(Z8 + .5)
5434 LET Z$ = LEFT$(R0$, Z9 - C + 2)
5436 GOSUB 6000
5438 LET Z8 = Z7
5440 NEXT J
5442 RETURN
5500 REM ---- the swords stuck in the ground (V5; V1() the middle, -9999 picked
5501 REM up; V2() the row stood on), down with the row under them as it falls
5502 REM (Y7): a gold pommel and guard (u), a dark grip (a), the blade (k), 13
5503 REM rows; gone with the row
5504 FOR Z0 = 0 TO V5 - 1
5505 IF V1(Z0) = -9999 THEN 5530
5506 LET Z8 = D6 - INT(V2(Z0) / D9 + .5)
5507 IF Y7(Z8) >= 200 THEN 5530
5508 LET Z1 = INT(V1(Z0) - S7 + .5)
5509 IF ABS(Z1 - 240) > 260 THEN 5530
5510 LET Z2 = C1 - V2(Z0) + Y7(Z8) + 1
5511 LET J = Z2 - 12
5512 LET C = Z1 - 1
5513 LET Z$ = "uu"
5514 GOSUB 6000
5515 FOR J = Z2 - 11 TO Z2 - 10
5516 LET C = Z1 - 1
5517 LET Z$ = "aa"
5518 GOSUB 6000
5519 NEXT J
5520 LET J = Z2 - 9
5521 LET C = Z1 - 5
5522 LET Z$ = "uuuuuuuuuu"
5523 GOSUB 6000
5524 FOR J = Z2 - 8 TO Z2
5525 LET C = Z1 - 1
5526 LET Z$ = "kk"
5527 GOSUB 6000
5528 NEXT J
5530 NEXT Z0
5531 RETURN
5997 REM ---- lay Z$ into screen row J at column C, cut to the screen: a row is
5998 REM V$(J, 0) to V$(J, 2), 160 columns each (a string holds 255 at most). In
5999 REM a colour B5 other than 7, or after anything was, keep it for 4910 too
6000 IF J < 2 THEN 6029
6004 IF J > 150 THEN 6029
6006 IF C >= 1 THEN 6012
6008 IF C + LEN(Z$) <= 1 THEN 6029
6010 LET Z$ = MID$(Z$, 2 - C)
6011 LET C = 1
6012 IF C > 480 THEN 6029
6013 IF C + LEN(Z$) <= 481 THEN 6015
6014 LET Z$ = LEFT$(Z$, 481 - C)
6015 LET Y2$ = Z$
6016 LET Y3 = C
6017 LET Y5 = INT((Y3 - 1) / 160)
6018 LET Y6 = Y3 - 160 * Y5
6019 LET Y1$ = Y2$
6020 IF LEN(Y1$) <= 161 - Y6 THEN 6022
6021 LET Y1$ = LEFT$(Y2$, 161 - Y6)
6022 LET V$(J, Y5) = LEFT$(V$(J, Y5), Y6 - 1) + Y1$ + MID$(V$(J, Y5), Y6 + LEN(Y1$))
6023 LET Y2$ = MID$(Y2$, LEN(Y1$) + 1)
6024 LET Y3 = Y3 + LEN(Y1$)
6025 IF LEN(Y2$) > 0 THEN 6017
6026 IF B1 > 0 THEN 6030
6028 IF B5 <> 7 THEN 6030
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
6300 REM ---- Z$ = the whole number Z (0 or more) in digits
6302 LET Z$ = ""
6304 LET Z = INT(Z)
6306 LET Z$ = CHR$(48 + Z - INT(Z / 10) * 10) + Z$
6308 LET Z = INT(Z / 10)
6310 IF Z > 0 THEN 6306
6312 RETURN
6400 REM ---- Z$ = the chase's time as M:SS
6402 LET Z = INT(S9 / 24) - INT(S9 / 1440) * 60
6404 GOSUB 6300
6406 LET Z$ = RIGHT$("0" + Z$, 2)
6408 LET Y7$ = Z$
6410 LET Z = INT(S9 / 1440)
6412 GOSUB 6300
6414 LET Z$ = Z$ + ":" + Y7$
6416 RETURN
6500 REM ---- M$ centred on screen row J, a space either side
6502 LET Z$ = " " + M$ + " "
6504 LET C = INT((480 - LEN(Z$)) / 2) + 1
6506 GOSUB 6000
6508 RETURN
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
6700 REM ---- four corners of a box: columns N1 to N2, screen rows N3 to N4, in red pixels (s, 2 columns each): 2 across and 1 more down or up
6702 LET J = N3
6704 GOSUB 6720
6706 LET J = N4
6708 GOSUB 6720
6710 LET J = N3 + 1
6712 GOSUB 6730
6714 LET J = N4 - 1
6716 GOSUB 6730
6718 RETURN
6720 LET C = N1
6722 LET Z$ = "ssss"
6724 GOSUB 6000
6726 LET C = N2 - 3
6727 LET Z$ = "ssss"
6728 GOSUB 6000
6729 RETURN
6730 LET C = N1
6732 LET Z$ = "ss"
6734 GOSUB 6000
6736 LET C = N2 - 1
6737 LET Z$ = "ss"
6738 GOSUB 6000
6739 RETURN
6800 REM ---- one layer of cells, each third P7 of the screen as W4(P7) pieces
6801 REM of cells laid over what is there: piece P8 is W2 columns cut from N$
6802 REM at W1, of kind W3 (4040's W$ kinds; 4 more with its first 2 columns
6803 REM outline, there being nothing left of the run, 8 more with its last 2,
6804 REM nothing right of it), at column W6 of the third; W5(P7) 1 if any. Where an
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
6846 GOSUB 6900
6848 LET Z1 = Z4 + 1
6850 IF Z1 <= Z2 THEN 6820
6852 NEXT P7
6854 RETURN
6856 LET W5(P7) = 1
6857 LET X1 = 0
6858 IF Z1 <> P6 + 16 * Z7 THEN 6865
6859 IF Z7 = 0 THEN 6865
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
6898 REM add columns N8 to N9 (cut at Z4) as a piece of kind T9, if any: kinds
6899 REM 9 to 12 are cut from the end of N$, so its outline is their last 2
6900 IF N9 <= Z4 THEN 6906
6904 LET N9 = Z4
6906 IF N8 > N9 THEN 6918
6907 IF T9 = 0 THEN 6918
6908 LET W4(P7) = W4(P7) + 1
6910 LET Z5 = W4(P7)
6911 LET W2(P7, Z5) = N9 - N8 + 1
6912 LET W3(P7, Z5) = T9
6913 LET W6(P7, Z5) = N8 - 160 * P7
6915 LET W1(P7, Z5) = N8 - P6 - 16 * INT((N8 - P6) / 16) + 1
6916 IF T9 < 9 THEN 6918
6917 LET W1(P7, Z5) = 193 - W2(P7, Z5)
6918 RETURN
6919 REM the corners of a side at columns X9, X9 + 1 (X8 1 left, 2 right) of a run of kind Z3: at the top if 2 or 4, at the bottom if 3 or 4
6920 IF Z3 = 1 THEN 6918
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
