#include <wonderful.h>
#include <ws.h>
#include "cygnals.h"

.code16
.arch i186
.intel_syntax noprefix

.global sound_note_table_whole

#ifdef __IA16_CMODEL_IS_FAR_TEXT
.section .fartext.sound_driver, "ax"
#else
.section .text.sound_driver, "ax"
#endif

sound_note_table_whole:
# note 0
.short 88
.byte 0
# note 1
.short 88
.byte 0
# note 2
.short 88
.byte 0
# note 3
.short 88
.byte 0
# note 4
.short 88
.byte 0
# note 5
.short 88
.byte 0
# note 6
.short 88
.byte 0
# note 7
.short 88
.byte 110
# note 8
.short 198
.byte 104
# note 9
.short 302
.byte 98
# note 10
.short 400
.byte 92
# note 11
.short 492
.byte 88
# note 12
.short 580
.byte 82
# note 13
.short 662
.byte 78
# note 14
.short 740
.byte 73
# note 15
.short 813
.byte 70
# note 16
.short 883
.byte 65
# note 17
.short 948
.byte 62
# note 18
.short 1010
.byte 58
# note 19
.short 1068
.byte 55
# note 20
.short 1123
.byte 52
# note 21
.short 1175
.byte 49
# note 22
.short 1224
.byte 46
# note 23
.short 1270
.byte 44
# note 24
.short 1314
.byte 41
# note 25
.short 1355
.byte 39
# note 26
.short 1394
.byte 36
# note 27
.short 1430
.byte 35
# note 28
.short 1465
.byte 33
# note 29
.short 1498
.byte 31
# note 30
.short 1529
.byte 29
# note 31
.short 1558
.byte 27
# note 32
.short 1585
.byte 26
# note 33
.short 1611
.byte 25
# note 34
.short 1636
.byte 23
# note 35
.short 1659
.byte 22
# note 36
.short 1681
.byte 20
# note 37
.short 1701
.byte 20
# note 38
.short 1721
.byte 18
# note 39
.short 1739
.byte 17
# note 40
.short 1756
.byte 17
# note 41
.short 1773
.byte 15
# note 42
.short 1788
.byte 15
# note 43
.short 1803
.byte 13
# note 44
.short 1816
.byte 13
# note 45
.short 1829
.byte 13
# note 46
.short 1842
.byte 11
# note 47
.short 1853
.byte 11
# note 48
.short 1864
.byte 10
# note 49
.short 1874
.byte 10
# note 50
.short 1884
.byte 9
# note 51
.short 1893
.byte 9
# note 52
.short 1902
.byte 8
# note 53
.short 1910
.byte 8
# note 54
.short 1918
.byte 7
# note 55
.short 1925
.byte 7
# note 56
.short 1932
.byte 6
# note 57
.short 1938
.byte 7
# note 58
.short 1945
.byte 5
# note 59
.short 1950
.byte 6
# note 60
.short 1956
.byte 5
# note 61
.short 1961
.byte 5
# note 62
.short 1966
.byte 4
# note 63
.short 1970
.byte 5
# note 64
.short 1975
.byte 4
# note 65
.short 1979
.byte 4
# note 66
.short 1983
.byte 3
# note 67
.short 1986
.byte 4
# note 68
.short 1990
.byte 3
# note 69
.short 1993
.byte 3
# note 70
.short 1996
.byte 3
# note 71
.short 1999
.byte 3
# note 72
.short 2002
.byte 2
# note 73
.short 2004
.byte 3
# note 74
.short 2007
.byte 2
# note 75
.short 2009
.byte 2
# note 76
.short 2011
.byte 2
# note 77
.short 2013
.byte 2
# note 78
.short 2015
.byte 2
# note 79
.short 2017
.byte 2
# note 80
.short 2019
.byte 1
# note 81
.short 2020
.byte 2
# note 82
.short 2022
.byte 1
# note 83
.short 2023
.byte 2
# note 84
.short 2025
.byte 1
# note 85
.short 2026
.byte 1
# note 86
.short 2027
.byte 1
# note 87
.short 2028
.byte 1
# note 88
.short 2029
.byte 1
# note 89
.short 2030
.byte 1
# note 90
.short 2031
.byte 1
# note 91
.short 2032
.byte 1
# note 92
.short 2033
.byte 1
# note 93
.short 2034
.byte 1
# note 94
.short 2035
.byte 0
# note 95
.short 2035
.byte 1
# note 96
.short 2036
.byte 1
# note 97
.short 2037
.byte 0
# note 98
.short 2037
.byte 1
# note 99
.short 2038
.byte 0
# note 100
.short 2038
.byte 1
# note 101
.short 2039
.byte 0
# note 102
.short 2039
.byte 1
# note 103
.short 2040
.byte 0
