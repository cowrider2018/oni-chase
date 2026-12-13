10 REM ONI CHASE - a BASIC game for the Jam for All BASIC Dialects #8
20 REM themes: chasing, bouncing, dots and lines. Chase the oni up a tower of
25 REM ledges. Lines 9000 and up are the art (ART.BAS, made by tools/cli.js pack).
30 WIDTH 160, 50
40 KEY OFF
50 CLS
60 DIM V$(50), K(9), M(9), W1(3), W2(3)
70 DIM L1(4), L2(4), L3(4), L4(4), L5(4), L6(4), L7(4), L8(4), L9(4)
80 DIM P1(6), P2(6), P3(6), N1(3), N2(3), N3(3), N4(3), N5(3)
90 LET B$ = ""
100 LET E$ = ""
110 FOR I = 1 TO 160
120 LET B$ = B$ + " "
130 LET E$ = E$ + "="
140 NEXT I
150 REM keys, by their numbers K(1) to K(9); the space bar (4) jumps like W (3)
160 LET C$ = "ADW SUJIK"
165 LET G9 = 1
166 REM rows between ledges, the jump's speed (15 rows high) and the fall per
167 REM tick for the hero and the logs alike
168 LET D9 = 13
169 LET J8 = 3.04
170 LET F7 = .28
172 LET W = 1
180 GOSUB 300
190 GOTO 400
300 REM ---- start a chase: the hero on the ground, the oni three ledges up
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
334 LET C1 = 48
336 LET O5 = 3
338 LET N9 = O5
340 GOSUB 1800
342 LET O1 = INT((W1(W3) + W2(W3)) / 2)
344 LET O2 = D9 * O5
346 LET O3 = -1
348 LET O4 = 0
350 LET O6 = 0
352 GOSUB 2480
354 FOR I = 1 TO 6
356 LET P3(I) = 0
358 NEXT I
360 FOR I = 1 TO 4
362 LET L5(I) = 0
364 NEXT I
366 FOR I = 1 TO 3
368 LET N5(I) = 0
370 NEXT I
372 LET P4 = 0
374 LET N = 0
376 LET L = 0
378 LET P = 0
380 LET S9 = 0
390 RETURN
400 REM ---- one frame: read every key the shell sent (it sends each held key
402 REM once a frame), then play one tick (24 a second)
410 LOCATE 1, 1
420 FOR I = 1 TO 9
422 LET M(I) = K(I)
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
480 IF W = 0 THEN 520
482 REM the title, or the end: wait for a key
484 LET Z = RND
486 IF Y9 = 0 THEN 492
488 LET Y9 = Y9 - 1
490 GOTO 600
492 IF Y8 = 0 THEN 600
494 IF W = 1 THEN 498
496 GOSUB 300
498 LET W = 0
499 GOTO 600
520 LET S9 = S9 + 1
530 GOSUB 1000
540 GOSUB 2000
550 GOSUB 2500
560 GOSUB 2700
570 GOSUB 2900
600 GOSUB 4000
610 GOTO 400
1000 REM ---- the hero: X the middle of the feet, Y the row it stands on (up is
1002 REM +), U and V its speed; G 0 in the air, 1 on a ledge, 2 on sword line G1
1004 IF H = 0 THEN 1010
1006 LET H = H - 1
1010 IF D1 = 0 THEN 1020
1012 LET D1 = D1 - 1
1020 REM the action: A 1 strike, 2 dash, 3 hurt; A1 counts its ticks
1022 IF A = 0 THEN 1100
1024 LET A1 = A1 + 1
1026 ON A GOTO 1030, 1050, 1080
1030 REM strike: the blow lands on tick 2, the swing ends after tick 6
1032 IF A1 <> 2 THEN 1036
1034 GOSUB 1600
1036 IF A1 < 6 THEN 1100
1038 LET A = 0
1040 GOTO 1100
1050 REM dash: 4 ticks straight to the point, the body's middle onto it
1052 LET X = Q7 + (P1(A2) - Q7) * A1 / 4
1054 LET Y = Q8 + (P2(A2) - 5 - Q8) * A1 / 4
1056 IF A1 < 4 THEN 1490
1058 GOSUB 1700
1060 GOTO 1490
1080 REM hurt: knocked back, no control for 10 ticks
1082 LET U = U * .85
1084 IF A1 < 10 THEN 1200
1086 LET A = 0
1100 REM ---- A / D run, W or space jumps (from the ground only), S drops
1102 REM through a ledge, U strikes the boxed log, J dashes to the marked point
1110 LET Z = 1.6 * (K(2) - K(1))
1112 LET U = U + (Z - U) * .5
1114 IF K(1) = K(2) THEN 1120
1116 LET F1 = K(2) - K(1)
1120 IF K(3) = 0 THEN 1150
1122 IF M(3) = 1 THEN 1160
1124 IF G = 0 THEN 1160
1140 LET V = J8
1142 LET G = 0
1145 LET J9 = 1
1146 GOTO 1160
1150 REM let go of the jump while rising: a short hop
1151 IF J9 = 0 THEN 1160
1152 IF V <= 1 THEN 1160
1154 LET V = 1
1160 IF K(5) = 0 THEN 1170
1162 IF M(5) = 1 THEN 1170
1164 IF G = 0 THEN 1170
1166 IF Y < 1 THEN 1170
1167 LET G = 0
1168 LET V = 0
1169 LET D1 = 4
1170 IF A > 0 THEN 1200
1172 IF K(6) = 0 THEN 1184
1174 IF M(6) = 1 THEN 1184
1176 LET A = 1
1178 LET A1 = 0
1180 LET A2 = L
1181 IF L = 0 THEN 1200
1182 LET F1 = SGN(L1(L) - X + .1)
1183 GOTO 1200
1184 IF K(7) = 0 THEN 1200
1186 IF M(7) = 1 THEN 1200
1188 IF P = 0 THEN 1200
1190 LET A = 2
1191 LET A1 = 0
1192 LET A2 = P
1193 LET Q7 = X
1194 LET Q8 = Y
1195 LET G = 0
1196 LET F1 = SGN(P1(P) - X + .1)
1197 GOTO 1490
1200 REM ---- move; walk off the end of a ledge or line and fall
1210 LET X = X + U
1212 IF X >= 3 THEN 1216
1214 LET X = 3
1216 IF X <= 158 THEN 1220
1218 LET X = 158
1220 IF G = 0 THEN 1300
1222 LET R = R + 1
1224 IF ABS(U) > .3 THEN 1228
1226 LET R = 0
1228 LET Z4 = X
1230 IF G = 2 THEN 1260
1232 LET N9 = INT(Y / D9 + .5)
1234 GOSUB 1800
1236 GOSUB 1950
1238 IF Z = 1 THEN 1490
1240 LET G = 0
1242 LET V = 0
1244 GOTO 1300
1260 LET Z1 = G1
1262 GOSUB 1980
1264 IF Z < 0 THEN 1240
1266 LET Y = Z
1268 GOTO 1490
1300 REM in the air: fall, and land on a ledge or a sword line crossed
1302 LET V = V - F7
1304 IF V >= -3 THEN 1310
1306 LET V = -3
1310 LET Z2 = Y
1312 LET Y = Y + V
1314 IF V > 0 THEN 1490
1316 IF D1 > 0 THEN 1490
1318 LET Z4 = X
1320 LET N9 = INT(Z2 / D9)
1322 IF Y > D9 * N9 THEN 1340
1324 GOSUB 1800
1326 GOSUB 1950
1328 IF Z = 0 THEN 1340
1330 LET Y = D9 * N9
1332 LET V = 0
1334 LET G = 1
1338 GOTO 1490
1340 FOR Z1 = 1 TO 3
1342 GOSUB 1980
1344 IF Z < 0 THEN 1360
1346 IF Z2 < Z THEN 1360
1348 IF Y > Z THEN 1360
1350 LET Y = Z
1352 LET V = 0
1354 LET G = 2
1356 LET G1 = Z1
1360 NEXT Z1
1490 RETURN
1600 REM ---- the blow knocks the locked log away in a straight line
1610 IF A2 = 0 THEN 1640
1612 IF L5(A2) <> 1 THEN 1640
1614 LET B9 = A2
1616 GOSUB 1650
1620 LET L3(A2) = 5 * D7
1622 LET L4(A2) = 5 * D8 / 2.4
1624 LET L5(A2) = 2
1626 LET L7(A2) = L1(A2)
1628 LET L8(A2) = L2(A2)
1640 RETURN
1650 REM ---- D7, D8: which way a blow sends log B9 (in column widths, length
1652 REM 1): straight away from the hero, or at the oni if within 25 degrees
1654 LET Z1 = L1(B9) - X
1656 LET Z2 = (L2(B9) - Y - 4) * 2.4
1658 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1660 IF Z3 > .5 THEN 1668
1662 LET Z1 = 0
1664 LET Z2 = 1
1666 LET Z3 = 1
1668 LET D7 = Z1 / Z3
1670 LET D8 = Z2 / Z3
1672 LET Z1 = O1 - L1(B9)
1674 LET Z2 = (O2 + 4 - L2(B9)) * 2.4
1676 LET Z3 = SQR(Z1 * Z1 + Z2 * Z2)
1678 IF Z3 < 1 THEN 1690
1680 IF (D7 * Z1 + D8 * Z2) / Z3 < .9 THEN 1690
1682 LET D7 = Z1 / Z3
1684 LET D8 = Z2 / Z3
1690 RETURN
1700 REM ---- the dash arrives: a sword line from where it started to the point
1702 LET N = N + 1
1704 IF N <= 3 THEN 1708
1706 LET N = 1
1708 LET N1(N) = Q7
1710 LET N2(N) = Q8
1712 LET N3(N) = X
1714 LET N4(N) = Y
1716 LET N5(N) = 72
1718 LET P3(A2) = 0
1720 LET A = 0
1722 LET V = 1
1723 LET J9 = 0
1724 LET G = 0
1730 RETURN
1800 REM ---- the ledges on level N9 (world row D9 * N9): W3 pieces, W1() to W2().
1802 REM Level 0 is the ground. Each level above is 20 cells of 8 columns with one
1804 REM gap of 6 cells (30%) that may wrap round the sides; whatever touches a
1806 REM side, ledge or gap, is at least 3 cells (15%). Small whole numbers only.
1810 IF N9 > 0 THEN 1820
1812 LET W3 = 1
1814 LET W1(1) = 1
1816 LET W2(1) = 160
1818 RETURN
1820 LET Z6 = N9 * 73 + 13
1822 LET Z6 = Z6 - INT(Z6 / 1009) * 1009
1824 LET Z7 = Z6 * Z6 + 31
1826 LET Z7 = Z7 - INT(Z7 / 1009) * 1009
1828 REM the gap starts at cell 0, 3 to 11, 14 or 17 (12 choices)
1830 LET Z8 = Z7 - INT(Z7 / 12) * 12
1832 LET Z5 = Z8 + 2
1834 IF Z8 > 0 THEN 1838
1836 LET Z5 = 0
1838 IF Z8 < 10 THEN 1842
1840 LET Z5 = 14 + 3 * (Z8 - 10)
1842 REM the ledge: the 14 cells after the gap, cut in two where it wraps
1844 LET Z5 = Z5 + 6
1846 IF Z5 < 20 THEN 1850
1848 LET Z5 = Z5 - 20
1850 LET W3 = 1
1852 LET W1(1) = 8 * Z5 + 1
1854 LET W2(1) = 8 * Z5 + 112
1856 IF W2(1) <= 160 THEN 1866
1858 LET W3 = 2
1860 LET W1(2) = 1
1862 LET W2(2) = W2(1) - 160
1864 LET W2(1) = 160
1866 RETURN
1950 REM ---- Z = 1 when column Z4 is over one of the ledges W1() to W2()
1952 LET Z = 0
1954 FOR Z5 = 1 TO W3
1956 IF Z4 < W1(Z5) - 1 THEN 1962
1958 IF Z4 > W2(Z5) + 1 THEN 1962
1960 LET Z = 1
1962 NEXT Z5
1964 RETURN
1980 REM ---- Z = the height of sword line Z1 at column Z4, or -1 off it
1982 LET Z = -1
1984 IF N5(Z1) = 0 THEN 1998
1986 IF N3(Z1) = N1(Z1) THEN 1998
1988 IF (Z4 - N1(Z1)) * (Z4 - N3(Z1)) > 0 THEN 1998
1990 LET Z = N2(Z1) + (N4(Z1) - N2(Z1)) * (Z4 - N1(Z1)) / (N3(Z1) - N1(Z1))
1998 RETURN
2000 REM ---- the oni: O 1 rests, 2 throws, 3 hops; E counts its ticks.
2002 REM O1, O2 where it stands, O3 its facing, O6 ticks left reeling from a hit
2004 IF O6 = 0 THEN 2010
2006 LET O6 = O6 - 1
2008 RETURN
2010 LET E = E + 1
2012 ON O GOTO 2100, 2200, 2300
2100 REM rest, facing the hero; flee at once from a hero who comes too near
2102 LET O3 = SGN(X - O1 + .1)
2104 GOSUB 2950
2106 IF Z < 40 THEN 2400
2108 IF E < T THEN 2190
2110 REM rested: far ahead it only throws; near, it hops on up or throws
2112 IF O2 - Y > 60 THEN 2120
2114 IF O2 < Y THEN 2400
2116 IF RND < .35 THEN 2400
2120 LET Z2 = 0
2122 FOR Z1 = 1 TO 4
2124 IF L5(Z1) = 0 THEN 2128
2126 LET Z2 = Z2 + 1
2128 NEXT Z1
2130 IF Z2 >= 3 THEN 2480
2132 LET O = 2
2134 LET E = 0
2190 RETURN
2200 REM throw (ONI-THROW): the log leaves its hand on tick 13
2210 IF E <> 13 THEN 2220
2212 GOSUB 2600
2220 IF E < 24 THEN 2190
2230 GOTO 2480
2300 REM hop along an arc to the next ledge, leaving a point at its top
2302 LET Z1 = E / Q5
2304 LET O1 = Q1 + (Q3 - Q1) * Z1
2306 LET O2 = Q2 + (Q4 - Q2) * Z1 + 4 * (6 + ABS(Q4 - Q2) / 2) * Z1 * (1 - Z1)
2308 IF E <> INT(Q5 / 2) THEN 2320
2310 GOSUB 2650
2320 IF E < Q5 THEN 2190
2322 LET O5 = Q6
2324 GOTO 2480
2400 REM ---- start a hop to the first level at least 12 rows up, onto a random
2402 REM ledge there; with the hero within 21 rows below (or above it), to the
2403 REM first level at least 26 rows over the hero
2404 LET Z = O2 + 12
2405 IF O2 - Y > 21 THEN 2409
2406 IF Y + 26 <= Z THEN 2409
2407 LET Z = Y + 26
2409 LET Q6 = -INT(-Z / D9)
2410 LET N9 = Q6
2412 GOSUB 1800
2414 LET Z1 = 1 + INT(RND * W3)
2416 LET Q3 = W1(Z1) + 2 + INT(RND * (W2(Z1) - W1(Z1) - 3))
2418 LET Q1 = O1
2420 LET Q2 = O2
2422 LET Q4 = D9 * Q6
2424 LET Q5 = 12 + INT((Q4 - Q2) / 3.5)
2426 LET O3 = SGN(Q3 - Q1 + .1)
2428 LET O = 3
2430 LET E = 0
2432 RETURN
2480 REM ---- rest for 0.5 to 1.25 seconds
2482 LET O = 1
2484 LET E = 0
2486 LET T = 12 + INT(RND * 18)
2488 RETURN
2500 REM ---- the logs: L5 0 none, 1 bouncing, 2 knocked flying. L1 the middle
2502 REM of its foot, L2 the row under it, L3 and L4 its speed, L6 its age; it
2503 REM bounces one jump high off each ledge and then falls through every level
2505 REM from that one up (L9 is the lowest level it has bounced off)
2504 FOR I = 1 TO 4
2506 ON L5(I) + 1 GOTO 2590, 2510, 2560
2510 LET L6(I) = L6(I) + 1
2512 LET L4(I) = L4(I) - F7
2514 IF L4(I) >= -3 THEN 2518
2516 LET L4(I) = -3
2518 LET L1(I) = L1(I) + L3(I)
2520 IF L1(I) >= 3 THEN 2524
2522 LET L3(I) = ABS(L3(I))
2524 IF L1(I) <= 158 THEN 2528
2526 LET L3(I) = -ABS(L3(I))
2528 LET Z2 = L2(I)
2530 LET L2(I) = L2(I) + L4(I)
2532 IF L4(I) > 0 THEN 2550
2533 IF Z2 < 0 THEN 2546
2534 LET Z4 = L1(I)
2535 LET N9 = INT(Z2 / D9)
2536 IF N9 >= L9(I) THEN 2546
2537 IF L2(I) > D9 * N9 THEN 2546
2538 GOSUB 1800
2539 GOSUB 1950
2540 IF Z = 0 THEN 2546
2541 LET L9(I) = N9
2542 LET Z = D9 * N9
2543 GOSUB 2580
2546 FOR Z1 = 1 TO 3
2547 GOSUB 1980
2548 GOSUB 2800
2549 NEXT Z1
2550 REM gone when far below the screen, or after 15 seconds
2552 IF L2(I) < C1 - 60 THEN 2556
2554 IF L6(I) < 360 THEN 2557
2556 LET L5(I) = 0
2557 GOSUB 2850
2558 GOTO 2590
2560 REM knocked: straight on through everything, until it hits the oni or leaves
2562 LET L1(I) = L1(I) + L3(I)
2564 LET L2(I) = L2(I) + L4(I)
2566 IF ABS(L1(I) - O1) > 8 THEN 2572
2567 IF L2(I) + 2 < O2 THEN 2572
2568 IF L2(I) > O2 + 10 THEN 2572
2569 LET O6 = 60
2570 LET O4 = O4 + 1
2571 LET L5(I) = 0
2572 IF L1(I) < 1 THEN 2578
2573 IF L1(I) > 160 THEN 2578
2574 IF L2(I) < C1 - 60 THEN 2578
2575 IF L2(I) > C1 + 60 THEN 2578
2576 GOTO 2590
2578 LET L5(I) = 0
2590 NEXT I
2592 RETURN
2580 REM ---- log I bounces off a floor at height Z, as high as a jump
2581 LET L2(I) = Z
2582 LET L4(I) = J8
2584 RETURN
2600 REM ---- a log leaves the oni's hand, toward the hero
2602 LET Z2 = 0
2604 FOR Z1 = 4 TO 1 STEP -1
2606 IF L5(Z1) <> 0 THEN 2610
2608 LET Z2 = Z1
2610 NEXT Z1
2612 IF Z2 = 0 THEN 2640
2614 LET L1(Z2) = O1 + 10 * O3
2616 LET L2(Z2) = O2 + 5
2618 REM toward the hero's column in about 40 ticks, at .5 to 1.5 a tick
2619 LET Z1 = ABS(X - O1) / 40
2620 IF Z1 >= .5 THEN 2626
2621 LET Z1 = .5
2626 IF Z1 <= 1.5 THEN 2628
2627 LET Z1 = 1.5
2628 LET L3(Z2) = O3 * Z1
2630 LET L4(Z2) = .8
2632 LET L5(Z2) = 1
2634 LET L6(Z2) = 0
2636 LET L9(Z2) = O5 + 1
2640 RETURN
2650 REM ---- a point where the hop tops out, for 10 seconds
2652 LET P4 = P4 + 1
2654 IF P4 <= 6 THEN 2658
2656 LET P4 = 1
2658 LET P1(P4) = O1
2660 LET P2(P4) = O2 + 5
2662 LET P3(P4) = 240
2664 RETURN
2700 REM ---- points and sword lines fade; then what U and J would go for
2702 FOR I = 1 TO 6
2704 IF P3(I) = 0 THEN 2708
2706 LET P3(I) = P3(I) - 1
2708 NEXT I
2710 FOR I = 1 TO 3
2712 IF N5(I) = 0 THEN 2716
2714 LET N5(I) = N5(I) - 1
2716 NEXT I
2720 REM the lock (L): the nearest bouncing log within 30 column widths
2722 LET L = 0
2724 LET Z3 = 900
2726 FOR I = 1 TO 4
2728 IF L5(I) <> 1 THEN 2740
2730 LET Z1 = L1(I) - X
2732 LET Z2 = (L2(I) - Y - 4) * 2.4
2734 LET Z = Z1 * Z1 + Z2 * Z2
2736 IF Z >= Z3 THEN 2740
2738 LET Z3 = Z
2739 LET L = I
2740 NEXT I
2742 IF L = 0 THEN 2750
2744 LET B9 = L
2746 GOSUB 1650
2750 REM the dash (P): the nearest point higher than the feet, within 60
2752 LET P = 0
2754 LET Z3 = 3600
2756 FOR I = 1 TO 6
2758 IF P3(I) = 0 THEN 2770
2760 IF P2(I) - 5 <= Y THEN 2770
2762 LET Z1 = P1(I) - X
2764 LET Z2 = (P2(I) - Y - 5) * 2.4
2766 LET Z = Z1 * Z1 + Z2 * Z2
2767 IF Z >= Z3 THEN 2770
2768 LET Z3 = Z
2769 LET P = I
2770 NEXT I
2790 RETURN
2800 REM ---- falling log I across sword line Z1 (its height Z there): bounce
2802 IF Z < 0 THEN 2810
2804 IF L4(I) > 0 THEN 2810
2806 IF Z2 < Z THEN 2810
2807 IF L2(I) > Z THEN 2810
2808 GOSUB 2580
2810 RETURN
2850 REM ---- bouncing log I meets the hero: stamped on from above (a spring
2852 REM up), or a hit (knocked back, 1.5 seconds blinking and safe)
2854 IF L5(I) <> 1 THEN 2898
2856 IF A = 2 THEN 2898
2858 IF ABS(L1(I) - X) > 4 THEN 2898
2860 IF L2(I) + 2 < Y THEN 2898
2862 IF L2(I) > Y + 9 THEN 2898
2864 IF V >= 0 THEN 2880
2866 IF Y < L2(I) + 1 THEN 2880
2868 LET V = 3.2
2870 LET G = 0
2873 LET J9 = 0
2874 LET L4(I) = -1.5
2876 RETURN
2880 IF H > 0 THEN 2898
2882 LET A = 3
2884 LET A1 = 0
2886 LET H = 36
2888 LET U = -1.5 * SGN(L1(I) - X + .1)
2890 LET V = 1.5
2892 LET G = 0
2894 LET L3(I) = -L3(I)
2898 RETURN
2900 REM ---- caught: the hero touches the oni while it reels (any other time
2901 REM it slips away)
2902 IF O6 = 0 THEN 2990
2903 IF ABS(O1 - X) > 8 THEN 2990
2904 IF O2 > Y + 9 THEN 2990
2906 IF O2 + 9 < Y THEN 2990
2908 LET W = 2
2910 LET Y9 = 36
2990 RETURN
2950 REM ---- Z = how far the hero is from the oni, in column widths
2952 LET Z1 = O1 - X
2954 LET Z2 = (O2 - Y) * 2.4
2956 LET Z = SQR(Z1 * Z1 + Z2 * Z2)
2958 RETURN
4000 REM ---- draw. The camera keeps the hero's feet near screen row 34;
4002 REM screen row J shows world row C1 - J + 2, and every D9th row has ledges
4010 LET Z = INT(Y) + 32 - C1
4012 LET C1 = C1 + SGN(Z) * INT((ABS(Z) + 1) / 2)
4014 IF C1 >= 48 THEN 4020
4016 LET C1 = 48
4020 FOR J = 2 TO 50
4022 LET V$(J) = B$
4024 LET Z1 = C1 - J + 2
4026 IF Z1 - INT(Z1 / D9) * D9 <> 0 THEN 4040
4028 LET N9 = Z1 / D9
4030 GOSUB 1800
4032 FOR Z5 = 1 TO W3
4034 LET V$(J) = LEFT$(V$(J), W1(Z5) - 1) + LEFT$(E$, W2(Z5) - W1(Z5) + 1) + MID$(V$(J), W2(Z5) + 1)
4036 NEXT Z5
4040 NEXT J
4100 REM sword lines (blinking out), knocked logs' trails, the aim of the lock
4102 FOR I = 1 TO 3
4104 IF N5(I) = 0 THEN 4120
4106 IF N5(I) > 24 THEN 4110
4108 IF S9 - INT(S9 / 4) * 4 < 2 THEN 4120
4110 LET G5 = N1(I)
4112 LET G6 = N2(I)
4114 LET G7 = N3(I)
4116 LET G8 = N4(I)
4117 LET G$ = ""
4118 LET G9 = 1
4119 GOSUB 6100
4120 NEXT I
4130 FOR I = 1 TO 4
4132 IF L5(I) <> 2 THEN 4141
4134 LET G5 = L7(I)
4135 LET G6 = L8(I) + 1
4136 LET G7 = L1(I)
4137 LET G8 = L2(I) + 1
4138 LET G$ = ":"
4139 LET G9 = 2
4140 GOSUB 6100
4141 NEXT I
4150 IF L = 0 THEN 4200
4152 LET G5 = L1(L) + 4 * D7
4154 LET G6 = L2(L) + 1 + 4 * D8 / 2.4
4156 LET G7 = L1(L) + 40 * D7
4158 LET G8 = L2(L) + 1 + 40 * D8 / 2.4
4160 LET G$ = "."
4162 LET G9 = 3
4164 GOSUB 6100
4200 REM the oni's points (the one J would dash to in brackets)
4202 FOR I = 1 TO 6
4204 IF P3(I) = 0 THEN 4220
4206 IF P3(I) > 48 THEN 4210
4208 IF S9 - INT(S9 / 4) * 4 < 2 THEN 4220
4210 LET J = C1 - INT(P2(I) + .5) + 2
4212 LET C = INT(P1(I) + .5)
4214 LET Z$ = "*"
4215 IF I <> P THEN 4218
4216 LET Z$ = "(*)"
4217 LET C = C - 1
4218 GOSUB 6000
4220 NEXT I
4300 REM the logs, 4 wide and 2 high, turning as they go
4302 FOR I = 1 TO 4
4304 IF L5(I) = 0 THEN 4330
4306 LET J = C1 - INT(L2(I) + .5)
4308 LET C = INT(L1(I) + .5) - 1
4310 LET Z = INT(L1(I) / 2) + INT(S9 / 2) * (L5(I) - 1)
4312 LET Z$ = "/@#\"
4314 IF Z - INT(Z / 2) * 2 = 0 THEN 4318
4316 LET Z$ = "/#@\"
4318 GOSUB 6000
4320 LET J = J + 1
4322 LET C = INT(L1(I) + .5) - 1
4324 LET Z$ = "\" + MID$("#@#", 1 + Z - INT(Z / 2) * 2, 2) + "/"
4326 GOSUB 6000
4330 NEXT I
4400 REM the oni: rests (ONI-RUN), throws, hops (ONI-CHARGE, leaping frames);
4402 REM blinking and seeing stars while it reels
4404 IF O6 = 0 THEN 4410
4406 IF O6 - INT(O6 / 4) * 4 < 1 THEN 4470
4410 ON O GOTO 4420, 4430, 4440
4420 LET A9 = 5
4422 LET F9 = INT(S9 / 2) - INT(S9 / 24) * 12 + 1
4424 IF O3 > 0 THEN 4460
4426 LET A9 = 12
4428 GOTO 4460
4430 LET A9 = 6
4432 LET F9 = INT((E + 1) / 2)
4434 GOTO 4444
4440 LET A9 = 7
4442 LET F9 = 10 + INT(5 * E / Q5)
4444 IF F9 >= 1 THEN 4446
4445 LET F9 = 1
4446 IF O3 < 0 THEN 4460
4448 LET A9 = A9 + 7
4460 LET Z6 = O1
4462 LET Z7 = O2
4464 GOSUB 6200
4470 IF O6 = 0 THEN 4500
4472 LET J = C1 - INT(O2 + .5) - 9
4474 LET C = INT(O1 + .5) - 5
4476 LET Z$ = MID$("*  .  *  .  *  .  ", 1 + INT(S9 / 3) - INT(S9 / 9) * 3, 11)
4478 GOSUB 6000
4500 REM the hero: stands, runs, leaps, strikes (SLASH-V), dashes (SLASH-H);
4502 REM blinking while it is safe after a hit
4504 IF H - INT(H / 2) * 2 = 1 THEN 4600
4506 LET A9 = 1
4508 LET F9 = 1
4510 ON A + 1 GOTO 4520, 4540, 4550, 4560
4520 IF G > 0 THEN 4532
4522 LET A9 = 2
4524 LET F9 = 6
4526 IF V < .5 THEN 4528
4527 LET F9 = 4
4528 IF V > -.5 THEN 4570
4529 LET F9 = 8
4530 GOTO 4570
4532 IF R = 0 THEN 4570
4534 LET F9 = INT(R / 2) - INT(R / 24) * 12 + 1
4536 GOTO 4570
4540 LET A9 = 3
4542 LET F9 = 4 + A1
4544 GOTO 4570
4550 LET A9 = 4
4552 LET F9 = 6
4554 GOTO 4570
4560 LET A9 = 2
4562 LET F9 = 10
4570 IF F1 > 0 THEN 4580
4572 LET A9 = A9 + 7
4580 LET Z6 = X
4582 LET Z7 = Y
4584 GOSUB 6200
4600 REM the lock: four corners round the log U would strike
4602 IF L = 0 THEN 4700
4604 LET J = C1 - INT(L2(L) + .5) - 2
4606 LET C = INT(L1(L) + .5) - 5
4608 LET Z$ = "+--      --+"
4610 GOSUB 6000
4612 LET J = J + 1
4614 LET C = INT(L1(L) + .5) - 5
4616 LET Z$ = "|"
4618 GOSUB 6000
4620 LET C = INT(L1(L) + .5) + 6
4622 LET Z$ = "|"
4624 GOSUB 6000
4626 LET J = J + 3
4628 LET C = INT(L1(L) + .5) - 5
4630 LET Z$ = "|"
4632 GOSUB 6000
4634 LET C = INT(L1(L) + .5) + 6
4636 LET Z$ = "|"
4638 GOSUB 6000
4640 LET J = J + 1
4642 LET C = INT(L1(L) + .5) - 5
4644 LET Z$ = "+--      --+"
4646 GOSUB 6000
4700 REM an oni above the screen shows as a mark on row 2
4702 IF O2 < C1 - 6 THEN 4800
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
4812 LET M$ = M$ + "   ONI: LEDGE " + Z$
4814 LET Z = O4
4816 GOSUB 6300
4818 LET M$ = M$ + "   STUNS " + Z$ + "   TIME "
4820 GOSUB 6400
4822 LET M$ = M$ + Z$ + "   |   A/D MOVE   W/SPACE JUMP   S DROP   U STRIKE BOXED LOG   J DASH TO (*)"
4824 IF LEN(M$) >= 160 THEN 4828
4826 LET M$ = M$ + LEFT$(B$, 160 - LEN(M$))
4828 LET V$(1) = LEFT$(M$, 160)
4830 ON W + 1 GOTO 4900, 4840, 4870
4840 LET M$ = "THE ONI IS GETTING AWAY UP THE TOWER!"
4842 LET J = 10
4844 GOSUB 6500
4846 LET M$ = "IT HOPS FROM LEDGE TO LEDGE AND THROWS LOGS THAT BOUNCE DOWN AT YOU. JUMP THEM, OR STAMP ON THEM TO SPRING UP."
4848 LET J = 13
4850 GOSUB 6500
4852 LET M$ = "U STRIKES THE LOG IN THE BOX AND KNOCKS IT AWAY IN A STRAIGHT LINE. KNOCK IT INTO THE ONI TO STUN IT."
4854 LET J = 15
4856 GOSUB 6500
4858 LET M$ = "WHERE IT HOPS IT LEAVES A POINT (*). J DASHES TO THE POINT IN ( ) AND LEAVES A LINE YOU CAN STAND ON."
4860 LET J = 17
4862 GOSUB 6500
4864 LET M$ = "CATCH THE ONI.          PRESS ANY KEY TO GIVE CHASE"
4866 LET J = 20
4868 GOTO 4898
4870 LET M$ = "*   YOU CAUGHT THE ONI!   *"
4872 LET J = 12
4874 GOSUB 6500
4876 GOSUB 6400
4878 LET M$ = "TIME " + Z$
4880 LET Z = O4
4882 GOSUB 6300
4884 LET M$ = M$ + "     STUNS " + Z$
4886 LET J = 15
4888 GOSUB 6500
4890 IF Y9 > 0 THEN 4900
4892 LET M$ = "PRESS ANY KEY TO CHASE AGAIN"
4894 LET J = 18
4898 GOSUB 6500
4900 REM print the 50 rows; the last one short of the corner, or the screen scrolls
4902 FOR J = 1 TO 49
4904 PRINT V$(J);
4906 NEXT J
4908 PRINT LEFT$(V$(50), 159);
4910 RETURN
6000 REM ---- lay Z$ into screen row J at column C, cut to the screen
6002 IF J < 2 THEN 6020
6004 IF J > 50 THEN 6020
6006 IF C >= 1 THEN 6012
6008 IF C + LEN(Z$) <= 1 THEN 6020
6010 LET Z$ = MID$(Z$, 2 - C)
6011 LET C = 1
6012 IF C > 160 THEN 6020
6014 LET V$(J) = LEFT$(LEFT$(V$(J), C - 1) + Z$ + MID$(V$(J), C + LEN(Z$)), 160)
6020 RETURN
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
6202 REM (the canvas is 14 rows; its row 14 is world row Z7 + 1)
6204 GOSUB 9000
6206 READ T7, T8, T6
6208 LET Z8 = C1 - INT(Z7 + .5) - 13 + T7
6210 FOR Z5 = 1 TO T8
6212 READ S$
6214 LET J = Z8 + Z5 - 1
6216 LET C = INT(Z6 + .5) + T6 + ASC(S$) - 65
6218 LET Z$ = MID$(S$, 2)
6220 GOSUB 6000
6222 NEXT Z5
6224 RETURN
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
6504 LET C = INT((160 - LEN(Z$)) / 2) + 1
6506 GOSUB 6000
6508 RETURN
