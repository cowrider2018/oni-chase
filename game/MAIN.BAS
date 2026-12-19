10 REM ONI CHASE - a BASIC game for the Jam for All BASIC Dialects #8
20 REM themes: chasing, bouncing, dots and lines. Run after the oni across the
25 REM land. Lines 9000 and up are the art (ART.BAS, made by tools/cli.js pack).
30 WIDTH 480, 150
40 KEY OFF
50 CLS
60 DIM V$(150, 2), K(9), M(9), A$(40), Y$(63), Q$(9), P$(15), M9(17)
61 DIM W1(2, 12), W2(2, 12), W3(2, 12), W4(2), W5(2)
62 DIM I$(17, 1), N5(17, 1)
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
157 REM the chunks the ground is made of (8000): those that can follow a right
158 LET E7$ = "AAADEFGHI"
159 LET E5$ = "BBCJK"
160 LET C$ = "ADW SUJIK"
161 REM edge at row 7 (E7$) or row 5 (E5$), A the first chunk (8100)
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
174 GOSUB 6900
176 GOSUB 7000
177 LET W = 1
180 GOSUB 300
190 GOTO 400
191 REM the block, a row of 16 pixels each
192 DATA cccccccccccccccc,cggggggggggggggc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeedeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc
193 DATA cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeddeedc,cgeeeeeeeeedeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cgeeeeeeeeeeeedc,cccccccccccccccc
300 REM ---- start a chase: the hero standing at column 100 on the ground, the
301 REM oni a gap of 60 ahead. World row 0 (the ground) is screen row 125
310 LET X = 100
312 LET Y = 0
316 LET V = 0
318 LET G = 1
322 LET F1 = 1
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
356 LET N6 = 3
357 LET N7 = 0
358 LET N8 = 0
359 LET Q8 = 0
360 LET Q9 = 0
361 LET Q7 = 100
362 GOSUB 2990
363 REM the ground from world column -128 on, three flat chunks first
364 LET U4 = -4
365 LET U6 = 7
366 LET U7 = 3
367 LET Q0 = 0
368 LET Q1 = 0
369 GOSUB 1800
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
555 GOSUB 1800
560 GOSUB 2700
580 FOR I = 1 TO 9
582 LET M(I) = K(I)
584 NEXT I
600 GOSUB 4000
610 GOTO 400
1000 REM ---- the hero: X the middle of the feet (on screen), Y the row it
1002 REM stands on (up is +), V its speed up; G 0 in the air, 1 on the ground.
1003 REM Its box is 24 columns (12 either side) by world rows Y to Y + 14
1004 IF H = 0 THEN 1010
1006 LET H = H - 1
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
1042 IF A1 < 10 THEN 1200
1044 LET A = 0
1100 REM ---- W or space jumps, U strikes; each on the press only
1110 IF K(3) = 0 THEN 1130
1112 IF M(3) = 1 THEN 1130
1114 IF G = 0 THEN 1130
1116 LET V = J8
1118 LET G = 0
1130 IF K(6) = 0 THEN 1200
1132 IF M(6) = 1 THEN 1200
1134 IF A > 0 THEN 1200
1136 LET A = 1
1138 LET A1 = 0
1140 LET A2 = L
1200 REM ---- move: A and D run left and right (P9 a tick), not while hurt. The
1201 REM box (12 columns either side of X) is kept out of the blocks (1360) and
1202 REM on the screen (12 at least); past column 100 the camera follows (1380).
1203 REM Then stand on the highest block top under the box at or below the feet
1204 LET Z = 0
1205 IF A = 2 THEN 1212
1206 IF K(1) = 0 THEN 1208
1207 LET Z = Z - 1
1208 IF K(2) = 0 THEN 1212
1209 LET Z = Z + 1
1212 LET U1 = Z
1213 LET X = X + Z * P9
1214 IF Z = 0 THEN 1218
1216 LET F1 = Z
1218 IF X >= 12 THEN 1222
1220 LET X = 12
1222 GOSUB 1360
1224 IF X <= 100 THEN 1230
1226 LET Z = X - 100
1228 GOSUB 1380
1230 LET Z4 = S8 + X - 12
1231 LET Z3 = Y
1232 GOSUB 1950
1233 LET P1 = Z
1234 LET Q6 = Z
1235 LET Z4 = S8 + X + 12
1236 LET Z3 = Y
1237 GOSUB 1950
1238 IF Z <= P1 THEN 1240
1239 LET P1 = Z
1240 IF G = 0 THEN 1300
1242 IF P1 >= Y - .5 THEN 1250
1244 LET G = 0
1246 LET V = 0
1248 GOTO 1300
1250 REM standing: the run counts on while moving; a spot with blocks under
1251 REM both sides of the box is kept to come back to (Q7, Q5)
1252 LET R = R + 1
1254 IF U1 <> 0 THEN 1258
1256 LET R = 0
1258 IF Q6 <> Z THEN 1490
1260 LET Q7 = S8 + X
1262 LET Q5 = Y
1264 GOTO 1490
1300 LET V = V - F7
1302 IF V >= -6 THEN 1306
1304 LET V = -6
1306 LET Z2 = Y
1308 LET Y = Y + V
1310 IF V > 0 THEN 1330
1316 IF Z2 < P1 THEN 1342
1318 IF Y > P1 THEN 1342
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
1361 REM rows of its feet and head pushes it back out
1362 LET Z6 = Y + 1
1363 LET Z7 = Y + 14
1364 LET Z4 = S8 + X + 12
1365 GOSUB 1970
1366 IF Z = 0 THEN 1370
1367 LET X = 32 * INT(Z4 / 32) - S8 - 13
1368 RETURN
1370 LET Z4 = S8 + X - 12
1371 GOSUB 1970
1372 IF Z = 0 THEN 1376
1374 LET X = 32 * INT(Z4 / 32) + 32 - S8 + 13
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
1416 LET G = 1
1418 LET H = 36
1490 RETURN
1600 REM ---- the blow: on the oni if it is swinging within reach, else it
1601 REM knocks the rock locked when U was pressed along the line (1650)
1602 IF Q8 = 0 THEN 1610
1604 GOSUB 2930
1606 RETURN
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
1800 REM ---- the ground, in blocks of 32 world columns (screen column X is
1801 REM world column S8 + X; block K is columns 32K to 32K + 31), each a column
1802 REM of 10 cells: Y$(K mod 64) holds the last 64 round, a character a cell
1803 REM from the top (row 0) down, 0 empty. Row R's top is world row 16(7 - R):
1804 REM row 7 is the ground's top, 0 and 1 the highest. The blocks come out of
1805 REM chunks laid end to end (8000): Q$() the chunk's rows, Q0 its columns, Q1
1806 REM the next column to take. U4 the next block, made while less than 640 ahead
1810 IF 32 * U4 >= S8 + 640 THEN 1890
1812 IF Q1 < Q0 THEN 1830
1814 GOSUB 8000
1830 LET Z$ = ""
1832 FOR Z8 = 0 TO 9
1834 LET Z$ = Z$ + MID$(Q$(Z8), Q1 + 1, 1)
1836 NEXT Z8
1838 LET Y$(U4 - INT(U4 / 64) * 64) = Z$
1840 LET Q1 = Q1 + 1
1842 LET U4 = U4 + 1
1844 GOTO 1810
1890 RETURN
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
2008 IF O0 = 0 THEN 2016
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
2058 LET O8 = 12
2059 LET O9 = 36 + INT(RND * 48)
2060 RETURN
2100 REM ---- the oni's row: easing to the highest block top under it no more
2101 REM than 20 above its feet, or over a hole 10 above the next blocks along (a
2102 REM leap); in the fight to the hero's when the hero stands
2104 IF N7 = 0 THEN 2112
2106 IF G = 0 THEN 2190
2108 LET Z3 = Y
2110 GOTO 2124
2112 LET Z4 = S8 + O1
2113 LET Z3 = O2 + 20
2114 GOSUB 1950
2115 IF Z > -999 THEN 2122
2116 IF Z4 > S8 + 600 THEN 2190
2117 LET Z4 = Z4 + 32
2118 LET Z3 = O2 + 20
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
2601 REM there in about 40 ticks, 2 columns a tick at least
2602 IF O7 <= 0 THEN 2640
2603 LET Z2 = 0
2604 FOR Z1 = 4 TO 1 STEP -1
2606 IF L5(Z1) <> 0 THEN 2610
2608 LET Z2 = Z1
2610 NEXT Z1
2612 IF Z2 = 0 THEN 2640
2614 LET L1(Z2) = O1
2616 LET L2(Z2) = O2 + 13
2618 LET Z1 = (O1 - X) / 40
2620 IF Z1 >= 2 THEN 2624
2622 LET Z1 = 2
2624 LET L3(Z2) = -Z1
2626 LET L4(Z2) = 2
2628 LET L5(Z2) = 1
2640 RETURN
2700 REM ---- the cut fades; then the lock: Q8 1 when the swinging oni is within
2701 REM 64 columns, else L the nearest bouncing rock the way the hero faces
2702 REM (its middle 16 behind to 72 ahead, and within 24 rows of the hero's middle)
2704 IF T5 = 0 THEN 2708
2706 LET T5 = T5 - 1
2708 LET Q8 = 0
2710 IF N7 <> 2 THEN 2722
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
2970 LET V = 3
2972 LET G = 0
2980 RETURN
2990 REM ---- no rocks
2992 FOR I = 1 TO 4
2994 LET L5(I) = 0
2995 NEXT I
2998 RETURN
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
4040 REM the ground, a row of cells B9 at a time (0 to 8; row R's 16 screen rows
4041 REM start at 13 + 16R, row 7 the ground's top at 125): which of the 17
4042 REM blocks on screen have a cell there (M9, block 0 starting at screen column
4043 REM P6), then each third of the screen as pieces (6800), then its 16 rows
4044 REM made of those pieces: P$ where the cells are, what was there before
4045 REM elsewhere. A row under the mountains that is the same as the one above
4046 REM is copied
4048 LET S7 = INT(S8)
4050 LET P2 = INT(S7 / 32)
4052 LET P6 = 32 * P2 - S7
4054 FOR B9 = 0 TO 8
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
4402 REM rock (thrown at the end of frame 3), m_stand stunned or waiting to
4403 REM fight, m_attack swinging; blinking (and seeing stars when stunned)
4404 IF O6 = 0 THEN 4408
4406 IF O6 - INT(O6 / 4) * 4 < 1 THEN 4470
4407 GOTO 4410
4408 IF N7 <> 3 THEN 4410
4409 IF N8 - INT(N8 / 2) * 2 = 1 THEN 4470
4410 LET A9 = 3
4411 LET F9 = 1
4412 IF N7 = 2 THEN 4424
4413 IF N7 > 0 THEN 4430
4414 IF O6 > 0 THEN 4430
4415 IF O8 < 4 THEN 4420
4416 LET A9 = 6
4417 LET F9 = INT((12 - O8) / 3) + 1
4418 GOTO 4430
4420 LET A9 = 4
4422 LET F9 = INT((E - 1) / 4) - INT((E - 1) / 16) * 4 + 1
4423 GOTO 4430
4424 LET A9 = 5
4426 LET F9 = INT(N8 / 3) + 1
4427 IF F9 <= 5 THEN 4430
4428 LET F9 = 5
4430 IF O3 > 0 THEN 4460
4432 LET A9 = A9 + 9
4460 LET Z6 = O1
4462 LET Z7 = O2
4464 GOSUB 6200
4470 IF O6 = 0 THEN 4500
4472 LET J = C1 - INT(O2 + .5) - 17
4474 LET C = INT(O1 + .5) - 5
4476 LET Z$ = MID$("*  .  *  .  *  .  ", 1 + INT(S9 / 3) - INT(S9 / 9) * 3, 11)
4478 GOSUB 6000
4500 REM the hero: s_run while running (3 pictures, a frame every 4 ticks),
4502 REM s_jump in the air, s_attack striking (1 on tick 1, 2 on ticks 2-3, 3
4503 REM on ticks 4-6), s_stand otherwise; blinking while it is safe after a hit
4504 IF H - INT(H / 2) * 2 = 1 THEN 4586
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
4586 REM the crescent of the cut, on ticks 2 to 4 of a strike, the way the
4587 REM hero faces, round its middle (made in 6900)
4588 IF A <> 1 THEN 4600
4589 IF A1 < 2 THEN 4600
4590 IF A1 > 4 THEN 4600
4591 LET Z4 = (1 - F1) / 2
4592 FOR Z5 = 1 TO 17
4593 IF LEN(I$(Z5, Z4)) = 0 THEN 4598
4594 LET J = C1 - INT(Y + 8) + 2 + Z5 - 9
4595 LET C = INT(X + .5) + N5(Z5, Z4)
4596 LET Z$ = I$(Z5, Z4)
4597 GOSUB 6000
4598 NEXT Z5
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
6900 REM ---- the crescent of the cut, made once. Row Z5 (1 to 17) is screen row
6901 REM Z5 - 9 from the hero's middle: I$(Z5, 0) facing right, starting N5(Z5,
6902 REM 0) columns from X, I$(Z5, 1) the same facing left. It lies inside a
6903 REM circle of 20 column widths round the middle and outside one of 17
6904 REM whose centre is 5 behind: thick ahead, thin at the horns
6906 FOR Z5 = 1 TO 17
6908 LET Z2 = (Z5 - 9) * 2.4
6910 LET I$(Z5, 0) = ""
6912 LET N5(Z5, 0) = -1
6914 FOR Z1 = 0 TO 20
6916 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
6918 IF Z3 > 20 THEN 6940
6920 IF (Z1 + 5) * (Z1 + 5) + Z2 * Z2 <= 289 THEN 6940
6922 IF N5(Z5, 0) >= 0 THEN 6926
6924 LET N5(Z5, 0) = Z1
6926 LET Z$ = "."
6928 IF 20 - Z3 >= 3.5 THEN 6936
6930 LET Z$ = ":"
6932 IF 20 - Z3 >= 1.5 THEN 6936
6934 LET Z$ = "*"
6936 LET I$(Z5, 0) = I$(Z5, 0) + Z$
6940 NEXT Z1
6942 LET I$(Z5, 1) = ""
6944 FOR Z1 = 1 TO LEN(I$(Z5, 0))
6946 LET I$(Z5, 1) = MID$(I$(Z5, 0), Z1, 1) + I$(Z5, 1)
6948 NEXT Z1
6950 LET N5(Z5, 1) = -N5(Z5, 0) - LEN(I$(Z5, 0)) + 1
6952 NEXT Z5
6954 RETURN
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
8000 REM ---- the next chunk of ground: three flat ones (A) first (U7 left),
8001 REM then any whose left edge meets the last one's right edge U6 (row 7 or
8002 REM 5), drawn from E7$ or E5$ (a letter a chunk; some come up more often)
8004 LET Z = 1
8006 IF U7 = 0 THEN 8012
8008 LET U7 = U7 - 1
8010 GOTO 8024
8012 LET Z$ = E7$
8014 IF U6 = 7 THEN 8018
8016 LET Z$ = E5$
8018 LET Z = ASC(MID$(Z$, 1 + INT(RND * LEN(Z$)), 1)) - 64
8024 GOSUB 8040
8026 READ Z1, U6, Q0
8028 FOR Z8 = 0 TO 9
8030 READ Q$(Z8)
8032 NEXT Z8
8034 LET Q1 = 0
8036 RETURN
8040 ON Z GOTO 8051, 8053, 8055, 8057, 8059, 8061, 8063, 8065, 8067, 8069, 8071
8051 RESTORE 8100
8052 RETURN
8053 RESTORE 8120
8054 RETURN
8055 RESTORE 8140
8056 RETURN
8057 RESTORE 8160
8058 RETURN
8059 RESTORE 8180
8060 RETURN
8061 RESTORE 8200
8062 RETURN
8063 RESTORE 8220
8064 RETURN
8065 RESTORE 8240
8066 RETURN
8067 RESTORE 8260
8068 RETURN
8069 RESTORE 8280
8070 RETURN
8071 RESTORE 8300
8072 RETURN
8090 REM the chunks: the rows of their left and right edges' tops, their
8091 REM columns, then rows 0 to 9 (2 a top cell, 1 under it, 0 empty)
8092 REM A flat
8100 DATA 7, 7, 12
8101 DATA 000000000000
8102 DATA 000000000000
8103 DATA 000000000000
8104 DATA 000000000000
8105 DATA 000000000000
8106 DATA 000000000000
8107 DATA 000000000000
8108 DATA 222222222222
8109 DATA 111111111111
8110 DATA 111111111111
8112 REM B high flat
8120 DATA 5, 5, 10
8121 DATA 0000000000
8122 DATA 0000000000
8123 DATA 0000000000
8124 DATA 0000000000
8125 DATA 0000000000
8126 DATA 2222222222
8127 DATA 1111111111
8128 DATA 1111111111
8129 DATA 1111111111
8130 DATA 1111111111
8132 REM C steps down from high
8140 DATA 5, 7, 10
8141 DATA 0000000000
8142 DATA 0000000000
8143 DATA 0000000000
8144 DATA 0000000000
8145 DATA 0000000000
8146 DATA 2200000000
8147 DATA 1122200000
8148 DATA 1111122222
8149 DATA 1111111111
8150 DATA 1111111111
8152 REM D steps up to high
8160 DATA 7, 5, 10
8161 DATA 0000000000
8162 DATA 0000000000
8163 DATA 0000000000
8164 DATA 0000000000
8165 DATA 0000000000
8166 DATA 0000000022
8167 DATA 0000022211
8168 DATA 2222211111
8169 DATA 1111111111
8170 DATA 1111111111
8172 REM E a hole two wide
8180 DATA 7, 7, 12
8181 DATA 000000000000
8182 DATA 000000000000
8183 DATA 000000000000
8184 DATA 000000000000
8185 DATA 000000000000
8186 DATA 000000000000
8187 DATA 000000000000
8188 DATA 222220022222
8189 DATA 111110011111
8190 DATA 111110011111
8192 REM F a rock floating over a sunken floor
8200 DATA 7, 7, 14
8201 DATA 00000000000000
8202 DATA 00000000000000
8203 DATA 00000222220000
8204 DATA 00002111112000
8205 DATA 00001111111000
8206 DATA 00000111110000
8207 DATA 00000000000000
8208 DATA 22200000000022
8209 DATA 11122222222211
8210 DATA 11111111111111
8212 REM G a hill
8220 DATA 7, 7, 12
8221 DATA 000000000000
8222 DATA 000000000000
8223 DATA 000000000000
8224 DATA 000000000000
8225 DATA 000000000000
8226 DATA 000022220000
8227 DATA 000211112000
8228 DATA 222111111222
8229 DATA 111111111111
8230 DATA 111111111111
8232 REM H a roof overhead
8240 DATA 7, 7, 12
8241 DATA 022222222220
8242 DATA 011111111110
8243 DATA 001111111100
8244 DATA 000000000000
8245 DATA 000000000000
8246 DATA 000000000000
8247 DATA 000000000000
8248 DATA 222222222222
8249 DATA 111111111111
8250 DATA 111111111111
8252 REM I stairs up over holes
8260 DATA 7, 5, 12
8261 DATA 000000000000
8262 DATA 000000000000
8263 DATA 000000000000
8264 DATA 000000000000
8265 DATA 000000000000
8266 DATA 000000000222
8267 DATA 000022220111
8268 DATA 222011110011
8269 DATA 111001100000
8270 DATA 110000000000
8272 REM J stairs down over holes
8280 DATA 5, 7, 12
8281 DATA 000000000000
8282 DATA 000000000000
8283 DATA 000000000000
8284 DATA 000000000000
8285 DATA 000000000000
8286 DATA 222000000000
8287 DATA 111022220000
8288 DATA 110011110222
8289 DATA 000001100111
8290 DATA 000000000011
8292 REM K a hole two wide up high
8300 DATA 5, 5, 10
8301 DATA 0000000000
8302 DATA 0000000000
8303 DATA 0000000000
8304 DATA 0000000000
8305 DATA 0000000000
8306 DATA 2222002222
8307 DATA 1111001111
8308 DATA 1111001111
8309 DATA 1111001111
8310 DATA 1111001111
