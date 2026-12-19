10 REM ONI CHASE - a BASIC game for the Jam for All BASIC Dialects #8
20 REM themes: chasing, bouncing, dots and lines. Chase the oni up a tower of
25 REM ledges. Lines 9000 and up are the art (ART.BAS, made by tools/cli.js pack).
30 WIDTH 480, 150
40 KEY OFF
50 CLS
60 DIM V$(150, 2), K(9), M(9), W1(3), W2(3), P$(6), U$(2, 2)
62 DIM I$(17, 1), N5(17, 1)
70 DIM L1(4), L2(4), L3(4), L4(4), L5(4), L6(4), L7(4), L8(4), L9(4)
80 REM what is printed over the screen in colour (6030): B1 pieces, each at
81 REM row B2(), column B3(), in colour B4(), F$() the text; B5 the colour 6000
82 REM lays in, 7 (plain) but while art of another colour is drawn
84 DIM B2(250), B3(250), B4(250), F$(250)
86 LET B5 = 7
90 LET B$ = ""
100 LET E$ = ""
110 FOR I = 1 TO 160
120 LET B$ = B$ + " "
130 LET E$ = E$ + "="
140 NEXT I
142 REM the fill of a ledge's layer below it, for even and odd world rows:
143 REM P$(1), P$(2) the front layer, P$(3) to P$(6) two layers further back
144 FOR I = 1 TO 6
145 LET P$(I) = ""
146 NEXT I
147 FOR I = 1 TO 5
148 LET P$(1) = P$(1) + ".       .       .       .       "
149 LET P$(2) = P$(2) + "    .       .       .       .   "
150 LET P$(3) = P$(3) + ".               .               "
151 LET P$(4) = P$(4) + "        .               .       "
152 LET P$(5) = P$(5) + ".                               "
153 LET P$(6) = P$(6) + "                .               "
154 NEXT I
155 REM keys, by their numbers K(1) to K(9); the space bar (4) jumps like W (3)
160 LET C$ = "ADW SUJIK"
165 LET G9 = 1
166 REM rows between ledges (7 or 8 to a screen), the jump's speed (24 rows high)
167 REM and the fall per tick for the hero and the logs alike
168 LET D9 = 20
169 LET J8 = 5.47
170 LET F7 = .56
172 LET W = 1
174 GOSUB 6900
180 GOSUB 300
190 GOTO 400
300 REM ---- start a chase: the hero on the ground, the oni six ledges up
310 LET X = 40
312 LET Y = 0
314 LET U = 0
316 LET V = 0
318 LET G = 1
322 LET F1 = 1
324 LET A = 0
326 LET A1 = 0
328 LET H = 0
330 LET D1 = 0
332 LET R = 0
334 LET C1 = 148
336 LET O5 = 6
338 LET N9 = O5
340 GOSUB 1800
342 LET O1 = INT((W1(W3) + W2(W3)) / 2)
344 LET O2 = D9 * O5
346 LET O3 = -1
348 LET O4 = 0
350 LET O6 = 0
351 LET O7 = 6
352 LET O8 = 0
353 LET O9 = -1
354 LET E = 0
355 LET Q7 = 0
356 LET N6 = 3
357 LET N7 = 0
358 LET N8 = 0
359 LET Q8 = 0
360 FOR I = 1 TO 4
362 LET L5(I) = 0
364 NEXT I
376 LET L = 0
378 LET T5 = 0
379 LET T9 = 0
380 LET S9 = 0
390 RETURN
400 REM ---- one frame: read every key the shell sent (it sends each held key
402 REM once a frame), then play one tick (24 a second). While U is held the
404 REM world moves one tick in 3. M() holds the keys of the last tick played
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
510 GOSUB 1700
512 IF T9 - INT(T9 / 3) * 3 <> 0 THEN 600
520 LET S9 = S9 + 1
530 GOSUB 1000
540 GOSUB 2000
550 GOSUB 2500
560 GOSUB 2700
580 FOR I = 1 TO 9
582 LET M(I) = K(I)
584 NEXT I
600 GOSUB 4000
610 GOTO 400
1000 REM ---- the hero: X the middle of the feet, Y the row it stands on (up is
1002 REM +), U and V its speed; G 0 in the air, 1 on a ledge. Its box is 24
1003 REM columns (12 either side) by world rows Y to Y + 14; its middle Y + 7.5
1004 IF H = 0 THEN 1010
1006 LET H = H - 1
1010 IF D1 = 0 THEN 1020
1012 LET D1 = D1 - 1
1020 REM the action: A 1 strike, 2 hurt; A1 counts its ticks
1022 IF A = 0 THEN 1100
1024 LET A1 = A1 + 1
1026 ON A GOTO 1030, 1080
1030 REM strike: the blow lands on tick 2, the swing ends after tick 6
1032 IF A1 <> 2 THEN 1036
1034 GOSUB 1600
1036 IF A1 < 6 THEN 1100
1038 LET A = 0
1040 GOTO 1100
1080 REM hurt: knocked back, no control for 10 ticks
1082 LET U = U * .85
1084 IF A1 < 10 THEN 1200
1086 LET A = 0
1100 REM ---- A / D run, W or space jumps (from the ground only), S drops
1102 REM through a ledge (U, the strike, is in 1700)
1110 LET Z = 3.2 * (K(2) - K(1))
1112 LET U = U + (Z - U) * .5
1114 IF K(1) = K(2) THEN 1120
1116 LET F1 = K(2) - K(1)
1118 REM a jump starts on the press only, and always goes the full height
1120 IF K(3) = 0 THEN 1160
1122 IF M(3) = 1 THEN 1160
1124 IF G = 0 THEN 1160
1140 LET V = J8
1142 LET G = 0
1160 IF K(5) = 0 THEN 1200
1162 IF M(5) = 1 THEN 1200
1164 IF G = 0 THEN 1200
1166 IF Y < 1 THEN 1200
1167 LET G = 0
1168 LET V = 0
1169 LET D1 = 4
1200 REM ---- move; walk off the end of a ledge and fall
1202 REM the walls keep the hero's box (24 columns, 12 either side) on screen
1210 LET X = X + U
1212 IF X >= 13 THEN 1216
1214 LET X = 13
1216 IF X <= 468 THEN 1220
1218 LET X = 468
1220 IF G = 0 THEN 1300
1222 LET R = R + 1
1224 IF ABS(U) > .3 THEN 1228
1226 LET R = 0
1228 LET Z4 = X
1232 LET N9 = INT(Y / D9 + .5)
1234 GOSUB 1800
1236 GOSUB 1950
1238 IF Z = 1 THEN 1490
1240 LET G = 0
1242 LET V = 0
1244 GOTO 1300
1300 REM in the air: fall, and land on a ledge crossed
1302 LET V = V - F7
1304 IF V >= -6 THEN 1310
1306 LET V = -6
1310 LET Z2 = Y
1312 LET Y = Y + V
1314 IF V > 0 THEN 1490
1316 IF D1 > 0 THEN 1490
1318 LET Z4 = X
1320 LET N9 = INT(Z2 / D9)
1322 IF Y > D9 * N9 THEN 1490
1324 GOSUB 1800
1326 GOSUB 1950
1328 IF Z = 0 THEN 1490
1330 LET Y = D9 * N9
1332 LET V = 0
1334 LET G = 1
1338 GOTO 1490
1490 RETURN
1600 REM ---- the blow: on the oni if it is down here swinging and within reach,
1601 REM else it knocks the locked log away in a straight line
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
1630 REM the cut: a line from the hero to the log, for 4 ticks
1632 LET T1 = X
1634 LET T2 = Y + 7.5
1636 LET T3 = L1(A2)
1638 LET T4 = L2(A2) + 3
1639 LET T5 = 4
1640 RETURN
1650 REM ---- D7, D8: which way a blow sends log B9 (in column widths, length
1652 REM 1): straight away from the hero, or at the oni if within 25 degrees
1654 LET Z1 = L1(B9) - X
1656 LET Z2 = (L2(B9) - Y - 4.5) * 2.4
1658 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1660 IF Z3 > .5 THEN 1668
1662 LET Z1 = 0
1664 LET Z2 = 1
1666 LET Z3 = 1
1668 LET D7 = Z1 / Z3
1670 LET D8 = Z2 / Z3
1672 LET Z1 = O1 - L1(B9)
1674 LET Z2 = (O2 + 5 - L2(B9)) * 2.4
1676 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1678 IF Z3 < 1 THEN 1690
1680 IF (D7 * Z1 + D8 * Z2) / Z3 < .9 THEN 1690
1682 LET D7 = Z1 / Z3
1684 LET D8 = Z2 / Z3
1690 RETURN
1700 REM ---- the charged strike, every tick: press U to start (when the hero is
1702 REM free), hold it while the world slows to a third and the hero lines up
1704 REM the blow, let go to strike the boxed log; after 30 ticks (1.25 s) it
1706 REM strikes by itself. T9 counts the ticks held, 0 when not charging
1708 IF T9 > 0 THEN 1720
1710 IF A > 0 THEN 1790
1712 IF K(6) = 0 THEN 1790
1714 IF M(6) = 1 THEN 1790
1716 LET T9 = 1
1718 RETURN
1720 IF A <> 2 THEN 1726
1722 LET T9 = 0
1724 RETURN
1726 IF K(6) = 0 THEN 1734
1728 IF T9 >= 30 THEN 1734
1730 LET T9 = T9 + 1
1732 RETURN
1734 LET T9 = 0
1736 LET A = 1
1738 LET A1 = 0
1740 LET A2 = L
1741 IF Q8 = 1 THEN 1746
1742 IF L = 0 THEN 1790
1744 LET F1 = SGN(L1(L) - X + .1)
1745 GOTO 1790
1746 LET F1 = SGN(O1 - X + .1)
1790 RETURN
1800 REM ---- the ledges on level N9 (world row D9 * N9): W3 pieces, W1() to W2().
1802 REM Level 0 is the ground. Each level above has one or two ledges of 3 to 6
1804 REM cells, a cell being 16 columns (30 across). The first always holds
1806 REM cell W8 of a path winding up the tower at most 2 cells a level (straight
1808 REM between random cells every 16 levels), so the way up is never cut. The
1810 REM second, on about half the levels, goes in the wider room beside it, a
1812 REM cell or more away. Uses W4 to W9 only, and small whole numbers.
1814 IF N9 > 0 THEN 1824
1816 LET W3 = 1
1818 LET W1(1) = 1
1820 LET W2(1) = 480
1822 RETURN
1824 REM the path: cell W7 at level 16k, cell W8 at level 16k + 16, a line between
1826 LET W4 = INT(N9 / 16)
1828 LET W9 = W4 * 151 + 29
1830 GOSUB 1940
1832 LET W7 = 4 + W9 - INT(W9 / 22) * 22
1834 LET W9 = W4 * 151 + 180
1836 GOSUB 1940
1838 LET W8 = 4 + W9 - INT(W9 / 22) * 22
1840 LET W8 = W7 + INT((W8 - W7) * (N9 - 16 * W4) / 16 + .5)
1842 REM the first ledge: W5 cells from cell W4, over cell W8 of the path
1844 LET W9 = N9 * 73 + 13
1846 GOSUB 1940
1848 LET W5 = 3 + W9 - INT(W9 / 4) * 4
1850 GOSUB 1940
1852 LET W4 = W8 - (W9 - INT(W9 / W5) * W5)
1854 IF W4 >= 0 THEN 1858
1856 LET W4 = 0
1858 IF W4 + W5 <= 30 THEN 1862
1860 LET W4 = 30 - W5
1862 LET W3 = 1
1864 LET W1(1) = 16 * W4 + 1
1866 LET W2(1) = 16 * (W4 + W5)
1868 REM the second: W6 cells of room from cell W7, left or right of the first
1870 GOSUB 1940
1872 IF W9 - INT(W9 / 2) * 2 = 0 THEN 1910
1874 LET W6 = W4 - 1
1876 LET W7 = 0
1878 IF 29 - W4 - W5 <= W6 THEN 1884
1880 LET W6 = 29 - W4 - W5
1882 LET W7 = W4 + W5 + 1
1884 IF W6 < 3 THEN 1910
1886 GOSUB 1940
1888 LET W5 = 3 + W9 - INT(W9 / 4) * 4
1890 IF W5 <= W6 THEN 1894
1892 LET W5 = W6
1894 GOSUB 1940
1896 LET W7 = W7 + W9 - INT(W9 / (W6 - W5 + 1)) * (W6 - W5 + 1)
1898 LET W3 = 2
1900 LET W1(2) = 16 * W7 + 1
1902 LET W2(2) = 16 * (W7 + W5)
1910 RETURN
1940 REM the next small random number W9 (0 to 1008), the same on any machine
1942 LET W9 = W9 * 263 + 71
1944 LET W9 = W9 - INT(W9 / 1009) * 1009
1946 RETURN
1950 REM ---- Z = 1 when column Z4 is over one of the ledges W1() to W2()
1952 LET Z = 0
1954 FOR Z5 = 1 TO W3
1956 IF Z4 < W1(Z5) - 1 THEN 1962
1958 IF Z4 > W2(Z5) + 1 THEN 1962
1960 LET Z = 1
1962 NEXT Z5
1964 RETURN
2000 REM ---- the oni stands on its ledge until the hero comes nearer than
2001 REM INT(O7) levels below it (O7 starts at 6, drops .5 with each stun, down to 2).
2002 REM The tick the hero comes near does not count; if it is still near 8 ticks
2003 REM later, the oni hops up a level, stops there to throw a log at the hero,
2004 REM and hops again after the pause, a level at a time, until the hero is
2005 REM that far below. O1, O2 where it is, O3 its facing, O5 its level, O6
2006 REM ticks left reeling, O8 ticks left in the pause after a throw, O9 which
2007 REM way it threw, Q7 ticks the hero has been near, E ticks into the hop
2008 IF O6 = 0 THEN 2012
2010 LET O6 = O6 - 1
2011 RETURN
2012 IF E > 0 THEN 2300
2013 IF N7 >= 2 THEN 2200
2014 LET O3 = SGN(X - O1 + .1)
2016 IF O8 = 0 THEN 2100
2018 LET O8 = O8 - 1
2019 IF O8 <> 3 THEN 2021
2020 GOSUB 2600
2021 IF O8 > 0 THEN 2390
2022 REM the pause is over: on up while the hero is still near
2023 IF INT(O7) <= 2 THEN 2390
2024 IF O5 - INT(Y / D9) >= INT(O7) THEN 2390
2026 GOSUB 2400
2028 GOTO 2300
2100 REM standing: counting the ticks the hero has been near
2104 IF O5 - INT(Y / D9) < INT(O7) THEN 2110
2106 LET Q7 = 0
2108 RETURN
2110 LET Q7 = Q7 + 1
2112 IF Q7 <= 8 THEN 2390
2114 LET Q7 = 0
2115 IF INT(O7) <= 2 THEN 2118
2116 GOSUB 2400
2117 GOTO 2300
2118 GOSUB 2450
2119 GOTO 2300
2200 REM ---- close in (at a gap of 2): N7 2 swinging the club, the blow coming
2201 REM down on tick 10 of 18; 3 reeling from the hero's blow for 18 ticks.
2202 REM N8 counts the ticks. Then back up to INT(O7) levels above the hero
2204 LET N8 = N8 + 1
2206 IF N7 = 3 THEN 2230
2208 IF N8 <> 10 THEN 2230
2210 GOSUB 2900
2230 IF N8 < 18 THEN 2390
2232 LET N7 = 0
2234 LET Q6 = INT(Y / D9) + INT(O7)
2236 GOSUB 2418
2238 GOTO 2300
2300 REM along the arc; at its end standing on the new level, lifting a log
2301 LET E = E + 1
2302 LET Z1 = E / Q5
2304 LET O1 = Q1 + (Q3 - Q1) * Z1
2306 LET O2 = Q2 + (Q4 - Q2) * Z1 + 4 * (8 + ABS(Q4 - Q2) / 2) * Z1 * (1 - Z1)
2320 IF E < Q5 THEN 2390
2322 LET O5 = Q6
2324 LET E = 0
2326 LET O3 = SGN(X - O1 + .1)
2328 IF N7 = 1 THEN 2334
2330 LET O8 = 12
2332 RETURN
2334 LET N7 = 2
2336 LET N8 = 0
2390 RETURN
2400 REM ---- a hop up one level, onto a random ledge there
2404 LET Q6 = O5 + 1
2418 LET N9 = Q6
2420 GOSUB 1800
2422 LET Z1 = 1 + INT(RND * W3)
2424 LET Q3 = W1(Z1) + 2 + INT(RND * (W2(Z1) - W1(Z1) - 3))
2426 LET Q1 = O1
2428 LET Q2 = O2
2430 LET Q4 = D9 * Q6
2432 LET Q5 = 12 + INT(ABS(Q4 - Q2) / 7)
2434 LET O3 = SGN(Q3 - Q1 + .1)
2436 LET E = 0
2438 RETURN
2450 REM ---- a jump down onto the hero's level, landing 36 columns from it on
2451 REM the side the oni comes from (kept on the ledge the hero is over), to
2452 REM swing its club
2453 LET Q6 = INT(Y / D9)
2454 LET N9 = Q6
2455 GOSUB 1800
2456 LET Q3 = X + 36 * SGN(O1 - X + .1)
2458 LET Z2 = 1
2460 FOR Z5 = 1 TO W3
2462 IF X < W1(Z5) - 1 THEN 2466
2464 IF X > W2(Z5) + 1 THEN 2466
2465 LET Z2 = Z5
2466 NEXT Z5
2468 IF Q3 >= W1(Z2) + 2 THEN 2471
2470 LET Q3 = W1(Z2) + 2
2471 IF Q3 <= W2(Z2) - 2 THEN 2474
2472 LET Q3 = W2(Z2) - 2
2474 LET N7 = 1
2476 LET Q1 = O1
2478 LET Q2 = O2
2480 LET Q4 = D9 * Q6
2482 LET Q5 = 12 + INT(ABS(Q4 - Q2) / 7)
2484 LET O3 = SGN(X - Q3 + .1)
2486 LET E = 0
2488 RETURN
2500 REM ---- the logs: L5 0 none, 1 bouncing, 2 knocked flying. L1 the middle
2502 REM of its foot, L2 the row under it, L3 and L4 its speed, L6 its age; it
2503 REM bounces one jump high off each ledge and then falls through every level
2504 FOR I = 1 TO 4
2505 REM from that one up (L9 is the lowest level it has bounced off)
2506 ON L5(I) + 1 GOTO 2590, 2510, 2560
2510 LET L6(I) = L6(I) + 1
2512 LET L4(I) = L4(I) - F7
2514 IF L4(I) >= -6 THEN 2518
2516 LET L4(I) = -6
2518 LET L1(I) = L1(I) + L3(I)
2520 IF L1(I) >= 17 THEN 2524
2522 LET L3(I) = ABS(L3(I))
2524 IF L1(I) <= 464 THEN 2528
2526 LET L3(I) = -ABS(L3(I))
2528 LET Z2 = L2(I)
2530 LET L2(I) = L2(I) + L4(I)
2532 IF L4(I) > 0 THEN 2550
2533 IF Z2 < 0 THEN 2550
2534 LET Z4 = L1(I)
2535 LET N9 = INT(Z2 / D9)
2536 IF N9 >= L9(I) THEN 2550
2537 IF L2(I) > D9 * N9 THEN 2550
2538 GOSUB 1800
2539 GOSUB 1950
2540 IF Z = 0 THEN 2550
2541 LET L9(I) = N9
2542 LET Z = D9 * N9
2543 GOSUB 2580
2550 REM gone when far below the screen, or after 15 seconds
2552 IF L2(I) < C1 - 180 THEN 2556
2554 IF L6(I) < 360 THEN 2557
2556 LET L5(I) = 0
2557 GOSUB 2850
2558 GOTO 2590
2560 REM knocked: straight on through everything, until it hits the oni or leaves;
2561 REM a hit stuns the oni and brings its aim half a level nearer the hero
2562 LET L1(I) = L1(I) + L3(I)
2564 LET L2(I) = L2(I) + L4(I)
2566 IF ABS(L1(I) - O1) > 28 THEN 2574
2567 IF L2(I) + 6 < O2 THEN 2574
2568 IF L2(I) > O2 + 16 THEN 2574
2569 LET O6 = 60
2570 LET O4 = O4 + 1
2571 LET L5(I) = 0
2572 IF O7 <= 2 THEN 2574
2573 LET O7 = O7 - .5
2574 IF L1(I) < 1 THEN 2579
2575 IF L1(I) > 480 THEN 2579
2576 IF L2(I) < C1 - 180 THEN 2579
2577 IF L2(I) > C1 + 180 THEN 2579
2578 GOTO 2590
2579 LET L5(I) = 0
2580 REM ---- log I bounces off a floor at height Z, as high as a jump
2581 LET L2(I) = Z
2582 LET L4(I) = J8
2584 RETURN
2590 NEXT I
2592 RETURN
2600 REM ---- a log leaves the oni's hands above its head, toward the hero
2601 IF INT(O7) <= 2 THEN 2640
2602 LET Z2 = 0
2604 FOR Z1 = 4 TO 1 STEP -1
2606 IF L5(Z1) <> 0 THEN 2610
2608 LET Z2 = Z1
2610 NEXT Z1
2612 IF Z2 = 0 THEN 2640
2613 LET O9 = SGN(X - O1 + .1)
2614 LET L1(Z2) = O1
2616 LET L2(Z2) = O2 + 13
2618 REM toward the hero's column in about 40 ticks, at 1 to 3 a tick
2619 LET Z1 = ABS(X - O1) / 40
2620 IF Z1 >= 1 THEN 2626
2621 LET Z1 = 1
2626 IF Z1 <= 3 THEN 2628
2627 LET Z1 = 3
2628 LET L3(Z2) = O9 * Z1
2630 LET L4(Z2) = 1.6
2632 LET L5(Z2) = 1
2634 LET L6(Z2) = 0
2636 LET L9(Z2) = INT(L2(Z2) / D9) + 1
2640 RETURN
2700 REM ---- the cut fades; then the lock (L): the nearest bouncing log within
2702 REM 48 column widths of the hero's middle (48 columns across, 20 rows up
2703 REM or down)
2704 IF T5 = 0 THEN 2708
2706 LET T5 = T5 - 1
2708 LET Q8 = 0
2710 IF N7 <> 2 THEN 2722
2712 LET Z1 = O1 - X
2714 LET Z2 = (O2 - Y + .5) * 2.4
2716 IF Z1 * Z1 + Z2 * Z2 > 2304 THEN 2722
2718 LET Q8 = 1
2722 LET L = 0
2724 LET Z3 = 99999
2726 FOR I = 1 TO 4
2728 IF L5(I) <> 1 THEN 2740
2730 LET Z1 = L1(I) - X
2731 LET Z2 = L2(I) - Y - 4.5
2732 IF Z1 * Z1 / 2304 + Z2 * Z2 / 400 > 1 THEN 2740
2733 LET Z2 = Z2 * 2.4
2734 LET Z = Z1 * Z1 + Z2 * Z2
2736 IF Z >= Z3 THEN 2740
2738 LET Z3 = Z
2739 LET L = I
2740 NEXT I
2742 IF L = 0 THEN 2790
2744 LET B9 = L
2746 GOSUB 1650
2790 RETURN
2850 REM ---- bouncing log I meets the hero: stamped on from above (a spring
2852 REM up), or a hit (knocked back, 1.5 seconds blinking and safe)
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
2882 LET A = 2
2884 LET A1 = 0
2886 LET H = 36
2888 LET U = -3 * SGN(L1(I) - X + .1)
2890 LET V = 3
2892 LET G = 0
2894 LET L3(I) = -L3(I)
2898 RETURN
2900 REM ---- the club comes down: it hits the hero ahead of the oni (up to 40
2901 REM columns, the hero's box half 12 more) on about its level
2902 IF H > 0 THEN 2928
2904 IF (X - O1) * O3 < -12 THEN 2928
2906 IF (X - O1) * O3 > 52 THEN 2928
2908 IF ABS(Y - O2) > 12 THEN 2928
2910 LET A = 2
2912 LET A1 = 0
2914 LET H = 36
2916 LET U = 3 * O3
2918 LET V = 3
2920 LET G = 0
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
4000 REM ---- draw. The camera keeps the hero's feet near screen row 102;
4001 REM screen row J shows world row C1 - J + 2, and every D9th row has ledges.
4002 REM screen row J shows world row C1 - J + 2, and every D9th row has ledges.
4004 REM Each ledge's layer reaches down to the bottom of the screen, the lower
4006 REM layers in front: a row below level U9 shows layer U9, where it has its
4008 REM gap layer U9 + 1 behind, then U9 + 2 (the band, made once in 4050)
4010 LET Z = INT(Y) + 100 - C1
4012 LET C1 = C1 + SGN(Z) * INT((ABS(Z) + 1) / 2)
4014 IF C1 >= 148 THEN 4020
4016 LET C1 = 148
4018 REM a screen row is three strings of 160: V$(J, 0) to V$(J, 2)
4020 FOR J = 2 TO 150
4021 LET Z1 = C1 - J + 2
4022 LET Z = INT(Z1 / D9) + 1
4023 IF Z = U9 THEN 4025
4024 GOSUB 4051
4025 LET Z2 = 1 + Z1 - INT(Z1 / 2) * 2
4026 LET V$(J, 0) = U$(Z2, 0)
4027 LET V$(J, 1) = U$(Z2, 1)
4028 LET V$(J, 2) = U$(Z2, 2)
4030 IF Z1 - INT(Z1 / D9) * D9 <> 0 THEN 4040
4031 LET N9 = Z1 / D9
4032 GOSUB 1800
4033 FOR Z5 = 1 TO W3
4034 LET C = W1(Z5)
4035 LET Z3 = W2(Z5) - W1(Z5) + 1
4036 GOSUB 4043
4037 NEXT Z5
4040 NEXT J
4042 GOTO 4100
4043 LET Z$ = E$
4044 IF Z3 >= 160 THEN 4046
4045 LET Z$ = LEFT$(E$, Z3)
4046 GOSUB 6000
4047 LET C = C + 160
4048 LET Z3 = Z3 - 160
4049 IF Z3 > 0 THEN 4043
4050 RETURN
4051 REM ---- the band below level U9: U$(1, k) the three pieces of even world
4052 REM rows, U$(2, k) of odd ones. Layers U9 + 2, U9 + 1, U9 from the back,
4053 REM each over the one behind; the front layer's ends are edged with ':'
4054 REM (not at the sides)
4055 LET U9 = Z
4056 FOR U7 = 1 TO 2
4058 LET U$(U7, 0) = B$
4060 LET U$(U7, 1) = B$
4061 LET U$(U7, 2) = B$
4062 NEXT U7
4063 FOR U8 = 2 TO 0 STEP -1
4064 LET N9 = U9 + U8
4065 GOSUB 1800
4066 FOR Z5 = 1 TO W3
4067 FOR U7 = 0 TO 2
4068 LET Z3 = W1(Z5) - 160 * U7
4069 LET Z4 = W2(Z5) - 160 * U7
4070 IF Z3 >= 1 THEN 4072
4071 LET Z3 = 1
4072 IF Z4 <= 160 THEN 4074
4073 LET Z4 = 160
4074 IF Z4 < Z3 THEN 4079
4075 LET U$(1, U7) = LEFT$(U$(1, U7), Z3 - 1) + MID$(P$(2 * U8 + 1), Z3, Z4 - Z3 + 1) + MID$(U$(1, U7), Z4 + 1)
4076 LET U$(2, U7) = LEFT$(U$(2, U7), Z3 - 1) + MID$(P$(2 * U8 + 2), Z3, Z4 - Z3 + 1) + MID$(U$(2, U7), Z4 + 1)
4079 NEXT U7
4080 IF U8 > 0 THEN 4092
4081 LET Z3 = W1(Z5)
4082 IF Z3 = 1 THEN 4085
4083 GOSUB 6800
4085 LET Z3 = W2(Z5)
4086 IF Z3 = 480 THEN 4092
4088 GOSUB 6800
4092 NEXT Z5
4094 NEXT U8
4096 RETURN
4100 REM knocked logs' trails, the aim of the lock, the cut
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
4300 REM the logs: the slab from m_drop_2, 32 wide and 6 high, facing the way
4301 REM it goes
4302 FOR I = 1 TO 4
4304 IF L5(I) = 0 THEN 4330
4306 LET A9 = 7
4308 IF L3(I) >= 0 THEN 4312
4310 LET A9 = 14
4312 LET F9 = 1
4314 LET Z6 = L1(I)
4316 LET Z7 = L2(I)
4318 GOSUB 6200
4330 NEXT I
4400 REM the oni: m_stand waiting, m_walk along a hop, m_drop lifting the log
4402 REM in the pause after it (thrown at the end of frame 3), m_attack swinging
4403 REM its club; blinking (and seeing stars when stunned) while it reels
4404 IF O6 = 0 THEN 4408
4406 IF O6 - INT(O6 / 4) * 4 < 1 THEN 4470
4407 GOTO 4410
4408 IF N7 <> 3 THEN 4410
4409 IF N8 - INT(N8 / 2) * 2 = 1 THEN 4470
4410 LET A9 = 3
4411 LET F9 = 1
4412 IF E > 0 THEN 4420
4413 IF N7 = 2 THEN 4424
4414 IF O8 < 4 THEN 4430
4415 LET A9 = 6
4416 LET F9 = INT((12 - O8) / 3) + 1
4417 GOTO 4430
4420 LET A9 = 4
4422 LET F9 = INT((E - 1) / 4) - INT((E - 1) / 16) * 4 + 1
4423 GOTO 4430
4424 LET A9 = 5
4426 LET F9 = INT(N8 / 3) + 1
4427 IF F9 <= 5 THEN 4430
4428 LET F9 = 5
4430 IF O3 > 0 THEN 4460
4432 LET A9 = A9 + 7
4460 LET Z6 = O1
4462 LET Z7 = O2
4464 GOSUB 6200
4470 IF O6 = 0 THEN 4500
4472 LET J = C1 - INT(O2 + .5) - 17
4474 LET C = INT(O1 + .5) - 5
4476 LET Z$ = MID$("*  .  *  .  *  .  ", 1 + INT(S9 / 3) - INT(S9 / 9) * 3, 11)
4478 GOSUB 6000
4500 REM the hero: s_run while running (a frame every 4 ticks), s_run 3 in the
4502 REM air, s_stand otherwise (striking, charging, hit: no pictures yet);
4503 REM blinking while it is safe after a hit
4504 IF H - INT(H / 2) * 2 = 1 THEN 4586
4506 LET A9 = 1
4508 LET F9 = 1
4510 IF A > 0 THEN 4570
4512 IF T9 > 0 THEN 4570
4514 IF G > 0 THEN 4520
4516 LET A9 = 2
4518 LET F9 = 3
4519 GOTO 4570
4520 IF R = 0 THEN 4570
4522 LET A9 = 2
4524 LET F9 = INT((R - 1) / 4) - INT((R - 1) / 24) * 6 + 1
4570 IF F1 > 0 THEN 4580
4572 LET A9 = A9 + 7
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
4600 REM the lock: four corners round the log U would strike, 40 by 10, and while
4601 IF Q8 = 1 THEN 4630
4602 IF L = 0 THEN 4700
4603 REM charging a second box shrinking from twice that; or round the oni
4604 LET N1 = INT(L1(L) + .5) - 19
4606 LET N2 = N1 + 39
4608 LET N3 = C1 - INT(L2(L) + .5) - 6
4610 LET N4 = N3 + 9
4612 GOSUB 6700
4614 IF T9 = 0 THEN 4700
4616 LET Z = 2 - T9 / 30
4618 LET N1 = INT(INT(L1(L) + .5) + 1 - 20 * Z)
4620 LET N2 = N1 + INT(40 * Z + .5) - 1
4622 LET N3 = INT(C1 - INT(L2(L) + .5) - 1 - 5 * Z)
4624 LET N4 = N3 + INT(10 * Z + .5) - 1
4626 GOSUB 6700
4628 GOTO 4700
4630 REM the swinging oni within reach: the corners round it
4631 LET N1 = INT(O1 + .5) - 17
4632 LET N2 = N1 + 34
4633 LET N3 = C1 - INT(O2 + .5) - 15
4634 LET N4 = N3 + 17
4635 GOSUB 6700
4700 REM an oni above the screen shows as a mark on row 2
4702 IF O2 < C1 - 10 THEN 4800
4704 LET J = 2
4706 LET C = INT(O1 + .5) - 4
4712 LET Z$ = " ^ ONI ^ "
4714 GOSUB 6000
4800 REM the status row, and the messages of the title and the end
4802 LET Z = INT(Y / D9)
4804 GOSUB 6300
4806 LET M$ = " ONI CHASE   |   YOU: LEDGE " + Z$
4808 LET Z = O5
4810 GOSUB 6300
4812 LET M$ = M$ + "   ONI: LEDGE " + Z$ + "   GAP "
4813 GOSUB 6600
4814 LET Z = O4
4815 GOSUB 6300
4816 LET M$ = M$ + "   STUNS " + Z$ + "   ONI LIFE "
4817 LET Z = N6
4818 GOSUB 6300
4819 LET M$ = M$ + Z$ + "   TIME "
4820 GOSUB 6400
4822 LET M$ = M$ + Z$ + "   |   A/D MOVE   W/SPACE JUMP   S DROP THROUGH   HOLD U, LET GO: STRIKE"
4824 LET V$(1, 0) = LEFT$(M$, 160)
4825 LET V$(1, 0) = V$(1, 0) + LEFT$(B$, 160 - LEN(V$(1, 0)))
4826 LET V$(1, 1) = MID$(M$ + " ", 161)
4827 LET V$(1, 1) = V$(1, 1) + LEFT$(B$, 160 - LEN(V$(1, 1)))
4828 LET V$(1, 2) = B$
4830 ON W + 1 GOTO 4900, 4840, 4870
4840 LET M$ = "THE ONI IS GETTING AWAY UP THE TOWER!"
4842 LET J = 30
4844 GOSUB 6500
4846 LET M$ = "IT WAITS 6 LEDGES ABOVE YOU. COME NEARER AND IT HOPS UP A LEDGE AT A TIME, STOPPING ON EACH TO THROW A LOG THAT BOUNCES DOWN. JUMP IT, OR STAMP ON IT TO SPRING UP."
4848 LET J = 39
4850 GOSUB 6500
4852 LET M$ = "HOLD U AND TIME SLOWS (1.25 S AT MOST) TO LINE UP; LET GO TO KNOCK THE BOXED LOG, UP TO HALF THE SCREEN AWAY, IN A STRAIGHT LINE."
4854 LET J = 45
4856 GOSUB 6500
4858 LET M$ = "KNOCK A LOG INTO THE ONI TO STUN IT: EACH STUN BRINGS IT HALF A LEDGE NEARER (THE GAP). AT A GAP OF 2 IT STOPS THROWING AND JUMPS DOWN TO CLUB YOU."
4860 LET J = 51
4862 GOSUB 6500
4864 LET M$ = "STRIKE IT WHILE IT SWINGS TO BREAK THE BLOW. THREE STRIKES AND IT IS BEATEN.          PRESS ANY KEY TO GIVE CHASE"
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
6600 REM ---- add the oni's gap O7 (a multiple of .5) to M$ as N.N
6602 LET Z = INT(O7)
6604 GOSUB 6300
6606 LET M$ = M$ + Z$ + ".0"
6608 IF O7 - INT(O7) < .25 THEN 6612
6610 LET M$ = LEFT$(M$, LEN(M$) - 1) + "5"
6612 RETURN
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
6800 REM ---- an end of a terrace: ':' at column Z3 of the band rows U$()
6802 LET U7 = INT((Z3 - 1) / 160)
6804 LET Z4 = Z3 - 160 * U7
6806 LET U$(1, U7) = LEFT$(U$(1, U7), Z4 - 1) + ":" + MID$(U$(1, U7), Z4 + 1)
6808 LET U$(2, U7) = LEFT$(U$(2, U7), Z4 - 1) + ":" + MID$(U$(2, U7), Z4 + 1)
6810 RETURN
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
