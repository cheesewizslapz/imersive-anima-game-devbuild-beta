"""Ledger block for climate.py (owned by helper C).

Every number climate.py uses lives here. The big tables below were computed once from public
datasets by the script described in each entry's source text (method + URL), so their tag is
ESTIMATE (arithmetic on sourced data). Physical constants and published rules are SOURCED.
Openly listed guesses are ASSUMPTION with the reason.

Table layout conventions
  * "1-degree signed latitude" tables have 180 entries, index i covers latitude [-90 + i, -89 + i).
  * "band x distance" tables have 18 rows (absolute latitude bands 0-5, 5-10, ... 85-90 degrees, both
    hemispheres pooled, southern months shifted by six so month 0 is the local January-equivalent)
    and 7 columns (distance from the sea: 0-50, 50-100, 100-200, 200-400, 400-800, 800-1600,
    1600+ km). None marks a bin with too little ice-free land to measure.
"""
from land.ledger import add

_WC = ("WorldClim 2.1, 10 arc-min, 1970-2000 monthly normals (tavg, prec, wind, elev); Fick & Hijmans 2017, "
       "Int. J. Climatol. 37:4302-4315, https://www.worldclim.org/data/worldclim21.html "
       "(files https://geodata.ucdavis.edu/climate/worldclim/2_1/base/wc2.1_10m_{tavg,prec,wind,elev}.zip)")
_LGMR = ("LGMR, Osman et al. 2021, Nature 599:239-244, doi:10.1038/s41586-021-03984-4; data "
         "https://www.ncei.noaa.gov/pub/data/paleo/reconstructions/osman2021/")
_METHOD = ("Computed by area-weighted means over ice-free land cells (cell area from latitude), "
           "distance to the sea from a great-circle nearest-coast search on the WorldClim land mask; "
           "land counted as ice cap and dropped when Koppen EF (warmest month <= 0 C) today or at 12 ka "
           "(see clim_icecap_rule).")

# ---------------------------------------------------------------------------------------------
# Data tables (generated from the datasets; do not hand-edit)
# ---------------------------------------------------------------------------------------------
TAB_LAND_AREA_KM2 = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6272, 21569, 4072, 994, 1450, 5073, 3538, 2218, 154,
    2859, 328, 0, 701, 360, 740, 567, 21084, 60231, 46993, 56915, 71152, 55721, 78325, 79428, 80049, 93177,
    108583, 120032, 128813, 146877, 152573, 147251, 149476, 228045, 285567, 286024, 306476, 411433, 554508,
    626037, 728360, 777419, 808911, 853593, 876472, 888600, 919481, 981664, 1021760, 1062039, 1080076, 1058036,
    1012033, 1036066, 1080597, 1103488, 1054414, 1002503, 946419, 923098, 888835, 912144, 974569, 1119600,
    1133571, 1123699, 1148333, 1133661, 1217327, 1193028, 1174194, 1090753, 1073582, 1025880, 982706, 943067,
    998057, 1086114, 1108004, 1155690, 1181061, 1162906, 1154602, 1059835, 1049185, 1094686, 1144151, 1175542,
    1238155, 1290856, 1399564, 1370081, 1398372, 1492862, 1552892, 1537331, 1536375, 1584924, 1621922, 1644136,
    1657354, 1694529, 1750984, 1675413, 1604472, 1549125, 1582410, 1575439, 1589245, 1613594, 1574564, 1603790,
    1649940, 1617512, 1596647, 1655715, 1677384, 1646193, 1552953, 1482091, 1428800, 1261761, 1179185, 1162749,
    1168756, 1118446, 1026400, 983164, 977334, 953556, 927131, 979638, 1036921, 1052886, 1072185, 1015791, 991698,
    969723, 930216, 854676, 737952, 597825, 365374, 271626, 169171, 85515, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0,
]

TAB_DT12_C = [
    None, None, None, None, None, None, None, None, None, None, None, None, None, None, None, None, None, None,
    -0.6, -0.34, None, None, None, -0.81, None, None, None, None, None, None, None, None, None, None, -0.67,
    -0.83, -1.15, -0.77, -0.73, -0.68, -0.61, -0.61, -0.61, -0.46, -0.13, -0.12, 0.16, 0.17, 0.16, 0.23, -0.03,
    0.06, 0.05, 0.05, 0.28, 0.14, 0.04, 0.04, -0.05, -0.09, -0.11, -0.13, -0.2, -0.16, -0.16, -0.19, -0.24, -0.39,
    -0.49, -0.88, -1.24, -1.53, -1.53, -1.86, -1.91, -1.84, -1.91, -2.01, -2.12, -2.24, -2.14, -2.02, -2.01,
    -2.03, -1.81, -1.78, -1.71, -1.73, -1.74, -1.87, -2.15, -2.15, -2.15, -2.18, -2.21, -2.3, -2.4, -2.52, -2.62,
    -2.55, -2.49, -2.38, -2.38, -2.49, -2.73, -2.91, -2.91, -3.05, -3.03, -3.13, -3.11, -3.09, -3.09, -3.13,
    -3.25, -3.31, -3.34, -3.4, -3.41, -3.42, -3.34, -3.31, -3.2, -3.2, -3.02, -3.01, -2.95, -2.92, -3.03, -3.01,
    -2.92, -3.06, -3.22, -3.33, -3.75, -3.84, -4.01, -4.25, -4.38, -4.09, -3.89, -4.05, -4.1, -4.19, -4.16, -4.43,
    -4.46, -4.9, -4.95, -5.44, -5.5, -5.75, -5.72, -5.38, -5.3, -5.28, -5.72, -5.84, -5.86, -5.36, -5.32, -5.31,
    -6.94, -6.7, None, None, None, None, None, None, None, None, None, None, None, None, None, None, None, None,
]

