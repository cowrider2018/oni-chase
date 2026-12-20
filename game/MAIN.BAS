10 REM ONI CHASE - a BASIC game for the Jam for All BASIC Dialects #8
20 REM themes: chasing, bouncing, dots and lines. Run after the oni across the
25 REM land. Lines 9000 and up are the art (ART.BAS, made by tools/cli.js pack).
30 WIDTH 480, 150
40 KEY OFF
50 CLS
60 DIM V$(150, 2), K(9), M(9), A$(40), Y$(127), P$(15), L$(19), D$(4), N$(7, 12), K6(64), K7(64)
61 DIM W1(2, 40), W2(2, 40), W3(2, 40), W4(2), W5(2)
70 DIM L1(4), L2(4), L3(4), L4(4), L5(4), L7(4), L8(4)
80 REM what is printed over the screen in colour (6030): B1 pieces, each at
81 REM row B2(), column B3(), in colour B4(), F$() the text; B5 the colour 6000
82 REM lays in, 7 (plain) but while art of another colour is drawn
84 DIM B2(250), B3(250), B4(250), F$(250)
86 LET B5 = 7
88 REM B$ 160 blanks; I1$ 160 of the mountains. a (darkest) to i are solid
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
159 REM keys, by their numbers K(1) to K(9); the space bar (4) jumps like W (3)
160 LET C$ = "ADW SUJIK"
161 LET B0$ = "00000000000000000000"
162 FOR I = 0 TO 127
163 LET Y$(I) = B0$
164 NEXT I
165 LET G9 = 1
166 REM the hero's jump: its speed and fall per tick (about 41 rows high, two
167 REM blocks up but not three; about 30 ticks in the air). The rocks' fall per
168 REM tick and bounce (24 rows high); D9 the rows of a cell (16 columns wide)
169 LET D9 = 8
170 LET J8 = 6
171 LET F7 = .4
172 LET F8 = .56
173 LET J9 = 5.5
174 REM sliding down a wall at most H4 a tick; a kick off a wall H5 away and
175 REM H6 up
180 LET H4 = 1.2
181 LET H5 = 3.6
182 LET H6 = 5.6
185 GOSUB 7000
186 LET W = 1
187 GOSUB 191
188 GOSUB 300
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
222 RETURN
300 REM ---- start a chase: the hero standing at column 100 on the ground, the
301 REM oni at its place O5 on the right of the screen. World row 0 (the
302 REM ground) is screen row 125
310 LET X = 100
312 LET Y = 0
316 LET V = 0
317 LET U2 = 0
318 LET G = 1
319 LET U3 = 0
320 LET U5 = 0
321 LET Q1 = 0
322 LET F1 = 1
323 LET Q2 = 0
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
346 LET O2 = 0
347 LET V3 = 0
348 LET O3 = 1
349 LET V1 = 0
350 LET O6 = 0
352 LET O8 = 0
353 LET O9 = 36
354 LET E = 0
355 LET K1 = 0
356 LET N6 = 3
357 LET N7 = 0
359 LET Q8 = 0
361 LET Q7 = 100
362 GOSUB 2990
363 REM the ground from world column -128 on, flat at the ground's height for
364 REM the first 48 columns (to world column 639); X5 the first column 3430 draws:
365 LET U4 = -8
366 LET U6 = 14
367 LET U7 = 48
368 LET X5 = -8
369 GOSUB 3000
370 REM the first 40 now (past the right of the screen), the rest 4 a tick
371 LET X4 = 40
372 GOSUB 3430
378 LET T5 = 0
380 LET S9 = 0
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
432 IF K$ = "" THEN 470
434 LET Y8 = 1
436 IF ASC(K$) < 97 THEN 440
438 LET K$ = CHR$(ASC(K$) - 32)
440 FOR I = 1 TO 9
442 IF MID$(C$, I, 1) <> K$ THEN 446
444 LET K(I) = 1
446 NEXT I
448 GOTO 430
470 IF K(4) = 0 THEN 480
472 LET K(3) = 1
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
540 GOSUB 2000
550 GOSUB 2500
555 GOSUB 3000
556 LET X4 = 4
557 GOSUB 3430
560 GOSUB 2700
580 FOR I = 1 TO 9
582 LET M(I) = K(I)
584 NEXT I
600 GOSUB 4000
610 GOTO 400
1000 REM ---- the hero: X the middle of the feet (on screen), Y the row it
1001 REM stands on (up is +), U2 and V its speed across and up; G 0 in the air,
1002 REM 1 on the blocks. Its box is 24 columns (12 either side) by world rows Y
1003 REM to Y + 14. It moves as in coparkour: it speeds up and slows down, a jump
1004 REM pressed is kept 3 ticks, one is allowed 2 ticks after leaving an edge,
1005 REM it slides slowly down a wall it holds toward, and kicks off it
1006 IF H = 0 THEN 1009
1008 LET H = H - 1
1009 LET E2 = Y
1010 REM the action: A 1 strike, 2 hurt, 3 the dash (1500); A1 counts its ticks
1012 IF A = 0 THEN 1100
1014 LET A1 = A1 + 1
1016 ON A GOTO 1020, 1040, 1500
1020 REM strike: the blow lands on tick 2, the swing ends after tick 6
1022 IF A1 <> 2 THEN 1026
1024 GOSUB 1600
1026 IF A1 < 6 THEN 1100
1028 LET A = 0
1030 GOTO 1100
1040 REM hurt: no control for 10 ticks
1042 IF A1 < 10 THEN 1130
1044 LET A = 0
1100 REM ---- W or space (the press) is kept for 3 ticks (Q1); U strikes, or on
1101 REM a rock with the oni still standing kicks off it (1700)
1110 IF K(3) = 0 THEN 1116
1112 IF M(3) = 1 THEN 1116
1114 LET Q1 = 3
1116 IF K(6) = 0 THEN 1130
1118 IF M(6) = 1 THEN 1130
1120 IF A > 0 THEN 1130
1121 IF Q8 = 2 THEN 1700
1122 LET A = 1
1124 LET A1 = 0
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
1240 REM ---- move across: the box is kept out of the blocks (1360) and on the
1241 REM screen (12 at least); past column 100 the camera follows (1380). Then
1242 REM U3 says which side a wall is on (1460)
1244 LET X = X + U2
1246 IF X >= 12 THEN 1252
1248 LET X = 12
1250 LET U2 = 0
1252 GOSUB 1360
1254 IF X <= 100 THEN 1260
1256 LET Z = X - 100
1258 GOSUB 1380
1260 GOSUB 1460
1261 IF G = 2 THEN 1346
1262 REM ---- stand on the highest block top under the box at or below the feet
1264 LET Z4 = S8 + X - 12
1266 LET Z3 = Y
1268 GOSUB 1950
1270 LET P1 = Z
1272 LET Q6 = Z
1274 LET Z4 = S8 + X + 12
1276 LET Z3 = Y
1278 GOSUB 1950
1280 IF Z <= P1 THEN 1282
1281 LET P1 = Z
1282 IF G = 0 THEN 1300
1284 IF P1 >= Y - .5 THEN 1290
1286 REM off an edge: falling, a jump still allowed for 2 ticks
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
1320 IF Z2 < P1 THEN 1342
1322 IF Y > P1 THEN 1342
1324 LET Y = P1
1326 LET V = 0
1328 LET G = 1
1329 GOTO 1490
1330 REM going up: the head (row Y + 14) in a block stops under it
1331 LET Z6 = Y + 14
1332 LET Z7 = Z6
1333 LET Z4 = S8 + X - 12
1334 GOSUB 1970
1335 IF Z = 1 THEN 1338
1336 LET Z4 = S8 + X + 12
1337 GOSUB 1970
1338 IF Z = 0 THEN 1490
1339 LET Y = D9 * INT(Z6 / D9) - 15
1340 LET V = 0
1341 GOTO 1490
1342 IF Y < -40 THEN 1400
1344 GOTO 1490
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
1368 LET U2 = 0
1369 RETURN
1370 LET Z4 = S8 + X - 12
1371 GOSUB 1970
1372 IF Z = 0 THEN 1376
1374 LET X = 16 * INT(Z4 / 16) + 16 - S8 + 12.01
1375 LET U2 = 0
1376 RETURN
1380 REM ---- the camera moves Z columns on: everything on screen Z back
1382 LET S8 = S8 + Z
1384 LET X = X - Z
1386 LET O1 = O1 - Z
1388 LET T1 = T1 - Z
1390 LET T3 = T3 - Z
1392 FOR I = 1 TO 4
1394 LET L1(I) = L1(I) - Z
1396 LET L7(I) = L7(I) - Z
1398 NEXT I
1399 RETURN
1400 REM ---- fallen out of the world: back where it last stood on both feet
1401 REM (Q7, Q5; on the screen), else on the nearest block top to it (1560);
1402 REM blinking and safe
1403 LET Z4 = Q7
1404 IF Z4 >= S8 + 12 THEN 1406
1405 LET Z4 = S8 + 12
1406 LET Z3 = Q5 + 1
1407 GOSUB 1950
1408 IF Z >= Q5 - .5 THEN 1413
1409 LET D1 = Z4
1410 GOSUB 1560
1411 LET Z4 = D4
1412 LET Z = D5
1413 LET X = Z4 - S8
1414 LET Y = Z
1415 LET V = 0
1416 LET U2 = 0
1417 LET G = 1
1418 LET H = 36
1419 RETURN
1460 REM ---- U3: 1 if a block is within 3 columns right of the box (between
1461 REM the rows 2 above its feet and 1 below its head), -1 if left, else 0
1462 LET U3 = 0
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
1500 REM ---- the dash (A 3), kicked off a rock: D3 1 flying at the oni's middle
1501 REM 16 columns a tick (40 ticks at most); reached, the blow lands (2400)
1502 REM unless it is already knocked back, and D3 2 flies back in 16 ticks along
1503 REM an arc 10 rows high from (E3, E4) to the spot to land on, D4 (a world
1504 REM column) and D5 (1560). E5 counts those ticks. The camera stays still
1506 IF D3 = 2 THEN 1540
1508 LET Z1 = O1 - X
1510 LET Z2 = (O2 + 8 - Y - 7.5) * 2.4
1512 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1514 IF Z3 <= 16 THEN 1526
1516 IF A1 > 40 THEN 1530
1518 LET X = X + 16 * Z1 / Z3
1520 LET Y = Y + 16 * Z2 / Z3 / 2.4
1522 LET F1 = SGN(Z1)
1524 RETURN
1526 IF K1 = 3 THEN 1530
1528 GOSUB 2400
1530 GOSUB 1560
1532 LET D3 = 2
1534 LET E3 = X
1536 LET E4 = Y
1538 LET E5 = 0
1539 RETURN
1540 LET E5 = E5 + 1
1542 LET Z = E5 / 16
1544 LET X = E3 + (D4 - S8 - E3) * Z
1546 LET Y = E4 + (D5 - E4) * Z + 40 * Z * (1 - Z)
1548 IF E5 < 16 THEN 1558
1550 LET X = D4 - S8
1551 LET Y = D5
1552 LET G = 1
1553 LET V = 0
1554 LET U2 = 0
1555 LET R = 0
1556 LET A = 0
1557 LET F1 = 1
1558 RETURN
1560 REM ---- D4, D5: the middle of the cell column nearest to world column D1
1561 REM (where the dash set out) with a top to land on, on the screen: its
1562 REM highest cell, D5 its top. Columns out from D1's, ahead first; else the
1563 REM spot it last stood on
1564 LET E6 = 0
1566 LET E7 = INT((E6 + 1) / 2)
1568 IF E6 - INT(E6 / 2) * 2 = 0 THEN 1572
1570 LET E7 = -E7
1572 LET Z4 = 16 * (INT(D1 / 16) - E7) + 8
1574 IF Z4 < S8 + 12 THEN 1584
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
1600 REM ---- the blow (tick 2 of a strike): on the oni if it swings within reach
1602 IF Q8 <> 1 THEN 1690
1604 IF K1 <> 2 THEN 1690
1606 GOSUB 2400
1690 RETURN
1700 REM ---- U on a rock: kick off it at the oni (the dash), the rock sent
1701 REM flying back and down; D1 is where it set out from
1702 LET A = 3
1704 LET A1 = 0
1706 LET D3 = 1
1708 LET D1 = S8 + X
1710 LET L5(Q4) = 2
1712 LET L3(Q4) = -8
1714 LET L4(Q4) = -2
1716 LET L7(Q4) = L1(Q4)
1718 LET L8(Q4) = L2(Q4)
1720 LET G = 0
1722 LET V = 0
1724 LET U2 = 0
1726 RETURN
1950 REM ---- Z = the top (world row) of the highest cell at world column Z4
1951 REM whose top is at or below row Z3 (half a row of slack), -999 if none.
1952 REM Cell row R (0 to 19) has its top at world row 8(14 - R)
1953 LET Z5 = INT(Z4 / 16)
1954 LET Z5 = Z5 - INT(Z5 / 128) * 128
1955 LET Z = -999
1956 LET Z8 = 14 - INT((Z3 + .5) / D9)
1958 IF Z8 >= 0 THEN 1960
1959 LET Z8 = 0
1960 IF Z8 > 19 THEN 1966
1961 IF MID$(Y$(Z5), Z8 + 1, 1) <> "0" THEN 1964
1962 LET Z8 = Z8 + 1
1963 GOTO 1960
1964 LET Z = D9 * (14 - Z8)
1966 RETURN
1970 REM ---- Z = 1 if a cell at world column Z4 holds any of world rows Z6 to
1971 REM Z7 (Z6 the lower), else 0. Below row 19 counts as row 19
1972 LET Z5 = INT(Z4 / 16)
1973 LET Z5 = Z5 - INT(Z5 / 128) * 128
1974 LET Z = 0
1975 LET Z8 = 13 - INT(Z7 / D9)
1976 LET Z1 = 13 - INT(Z6 / D9)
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
2000 REM ---- the oni keeps to its place O5 on the right of the screen (O1 its
2001 REM column, O2 its row, O3 its facing): it runs there as the hero runs
2002 REM (2100), after the camera as it moves on and back after every leap and
2003 REM every knock. Every O9 ticks it stops to lift a rock (O8 ticks, thrown
2004 REM with 3 to go) or leaps in to swing its club (2300); O6 ticks left
2005 REM stunned, standing. N7 1 once its lives are gone: then it stands still
2006 REM until the hero reaches it
2007 LET E = E + 1
2008 IF N7 > 0 THEN 2080
2009 LET V3 = V3 - SGN(V3)
2010 IF K1 > 0 THEN 2300
2011 LET R9 = O5
2012 LET R0 = 4
2013 LET Q9 = 1
2014 IF O6 = 0 THEN 2017
2015 LET O6 = O6 - 1
2016 LET R9 = O1
2017 GOSUB 2100
2018 IF O6 > 0 THEN 2028
2020 IF O8 = 0 THEN 2030
2022 LET O8 = O8 - 1
2024 IF O8 <> 3 THEN 2028
2026 GOSUB 2600
2028 RETURN
2030 LET O9 = O9 - 1
2032 IF O9 > 0 THEN 2028
2034 REM time for an act: a leap in (1 in 3, from 120 or more ahead), else a
2035 REM rock
2036 LET O9 = 36 + INT(RND * 48)
2038 IF O1 - X < 120 THEN 2050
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
2085 IF A = 3 THEN 2098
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
2108 REM column Q0 (where it means to land); N5 1 a jump this tick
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
2122 GOSUB 2200
2123 GOTO 2130
2124 IF Q9 = 0 THEN 2130
2125 GOSUB 2260
2130 IF R5 = 0 THEN 2134
2131 LET R5 = R5 - 1
2132 LET Z9 = R6
2133 GOTO 2140
2134 IF N0 = 0 THEN 2140
2136 IF (S8 + O1 - Q0) * SGN(Z9) < 0 THEN 2140
2137 LET Z9 = 0
2140 IF N5 = 0 THEN 2146
2141 LET N5 = 0
2142 LET R1 = J8
2143 LET R2 = 0
2146 LET O1 = O1 + Z9
2147 GOSUB 2244
2148 GOSUB 2280
2149 REM the highest block top under its box (either side or the middle), at
2150 REM or below its feet: stood on, or come down on
2151 LET Z2 = -999
2152 LET Z3 = O2
2153 FOR K0 = -12 TO 12 STEP 12
2154 LET Z4 = S8 + O1 + K0
2155 GOSUB 1950
2156 IF Z <= Z2 THEN 2158
2157 LET Z2 = Z
2158 NEXT K0
2159 IF R2 = 0 THEN 2163
2160 IF Z2 >= O2 - .5 THEN 2198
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
2173 IF Z3 < Z2 THEN 2193
2174 IF O2 > Z2 THEN 2193
2175 LET O2 = Z2
2176 LET R1 = 0
2177 LET R2 = 1
2178 RETURN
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
2191 RETURN
2192 REM fallen out of the world: back from the sky (2730)
2193 IF O2 >= -40 THEN 2198
2194 GOSUB 2730
2198 RETURN
2200 REM ---- on the blocks, heading R4: a block ahead (within 8 columns of
2201 REM the box) between its feet and head: a jump, over it or onto it.
2202 REM Within 4 of an edge: a drop to blocks below is walked off; over a
2203 REM hole it looks 7 cell columns on for a top it can jump to (40 rows up
2204 REM at most, with room above it) and jumps, to come down over its near
2205 REM end (Q0); none, but a wall: it jumps at the wall to climb it (K3);
2206 REM neither: it waits at the edge
2207 IF R4 = 0 THEN 2239
2208 LET Z6 = O2 + 1
2209 LET Z7 = O2 + 14
2210 LET Z4 = S8 + O1 + R4 * 20
2211 GOSUB 1970
2212 IF Z = 0 THEN 2215
2213 LET N5 = 1
2214 RETURN
2215 LET Z4 = S8 + O1 + R4 * 16
2216 LET Z3 = O2
2217 GOSUB 1950
2218 IF Z >= O2 - .5 THEN 2239
2219 IF Z > -999 THEN 2489
2220 LET Z2 = INT(Z4 / 16)
2221 FOR K0 = 1 TO 7
2222 LET Z4 = 16 * (Z2 + K0 * R4) + 8
2223 LET Z3 = O2 + 40
2224 GOSUB 1950
2225 IF Z = -999 THEN 2236
2226 LET Z6 = Z + 1
2227 LET Z7 = Z + 14
2228 GOSUB 1970
2229 IF Z = 1 THEN 2233
2230 LET Q0 = Z4 + 6 * R4
2231 LET N0 = 1
2232 GOTO 2235
2233 LET R7 = 1
2234 LET K3 = R4
2235 LET K0 = 7
2236 NEXT K0
2237 IF N0 + R7 > 0 THEN 2241
2238 LET Z9 = 0
2239 RETURN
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
2260 REM ---- in the air: a jump meant to come down over Q0 heads there (2457);
2261 REM on a wall it heads into (any, climbing), once slow, it kicks off (2440)
2262 IF R7 + 1 - N0 <> 0 THEN 2264
2263 GOSUB 2457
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
2300 REM ---- the leap: K1 1 the oni leaps in (20 rows up) toward 44 columns
2301 REM ahead of the hero, 7 a tick, and swings once it stands there (or
2302 REM after 36 ticks); 2 swings, creeping on, the club coming down on tick
2303 REM 10 of 18; 3 knocked back by a blow, a hop toward 40 right of its
2304 REM place (10 ticks); 4 runs back to its place (48 ticks at most), then
2305 REM after a knock stands stunned for 12 ticks (K5 1). K2 counts the
2306 REM ticks; K4 0 (it is drawn where it is)
2310 LET K2 = K2 + 1
2312 LET K4 = 0
2313 LET Q9 = 1
2314 ON K1 GOTO 2320, 2340, 2360, 2380
2320 LET R9 = X + 44
2321 LET R0 = 7
2322 IF K2 > 1 THEN 2327
2323 GOSUB 2464
2324 IF K1 = 0 THEN 2333
2327 GOSUB 2100
2328 IF K2 >= 36 THEN 2331
2329 IF R2 = 0 THEN 2398
2330 IF ABS(O1 - R9) > 8 THEN 2398
2331 LET K1 = 2
2332 LET K2 = 0
2333 RETURN
2340 LET R9 = X + 44
2341 LET R0 = 1
2342 LET Q9 = 0
2343 GOSUB 2100
2344 IF K2 <> 10 THEN 2348
2346 GOSUB 2900
2348 IF K2 < 18 THEN 2398
2350 LET K1 = 4
2352 LET K2 = 0
2354 LET K5 = 0
2356 LET O3 = 1
2358 RETURN
2360 LET R9 = O1 + V2 * V1
2361 LET R0 = 99
2362 LET Q9 = 0
2363 LET N0 = 0
2364 IF K2 > 1 THEN 2367
2365 LET R1 = 3
2366 LET R2 = 0
2367 GOSUB 2100
2368 IF K1 <> 3 THEN 2398
2369 LET V1 = V1 - .3
2370 IF V1 > 0 THEN 2398
2371 LET V1 = 0
2372 IF R2 = 0 THEN 2398
2373 LET K1 = 4
2374 LET K2 = 0
2375 LET K5 = 1
2376 LET O3 = 1
2379 RETURN
2380 LET R9 = O5
2381 LET R0 = 6
2382 GOSUB 2100
2384 IF K2 >= 48 THEN 2387
2385 IF R2 = 0 THEN 2398
2386 IF ABS(O1 - O5) > 4 THEN 2398
2387 LET R7 = 0
2388 LET K1 = 0
2390 IF K5 = 0 THEN 2398
2392 LET O6 = 12
2398 RETURN
2400 REM ---- a blow lands on the oni (the dash, or a strike while it swings),
2401 REM unless it is blinking back from the sky: the throw or swing is broken
2402 REM and it is knocked back (K1 3, 2800); the cut drawn
2403 IF V3 > 0 THEN 2424
2404 GOSUB 2800
2405 LET K1 = 3
2406 LET K2 = 0
2408 LET O3 = -1
2410 LET O6 = 0
2412 LET O8 = 0
2414 LET T1 = X
2416 LET T2 = Y + 7.5
2418 LET T3 = O1
2420 LET T4 = O2 + 8
2422 LET T5 = 4
2424 RETURN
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
2464 REM ---- the leap's landing: the cell column nearest the one 44 columns
2465 REM ahead of the hero, 6 cells either way, with a top 20 rows up at most;
2466 REM Q0 its middle, and the leap (4 up). None: a rock instead
2467 LET N0 = 0
2468 LET Z2 = INT((S8 + X + 44) / 16)
2469 FOR K0 = 0 TO 12
2470 LET Z4 = 16 * (Z2 + INT((K0 + 1) / 2) * (2 * (K0 - 2 * INT(K0 / 2)) - 1)) + 8
2471 LET Z3 = O2 + 20
2472 GOSUB 1950
2473 IF Z = -999 THEN 2477
2474 LET Q0 = Z4
2475 LET N0 = 1
2476 LET K0 = 12
2477 NEXT K0
2478 IF N0 = 1 THEN 2483
2479 LET K1 = 0
2480 LET O8 = 12
2481 LET O3 = 1
2482 RETURN
2483 IF R2 = 0 THEN 2486
2484 LET R1 = 4
2485 LET R2 = 0
2486 RETURN
2487 REM a drop: walked off, to come down over the near end of the column
2488 REM past the edge (Q0)
2489 LET Q0 = 16 * INT(Z4 / 16) + 8 + 6 * R4
2490 LET N0 = 1
2491 RETURN
2500 REM ---- the rocks: bricks 3 cells wide and 1 high (48 columns by 8
2501 REM rows). L5 0 none, 1 bouncing, 2 kicked away. L1 the middle of its
2502 REM bottom (on screen), L2 the row under it (its top is 8 above), L3 and
2503 REM L4 its speed; it bounces 24 rows high off the top of a block under its
2504 REM left end, middle or right end, and is lost against a block's side. The
2505 REM rock the hero stands on (Q4) carries it
2506 FOR I = 1 TO 4
2507 ON L5(I) + 1 GOTO 2590, 2510, 2560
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
2555 IF X >= 12 THEN 2557
2556 LET X = 12
2557 GOSUB 1360
2558 GOTO 2590
2560 REM kicked away: straight on through everything until it leaves
2562 LET L1(I) = L1(I) + L3(I)
2564 LET L2(I) = L2(I) + L4(I)
2575 IF L1(I) < -40 THEN 2579
2576 IF L1(I) > 520 THEN 2579
2577 IF ABS(L2(I) - 30) > 130 THEN 2579
2578 GOTO 2590
2579 LET L5(I) = 0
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
2640 RETURN
2700 REM ---- the cut fades; then the lock (Q8): 2 on the oni while the hero
2701 REM stands on a rock (U kicks off it at the oni), 1 on the oni while it
2702 REM swings within 64 columns (U breaks the blow), else 0
2704 IF T5 = 0 THEN 2708
2706 LET T5 = T5 - 1
2708 LET Q8 = 0
2710 IF N7 > 0 THEN 2790
2712 IF G <> 2 THEN 2716
2714 LET Q8 = 2
2715 RETURN
2716 IF K1 <> 2 THEN 2790
2718 IF ABS(O1 - X) > 64 THEN 2790
2720 LET Q8 = 1
2721 RETURN
2730 REM ---- the oni fell out of the world: knocked off (K1 3) it loses a life
2731 REM (the last: beaten, N7 1, it stands still where it comes down). It
2732 REM drops back from the top of the screen over the cell column nearest
2733 REM its place with a top (8 cells either way, Q0), blinking 48 ticks (V3)
2734 IF K1 <> 3 THEN 2738
2735 LET N6 = N6 - 1
2736 IF N6 > 0 THEN 2738
2737 LET N7 = 1
2738 LET K1 = 0
2739 LET K5 = 0
2740 LET Z2 = INT((S8 + O5) / 16)
2741 LET Q0 = 16 * Z2 + 8
2742 FOR K0 = 0 TO 16
2743 LET Z4 = 16 * (Z2 + INT((K0 + 1) / 2) * (2 * (K0 - 2 * INT(K0 / 2)) - 1)) + 8
2744 LET Z3 = 999
2745 GOSUB 1950
2746 IF Z = -999 THEN 2749
2747 LET Q0 = Z4
2748 LET K0 = 16
2749 NEXT K0
2750 LET O1 = Q0 - S8
2751 LET O2 = 96
2752 LET R1 = 0
2753 LET R2 = 0
2754 LET R5 = 0
2755 LET R7 = 0
2756 LET N0 = 1
2757 LET V3 = 48
2758 LET O3 = 1
2759 LET O6 = 0
2760 LET O8 = 0
2761 RETURN
2790 RETURN
2800 REM ---- the knock: V2 the way (away from the hero), V1 the least speed
2801 REM that carries the whole box over the nearest cliff that way (2 cell
2802 REM columns side by side with no top 12 rows up from its feet or lower,
2803 REM 40 cells on at most, not past the ground made so far, U4). It slows
2804 REM .3 a tick, so a speed V goes about V * V / .6 + V / 2. No cliff: 4
2805 LET V2 = 1
2806 IF O1 >= X THEN 2808
2807 LET V2 = -1
2808 LET V1 = 4
2809 LET Z2 = INT((S8 + O1) / 16)
2810 LET Z9 = 0
2811 FOR K0 = 0 TO 40
2812 LET Z4 = 16 * (Z2 + K0 * V2) + 8
2813 LET Z3 = O2 + 12
2814 GOSUB 1950
2815 IF Z2 + K0 * V2 < U4 THEN 2817
2816 LET Z = 0
2817 IF Z = -999 THEN 2820
2818 LET Z9 = 0
2819 GOTO 2829
2820 LET Z9 = Z9 + 1
2821 IF Z9 < 2 THEN 2829
2822 REM Z the way to go: to 13 past the near edge of the first empty column
2823 LET Z = 16 * (Z2 + (K0 - 1) * V2) + 8 - 8 * V2
2824 LET Z = (Z + 13 * V2 - S8 - O1) * V2
2825 IF Z >= 1 THEN 2827
2826 LET Z = 1
2827 LET V1 = (SQR(.09 + 2.4 * Z) - .3) / 2 + .1
2828 LET K0 = 40
2829 NEXT K0
2830 RETURN
2850 REM ---- bouncing rock I meets the hero: landed on from above (the hero's
2851 REM feet, E2 before it moved, were not below the rock's top, E1 + 8
2852 REM before it moved, and they overlap by 5 columns or more) it is stood
2853 REM on; anything else is a hit, unless the hero is safe or dashing
2854 IF L5(I) <> 1 THEN 2898
2858 IF ABS(L1(I) - X) > 36 THEN 2898
2860 IF L2(I) + 8 < Y THEN 2898
2862 IF L2(I) > Y + 14 THEN 2898
2864 IF A = 3 THEN 2898
2866 IF E2 < E1 + 7 THEN 2880
2868 IF ABS(L1(I) - X) > 31 THEN 2880
2870 LET Y = L2(I) + 8
2872 LET V = 0
2874 LET G = 2
2876 LET Q4 = I
2877 LET U5 = 0
2878 RETURN
2880 IF H > 0 THEN 2898
2884 GOSUB 2960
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
2971 LET Q2 = 0
2972 LET V = 3
2974 LET G = 0
2980 RETURN
2990 REM ---- no rocks
2992 FOR I = 1 TO 4
2994 LET L5(I) = 0
2995 NEXT I
2998 RETURN
3000 REM ---- the ground, a column of 20 cells at a time (screen column X is
3001 REM world column S8 + X; cell column K is columns 16K to 16K + 15):
3002 REM Y$(K mod 128) holds the last 128 round, a character a cell from the top
3003 REM (row 0) down, 0 empty. Row R's top is world row 8(14 - R): row 14 is the
3004 REM ground's top. U4 is the next column; while it is less than 1120 ahead a
3005 REM whole piece is made, as in coparkour's level: slabs one cell thick at
3006 REM row U6 (kept to rows 6 to 16), after holes, up or down a cell or two;
3007 REM walls to kick off. The hero jumps 5 cells up and about 5 across. U7
3008 REM columns of flat ground come first
3010 IF 16 * U4 >= S8 + 1120 THEN 3098
3012 IF U7 = 0 THEN 3020
3014 LET Z$ = "00000000000000111111"
3016 GOSUB 3400
3018 LET U7 = U7 - 1
3019 GOTO 3010
3020 REM the piece U8, as often as in coparkour (its spikes, fork and flat all
3021 REM made flat; no shaft): 1 flat (40 in 100), 2 stairs (14), 3 pillars
3022 REM (12), 4 a long jump (11), 5 a high road (9), 6 a wall (7), 7 a gate (7)
3023 LET Z = RND
3024 LET U8 = 1
3025 IF Z < .4 THEN 3060
3026 LET U8 = 2
3027 IF Z < .54 THEN 3060
3028 LET U8 = 3
3029 IF Z < .66 THEN 3060
3030 LET U8 = 4
3031 IF Z < .77 THEN 3060
3032 LET U8 = 5
3033 IF Z < .86 THEN 3060
3034 LET U8 = 6
3035 IF Z < .93 THEN 3060
3036 LET U8 = 7
3060 ON U8 GOTO 3100, 3120, 3150, 3170, 3190, 3220, 3300
3098 RETURN
3100 REM flat: a hole of 1 to 3, then 5 to 12 cells up to 2 rows up or down
3102 LET Z1 = 1 + INT(RND * 3)
3104 LET Z2 = INT(RND * 5) - 2
3106 LET Z3 = 5 + INT(RND * 8)
3108 GOSUB 3350
3110 GOTO 3010
3120 REM stairs: 3 to 5 steps of 2 to 4 cells after holes of 1 or 2, all 1 or
3121 REM 2 rows up (55 in 100) or all 1 or 2 rows down
3122 LET U9 = 3 + INT(RND * 3)
3124 LET Z9 = -1
3126 IF RND < .55 THEN 3130
3128 LET Z9 = 1
3130 LET Z1 = 1 + INT(RND * 2)
3132 LET Z2 = Z9 * (1 + INT(RND * 2))
3134 LET Z3 = 2 + INT(RND * 3)
3136 GOSUB 3350
3138 LET U9 = U9 - 1
3140 IF U9 > 0 THEN 3130
3142 GOTO 3010
3150 REM pillars: 3 to 5 tops of 2 cells after holes of 2 or 3, each up to 2
3151 REM rows up or down
3152 LET U9 = 3 + INT(RND * 3)
3154 LET Z1 = 2 + INT(RND * 2)
3156 LET Z2 = INT(RND * 5) - 2
3158 LET Z3 = 2
3160 GOSUB 3350
3162 LET U9 = U9 - 1
3164 IF U9 > 0 THEN 3154
3166 GOTO 3010
3170 REM the long jump: a hole of 4 or 5, then 8 to 12 cells level or up to 2
3171 REM rows down
3172 LET Z1 = 4 + INT(RND * 2)
3174 LET Z2 = INT(RND * 3)
3176 LET Z3 = 8 + INT(RND * 5)
3178 GOSUB 3350
3180 GOTO 3010
3190 REM the high road: 2 or 3 slabs of 4 to 8 cells after holes of 1 or 2, the
3191 REM first 2 or 3 rows up, the others a row up, level or down
3192 LET U9 = 2 + INT(RND * 2)
3194 LET Z2 = -2 - INT(RND * 2)
3196 LET Z1 = 1 + INT(RND * 2)
3198 LET Z3 = 4 + INT(RND * 5)
3200 GOSUB 3350
3202 LET Z2 = INT(RND * 3) - 1
3204 LET U9 = U9 - 1
3206 IF U9 > 0 THEN 3196
3208 GOTO 3010
3220 REM the wall: after a hole of 1 to 3, a slab (row 12 or lower) of 3 or 4
3221 REM cells, a wall 6 cells high (48 rows) standing on it, too high to jump:
3222 REM kick off it; then 4 to 6 cells more
3224 LET Z1 = 1 + INT(RND * 3)
3226 LET Z2 = INT(RND * 5) - 2
3228 IF U6 + Z2 >= 12 THEN 3232
3230 LET Z2 = 12 - U6
3232 LET Z3 = 3 + INT(RND * 2)
3234 GOSUB 3350
3236 LET Z$ = LEFT$(B0$, U6 - 6) + "1111111" + LEFT$(B0$, 19 - U6)
3238 GOSUB 3400
3240 LET Z1 = 0
3242 LET Z2 = 0
3244 LET Z3 = 4 + INT(RND * 3)
3246 GOSUB 3350
3248 GOTO 3010
3300 REM the gate: after a hole of 1 to 3, 6 to 8 cells at row 12 to 14; a hole
3301 REM of 4; a pillar 2 cells wide from row 6 to the bottom, too high to jump
3302 REM (climb it by kicking off it); a hole of 4; 6 to 10 cells up to 2 rows
3303 REM up or down (not above row 12)
3304 LET Z1 = 1 + INT(RND * 3)
3306 LET Z2 = 12 + INT(RND * 3) - U6
3308 LET Z3 = 6 + INT(RND * 3)
3310 GOSUB 3350
3312 LET Z1 = 4
3314 LET Z$ = B0$
3316 GOSUB 3410
3318 LET Z$ = "00000011111111111111"
3319 LET Z1 = 2
3320 GOSUB 3410
3322 LET Z1 = 4
3324 LET Z2 = INT(RND * 5) - 2
3326 IF U6 + Z2 >= 12 THEN 3330
3328 LET Z2 = 12 - U6
3330 LET Z3 = 6 + INT(RND * 5)
3332 GOSUB 3350
3334 GOTO 3010
3350 REM ---- Z1 holes, then Z3 slabs one cell thick at row U6 + Z2 (kept to
3351 REM rows 6 to 16)
3352 LET U6 = U6 + Z2
3354 IF U6 >= 6 THEN 3358
3356 LET U6 = 6
3358 IF U6 <= 16 THEN 3362
3360 LET U6 = 16
3362 LET Z$ = B0$
3364 GOSUB 3410
3366 LET Z1 = Z3
3368 LET Z$ = LEFT$(B0$, U6) + "1" + LEFT$(B0$, 19 - U6)
3370 GOSUB 3410
3372 RETURN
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
3437 LET X$ = Y$(X6)
3438 FOR X3 = 6 TO 17
3439 LET T$ = "0"
3440 IF MID$(X$, X3 + 1, 1) = "0" THEN 3442
3441 LET T$ = CHR$(196 - ASC(MID$(X$, X3, 1)) - 2 * ASC(MID$(X$, X3 + 2, 1)))
3442 LET L$(X3) = LEFT$(L$(X3), X6) + T$ + MID$(L$(X3), X6 + 2)
3443 NEXT X3
3444 LET X5 = X5 + 1
3445 LET X4 = X4 - 1
3446 GOTO 3434
3450 RETURN
4000 REM ---- draw. Screen row J shows world row C1 - J + 2: rows 2 to 84 sky,
4001 REM 85 to 124 the mountains (A$, passing at a third of the run), then the
4002 REM ground. A row is three strings of 160: V$(J, 0) to V$(J, 2)
4004 LET Z = INT(S8 / 3)
4006 LET Z1 = Z - INT(Z / 160) * 160
4008 LET Z2 = Z1 + 80 - INT((Z1 + 80) / 160) * 160
4012 FOR J = 2 TO 84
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
4047 REM for kind 0. A row the same as the last one split (F0$) keeps its pieces
4048 LET S7 = INT(S8)
4050 LET P2 = INT(S7 / 16)
4052 LET P6 = 16 * P2 - S7
4053 LET F0$ = ""
4054 LET X2 = P2 - INT(P2 / 128) * 128
4055 FOR B9 = 6 TO 17
4056 IF X2 > 97 THEN 4059
4057 LET W$ = MID$(L$(B9), X2 + 1, 31) + "9"
4058 GOTO 4060
4059 LET W$ = MID$(L$(B9), X2 + 1) + LEFT$(L$(B9), X2 - 97) + "9"
4060 IF W$ = E$ THEN 4118
4061 IF W$ = F0$ THEN 4064
4062 GOSUB 6800
4063 LET F0$ = W$
4064 LET Z7 = 13 + D9 * B9
4066 FOR P5 = 0 TO 7
4068 LET J = Z7 + P5
4070 IF J > 150 THEN 4118
4071 LET X7 = K8 * INT(ABS(P5 - 3.5) / 2.5)
4082 FOR P7 = 0 TO 2
4084 IF W5(P7) = 0 THEN 4114
4086 LET Z$ = ""
4088 FOR P8 = 1 TO W4(P7)
4090 IF W3(P7, P8) = 0 THEN 4096
4092 LET Z$ = Z$ + MID$(N$(P5, W3(P7, P8)), W1(P7, P8), W2(P7, P8))
4094 GOTO 4098
4096 LET Z$ = Z$ + MID$(V$(J, P7), W1(P7, P8), W2(P7, P8))
4098 NEXT P8
4100 IF X7 = 0 THEN 4104
4102 GOSUB 6950
4104 LET V$(J, P7) = Z$
4114 NEXT P7
4116 NEXT P5
4118 NEXT B9
4120 REM kicked rocks' trails, the dash's line to the oni, the cut
4130 FOR I = 1 TO 4
4132 IF L5(I) <> 2 THEN 4141
4134 LET G5 = L7(I)
4135 LET G6 = L8(I) + 3
4136 LET G7 = L1(I)
4137 LET G8 = L2(I) + 3
4138 LET G$ = ":"
4139 LET G9 = 4
4140 GOSUB 6100
4141 NEXT I
4149 IF Q8 <> 2 THEN 4170
4152 LET G5 = X
4154 LET G6 = Y + 7.5
4156 LET G7 = O1
4158 LET G8 = O2 + 8
4160 LET G$ = "."
4162 LET G9 = 6
4164 GOSUB 6100
4170 IF T5 = 0 THEN 4300
4172 LET G5 = T1
4174 LET G6 = T2
4176 LET G7 = T3
4178 LET G8 = T4
4180 LET G$ = ""
4182 GOSUB 6100
4300 REM the rocks: bricks of the ground's stone, 3 cells (48 columns by 8 rows),
4301 REM outlined all round with the corners cut in a pixel, each row laid from
4302 REM 24 left of the middle, the top row at world row L2 + 8
4303 FOR I = 1 TO 4
4304 IF L5(I) = 0 THEN 4330
4306 LET C2 = INT(L1(I) + .5) - 24
4308 LET Z7 = C1 - INT(L2(I) + .5) - 6
4310 FOR P5 = 0 TO 7
4312 LET J = Z7 + P5
4314 LET C = C2
4315 LET Z$ = "ll" + MID$(P$(P5), 3, 44) + "ll"
4316 IF P5 = 1 THEN 4324
4317 IF P5 = 6 THEN 4324
4318 IF P5 = 0 THEN 4321
4319 IF P5 < 7 THEN 4326
4321 LET C = C2 + 2
4322 LET Z$ = LEFT$(O$, 44)
4323 GOTO 4326
4324 LET Z$ = "llll" + MID$(P$(P5), 5, 40) + "llll"
4326 GOSUB 6000
4328 NEXT P5
4330 NEXT I
4400 REM the oni: m_walk running on with the camera (a frame every 4 ticks),
4401 REM m_drop lifting the rock (thrown at the end of frame 3), m_attack
4402 REM swinging (drawn facing left, never mirrored), m_stand otherwise; blinking when stunned or knocked back,
4403 REM seeing stars when stunned or beaten. K4 lifts it in a leap
4404 IF V3 - INT(V3 / 4) * 4 >= 2 THEN 4470
4405 IF O6 = 0 THEN 4408
4406 IF O6 - INT(O6 / 4) * 4 < 1 THEN 4470
4407 GOTO 4410
4408 IF K1 <> 3 THEN 4410
4409 IF K2 - INT(K2 / 2) * 2 = 1 THEN 4470
4410 LET A9 = 3
4411 LET F9 = 1
4412 IF N7 > 0 THEN 4430
4414 IF K1 = 2 THEN 4440
4415 IF K1 > 0 THEN 4430
4416 IF O6 > 0 THEN 4430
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
4470 LET Q3 = S8
4471 IF O6 > 0 THEN 4473
4472 IF N7 = 0 THEN 4500
4473 LET J = C1 - INT(O2 + .5) - 17
4474 LET C = INT(O1 + .5) - 5
4476 LET Z$ = MID$("*  .  *  .  *  .  ", 1 + INT(S9 / 3) - INT(S9 / 9) * 3, 11)
4478 GOSUB 6000
4500 REM the hero: s_run while running (3 pictures, a frame every 4 ticks),
4502 REM s_jump in the air, s_attack striking (1 on tick 1, 2 on ticks 2-3, 3
4503 REM on ticks 4-6) and on the first 6 ticks back from the dash's blow,
4504 REM s_stand otherwise; blinking while it is safe after a hit
4505 IF H - INT(H / 2) * 2 = 1 THEN 4600
4506 LET A9 = 1
4508 LET F9 = 1
4510 IF A = 2 THEN 4570
4511 IF A = 3 THEN 4530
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
4530 LET A9 = 8
4532 IF D3 = 1 THEN 4570
4534 IF E5 >= 6 THEN 4570
4536 LET A9 = 9
4538 LET F9 = 3
4570 IF F1 > 0 THEN 4580
4572 LET A9 = A9 + 9
4580 LET Z6 = X
4582 LET Z7 = Y
4584 GOSUB 6200
4600 REM the lock: four corners round the oni, when U on a rock would dash at
4601 REM it or a strike would break its swing
4602 IF Q8 = 0 THEN 4800
4630 LET N1 = INT(O1 + .5) - 17
4632 LET N2 = N1 + 34
4633 LET N3 = C1 - INT(O2 + K4 + .5) - 15
4634 LET N4 = N3 + 17
4635 GOSUB 6700
4800 REM the status row, and the messages of the title and the end
4802 LET Z = N6
4804 GOSUB 6300
4806 LET M$ = " ONI CHASE   |   ONI LIFE " + Z$ + "   TIME "
4820 GOSUB 6400
4822 LET M$ = M$ + Z$ + "   |   A/D RUN   W/SPACE JUMP (AND KICK OFF WALLS)   U STRIKE (ON A ROCK: DASH AT THE ONI)"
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
4846 LET M$ = "RUN AFTER IT WITH A AND D OVER THE BLOCKS. W OR SPACE JUMPS UP ONE BLOCK; JUMP AT A WALL AND HOLD TOWARD IT TO SLIDE DOWN SLOWLY, JUMP AGAIN TO KICK OFF IT."
4848 LET J = 39
4850 GOSUB 6500
4852 LET M$ = "IT THROWS BOUNCING ROCKS BACK. A ROCK HURTS FROM THE SIDE, BUT LAND ON ONE AND IT CARRIES YOU: JUMP ON FROM IT, OR PRESS U TO KICK OFF IT AT THE ONI (THE DOTS) AND STRIKE."
4854 LET J = 45
4856 GOSUB 6500
4858 LET M$ = "WHEN IT LEAPS IN TO SWING ITS CLUB, STRIKE IT TO BREAK THE BLOW. THREE DASHES THAT LAND AND IT IS BEATEN: THEN IT STANDS STILL, SO RUN AND CATCH IT."
4860 LET J = 51
4862 GOSUB 6500
4864 LET M$ = "PRESS ANY KEY TO GIVE CHASE"
4866 LET J = 60
4868 GOTO 4898
4870 LET M$ = "*   YOU CAUGHT THE ONI!   *"
4872 LET J = 36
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
6000 REM ---- lay Z$ into screen row J at column C, cut to the screen: a row is
6001 REM V$(J, 0) to V$(J, 2), 160 columns each (a string holds 255 at most). In
6002 REM a colour B5 other than 7, or after anything was, keep it for 4910 too
6003 IF J < 2 THEN 6029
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
6100 REM ---- a straight line from (G5, G6) to (G7, G8), in world columns and
6102 REM rows, drawn with G$ (by its slope when G$ is "") at every G9th step
6104 LET Z1 = G7 - G5
6106 LET Z2 = G8 - G6
6108 LET Z3 = INT(ABS(Z1))
6110 IF ABS(Z2) <= Z3 THEN 6114
6112 LET Z3 = INT(ABS(Z2))
6114 IF Z3 >= 1 THEN 6118
6116 LET Z3 = 1
6118 LET H$ = G$
6120 IF H$ <> "" THEN 6140
6122 LET H$ = "-"
6124 IF ABS(Z1) > 2.5 * ABS(Z2) THEN 6140
6126 LET H$ = "|"
6128 IF ABS(Z1) < ABS(Z2) THEN 6140
6130 LET H$ = "/"
6132 IF Z1 * Z2 > 0 THEN 6140
6134 LET H$ = "\"
6140 FOR Z5 = 0 TO Z3 STEP G9
6142 LET J = C1 - INT(G6 + Z2 * Z5 / Z3 + .5) + 2
6144 LET C = INT(G5 + Z1 * Z5 / Z3 + .5)
6146 LET Z$ = H$
6148 GOSUB 6000
6150 NEXT Z5
6152 LET G9 = 1
6154 RETURN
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
6700 REM ---- four corners of a box: columns N1 to N2, screen rows N3 to N4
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
6722 LET Z$ = "+--"
6724 GOSUB 6000
6726 LET C = N2 - 2
6727 LET Z$ = "--+"
6728 GOSUB 6000
6729 RETURN
6730 LET C = N1
6732 LET Z$ = "|"
6734 GOSUB 6000
6736 LET C = N2
6737 LET Z$ = "|"
6738 GOSUB 6000
6739 RETURN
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
