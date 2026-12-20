10 REM ONI CHASE - a BASIC game for the Jam for All BASIC Dialects #8
20 REM themes: chasing, bouncing, dots and lines. Run after the oni across the
25 REM land. Lines 9000 and up are the art (ART.BAS, made by tools/cli.js pack).
30 WIDTH 480, 150
40 KEY OFF
50 CLS
60 DIM V$(150, 2), K(9), M(9), A$(40), Y$(63), P$(15), M9(17)
61 DIM W1(2, 12), W2(2, 12), W3(2, 12), W4(2), W5(2)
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
145 REM the ground's block, 16 by 16 pixels (32 columns by 16 rows): P$(r) is
146 REM row r (0 the top) of six blocks side by side, 192 columns
147 FOR I = 0 TO 15
148 READ Z$
149 LET P$(I) = ""
150 FOR J = 1 TO 16
151 LET P$(I) = P$(I) + MID$(Z$, J, 1) + MID$(Z$, J, 1)
152 NEXT J
153 LET P$(I) = P$(I) + P$(I) + P$(I)
154 LET P$(I) = P$(I) + P$(I)
155 REM keys, by their numbers K(1) to K(9); the space bar (4) jumps like W (3)
156 NEXT I
160 LET C$ = "ADW SUJIK"
162 FOR I = 0 TO 63
163 LET Y$(I) = "0000000000"
164 NEXT I
165 LET G9 = 1
166 REM the hero's jump: its speed and fall per tick (30 rows high, one block
167 REM up but not two; 78 columns long, over a hole two blocks wide). The
168 REM rocks' fall per tick and bounce (24 rows high); D9 the rows of a block
169 LET D9 = 16
170 LET J8 = 4.9
171 LET F7 = .4
172 LET F8 = .56
173 LET J9 = 5.5
174 REM coparkour's moves in ticks: full speed in about 2.4 ticks on the blocks
175 REM (H1) and 4 in the air (H2), stopped in 2 (H3); sliding down a wall at
176 REM most H4 a tick; a kick off a wall H5 away and H6 up
177 LET H1 = 1.33
178 LET H2 = .8
179 LET H3 = 1.6
180 LET H4 = 1.2
181 LET H5 = 3.6
182 LET H6 = 4.6
185 GOSUB 7000
186 LET W = 1
188 GOSUB 300
190 GOTO 400
191 REM the block, a row of 16 pixels each
192 DATA cccccccccccccccc,cggggggggggggggc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeedeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc
193 DATA cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeddeedc,cgeeeeeeeeedeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cccccccccccccccc
300 REM ---- start a chase: the hero standing at column 100 on the ground, the
301 REM oni a gap of 60 ahead. World row 0 (the ground) is screen row 125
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
334 LET C1 = 123
336 LET P9 = 3.2
338 LET S8 = 0
340 LET O7 = 60
342 LET O1 = 160 + O7 * 2.8
344 LET O2 = 0
346 LET O3 = 1
348 LET O4 = 0
349 LET O5 = 3.2
350 LET O6 = 0
351 LET O0 = 0
352 LET O8 = 0
353 LET O9 = 36
354 LET E = 0
355 LET K1 = 0
356 LET N6 = 3
357 LET N7 = 0
358 LET N8 = 0
359 LET Q8 = 0
360 LET Q9 = 0
361 LET Q7 = 100
362 GOSUB 2990
363 REM the ground from world column -128 on, flat at the ground's height for
364 REM the first 24 blocks (to column 19)
365 LET U4 = -4
366 LET U6 = 7
367 LET U7 = 24
368 LET U9 = 0
369 GOSUB 3000
376 LET L = 0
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
1006 IF H = 0 THEN 1010
1008 LET H = H - 1
1010 REM the action: A 1 strike, 2 hurt; A1 counts its ticks
1012 IF A = 0 THEN 1100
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
1100 REM ---- W or space (the press) is kept for 3 ticks (Q1); U strikes
1110 IF K(3) = 0 THEN 1116
1112 IF M(3) = 1 THEN 1116
1114 LET Q1 = 3
1116 IF K(6) = 0 THEN 1130
1118 IF M(6) = 1 THEN 1130
1120 IF A > 0 THEN 1130
1122 LET A = 1
1124 LET A1 = 0
1126 LET A2 = L
1130 REM ---- A and D (U1 the way held, F1 the way faced): speed up to P9 a
1131 REM tick, by H1 on the blocks or H2 in the air; on the blocks with neither,
1132 REM slow down by H3. Not while hurt, nor for Q2 ticks after a kick off a wall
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
1158 IF Z = 0 THEN 1180
1160 LET Z1 = H2
1162 IF G = 0 THEN 1166
1164 LET Z1 = H1
1166 LET U2 = U2 + Z * Z1
1168 IF ABS(U2) <= P9 THEN 1200
1170 LET U2 = P9 * SGN(U2)
1172 GOTO 1200
1180 IF G = 0 THEN 1200
1182 IF ABS(U2) > H3 THEN 1188
1184 LET U2 = 0
1186 GOTO 1200
1188 LET U2 = U2 - H3 * SGN(U2)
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
1360 REM ---- the hero's box against the blocks: a block beside it between the
1361 REM rows of its feet and head pushes it back out and stops it
1362 LET Z6 = Y + 1
1363 LET Z7 = Y + 14
1364 LET Z4 = S8 + X + 12
1365 GOSUB 1970
1366 IF Z = 0 THEN 1370
1367 LET X = 32 * INT(Z4 / 32) - S8 - 12.01
1368 LET U2 = 0
1369 RETURN
1370 LET Z4 = S8 + X - 12
1371 GOSUB 1970
1372 IF Z = 0 THEN 1376
1374 LET X = 32 * INT(Z4 / 32) + 32 - S8 + 12.01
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
1401 REM (on the screen, or the next blocks along), blinking and safe
1403 LET Z4 = Q7
1404 IF Z4 >= S8 + 12 THEN 1406
1405 LET Z4 = S8 + 12
1406 LET Z3 = Q5 + 1
1407 GOSUB 1950
1408 IF Z > -999 THEN 1412
1409 LET Z4 = 32 * INT(Z4 / 32) + 48
1411 GOTO 1406
1412 LET X = Z4 - S8
1413 LET Y = Z
1414 LET V = 0
1415 LET U2 = 0
1416 LET G = 1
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
1600 REM ---- the blow: on the oni if it is swinging within reach, else it
1601 REM knocks the rock locked when U was pressed along the line (1650)
1602 IF Q8 = 0 THEN 1610
1603 IF K1 = 2 THEN 1607
1604 GOSUB 2930
1606 RETURN
1607 GOSUB 2400
1608 RETURN
1610 IF A2 = 0 THEN 1640
1612 IF L5(A2) <> 1 THEN 1640
1614 LET B9 = A2
1616 GOSUB 1650
1620 LET L3(A2) = 10 * D7
1622 LET L4(A2) = 10 * D8 / 2.4
1624 LET L5(A2) = 2
1626 LET L7(A2) = L1(A2)
1628 LET L8(A2) = L2(A2)
1630 REM the cut: a line from the hero to the rock, for 4 ticks
1632 LET T1 = X
1634 LET T2 = Y + 7.5
1636 LET T3 = L1(A2)
1638 LET T4 = L2(A2) + 3
1639 LET T5 = 4
1640 RETURN
1650 REM ---- D7, D8: which way a blow sends rock B9 (in column widths, length
1651 REM 1): along the line from the hero's middle through the rock, or at the
1652 REM oni's middle if that line is within 15 degrees of it
1654 LET Z1 = L1(B9) - X
1656 LET Z2 = (L2(B9) - Y - 4.5) * 2.4
1658 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1660 IF Z3 > .5 THEN 1668
1662 LET Z1 = 1
1664 LET Z2 = 0
1666 LET Z3 = 1
1668 LET D7 = Z1 / Z3
1670 LET D8 = Z2 / Z3
1672 LET Z1 = O1 - L1(B9)
1674 LET Z2 = (O2 + 5 - L2(B9)) * 2.4
1676 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1678 IF Z3 < 1 THEN 1690
1680 IF (D7 * Z1 + D8 * Z2) / Z3 < .966 THEN 1690
1682 LET D7 = Z1 / Z3
1684 LET D8 = Z2 / Z3
1690 RETURN
1950 REM ---- Z = the top (world row) of the highest cell at world column Z4
1951 REM whose top is at or below row Z3 (half a row of slack), -999 if none
1952 LET Z5 = INT(Z4 / 32)
1953 LET Z5 = Z5 - INT(Z5 / 64) * 64
1954 LET Z = -999
1955 LET Z8 = 7 - INT((Z3 + .5) / D9)
1956 IF Z8 >= 0 THEN 1958
1957 LET Z8 = 0
1958 IF Z8 > 9 THEN 1964
1959 IF MID$(Y$(Z5), Z8 + 1, 1) <> "0" THEN 1962
1960 LET Z8 = Z8 + 1
1961 GOTO 1958
1962 LET Z = D9 * (7 - Z8)
1964 RETURN
1970 REM ---- Z = 1 if a cell at world column Z4 holds any of world rows Z6 to
1971 REM Z7 (Z6 the lower), else 0. Below row 9 counts as row 9
1972 LET Z5 = INT(Z4 / 32)
1973 LET Z5 = Z5 - INT(Z5 / 64) * 64
1974 LET Z = 0
1975 LET Z8 = 6 - INT(Z7 / D9)
1976 LET Z1 = 6 - INT(Z6 / D9)
1977 IF Z8 >= 0 THEN 1979
1978 LET Z8 = 0
1979 IF Z1 <= 9 THEN 1981
1980 LET Z1 = 9
1981 IF Z8 > Z1 THEN 1989
1982 IF MID$(Y$(Z5), Z8 + 1, 1) = "0" THEN 1985
1983 LET Z = 1
1984 RETURN
1985 LET Z8 = Z8 + 1
1986 GOTO 1981
1989 RETURN
2000 REM ---- the oni runs on at O5 a tick (O1 its column, O2 its row, O3 its
2001 REM facing), waiting while it is 340 or more ahead of the hero. The gap O7
2002 REM is how far ahead: (O1 - X - 60) / 2.8, 0 to 100. Every O9 ticks it
2003 REM stops to lift a rock (O8 ticks, thrown with 3 to go); O6 ticks left
2004 REM stunned; O0 ticks left fleeing after a fight. Caught at a gap of 0 with
2005 REM the hero on the blocks, it turns to fight (2200)
2006 LET E = E + 1
2007 IF N7 > 0 THEN 2200
2008 IF K1 > 0 THEN 2300
2009 IF O0 = 0 THEN 2016
2010 LET O0 = O0 - 1
2012 LET O1 = O1 + (X + 144 - O1) * .1
2014 GOTO 2024
2016 IF O6 > 0 THEN 2024
2018 IF O8 > 0 THEN 2024
2020 IF O1 - X >= 340 THEN 2024
2022 LET O1 = O1 + O5
2024 LET O7 = (O1 - X - 60) / 2.8
2026 IF O7 >= 0 THEN 2030
2028 LET O7 = 0
2030 GOSUB 2100
2032 IF O6 = 0 THEN 2036
2034 LET O6 = O6 - 1
2035 RETURN
2036 IF O0 > 0 THEN 2050
2037 IF O7 > 0 THEN 2050
2038 IF G = 0 THEN 2050
2040 REM caught: the oni turns to fight
2041 LET N7 = 1
2042 LET N8 = 0
2044 LET O3 = -1
2046 LET O8 = 0
2048 GOSUB 2990
2049 RETURN
2050 IF O8 = 0 THEN 2056
2051 LET O8 = O8 - 1
2052 IF O8 <> 3 THEN 2055
2053 GOSUB 2600
2055 RETURN
2056 LET O9 = O9 - 1
2057 IF O9 > 0 THEN 2055
2058 REM time for an act: a leap in (1 in 3, not while fleeing, and only from
2059 REM 120 or more ahead), else a rock
2060 IF O0 > 0 THEN 2069
2061 IF O1 - X < 120 THEN 2069
2062 IF RND >= .35 THEN 2069
2063 LET K1 = 1
2064 LET K2 = 0
2065 LET K3 = O1 - X
2066 LET O3 = -1
2067 GOTO 2069
2068 REM a rock
2069 LET O9 = 36 + INT(RND * 48)
2070 IF K1 > 0 THEN 2072
2071 LET O8 = 12
2072 RETURN
2100 REM ---- the oni's row: easing to the highest block top under it, or over a
2101 REM hole 10 above the next blocks along (a leap); in the fight to the hero's
2102 REM when the hero stands
2104 IF N7 = 0 THEN 2112
2106 IF G = 0 THEN 2190
2108 LET Z3 = Y
2110 GOTO 2124
2112 LET Z4 = S8 + O1
2113 LET Z3 = 999
2114 GOSUB 1950
2115 IF Z > -999 THEN 2122
2116 IF Z4 > S8 + 600 THEN 2190
2117 LET Z4 = Z4 + 32
2118 LET Z3 = 999
2119 GOSUB 1950
2120 IF Z < -900 THEN 2116
2121 LET Z = Z + 10
2122 LET Z3 = Z
2124 LET O2 = O2 + (Z3 - O2) * .3
2190 RETURN
2200 REM ---- the fight (the world stands still): N7 1 the oni steps up to 44
2201 REM columns ahead of the hero and waits 24 ticks; 2 swings, the club coming
2202 REM down on tick 10 of 18; 3 reels from the hero's blow for 18 ticks. N8
2203 REM counts the ticks. A blow taken or given sends it off to a gap of 30
2204 LET O1 = O1 + (X + 44 - O1) * .2
2205 GOSUB 2100
2206 LET N8 = N8 + 1
2208 ON N7 GOTO 2210, 2220, 2240
2210 IF N8 < 24 THEN 2290
2212 LET N7 = 2
2214 LET N8 = 0
2216 LET Q9 = 0
2218 RETURN
2220 IF N8 <> 10 THEN 2224
2222 GOSUB 2900
2224 IF N8 < 18 THEN 2290
2226 IF Q9 = 1 THEN 2280
2228 LET N7 = 1
2230 LET N8 = 0
2232 RETURN
2240 IF N8 < 18 THEN 2290
2280 REM back to the chase: it flees to a gap of 30 for a second, and throws
2281 REM nothing for a second
2282 LET N7 = 0
2284 LET O0 = 24
2287 LET O3 = 1
2288 LET O9 = 24
2290 RETURN
2300 REM ---- the leap: K1 1 the oni leaps in to 44 columns ahead of the hero
2301 REM (12 ticks, 24 rows up at the top); 2 swings, the club coming down on
2302 REM tick 10 of 18; 3 knocked back by the hero's blow to K3 ahead, where it
2303 REM was before the leap (10 ticks), then stunned for 12 ticks, as long as a
2304 REM throw stops it; 4 leaps back to K3 ahead (12 ticks). K2 counts the
2305 REM ticks, K4 how high it is off the ground
2306 LET O7 = (O1 - X - 60) / 2.8
2307 IF O7 >= 0 THEN 2310
2308 LET O7 = 0
2310 LET K2 = K2 + 1
2312 LET K4 = 0
2314 ON K1 GOTO 2320, 2340, 2360, 2380
2320 LET O1 = O1 + (X + 44 - O1) * .25
2322 LET K4 = K2 * (12 - K2) * 2 / 3
2324 GOSUB 2100
2326 IF K2 < 12 THEN 2398
2328 LET K1 = 2
2330 LET K2 = 0
2332 RETURN
2340 LET O1 = O1 + (X + 44 - O1) * .2
2342 GOSUB 2100
2344 IF K2 <> 10 THEN 2348
2346 GOSUB 2900
2348 IF K2 < 18 THEN 2398
2350 LET K1 = 4
2352 LET K2 = 0
2354 LET O3 = 1
2356 RETURN
2360 LET O1 = O1 + (X + K3 - O1) * .3
2362 GOSUB 2100
2364 IF K2 < 10 THEN 2398
2365 LET O1 = X + K3
2366 LET K1 = 0
2368 LET O6 = 12
2370 LET O3 = 1
2372 RETURN
2380 LET O1 = O1 + (X + K3 - O1) * .25
2382 LET K4 = K2 * (12 - K2) * 2 / 3
2384 GOSUB 2100
2386 IF K2 < 12 THEN 2398
2387 LET O1 = X + K3
2388 LET K1 = 0
2398 RETURN
2400 REM ---- the hero's blow breaks the leaping oni's swing: knocked back (K1
2401 REM 3), a stun counted
2402 LET K1 = 3
2404 LET K2 = 0
2406 LET O4 = O4 + 1
2408 LET T1 = X
2410 LET T2 = Y + 7.5
2412 LET T3 = O1
2414 LET T4 = O2 + 8
2416 LET T5 = 4
2420 RETURN
2500 REM ---- the rocks: L5 0 none, 1 bouncing, 2 knocked flying. L1 the middle
2502 REM of its foot (on screen), L2 the row under it, L3 and L4 its speed; it
2503 REM bounces 24 rows high off the top of blocks, lost against their side
2504 FOR I = 1 TO 4
2506 ON L5(I) + 1 GOTO 2590, 2510, 2560
2510 LET L4(I) = L4(I) - F8
2512 IF L4(I) >= -6 THEN 2514
2513 LET L4(I) = -6
2514 LET L1(I) = L1(I) + L3(I)
2515 LET Z2 = L2(I)
2516 LET L2(I) = L2(I) + L4(I)
2517 LET Z4 = S8 + L1(I)
2518 LET Z6 = L2(I)
2519 LET Z7 = Z6
2520 GOSUB 1970
2521 IF Z = 0 THEN 2529
2522 REM in a block: come down on its top (a bounce), or into its side (lost)
2523 LET Z = D9 * INT(L2(I) / D9) + D9
2524 IF Z2 < Z THEN 2528
2525 LET L2(I) = Z
2526 LET L4(I) = J9
2527 GOTO 2529
2528 LET L5(I) = 0
2529 IF L1(I) < -20 THEN 2531
2530 IF L2(I) > -40 THEN 2532
2531 LET L5(I) = 0
2532 GOSUB 2850
2533 GOTO 2590
2560 REM knocked: straight on through everything, until it hits the oni or
2561 REM leaves; a hit stuns the oni for a second
2562 LET L1(I) = L1(I) + L3(I)
2564 LET L2(I) = L2(I) + L4(I)
2566 IF ABS(L1(I) - O1) > 28 THEN 2575
2567 IF L2(I) + 6 < O2 THEN 2575
2568 IF L2(I) > O2 + 16 THEN 2575
2569 LET O6 = 24
2570 LET O4 = O4 + 1
2571 LET L5(I) = 0
2572 GOTO 2590
2575 IF L1(I) < -20 THEN 2579
2576 IF L1(I) > 500 THEN 2579
2577 IF ABS(L2(I) - 30) > 130 THEN 2579
2578 GOTO 2590
2579 LET L5(I) = 0
2590 NEXT I
2592 RETURN
2600 REM ---- a rock leaves the oni's hands above its head, back at the hero:
2601 REM there in about 80 ticks, 1 column a tick at least
2602 IF O7 <= 0 THEN 2640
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
2700 REM ---- the cut fades; then the lock: Q8 1 when the swinging oni (in the
2701 REM fight or a leap) is within 64 columns, else L the nearest bouncing rock
2702 REM the way the hero faces (its middle 16 behind to 72 ahead, and within
2703 REM 24 rows of the hero's middle)
2704 IF T5 = 0 THEN 2708
2706 LET T5 = T5 - 1
2708 LET Q8 = 0
2710 IF N7 = 2 THEN 2712
2711 IF K1 <> 2 THEN 2722
2712 IF ABS(O1 - X) > 64 THEN 2722
2714 LET Q8 = 1
2722 LET L = 0
2724 LET Z3 = 99999
2726 FOR I = 1 TO 4
2728 IF L5(I) <> 1 THEN 2740
2730 LET Z1 = (L1(I) - X) * F1
2731 IF Z1 < -16 THEN 2740
2732 IF Z1 > 72 THEN 2740
2733 IF ABS(L2(I) - Y - 4.5) > 24 THEN 2740
2734 IF Z1 >= Z3 THEN 2740
2736 LET Z3 = Z1
2738 LET L = I
2740 NEXT I
2742 IF L = 0 THEN 2790
2744 LET B9 = L
2746 GOSUB 1650
2790 RETURN
2850 REM ---- bouncing rock I meets the hero: stamped on from above (a spring
2852 REM up), or a hit (the oni 6 further away)
2854 IF L5(I) <> 1 THEN 2898
2858 IF ABS(L1(I) - X) > 28 THEN 2898
2860 IF L2(I) + 6 < Y THEN 2898
2862 IF L2(I) > Y + 14 THEN 2898
2864 IF V >= 0 THEN 2880
2866 IF Y < L2(I) + 3 THEN 2880
2868 LET V = 6.4
2870 LET G = 0
2874 LET L4(I) = -3
2876 RETURN
2880 IF H > 0 THEN 2898
2882 LET Z9 = 6
2884 GOSUB 2960
2898 RETURN
2900 REM ---- the club comes down: it hits the hero ahead of the oni (up to 40
2901 REM columns, the hero's box half 12 more) unless it is 12 rows up or more
2902 IF H > 0 THEN 2928
2904 IF (X - O1) * O3 < -12 THEN 2928
2906 IF (X - O1) * O3 > 52 THEN 2928
2908 IF ABS(Y - O2) > 12 THEN 2928
2910 LET Z9 = 0
2912 GOSUB 2960
2914 LET Q9 = 1
2928 RETURN
2930 REM ---- the hero's blow lands on the swinging oni: a life gone, the swing
2931 REM broken; the third ends the chase
2932 LET N6 = N6 - 1
2934 LET N7 = 3
2936 LET N8 = 0
2938 LET T1 = X
2940 LET T2 = Y + 7.5
2942 LET T3 = O1
2944 LET T4 = O2 + 8
2946 LET T5 = 4
2948 IF N6 > 0 THEN 2958
2950 LET W = 2
2952 LET Y9 = 36
2958 RETURN
2960 REM ---- the hero is hit: no control for 10 ticks, knocked 24 columns back,
2961 REM 1.5 seconds blinking and safe
2962 LET A = 2
2964 LET A1 = 0
2966 LET H = 36
2968 LET X = X - 24
2969 LET U2 = 0
2970 LET V = 3
2971 LET Q2 = 0
2972 LET G = 0
2980 RETURN
2990 REM ---- no rocks
2992 FOR I = 1 TO 4
2994 LET L5(I) = 0
2995 NEXT I
2998 RETURN
3000 REM ---- the ground, in blocks of 32 world columns (screen column X is
3001 REM world column S8 + X; block K is columns 32K to 32K + 31), each a column
3002 REM of 10 cells: Y$(K mod 64) holds the last 64 round, a character a cell
3003 REM from the top (row 0) down, 0 empty. Row R's top is world row 16(7 - R):
3004 REM row 7 is the ground's top. U4 is the next block; while it is less than
3005 REM 640 ahead a whole piece is made, as in coparkour's level: slabs one cell
3006 REM thick at row U6 (kept to rows 3 to 8), each after a hole of 1 or 2
3007 REM blocks (2 is a long jump), a row up, level or a row down; walls to kick
3008 REM off. U7 blocks of flat ground come first
3010 IF 32 * U4 >= S8 + 640 THEN 3098
3012 IF U7 = 0 THEN 3020
3014 LET Z$ = "0000000111"
3016 GOSUB 3400
3018 LET U7 = U7 - 1
3019 GOTO 3010
3020 REM the piece U8, as often as in coparkour (its spikes, fork and flat all
3021 REM made flat): 1 flat (36 in 100), 2 stairs (13), 3 pillars (11), 4 a long
3022 REM jump (10), 5 a high road (8), 6 a wall (7), 7 a shaft (9), 8 a gate (6)
3023 LET Z = RND
3024 LET U8 = 1
3025 IF Z < .36 THEN 3060
3026 LET U8 = 2
3027 IF Z < .49 THEN 3060
3028 LET U8 = 3
3029 IF Z < .6 THEN 3060
3030 LET U8 = 4
3031 IF Z < .7 THEN 3060
3032 LET U8 = 5
3033 IF Z < .78 THEN 3060
3034 LET U8 = 6
3035 IF Z < .85 THEN 3060
3036 LET U8 = 7
3037 IF Z < .94 THEN 3060
3038 LET U8 = 8
3060 ON U8 GOTO 3100, 3120, 3150, 3170, 3190, 3220, 3250, 3300
3098 RETURN
3100 REM flat: a hole of 1 or 2, then 3 to 6 blocks a row up, level or down
3102 LET Z1 = 1 + INT(RND * 2)
3104 LET Z2 = INT(RND * 3) - 1
3106 LET Z3 = 3 + INT(RND * 4)
3108 GOSUB 3350
3110 GOTO 3010
3120 REM stairs: 3 or 4 steps of 1 or 2 blocks after holes of 1, all a row up
3121 REM (55 in 100) or all a row down
3122 LET U9 = 3 + INT(RND * 2)
3124 LET Z9 = -1
3126 IF RND < .55 THEN 3130
3128 LET Z9 = 1
3130 LET Z1 = 1
3132 LET Z2 = Z9
3134 LET Z3 = 1 + INT(RND * 2)
3136 GOSUB 3350
3138 LET U9 = U9 - 1
3140 IF U9 > 0 THEN 3130
3142 GOTO 3010
3150 REM pillars: 3 to 5 single blocks after holes of 1 or 2, each a row up,
3151 REM level or down
3152 LET U9 = 3 + INT(RND * 3)
3154 LET Z1 = 1 + INT(RND * 2)
3156 LET Z2 = INT(RND * 3) - 1
3158 LET Z3 = 1
3160 GOSUB 3350
3162 LET U9 = U9 - 1
3164 IF U9 > 0 THEN 3154
3166 GOTO 3010
3170 REM the long jump: a hole of 2, then 4 to 6 blocks level or a row down
3172 LET Z1 = 2
3174 LET Z2 = INT(RND * 2)
3176 LET Z3 = 4 + INT(RND * 3)
3178 GOSUB 3350
3180 GOTO 3010
3190 REM the high road: 2 or 3 slabs of 2 to 4 blocks after holes of 1, the
3191 REM first a row up
3192 LET U9 = 2 + INT(RND * 2)
3194 LET Z2 = -1
3196 LET Z1 = 1
3198 LET Z3 = 2 + INT(RND * 3)
3200 GOSUB 3350
3202 LET Z2 = INT(RND * 3) - 1
3204 LET U9 = U9 - 1
3206 IF U9 > 0 THEN 3196
3208 GOTO 3010
3220 REM the wall: after a hole of 1 or 2, a slab (row 5 or lower) of 2 blocks,
3221 REM a wall 2 cells high standing on it (too high to jump: kick off it), and
3222 REM 2 or 3 blocks more
3224 LET Z1 = 1 + INT(RND * 2)
3226 LET Z2 = INT(RND * 3) - 1
3228 IF U6 + Z2 >= 5 THEN 3232
3230 LET Z2 = 5 - U6
3232 LET Z3 = 2
3234 GOSUB 3350
3236 LET Z$ = LEFT$("0000000000", U6 - 2) + "111" + LEFT$("000000000", 9 - U6)
3238 GOSUB 3400
3240 LET Z1 = 0
3242 LET Z2 = 0
3244 LET Z3 = 2 + INT(RND * 2)
3246 GOSUB 3350
3248 GOTO 3010
3250 REM the shaft: after a hole of 1 or 2, a floor at row 8 of 3 blocks, the
3251 REM third with a pillar at rows 3 and 4 above it; a hole of 2; a wall from
3252 REM row 3 to the bottom, to climb by kicking off it (and off the pillar),
3253 REM with 2 to 4 blocks out at its top; then a slab a row or two lower
3254 LET Z1 = 1 + INT(RND * 2)
3256 LET Z$ = "0000000000"
3258 GOSUB 3410
3260 LET Z$ = "0000000011"
3262 GOSUB 3400
3264 GOSUB 3400
3266 LET Z$ = "0001100011"
3268 GOSUB 3400
3270 LET Z$ = "0000000000"
3272 GOSUB 3400
3274 GOSUB 3400
3276 LET Z$ = "0001111111"
3278 GOSUB 3400
3280 LET U6 = 3
3282 LET Z1 = 0
3284 LET Z2 = 0
3286 LET Z3 = 2 + INT(RND * 3)
3288 GOSUB 3350
3290 LET Z1 = 1
3292 LET Z2 = 1 + INT(RND * 2)
3294 LET Z3 = 3 + INT(RND * 2)
3296 GOSUB 3350
3298 GOTO 3010
3300 REM the gate: after a hole of 1 or 2, 3 or 4 blocks at row 6 or 7; a hole
3301 REM of 2; a pillar from row 3 to the bottom, too high to jump (climb it by
3302 REM kicking off it); a hole of 2; 3 to 5 blocks a row up, level or down (not
3303 REM above row 6)
3304 LET Z1 = 1 + INT(RND * 2)
3306 LET Z2 = 6 + INT(RND * 2) - U6
3308 LET Z3 = 3 + INT(RND * 2)
3310 GOSUB 3350
3312 LET Z1 = 2
3314 LET Z$ = "0000000000"
3316 GOSUB 3410
3318 LET Z$ = "0001111111"
3320 GOSUB 3400
3322 LET Z1 = 2
3324 LET Z2 = INT(RND * 3) - 1
3326 IF U6 + Z2 >= 6 THEN 3330
3328 LET Z2 = 6 - U6
3330 LET Z3 = 3 + INT(RND * 3)
3332 GOSUB 3350
3334 GOTO 3010
3350 REM ---- Z1 holes, then Z3 slabs one cell thick at row U6 + Z2 (kept to
3351 REM rows 3 to 8)
3352 LET U6 = U6 + Z2
3354 IF U6 >= 3 THEN 3358
3356 LET U6 = 3
3358 IF U6 <= 8 THEN 3362
3360 LET U6 = 8
3362 LET Z$ = "0000000000"
3364 GOSUB 3410
3366 LET Z1 = Z3
3368 LET Z$ = LEFT$("0000000000", U6) + "1" + LEFT$("000000000", 9 - U6)
3370 GOSUB 3410
3372 RETURN
3400 REM ---- Y$ of block U4 is Z$; U4 on to the next
3402 LET Y$(U4 - INT(U4 / 64) * 64) = Z$
3404 LET U4 = U4 + 1
3406 RETURN
3410 REM ---- Z1 blocks of Z$
3412 IF Z1 <= 0 THEN 3420
3414 GOSUB 3400
3416 LET Z1 = Z1 - 1
3418 GOTO 3412
3420 RETURN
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
4040 REM the ground, a row of cells B9 at a time (3 to 8, the rows it can
4041 REM fill on screen; row R's 16 screen rows start at 13 + 16R, row 7 the ground's
4042 REM top at 125): which of the 17 blocks on screen have a cell there (M9,
4043 REM block 0 starting at screen column P6), then each third of the screen as
4044 REM pieces (6800), then its 16 rows made of those pieces: P$ where the cells
4045 REM are, what was there before elsewhere. A row under the mountains that is
4046 REM the same as the one above is copied
4048 LET S7 = INT(S8)
4050 LET P2 = INT(S7 / 32)
4052 LET P6 = 32 * P2 - S7
4054 FOR B9 = 3 TO 8
4062 LET Z8 = 0
4064 FOR Z6 = 0 TO 16
4066 LET Z5 = P2 + Z6
4068 LET M9(Z6) = 0
4070 IF MID$(Y$(Z5 - INT(Z5 / 64) * 64), B9 + 1, 1) = "0" THEN 4076
4072 LET M9(Z6) = 1
4074 LET Z8 = 1
4076 NEXT Z6
4078 IF Z8 = 0 THEN 4118
4079 LET M9(17) = 2
4080 GOSUB 6800
4082 LET Z7 = 13 + D9 * B9
4084 FOR P5 = 0 TO 15
4086 LET J = Z7 + P5
4087 IF J > 150 THEN 4118
4088 LET R$ = P$(P5)
4089 IF J < 126 THEN 4092
4090 IF P5 = 0 THEN 4092
4091 IF R$ = P$(P5 - 1) THEN 4110
4092 FOR P7 = 0 TO 2
4093 IF W5(P7) = 0 THEN 4108
4094 LET Z$ = ""
4095 FOR P8 = 1 TO W4(P7)
4096 IF W3(P7, P8) = 0 THEN 4100
4097 LET Z$ = Z$ + MID$(R$, W1(P7, P8), W2(P7, P8))
4098 GOTO 4102
4100 LET Z$ = Z$ + MID$(V$(J, P7), W1(P7, P8), W2(P7, P8))
4102 NEXT P8
4104 LET V$(J, P7) = Z$
4108 NEXT P7
4109 GOTO 4116
4110 LET V$(J, 0) = V$(J - 1, 0)
4112 LET V$(J, 1) = V$(J - 1, 1)
4114 LET V$(J, 2) = V$(J - 1, 2)
4116 NEXT P5
4118 NEXT B9
4120 REM knocked rocks' trails, the aim of the lock, the cut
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
4149 IF Q8 = 1 THEN 4170
4150 IF L = 0 THEN 4170
4152 LET G5 = L1(L) + 8 * D7
4154 LET G6 = L2(L) + 3 + 8 * D8 / 2.4
4156 LET G7 = L1(L) + 80 * D7
4158 LET G8 = L2(L) + 3 + 80 * D8 / 2.4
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
4300 REM the rocks: the slab from m_drop_2, 32 wide and 6 high, facing the way
4301 REM it goes
4302 FOR I = 1 TO 4
4304 IF L5(I) = 0 THEN 4330
4306 LET A9 = 7
4308 IF L3(I) >= 0 THEN 4312
4310 LET A9 = 16
4312 LET F9 = 1
4314 LET Z6 = L1(I)
4316 LET Z7 = L2(I)
4318 GOSUB 6200
4330 NEXT I
4400 REM the oni: m_walk running (a frame every 4 ticks), m_drop lifting the
4402 REM rock (thrown at the end of frame 3), m_stand stunned, waiting to fight,
4403 REM leaping or knocked back, m_attack swinging; blinking (and seeing stars
4404 REM when stunned). K4 lifts it in a leap
4405 IF O6 = 0 THEN 4408
4406 IF O6 - INT(O6 / 4) * 4 < 1 THEN 4470
4407 GOTO 4410
4408 IF N7 <> 3 THEN 4410
4409 IF N8 - INT(N8 / 2) * 2 = 1 THEN 4470
4410 LET A9 = 3
4411 LET F9 = 1
4412 IF N7 = 2 THEN 4424
4413 IF N7 > 0 THEN 4430
4414 IF K1 = 2 THEN 4440
4415 IF K1 > 0 THEN 4430
4416 IF O6 > 0 THEN 4430
4417 IF O8 < 4 THEN 4421
4418 LET A9 = 6
4419 LET F9 = INT((12 - O8) / 3) + 1
4420 GOTO 4430
4421 LET A9 = 4
4422 LET F9 = INT((E - 1) / 4) - INT((E - 1) / 16) * 4 + 1
4423 GOTO 4430
4424 LET A9 = 5
4426 LET F9 = INT(N8 / 3) + 1
4427 IF F9 <= 5 THEN 4430
4428 LET F9 = 5
4430 IF O3 > 0 THEN 4460
4432 LET A9 = A9 + 9
4433 GOTO 4460
4440 LET A9 = 5
4442 LET F9 = INT(K2 / 3) + 1
4444 IF F9 <= 5 THEN 4430
4446 LET F9 = 5
4448 GOTO 4430
4460 LET Z6 = O1
4462 LET Z7 = O2 + K4
4464 GOSUB 6200
4470 IF O6 = 0 THEN 4500
4472 LET J = C1 - INT(O2 + .5) - 17
4474 LET C = INT(O1 + .5) - 5
4476 LET Z$ = MID$("*  .  *  .  *  .  ", 1 + INT(S9 / 3) - INT(S9 / 9) * 3, 11)
4478 GOSUB 6000
4500 REM the hero: s_run while running (3 pictures, a frame every 4 ticks),
4502 REM s_jump in the air, s_attack striking (1 on tick 1, 2 on ticks 2-3, 3
4503 REM on ticks 4-6), s_stand otherwise; blinking while it is safe after a hit
4504 IF H - INT(H / 2) * 2 = 1 THEN 4600
4506 LET A9 = 1
4508 LET F9 = 1
4510 IF A = 2 THEN 4570
4511 IF A = 0 THEN 4520
4512 LET A9 = 9
4513 IF A1 < 2 THEN 4570
4514 LET F9 = 2
4515 IF A1 < 4 THEN 4570
4516 LET F9 = 3
4517 GOTO 4570
4520 IF G > 0 THEN 4524
4521 LET A9 = 8
4522 GOTO 4570
4524 IF R = 0 THEN 4570
4526 LET A9 = 2
4528 LET F9 = INT((R - 1) / 4) - INT((R - 1) / 12) * 3 + 1
4570 IF F1 > 0 THEN 4580
4572 LET A9 = A9 + 9
4580 LET Z6 = X
4582 LET Z7 = Y
4584 GOSUB 6200
4600 REM the lock: four corners round the rock U would strike, 40 by 10, or
4601 REM round the swinging oni
4602 IF Q8 = 1 THEN 4630
4603 IF L = 0 THEN 4800
4604 LET N1 = INT(L1(L) + .5) - 19
4606 LET N2 = N1 + 39
4608 LET N3 = C1 - INT(L2(L) + .5) - 6
4610 LET N4 = N3 + 9
4612 GOSUB 6700
4614 GOTO 4800
4630 LET N1 = INT(O1 + .5) - 17
4632 LET N2 = N1 + 34
4633 LET N3 = C1 - INT(O2 + .5) - 15
4634 LET N4 = N3 + 17
4635 GOSUB 6700
4800 REM the status row, and the messages of the title and the end
4802 LET Z = O7
4804 GOSUB 6300
4806 LET M$ = " ONI CHASE   |   GAP " + Z$
4814 LET Z = O4
4815 GOSUB 6300
4816 LET M$ = M$ + "   STUNS " + Z$ + "   ONI LIFE "
4817 LET Z = N6
4818 GOSUB 6300
4819 LET M$ = M$ + Z$ + "   TIME "
4820 GOSUB 6400
4822 LET M$ = M$ + Z$ + "   |   A/D RUN   W/SPACE JUMP   U STRIKE"
4824 LET V$(1, 0) = LEFT$(M$, 160)
4825 LET V$(1, 0) = V$(1, 0) + LEFT$(B$, 160 - LEN(V$(1, 0)))
4826 LET V$(1, 1) = B$
4828 LET V$(1, 2) = B$
4830 ON W + 1 GOTO 4900, 4840, 4870
4840 LET M$ = "THE ONI IS RUNNING AWAY!"
4842 LET J = 30
4844 GOSUB 6500
4846 LET M$ = "RUN AFTER IT WITH A AND D OVER THE BLOCKS (W OR SPACE JUMPS UP ONE; FALL IN A HOLE AND YOU ARE BACK WHERE YOU STOOD). IT THROWS ROCKS BACK THAT BOUNCE: JUMP THEM, OR STAMP ON ONE TO SPRING UP."
4848 LET J = 39
4850 GOSUB 6500
4852 LET M$ = "WHEN A ROCK IS BOXED, PRESS U TO KNOCK IT ALONG THE LINE FROM YOU THROUGH IT (THE DOTS). LINE IT UP WITH THE ONI: EACH HIT STUNS IT FOR A SECOND, SO YOU CAN CATCH UP."
4854 LET J = 45
4856 GOSUB 6500
4858 LET M$ = "CATCH IT AND IT TURNS TO FIGHT. STRIKE IT WHILE IT SWINGS ITS CLUB TO BREAK THE BLOW. THREE STRIKES AND IT IS BEATEN."
4860 LET J = 51
4862 GOSUB 6500
4864 LET M$ = "PRESS ANY KEY TO GIVE CHASE"
4866 LET J = 60
4868 GOTO 4898
4870 LET M$ = "*   YOU BEAT THE ONI!   *"
4872 LET J = 36
4874 GOSUB 6500
4876 GOSUB 6400
4878 LET M$ = "TIME " + Z$
4880 LET Z = O4
4882 GOSUB 6300
4884 LET M$ = M$ + "     STUNS " + Z$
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
6800 REM ---- one layer of blocks, each third P7 of the screen as W4(P7)
6801 REM pieces: piece P8 is W2 columns, W3 1 blocks (W1 its column in P$) or 0
6802 REM what was there (W1 its column in the third); W5(P7) 1 if any are blocks.
6803 REM M9() says which blocks reach the layer, M9(17) = 2 ends the last run
6804 FOR P7 = 0 TO 2
6806 LET W4(P7) = 0
6808 LET W5(P7) = 0
6810 LET Z1 = 160 * P7 + 1
6812 LET Z2 = 160 * P7 + 160
6814 LET Z6 = INT((Z1 - P6) / 32)
6816 LET Z3 = M9(Z6)
6818 IF M9(Z6 + 1) <> Z3 THEN 6824
6820 LET Z6 = Z6 + 1
6822 GOTO 6818
6824 LET Z4 = P6 + 32 * Z6 + 31
6826 IF Z4 <= Z2 THEN 6830
6828 LET Z4 = Z2
6830 LET W4(P7) = W4(P7) + 1
6832 LET Z5 = W4(P7)
6834 LET W2(P7, Z5) = Z4 - Z1 + 1
6836 LET W3(P7, Z5) = Z3
6838 LET W1(P7, Z5) = Z1 - 160 * P7
6840 IF Z3 = 0 THEN 6846
6842 LET W1(P7, Z5) = Z1 - P6 - 32 * INT((Z1 - P6) / 32) + 1
6844 LET W5(P7) = 1
6846 LET Z1 = Z4 + 1
6848 IF Z1 <= Z2 THEN 6814
6850 NEXT P7
6852 RETURN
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