TAB_DIST_Q_KM = [
    [18.5, 18.5, 37.1, 55.6, 82.9, 123.9, 165.7, 216.9, 282.8, 364.1, 450.9, 538.6, 627.0, 712.4, 806.1, 906.7, 1015.9, 1134.7, 1266.6, 1421.9, 1806.2],
    [18.3, 18.5, 36.8, 55.1, 82.7, 129.7, 175.0, 229.1, 283.4, 344.0, 407.7, 481.2, 567.9, 680.1, 803.3, 929.1, 1056.1, 1187.2, 1321.7, 1467.5, 1833.9],
    [17.9, 18.5, 37.1, 65.4, 94.4, 138.9, 195.2, 272.3, 372.7, 482.3, 577.5, 662.1, 744.9, 828.4, 912.2, 1000.3, 1100.3, 1212.1, 1334.3, 1487.4, 1774.5],
    [17.4, 18.5, 51.0, 76.2, 107.1, 142.6, 179.5, 218.1, 262.7, 313.4, 371.3, 441.6, 533.2, 659.3, 806.0, 952.8, 1078.2, 1192.7, 1305.4, 1429.3, 1721.5],
    [16.8, 25.4, 58.2, 99.0, 139.6, 185.3, 228.1, 276.2, 321.5, 369.2, 419.8, 478.0, 538.1, 600.4, 670.7, 746.4, 821.2, 908.1, 1029.9, 1188.8, 1616.5],
    [16.1, 37.8, 84.1, 136.4, 191.0, 242.1, 290.6, 336.6, 382.0, 424.4, 464.1, 502.8, 542.4, 584.1, 628.8, 674.8, 724.2, 778.0, 841.9, 932.3, 1225.9],
    [15.2, 35.7, 60.9, 94.8, 129.7, 167.5, 206.5, 249.0, 294.4, 339.4, 389.2, 440.0, 495.9, 556.0, 621.4, 718.2, 884.5, 1038.6, 1181.9, 1333.4, 1649.3],
    [14.2, 23.5, 44.7, 73.1, 106.8, 152.8, 208.3, 273.2, 357.8, 470.9, 597.6, 701.0, 803.8, 918.7, 1033.2, 1153.9, 1311.8, 1497.0, 1632.5, 1788.7, 2134.1],
    [13.1, 23.2, 46.2, 75.4, 110.1, 151.8, 203.3, 268.1, 356.2, 482.6, 650.1, 822.8, 994.3, 1161.8, 1298.1, 1434.1, 1598.2, 1836.3, 2052.2, 2228.7, 2554.9],
    [11.9, 31.8, 73.2, 121.9, 179.0, 236.9, 297.9, 369.3, 445.9, 537.9, 644.0, 783.4, 934.5, 1104.6, 1271.4, 1442.8, 1738.4, 1953.8, 2106.9, 2251.5, 2549.6],
    [10.7, 21.7, 47.2, 80.9, 142.6, 248.8, 371.0, 464.3, 560.7, 672.8, 810.7, 1009.1, 1211.5, 1363.0, 1461.9, 1550.8, 1641.4, 1732.1, 1822.4, 1950.8, 2209.9],
    [9.3, 19.7, 37.1, 61.5, 96.9, 163.6, 308.8, 477.9, 631.7, 768.1, 861.6, 938.9, 1009.4, 1080.3, 1151.5, 1223.1, 1295.2, 1400.0, 1526.3, 1667.9, 1993.0],
    [7.9, 40.3, 83.9, 130.0, 171.6, 211.9, 251.5, 290.8, 338.0, 391.0, 445.1, 500.4, 555.1, 616.7, 687.9, 763.5, 862.3, 973.6, 1085.3, 1229.2, 1478.3],
    [6.4, 37.1, 61.7, 90.9, 116.2, 146.1, 172.6, 203.9, 232.4, 263.0, 296.6, 330.8, 363.8, 399.6, 438.2, 478.6, 522.3, 584.7, 651.3, 748.9, 950.3],
    [5.2, 18.5, 31.9, 44.7, 57.0, 74.1, 85.6, 96.4, 111.3, 127.2, 144.5, 163.7, 183.5, 204.6, 229.4, 256.2, 281.0, 309.7, 338.6, 376.6, 503.3],
    None,
    None,
    None,
]

TAB_BIN_AREA_KM2 = [
    [1422288, 1008416, 1199818, 1473941, 2444632, 3130245, 152914],
    [1513946, 980875, 1124815, 1909179, 2294799, 3122364, 247568],
    [1221992, 871489, 1006306, 1091516, 2252106, 3514952, 217098],
    [1148603, 1044946, 1657029, 2286645, 2070810, 3489569, 63195],
    [993079, 916957, 1490368, 2716912, 3885077, 2714521, 4494],
    [817715, 658304, 1143797, 2666525, 5610552, 1653028, 0],
    [924267, 872707, 1458856, 2503656, 2983505, 2504196, 12976],
    [1047709, 702477, 940420, 1173666, 1649638, 2659232, 1039079],
    [914764, 762342, 966681, 1077868, 1110976, 2286701, 1773415],
    [572945, 439959, 690570, 1198075, 1439028, 1743497, 1727287],
    [628720, 380465, 351441, 506346, 1086629, 1669598, 1323350],
    [614892, 368220, 305412, 293581, 674638, 2241045, 346488],
    [313701, 297003, 596996, 1162973, 1613343, 1191025, 0],
    [310130, 390780, 711024, 1258526, 1301101, 133957, 0],
    [148648, 184184, 253142, 304456, 29095, 0, 0],
    [0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0],
]

TAB_TSL_C = [
    [27.01, 27.23, 27.64, 28.02, 28.13, 27.95, 27.71],
    [27.1, 27.32, 28.02, 28.49, 28.67, 28.44, 29.63],
    [27.21, 27.8, 28.69, 29.28, 29.02, 28.93, 30.84],
    [26.25, 27.41, 28.58, 29.34, 29.16, 29.35, 31.25],
    [24.81, 25.7, 26.76, 27.69, 27.65, 28.36, None],
    [22.62, 23.31, 24.62, 25.03, 24.92, 26.5, None],
    [18.26, 19.52, 20.59, 21.52, 22.56, 25.52, 25.89],
    [15.83, 15.93, 16.99, 17.86, 18.85, 19.53, 21.64],
    [12.6, 13.42, 13.49, 12.67, 12.55, 13.77, 15.41],
    [7.74, 8.94, 9.77, 10.07, 8.58, 8.8, 9.15],
    [6.01, 6.67, 6.31, 6.2, 5.53, 3.51, 4.69],
    [4.24, 3.86, 2.61, 0.88, 1.17, 0.94, 0.37],
    [0.02, -0.7, -1.06, -1.8, -3.03, -5.36, None],
    [-6.24, -6.07, -6.62, -7.5, -8.73, -8.59, None],
    [-12.12, -13.13, -13.1, -12.52, -10.88, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
]

TAB_AMP_C = [
    [0.73, 0.77, 0.8, 0.92, 0.95, 0.78, 0.95],
    [1.01, 1.19, 1.35, 1.39, 1.23, 0.97, 1.83],
    [1.76, 2.14, 2.24, 2.18, 2.21, 2.26, 2.75],
    [2.61, 3.07, 3.53, 4.36, 4.53, 5.02, 4.37],
    [4.09, 4.79, 5.39, 6.01, 6.84, 7.94, None],
    [6.09, 6.79, 7.44, 8.23, 8.61, 8.78, None],
    [6.83, 7.36, 8.0, 9.33, 10.75, 10.96, 12.21],
    [8.11, 9.28, 9.46, 10.23, 11.89, 12.75, 14.25],
    [8.3, 9.41, 10.7, 12.5, 13.97, 14.89, 15.98],
    [9.52, 10.27, 10.9, 11.74, 14.94, 17.74, 18.52],
    [7.76, 8.79, 11.26, 13.68, 15.47, 18.96, 18.14],
    [9.61, 11.52, 14.45, 18.68, 18.08, 18.58, 19.64],
    [12.48, 14.74, 16.42, 18.59, 20.81, 23.83, None],
    [16.25, 17.27, 18.89, 21.78, 25.12, 25.83, None],
    [18.79, 21.78, 22.51, 22.84, 22.16, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
]

TAB_LAG_D = [
    [9.4, 4.2, 7.9, -15.0, -45.1, -33.6, -109.5],
    [-2.6, -10.4, -25.4, -45.9, -47.7, -37.6, -90.8],
    [4.1, -2.8, -6.2, -9.1, -27.3, -10.9, -25.4],
    [26.4, 12.4, 7.8, 5.0, 9.6, 9.5, 2.9],
    [34.1, 25.9, 21.3, 17.2, 15.8, 19.4, None],
    [36.9, 31.9, 28.8, 25.2, 22.6, 22.7, None],
    [37.9, 33.7, 30.7, 27.9, 25.8, 26.6, 28.2],
    [37.7, 33.6, 30.8, 28.8, 28.9, 27.6, 23.2],
    [35.7, 32.2, 30.0, 27.8, 30.6, 27.2, 23.8],
    [36.5, 31.1, 28.7, 26.9, 25.9, 25.3, 24.6],
    [36.4, 31.0, 27.7, 25.9, 24.4, 24.4, 25.0],
    [35.2, 31.4, 28.2, 24.2, 23.5, 23.7, 24.6],
    [33.9, 31.1, 28.5, 25.8, 24.3, 23.4, None],
    [35.3, 34.0, 31.5, 28.0, 25.2, 24.4, None],
    [32.1, 33.5, 32.0, 31.0, 30.8, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
]

TAB_PANN_MM = [
    [2401.4, 2350.8, 2179.5, 1965.1, 1854.0, 2005.9, 1707.5],
    [2168.3, 1985.0, 1555.8, 1445.5, 1376.3, 1602.1, 1219.8],
    [1764.1, 1390.4, 1108.3, 1074.7, 1119.2, 1025.9, 569.8],
    [1480.1, 1270.5, 977.4, 729.2, 718.6, 463.0, 126.5],
    [1067.1, 951.1, 776.2, 695.2, 569.9, 231.6, None],
    [627.8, 547.8, 462.7, 432.8, 556.5, 633.8, None],
    [841.3, 653.1, 538.3, 516.9, 442.1, 520.2, 207.0],
    [915.8, 919.4, 713.6, 565.4, 626.0, 441.4, 113.0],
    [1097.0, 1016.6, 794.8, 587.0, 477.9, 406.3, 199.2],
    [1204.1, 1114.9, 891.5, 665.8, 545.8, 311.4, 214.3],
    [1086.5, 947.9, 676.7, 627.3, 579.5, 406.5, 409.8],
    [1001.4, 973.2, 742.4, 570.0, 569.6, 486.3, 413.1],
    [778.8, 607.9, 500.6, 457.7, 468.4, 404.8, None],
    [385.0, 354.6, 344.3, 329.2, 324.9, 347.0, None],
    [252.7, 255.7, 266.6, 281.4, 338.9, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
]

TAB_WIND_MS = [
    [2.23, 1.61, 1.51, 1.62, 1.49, 1.32, 1.19],
    [2.54, 2.0, 2.01, 1.89, 1.64, 1.49, 1.63],
    [3.17, 2.53, 2.14, 1.93, 2.01, 2.17, 2.33],
    [3.4, 2.4, 2.17, 2.29, 2.45, 2.9, 2.93],
    [3.56, 2.67, 2.43, 2.58, 2.74, 3.45, None],
    [3.81, 3.02, 2.99, 3.15, 2.92, 2.74, None],
    [3.92, 3.18, 3.19, 3.22, 3.21, 2.74, 3.31],
    [3.88, 3.04, 2.93, 2.9, 2.83, 3.22, 2.78],
    [4.0, 3.15, 3.07, 3.28, 3.57, 3.93, 2.78],
    [5.03, 3.93, 3.7, 3.29, 3.13, 3.7, 2.84],
    [5.49, 4.33, 3.66, 2.91, 2.92, 2.98, 2.45],
    [4.69, 3.34, 2.64, 2.11, 2.43, 2.65, 1.89],
    [4.73, 3.37, 2.74, 2.54, 2.38, 1.94, None],
    [4.68, 3.77, 3.35, 2.9, 2.25, 1.77, None],
    [5.69, 4.13, 3.82, 3.7, 3.39, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
]

TAB_PSHARE = [
    [[0.0766, 0.0623, 0.0632, 0.0733, 0.0837, 0.0852, 0.0868, 0.0838, 0.0979, 0.1025, 0.0984, 0.0864], [0.0632, 0.0537, 0.061, 0.0795, 0.0906, 0.0813, 0.0853, 0.0876, 0.1087, 0.1153, 0.0993, 0.0745], [0.0538, 0.0488, 0.0612, 0.0903, 0.1025, 0.0845, 0.083, 0.0852, 0.1093, 0.1235, 0.0955, 0.0625], [0.0445, 0.0409, 0.0612, 0.1072, 0.1194, 0.0898, 0.0798, 0.0783, 0.0991, 0.128, 0.0975, 0.0544], [0.0358, 0.0385, 0.0634, 0.1075, 0.1131, 0.1002, 0.0958, 0.0929, 0.1, 0.11, 0.0939, 0.049], [0.04, 0.0487, 0.0711, 0.0927, 0.1032, 0.0949, 0.0962, 0.0977, 0.1066, 0.1107, 0.0877, 0.0506], [0.0205, 0.0355, 0.0725, 0.1028, 0.113, 0.0975, 0.0932, 0.112, 0.1201, 0.1304, 0.074, 0.0286]],
    [[0.0505, 0.0372, 0.0391, 0.0567, 0.0873, 0.108, 0.1151, 0.1085, 0.1183, 0.1138, 0.0956, 0.0698], [0.0423, 0.0342, 0.044, 0.0703, 0.1007, 0.1061, 0.1028, 0.1032, 0.1247, 0.1253, 0.0884, 0.0581], [0.0293, 0.0274, 0.0444, 0.0838, 0.1172, 0.1102, 0.1038, 0.1063, 0.1346, 0.1341, 0.0704, 0.0385], [0.0171, 0.0195, 0.0383, 0.0875, 0.1202, 0.1142, 0.1187, 0.1239, 0.1489, 0.1331, 0.0544, 0.0242], [0.0095, 0.015, 0.035, 0.0825, 0.114, 0.1269, 0.1454, 0.1487, 0.1554, 0.1153, 0.0386, 0.0137], [0.0084, 0.0147, 0.0386, 0.0754, 0.1136, 0.139, 0.1523, 0.1524, 0.149, 0.1053, 0.0388, 0.0124], [0.002, 0.007, 0.0269, 0.0591, 0.1061, 0.1494, 0.1687, 0.1909, 0.1665, 0.1002, 0.0204, 0.0029]],
    [[0.0386, 0.0282, 0.0314, 0.0443, 0.0695, 0.106, 0.1405, 0.1468, 0.142, 0.1119, 0.0839, 0.0533], [0.0233, 0.0192, 0.0273, 0.0515, 0.0845, 0.1133, 0.1523, 0.1662, 0.1621, 0.1096, 0.0596, 0.031], [0.0188, 0.0171, 0.027, 0.0561, 0.0942, 0.1165, 0.1561, 0.1667, 0.1628, 0.1119, 0.0484, 0.0246], [0.0109, 0.013, 0.024, 0.0487, 0.0952, 0.1346, 0.1847, 0.189, 0.1709, 0.0901, 0.0262, 0.0127], [0.0049, 0.0071, 0.016, 0.0416, 0.0956, 0.1511, 0.2071, 0.2226, 0.1674, 0.0667, 0.014, 0.0058], [0.0016, 0.0039, 0.0141, 0.0429, 0.0889, 0.1454, 0.2267, 0.249, 0.1571, 0.0558, 0.0118, 0.0029], [0.0001, 0.0004, 0.003, 0.0143, 0.0498, 0.1115, 0.2773, 0.3437, 0.1627, 0.0358, 0.0012, 0.0003]],
    [[0.0449, 0.0349, 0.0328, 0.0403, 0.0631, 0.1051, 0.1496, 0.1602, 0.1466, 0.0992, 0.068, 0.0526], [0.0282, 0.0227, 0.0273, 0.0372, 0.0642, 0.1198, 0.1903, 0.1952, 0.1584, 0.081, 0.0445, 0.0312], [0.0206, 0.0195, 0.0312, 0.0468, 0.0766, 0.1295, 0.2007, 0.2019, 0.158, 0.0661, 0.0296, 0.0195], [0.0156, 0.0208, 0.0497, 0.0609, 0.0804, 0.126, 0.1956, 0.2115, 0.1515, 0.0544, 0.0204, 0.0133], [0.0092, 0.0133, 0.0375, 0.0538, 0.0834, 0.1347, 0.2123, 0.2437, 0.1409, 0.0455, 0.0159, 0.0098], [0.0042, 0.0056, 0.0119, 0.0302, 0.0624, 0.1075, 0.2274, 0.3515, 0.1451, 0.0344, 0.0141, 0.0057], [0.0, 0.0, 0.0, 0.0076, 0.0339, 0.06, 0.2717, 0.47, 0.1393, 0.0165, 0.0009, 0.0]],
    [[0.0489, 0.0464, 0.0478, 0.0471, 0.0675, 0.1017, 0.1344, 0.1433, 0.1344, 0.0827, 0.0724, 0.0626], [0.0358, 0.0406, 0.0488, 0.0488, 0.0685, 0.1076, 0.1773, 0.1655, 0.1351, 0.0625, 0.0576, 0.0451], [0.0331, 0.0426, 0.0537, 0.0567, 0.0766, 0.1122, 0.1761, 0.1748, 0.1324, 0.0562, 0.0486, 0.0365], [0.0321, 0.0379, 0.0555, 0.0597, 0.08, 0.1142, 0.1688, 0.1811, 0.1325, 0.0567, 0.0374, 0.0314], [0.0276, 0.0206, 0.0509, 0.0566, 0.0812, 0.1056, 0.1679, 0.2184, 0.1311, 0.0564, 0.0383, 0.0259], [0.0322, 0.019, 0.0576, 0.041, 0.0894, 0.0946, 0.1298, 0.2829, 0.14, 0.0552, 0.037, 0.0191], None],
    [[0.115, 0.1019, 0.0916, 0.052, 0.0442, 0.0528, 0.0719, 0.0875, 0.0884, 0.07, 0.0915, 0.1332], [0.1086, 0.0963, 0.0937, 0.0613, 0.0516, 0.0575, 0.0931, 0.0961, 0.0857, 0.0622, 0.0825, 0.1115], [0.1028, 0.0947, 0.0959, 0.0694, 0.0615, 0.0572, 0.0901, 0.0927, 0.0799, 0.0609, 0.0816, 0.1084], [0.0894, 0.096, 0.0936, 0.077, 0.0699, 0.066, 0.095, 0.0997, 0.0833, 0.0688, 0.0701, 0.0863], [0.0651, 0.0488, 0.07, 0.0727, 0.0809, 0.0939, 0.1264, 0.1316, 0.0997, 0.0837, 0.0684, 0.0543], [0.0465, 0.0494, 0.0574, 0.0568, 0.0662, 0.1003, 0.151, 0.1633, 0.1176, 0.0887, 0.0572, 0.0457], None],
    [[0.1238, 0.1045, 0.0895, 0.0708, 0.0597, 0.0629, 0.0641, 0.0628, 0.0699, 0.0735, 0.0961, 0.1224], [0.1275, 0.1091, 0.0949, 0.0711, 0.0599, 0.0555, 0.062, 0.062, 0.0641, 0.0693, 0.0982, 0.1264], [0.1164, 0.1028, 0.0975, 0.0756, 0.0661, 0.0567, 0.065, 0.069, 0.0678, 0.0692, 0.0948, 0.1191], [0.0952, 0.0859, 0.0982, 0.0852, 0.0755, 0.0643, 0.0777, 0.0788, 0.0791, 0.0759, 0.0877, 0.0965], [0.1002, 0.0902, 0.113, 0.0905, 0.0743, 0.0653, 0.0815, 0.0757, 0.0749, 0.0712, 0.0719, 0.0912], [0.0424, 0.0498, 0.0605, 0.0605, 0.074, 0.1104, 0.1953, 0.1785, 0.121, 0.0518, 0.0223, 0.0334], [0.0025, 0.0039, 0.0091, 0.028, 0.0716, 0.1586, 0.2976, 0.3036, 0.0888, 0.0243, 0.0031, 0.0089]],
    [[0.1117, 0.0956, 0.0857, 0.0724, 0.0608, 0.0558, 0.0728, 0.0678, 0.0708, 0.0863, 0.103, 0.1172], [0.0981, 0.0866, 0.0839, 0.0794, 0.0722, 0.0694, 0.0892, 0.0792, 0.0739, 0.0761, 0.0907, 0.1012], [0.1046, 0.0926, 0.0926, 0.0891, 0.0805, 0.066, 0.0726, 0.0641, 0.0639, 0.0743, 0.0951, 0.1047], [0.0928, 0.0857, 0.0893, 0.0945, 0.0855, 0.0699, 0.0842, 0.076, 0.0683, 0.0731, 0.0879, 0.0927], [0.0737, 0.0756, 0.0982, 0.0944, 0.0908, 0.0684, 0.0958, 0.0951, 0.0796, 0.0745, 0.077, 0.0769], [0.0643, 0.0694, 0.1033, 0.0972, 0.1036, 0.0843, 0.109, 0.1082, 0.079, 0.0618, 0.0562, 0.0637], [0.0218, 0.02, 0.0308, 0.0418, 0.1148, 0.1965, 0.2556, 0.1924, 0.0761, 0.0227, 0.0096, 0.018]],
    [[0.0926, 0.0786, 0.078, 0.077, 0.0723, 0.0702, 0.0654, 0.0739, 0.0885, 0.0972, 0.1059, 0.1003], [0.0844, 0.0739, 0.0758, 0.083, 0.0826, 0.0801, 0.076, 0.0796, 0.0824, 0.0896, 0.099, 0.0936], [0.0763, 0.0663, 0.0664, 0.0796, 0.0914, 0.0939, 0.097, 0.0947, 0.0804, 0.0809, 0.0876, 0.0853], [0.0606, 0.0531, 0.0573, 0.0718, 0.0935, 0.1135, 0.134, 0.1175, 0.0833, 0.0709, 0.0745, 0.07], [0.056, 0.0502, 0.0608, 0.0698, 0.0886, 0.1085, 0.1371, 0.1296, 0.0914, 0.0709, 0.0726, 0.0645], [0.0426, 0.0407, 0.0738, 0.0932, 0.1144, 0.1152, 0.1316, 0.1186, 0.0872, 0.0694, 0.0606, 0.0526], [0.048, 0.0476, 0.0672, 0.0913, 0.1154, 0.1353, 0.1586, 0.1093, 0.0662, 0.0527, 0.0538, 0.0548]],
    [[0.0893, 0.0727, 0.0723, 0.0729, 0.0756, 0.0763, 0.0781, 0.0801, 0.09, 0.0939, 0.1009, 0.0981], [0.0872, 0.0726, 0.0717, 0.0735, 0.0804, 0.0846, 0.0838, 0.0812, 0.0858, 0.086, 0.0979, 0.0953], [0.0811, 0.0684, 0.067, 0.0729, 0.0846, 0.0924, 0.0923, 0.089, 0.0878, 0.0835, 0.0914, 0.0893], [0.0684, 0.0597, 0.06, 0.0718, 0.0917, 0.1105, 0.1105, 0.104, 0.0874, 0.0754, 0.0812, 0.0796], [0.049, 0.0414, 0.0471, 0.0638, 0.0935, 0.1344, 0.1627, 0.1377, 0.0917, 0.0618, 0.0599, 0.0571], [0.0343, 0.0289, 0.0417, 0.068, 0.101, 0.1513, 0.1835, 0.1573, 0.0926, 0.0571, 0.045, 0.0394], [0.0518, 0.0418, 0.0492, 0.0811, 0.0983, 0.1246, 0.1578, 0.1165, 0.0718, 0.0742, 0.07, 0.0631]],
    [[0.0817, 0.0662, 0.067, 0.063, 0.0713, 0.0745, 0.0841, 0.0928, 0.0997, 0.1106, 0.0994, 0.0898], [0.0798, 0.0617, 0.0654, 0.063, 0.0749, 0.0857, 0.0928, 0.0988, 0.0982, 0.1012, 0.0921, 0.0862], [0.067, 0.0524, 0.059, 0.0639, 0.0845, 0.1021, 0.116, 0.1141, 0.1004, 0.0886, 0.0774, 0.0747], [0.051, 0.0419, 0.0511, 0.0641, 0.0933, 0.118, 0.1479, 0.1335, 0.0999, 0.0719, 0.0653, 0.062], [0.0508, 0.0423, 0.0453, 0.0635, 0.086, 0.1294, 0.1575, 0.1296, 0.0991, 0.069, 0.067, 0.0605], [0.0433, 0.0334, 0.0324, 0.0546, 0.0791, 0.1379, 0.1895, 0.1551, 0.0966, 0.0684, 0.0583, 0.0513], [0.0368, 0.0287, 0.0278, 0.0571, 0.0921, 0.1355, 0.1933, 0.1592, 0.0975, 0.0678, 0.0559, 0.0483]],
    [[0.0758, 0.0579, 0.0601, 0.0552, 0.0631, 0.0721, 0.0911, 0.1083, 0.1139, 0.1158, 0.1004, 0.0864], [0.0723, 0.055, 0.0576, 0.0539, 0.064, 0.0794, 0.1018, 0.1161, 0.113, 0.1113, 0.0946, 0.0808], [0.0605, 0.0471, 0.0491, 0.0543, 0.0713, 0.0952, 0.1238, 0.1317, 0.1137, 0.101, 0.083, 0.0693], [0.0463, 0.0351, 0.0398, 0.0548, 0.0863, 0.1207, 0.1524, 0.1466, 0.1133, 0.0873, 0.0633, 0.054], [0.0469, 0.0355, 0.0375, 0.0544, 0.0848, 0.1341, 0.1557, 0.1397, 0.1105, 0.083, 0.0624, 0.0557], [0.0472, 0.0338, 0.0333, 0.053, 0.0874, 0.1294, 0.1572, 0.1471, 0.1056, 0.0835, 0.0673, 0.0553], [0.0377, 0.0281, 0.0279, 0.0529, 0.0893, 0.1204, 0.1766, 0.177, 0.104, 0.0729, 0.0602, 0.0531]],
    [[0.069, 0.0583, 0.0548, 0.0499, 0.0532, 0.0733, 0.1009, 0.1388, 0.1242, 0.1077, 0.0917, 0.0783], [0.0628, 0.0535, 0.0494, 0.0479, 0.0543, 0.0845, 0.118, 0.1468, 0.122, 0.1027, 0.0862, 0.0719], [0.0569, 0.0486, 0.0455, 0.0473, 0.0573, 0.0987, 0.1367, 0.1537, 0.1176, 0.0943, 0.0782, 0.0652], [0.0522, 0.0432, 0.0398, 0.0454, 0.0666, 0.1177, 0.1564, 0.1551, 0.1098, 0.0853, 0.0698, 0.059], [0.0489, 0.0371, 0.0357, 0.049, 0.0776, 0.1272, 0.1564, 0.1473, 0.1076, 0.0895, 0.068, 0.0557], [0.0453, 0.031, 0.0342, 0.0509, 0.0853, 0.1274, 0.1465, 0.1517, 0.1075, 0.0916, 0.0708, 0.0577], None],
    [[0.06, 0.0505, 0.05, 0.0519, 0.0579, 0.0816, 0.1237, 0.1561, 0.1238, 0.105, 0.0739, 0.0655], [0.0588, 0.0491, 0.0485, 0.0492, 0.0576, 0.0874, 0.1328, 0.1608, 0.1206, 0.0983, 0.0723, 0.0646], [0.0569, 0.0491, 0.0466, 0.0462, 0.0563, 0.0969, 0.1443, 0.1615, 0.1126, 0.0949, 0.0714, 0.0633], [0.0532, 0.0466, 0.0405, 0.0415, 0.056, 0.11, 0.1569, 0.1629, 0.1095, 0.0906, 0.0706, 0.0617], [0.0412, 0.035, 0.0328, 0.0432, 0.0709, 0.1332, 0.1711, 0.1647, 0.1097, 0.0867, 0.06, 0.0515], [0.0377, 0.0267, 0.0313, 0.0539, 0.0878, 0.1345, 0.1596, 0.1669, 0.108, 0.0858, 0.0599, 0.0478], None],
    [[0.0702, 0.057, 0.0747, 0.0523, 0.0525, 0.0875, 0.1189, 0.1325, 0.1057, 0.0903, 0.0892, 0.0691], [0.0556, 0.0507, 0.05, 0.0506, 0.0605, 0.107, 0.1457, 0.1562, 0.1099, 0.0897, 0.0631, 0.061], [0.0518, 0.0486, 0.0509, 0.0503, 0.0623, 0.11, 0.1481, 0.1507, 0.1102, 0.0942, 0.0638, 0.0593], [0.0466, 0.0431, 0.0524, 0.0569, 0.0669, 0.1103, 0.1463, 0.1463, 0.1125, 0.096, 0.0632, 0.0597], [0.0459, 0.0407, 0.0488, 0.0592, 0.0654, 0.1091, 0.1466, 0.1481, 0.1136, 0.0931, 0.0666, 0.0629], None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
    [None, None, None, None, None, None, None],
]


# ---------------------------------------------------------------------------------------------
# Latitude choice
# ---------------------------------------------------------------------------------------------
add("clim_land_area_by_lat_km2", TAB_LAND_AREA_KM2, "km2 per 1-degree signed latitude band", "ESTIMATE",
    "Ice-free land area per 1-degree band after removing 12 ka ice caps (clim_icecap_rule); summed cell "
    "areas of the WorldClim 2.1 10' land mask, " + _WC + ". Total 127.4 M km2 of 154.2 M km2 land; "
    "26.8 M km2 removed (Antarctica, Greenland and the 12 ka Laurentide/Fennoscandian ice). Check: Dalton "
    "et al. 2020 Table 1 gives 9.99 M km2 of North American ice incl. Greenland at 11.8 cal ka.")
add("clim_icecap_rule", {"warmest_month_max_c": 0.0, "south_limit_deg": -60.0}, "C; degrees", "SOURCED",
    "Ice-cap land is excluded from the latitude draw. (1) Koppen EF ice-cap climate = warmest month mean "
    "<= 0 C (Peel, Finlayson & McMahon 2007, HESS 11:1633, https://doi.org/10.5194/hess-11-1633-2007), "
    "tested on today's climate and on 12 ka climate (WorldClim warmest month + LGMR 12 ka annual anomaly, "
    + _LGMR + "). (2) No land south of 60 S: grounded Antarctic ice reached near the shelf edge through "
    "the deglaciation (RAISED Consortium, Bentley et al. 2014, QSR 100:1-9); this removes the few ice-free Antarctic cells.")
add("clim_dist_quantiles_km", TAB_DIST_Q_KM, "km at cumulative land-area fractions 0, 0.05, ... 1", "ESTIMATE",
    "Distribution of distance to the sea over ice-free land in each 5-degree band (both hemispheres), "
    "for drawing an off-map coast distance when the map has no sea. " + _METHOD + " " + _WC)
add("clim_bin_area_km2", TAB_BIN_AREA_KM2, "km2", "ESTIMATE",
    "Ice-free land area behind each band x distance bin of the climatology tables (shows data density). "
    + _METHOD + " " + _WC)
add("clim_interior_rule", "coast beyond the map half-width", "rule", "ASSUMPTION",
    "A map with no sea cell is taken to lie farther from the sea than its half-width; the distance is "
    "drawn from clim_dist_quantiles_km above that cut (rng 'continentality'). Spec asked to assume an "
    "interior continental setting when the terrain has no sea.")
add("clim_lat_within_band", "uniform", "rule", "ASSUMPTION",
    "Inside the chosen 1-degree band latitude is drawn uniformly; the land-area data are not finer.")

# ---------------------------------------------------------------------------------------------
# Day length
# ---------------------------------------------------------------------------------------------
add("clim_cbm_daylength", {"c0": 0.2163108, "c1": 0.9671396, "c2": 0.00860, "day0": 186.0,
                           "obliq_sin": 0.39795, "p_deg": 0.8333}, "various", "SOURCED",
    "CBM daylength model, Forsythe, Rykiel, Stahl, Wu & Schoolfield 1995, Ecological Modelling 80:87-95, "
    "https://doi.org/10.1016/0304-3800(94)00034-F: theta = c0 + 2 atan(c1 tan(c2 (J - day0))); "
    "phi = asin(obliq_sin cos theta); D = 24 - (24/pi) acos((sin p + sin L sin phi)/(cos L cos phi)); "
    "p = 0.8333 deg = sunrise/sunset when the top of the sun meets the horizon, with refraction.")

# ---------------------------------------------------------------------------------------------
# Temperature
# ---------------------------------------------------------------------------------------------
add("clim_band_deg", 5.0, "degrees", "ASSUMPTION",
    "Width of the latitude bands for the climatology tables; chosen so every band below 75 degrees has "
    "over 0.3 M km2 of land in most distance bins (data density), not to shape any output.")
add("clim_dist_edges_km", [0.0, 50.0, 100.0, 200.0, 400.0, 800.0, 1600.0], "km", "ASSUMPTION",
    "Lower edges of the distance-from-sea bins (doubling steps). Binning resolution only.")
add("clim_dist_rep_km", [25.0, 70.7, 141.4, 282.8, 565.7, 1131.4, 2262.7], "km", "ESTIMATE",
    "Representative distance per bin: 25 = middle of 0-50; others the geometric middle of each doubling "
    "bin (sqrt(lo*hi)); last bin 1600*sqrt(2). Used to interpolate tables in log(distance).")
add("clim_min_bin_area_km2", 5000.0, "km2", "ASSUMPTION",
    "A table bin with less than this much ice-free land is treated as empty and filled from the "
    "nearest non-empty bin (same band first, then nearest band). Data-density cut-off.")
add("clim_tsl_table_c", TAB_TSL_C, "C", "ESTIMATE",
    "Annual mean surface air temperature reduced to sea level (+6.5 C/km x max(elev,0)), by band x distance "
    "from sea. " + _METHOD + " " + _WC)
add("clim_amp_table_c", TAB_AMP_C, "C", "ESTIMATE",
    "Seasonal amplitude = first-harmonic amplitude of the 12 monthly means (half the peak-to-trough swing), "
    "by band x distance from sea; this IS the sourced function of latitude and continentality. " + _METHOD + " " + _WC)
add("clim_lag_table_days", TAB_LAG_D, "days after local summer solstice", "ESTIMATE",
    "Day of the first-harmonic temperature maximum minus the local summer solstice (21 Jun north, 21 Dec "
    "south), by band x distance. Typical 24-37 days outside the tropics. " + _METHOD + " " + _WC)
add("clim_solstice_doy", {"north": 172.0, "south": 355.0}, "day of year", "SOURCED",
    "June and December solstices fall on 20-22 Jun (day 172 in a common year) and 21-22 Dec (day 355); "
    "US Naval Observatory, Earth's Seasons tables.")
add("clim_month_mid_doy", [15.5, 45.0, 74.5, 105.0, 135.5, 166.0, 196.5, 227.5, 258.0, 288.5, 319.0, 349.5],
    "day of year", "SOURCED", "Middle day of each calendar month of a 365-day year (Gregorian calendar).")
add("clim_month_days", [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31], "days", "SOURCED",
    "Gregorian calendar, common year.")
add("clim_lapse_c_per_km", 6.5, "C per km", "SOURCED",
    "Standard atmosphere tropospheric lapse rate 6.5 K/km (ICAO Standard Atmosphere, ISO 2533:1975; "
    "U.S. Standard Atmosphere 1976, NOAA-S/T 76-1562). "
    "Also used to reduce WorldClim to sea level, so the reduction and re-application cancel exactly.")
add("clim_dt12_by_lat_c", TAB_DT12_C, "C", "ESTIMATE",
    "12 ka minus 0 ka annual mean surface air temperature: mean of the LGMR 11.9 and 12.1 ka bins minus the "
    "0.1 ka bin (0-200 BP), regridded to the WorldClim grid (nearest), then the AREA-WEIGHTED MEDIAN over "
    "ice-free land in each 1-degree band. Median, not mean, so the minority of cells under or right "
    "beside the ice sheets does not set the value (mean and median differ by up to 2.9 C). " + _LGMR)
add("clim_dgmst12_c", -2.94, "C", "ESTIMATE",
    "Global mean surface temperature at 12 ka vs 0 ka: LGMR_GMST_climo.nc, mean(11.9, 12.1 ka) - 0.1 ka. " + _LGMR)
add("clim_no_seasonal_change_12ka", True, "rule", "ASSUMPTION",
    "The 12 ka anomaly is applied to the annual mean only; today's seasonal amplitude and lag are kept. "
    "LGMR is annual-only. The LGMR iCESM priors (TREFHT monthly, same NCEI folder) give a +2 to +7 C "
    "LARGER amplitude over 35-75 N land at 12 ka, but that model signal includes ice-sheet cells and "
    "conflicts with the pollen July series in R4 (prairie July 3.9 C colder), so it is not applied.")
add("clim_baseline_bias", "not corrected", "rule", "ASSUMPTION",
    "WorldClim is 1970-2000 while the LGMR anomaly is relative to 0-200 BP, so the modern baseline carries "
    "some industrial-era warming (a few tenths of a C). Not corrected because no matched land number "
    "was sourced in this pass.")

# Ice sheet effect on nearby air
add("clim_ice_melt_cap_c", 0.0, "C", "SOURCED",
    "Air over a melting ice surface is held near the melting point (0 C) in summer because surface "
    "temperature cannot exceed 0 C (Cuffey & Paterson 2010, The Physics of Glaciers, 4th ed.). "
    "Applied as: monthly mean over ice = min(T, 0).")
add("clim_ice_cool_efold_km", 50.0, "km", "ASSUMPTION",
    "Off the ice, summer warmth is pulled toward the 0 C ice air by weight exp(-d/L). Evidence of off-ice "
    "winds reaches about 150 km from the margin (Conroy, Karamperidou & Grimley 2025, Quaternary Research, "
    "see R5 2.12); taking 150 km as 3 e-folds gives L = 50 km. No sourced size for 12 ka. NOTE: LGMR shows "
    "-10 to -14 C extra annual cooling over ice-free land beside the 12 ka Laurentide (100-115 W, 44-51 N) "
    "relative to the zonal median, which conflicts with the R4 pollen July series; not used.")
add("clim_ice_influence_halfplane", 2.0, "x ice share", "ESTIMATE",
    "Ice cooling weight = 2 x (ice share of the surroundings weighted by exp(-r/L)), capped at 1. "
    "Arithmetic: beside the straight margin of an ice sheet much larger than L, exactly half of a symmetric "
    "footprint is ice (share 0.5), so 2 x 0.5 = 1 reproduces full cooling at the margin. Replaces the old "
    "exp(-distance/L) rule, which gave a single small ice cap the cooling power of a continental ice sheet "
    "(seed 3: 0.7% ice cover held all land summers near 1 C).")
add("clim_ice_influence_cells_per_efold", 32.0, "coarse cells per e-fold", "ASSUMPTION",
    "Numerical resolution only: the ice-share footprint is computed on a coarse grid with 32 cells per "
    "e-fold length (1.6 km cells for L = 50 km) for speed; the result changes by well under 1% when doubled.")
add("clim_ice_influence_reach_efolds", 6.0, "e-folds", "ESTIMATE",
    "Numerical truncation of the exp(-r/L) footprint. Arithmetic: the 2-D weight beyond radius R is "
    "(1 + R/L) exp(-R/L); at R = 6 L that is 7 x e^-6 = 1.7% of the total, small against the rule's own "
    "uncertainty.")
add("clim_ice_offmap_rule", "mirror the map edge", "method", "ASSUMPTION",
    "What lies beyond the map edge is unknown; the ice-share footprint mirrors the edge cells, so an ice "
    "sheet touching the edge is treated as continuing off-map (ice sheets are far larger than the 220 km map) "
    "and bare land at the edge as continuing bare.")

# ---------------------------------------------------------------------------------------------
# Precipitation
# ---------------------------------------------------------------------------------------------
add("clim_pann_table_mm", TAB_PANN_MM, "mm/yr", "ESTIMATE",
    "Annual precipitation by band x distance from sea (zonal-mean land precipitation; the Hadley/Ferrel/"
    "polar belt pattern - wet equator, dry 20-35 deg, wetter 40-60 deg, dry poles - comes out of the data). "
    + _METHOD + " " + _WC)
add("clim_pshare_table", TAB_PSHARE, "fraction of annual, local-season month order", "ESTIMATE",
    "Share of annual precipitation in each month (southern data shifted 6 months so index 0 is the "
    "local January-equivalent), by band x distance: the measured seasonality pattern for that latitude "
    "and continentality. " + _METHOD + " " + _WC)
add("clim_hemisphere_month_shift", 6, "months", "ESTIMATE",
    "Southern Hemisphere seasons lag the northern by half a year, so pooled tables shift southern months "
    "by 6. Pooling the hemispheres by absolute latitude is a modelling choice made because southern land "
    "is too sparse at 35-55 S to stand alone.")
add("clim_hydro_sensitivity_per_k", 0.017, "fraction per K of global warming", "SOURCED",
    "Global-mean precipitation change per K of global temperature change, model median 1.7 %/K "
    "(Held & Soden 2006, J. Climate 19:5686-5699, https://doi.org/10.1175/JCLI3990.1).")
add("clim_p12_mult", round(1.0 + 0.017 * -2.94, 4), "multiplier", "ESTIMATE",
    "12 ka precipitation multiplier = 1 + 0.017/K x (-2.94 K) = 0.950, applied everywhere. Global-mean "
    "scaling only: real regional change was larger and of either sign (R4: central boreal Canada "
    "-44 to -133 mm, i.e. 0.62-0.88 of today, at 11.3-9 ka). Flag: likely understates regional drying.")

# Orographic precipitation (Smith & Barstad 2004 linear theory)
add("clim_lt_tau_s", {"conversion": 1000.0, "fallout": 1000.0}, "s", "SOURCED",
    "Cloud-water conversion and hydrometeor fall-out times, tau_c = tau_f = 1000 s (Smith & Barstad 2004, "
    "J. Atmos. Sci. 61:1377-1391; conference version https://ams.confex.com/ams/pdfpapers/62756.pdf; "
    "values used in their idealised and Olympic Mountains cases).")
add("clim_lt_nm_per_s", 0.005, "1/s", "SOURCED",
    "Moist static stability (buoyancy frequency) Nm = 0.005 /s, Smith & Barstad 2004 (same cases).")
add("clim_lt_formulas", "Cw = rho_v0 * Gamma_m / gamma; Hw = Rv T^2 / (L gamma)", "rule", "SOURCED",
    "Smith & Barstad 2004 eq. 4 (uplift sensitivity) and the water-vapour scale height; transfer function "
    "P^ = Cw i sigma h^ / ((1 - i m Hw)(1 + i sigma tau_c)(1 + i sigma tau_f)), sigma = U k + V l, "
    "m = sqrt((Nm^2 - sigma^2)/sigma^2 (k^2 + l^2)). Total = max(background + P_LT, 0).")
add("clim_phys_consts", {"Rv": 461.5, "Rd": 287.04, "Lv": 2.501e6, "cp": 1004.6, "g": 9.80665, "eps": 0.622,
                         "p_ref_pa": 100000.0}, "SI", "SOURCED",
    "Gas constants, latent heat of vaporisation at 0 C, specific heat of dry air, standard gravity "
    "(AMS Glossary of Meteorology, https://glossary.ametsoc.org; CODATA g). p_ref = 1000 hPa reference level.")
add("clim_es_bolton", {"a_hpa": 6.112, "b": 17.67, "c": 243.5}, "hPa, -, C", "SOURCED",
    "Saturation vapour pressure es = 6.112 exp(17.67 T/(T + 243.5)) hPa, Bolton 1980, Mon. Wea. Rev. "
    "108:1046-1053, https://doi.org/10.1175/1520-0493(1980)108<1046:TCOEPT>2.0.CO;2")
add("clim_moist_lapse_formula", "Gamma_m = g (1 + Lv rs/(Rd T)) / (cp + Lv^2 rs eps/(Rd T^2))", "rule", "SOURCED",
    "Saturated adiabatic lapse rate, AMS Glossary of Meteorology, 'Moist-adiabatic lapse rate', "
    "https://glossary.ametsoc.org/wiki/Moist-adiabatic_lapse_rate")
add("clim_precip_frequency_land", 0.08, "fraction of time", "SOURCED",
    "Precipitation falls about 8% of the time over land (11.0% for 60N-60S overall); Trenberth & Zhang "
    "2018, 'How often does it really rain?', BAMS 99:289-298; summary record https://n2t.org/ark:/85065/d79g5qh2")
add("clim_land_mean_precip_mm", 844.7, "mm/yr", "ESTIMATE",
    "Area-weighted mean annual precipitation over ice-free land, " + _WC)
add("clim_event_rate_mm_h", round(844.7 / (0.08 * 8766.0), 3), "mm/h", "ESTIMATE",
    "Typical background precipitation rate while it is precipitating = 844.7 mm/yr / (0.08 x 8766 h) = "
    "1.204 mm/h. Annual orographic multiplier = max(rate + P_LT, 0) / rate, so orographic gain scales "
    "with how often it precipitates, not with a fixed number of wet hours.")
add("clim_lt_pad_efolds", 4.0, "advection lengths", "ASSUMPTION",
    "Numerical only: the height field is mirror-padded by 4 x U x (tau_c + tau_f) on every side before "
    "the FFT so the periodic transform cannot wrap the rain shadow back onto the map; off-map terrain is "
    "unknown, and a mirror is the least-informative continuation.")
add("clim_lt_reference_level", "map land median height", "rule", "ASSUMPTION",
    "Cw and Hw are evaluated at each month's mean temperature at the median land height of the map "
    "(one moist layer per map); the linear theory takes one reference state.")
add("clim_wind_speed_table_ms", TAB_WIND_MS, "m/s", "ESTIMATE",
    "Mean 10 m wind speed over land by band x distance from sea. " + _METHOD + " " + _WC + ". Used as U in "
    "the linear theory; surface wind is weaker than the 850 hPa moisture-carrying flow, so the "
    "orographic effect is if anything understated.")
add("clim_wind_band_edges_deg", [35.0, 65.0], "degrees latitude", "ESTIMATE",
    "Hadley cell to 30-40 deg, Ferrel 30-40 to 60-70 deg, polar cell beyond (UK Met Office, 'Global "
    "circulation patterns', https://weather.metoffice.gov.uk/learn-about/weather/atmosphere/"
    "global-circulation-patterns); edges = midpoints of those ranges. Fixed through the year (ASSUMPTION).")
add("clim_wind_from_deg", {"trades": {"N": 45.0, "S": 135.0}, "westerlies": {"N": 247.5, "S": 292.5},
                           "polar_easterlies": {"N": 45.0, "S": 135.0}}, "degrees, direction wind blows FROM",
    "ESTIMATE",
    "Trades blow toward the equator turned west by Coriolis (from NE north, SE south); westerlies "
    "'from the west or southwest' in the north (Met Office, same page), mirrored to west/north-west in "
    "the south; polar easterlies from NE/SE. Values: 45/135 deg schematic, 247.5 = midpoint of W and SW.")

# ---------------------------------------------------------------------------------------------
# Snow, growing season, day-to-day spread used for expectations
# ---------------------------------------------------------------------------------------------
add("clim_snow_month_rule_c", 0.0, "C", "ASSUMPTION",
    "A month with mean temperature below 0 C counts as a snow month and its precipitation falls as snow "
    "(design 33 rule until the daily generator's rain/snow phase rule exists).")
add("clim_ddf_snow_mm_per_c_day", 3.0, "mm w.e. per C per day", "SOURCED",
    "Positive-degree-day melt factor for snow, 3 mm w.e./C/day (Reeh 1991, Polarforschung 59:113-128); glacier compilations span about 1-10 (Hock 2003, J. Hydrol. "
    "282:104-115). Snowpack is an ESTIMATE from this monthly degree-day bucket.")
add("clim_gdd_base_c", 5.0, "C", "SOURCED",
    "Growing degree days above 5 C, the ECCC climate-normals definition (R4 2.8: 1,645.7 C-days at the "
    "cold-grassland stand-in station) and the BIOME model's GDD5 (Prentice et al. 1992, J. Biogeogr. 19:117).")
add("clim_daily_sd_c", [8.9, 8.3, 6.7, 5.2, 4.5, 3.8, 3.2, 3.9, 4.3, 5.0, 6.6, 8.4], "C", "SOURCED",
    "Day-to-day spread (sd of daily mean anomaly) by month, R5 2.2 (ECCC daily records, cold-grassland "
    "stand-in station, 1981-2010), northern month order. Used for expected degree-days (normal daily "
    "spread around the monthly mean, Reeh 1991 / Calov & Greve 2005 form) and as daily-mode CHECKS.")
add("clim_daily_lag1_r", [0.80, 0.82, 0.83, 0.76, 0.69, 0.69, 0.62, 0.65, 0.66, 0.73, 0.82, 0.83], "r", "SOURCED",
    "Lag-1 autocorrelation of daily mean temperature anomaly by month, R5 2.2 (same station). Daily-mode CHECK.")
add("clim_daily_sd_standin", "not rescaled", "rule", "ASSUMPTION",
    "The R4/R5 spreads come from one cold continental grassland station; they are used unchanged at "
    "every latitude because no latitude-dependent spread was sourced. Too large for tropical seeds.")

# ---------------------------------------------------------------------------------------------
# Year-to-year noise (exposed for the daily weather model; never added twice)
# ---------------------------------------------------------------------------------------------
add("clim_month_sd_c", [4.79, 4.08, 3.43, 2.04, 1.65, 1.69, 1.34, 2.07, 1.58, 1.67, 3.82, 4.57], "C", "SOURCED",
    "Year-to-year sd of each monthly mean, ECCC 1981-2010 normals for the cold-grassland stand-in station "
    "(R4 2.8; https://api.weather.gc.ca/collections/climate-normals/items?CLIMATE_IDENTIFIER=4057120&f=json), "
    "northern month order (shifted 6 months for southern maps).")
add("clim_annual_sd_c", 1.17, "C", "SOURCED", "Year-to-year sd of the annual mean, same station, n = 29 (R4 2.8).")
add("clim_precip_cv", 0.24, "ratio", "ESTIMATE",
    "Year-to-year coefficient of variation of annual precipitation = 82.8 / 351.6 mm (R4 2.8, ECCC daily); "
    "R5 gives 0.21-0.23 for three stations.")
add("clim_year_carryover_r", 0.0, "r", "SOURCED",
    "Year-to-year autocorrelation of annual mean temperature 0.00-0.11 (R5 2.2), so years are drawn independently.")
add("clim_noise_shape", "normal (precip multiplier clipped at 0)", "rule", "ASSUMPTION",
    "No source on the distribution shape (design 33).")
add("clim_noise_mode_rule", "monthly mode draws; daily mode draws nothing", "rule", "SOURCED",
    "Design 33 section 3.6 step 4: the daily process (Jan sd 8.9 C, r 0.80) already implies a monthly-mean "
    "spread of about 4.8 C, so in daily mode the monthly sds are a CHECK, never an input; adding both "
    "would double the spread.")

# ---------------------------------------------------------------------------------------------
# Koppen check field
# ---------------------------------------------------------------------------------------------
add("clim_koppen_rules", {"A_tcold": 18.0, "E_thot": 10.0, "EF_thot": 0.0, "CD_tcold": 0.0,
                          "Af_pdry": 60.0, "Am_a": 100.0, "Am_b": 25.0, "B_mult": 10.0, "BW_mult": 5.0,
                          "Pth_winter": 0.0, "Pth_summer": 28.0, "Pth_even": 14.0, "Pth_frac": 0.70,
                          "h_mat": 18.0, "s_psdry": 40.0, "s_ratio": 3.0, "w_ratio": 10.0,
                          "a_thot": 22.0, "b_tmon10": 4, "c_tmon10": 1, "d_tcold": -38.0, "tmon_thr": 10.0},
    "C, mm, counts", "SOURCED",
    "Koppen-Geiger rules as in Peel, Finlayson & McMahon 2007, HESS 11:1633-1644, Table 1 "
    "(https://doi.org/10.5194/hess-11-1633-2007): summer = warmer of AMJJAS/ONDJFM; Pthreshold = 2 MAT "
    "(+0 if >= 70% of rain in winter, +28 if >= 70% in summer, else +14). Precedence E, then B, then "
    "A/C/D is an ASSUMPTION (the table does not state an E-vs-B tie-break).")
