; Erzeugt von tools/gen_consts.py - nicht von Hand ändern
fw_table: ; Breiten (1/250 em) für Zeichen 20h..FFh, Helvetica/URW Sans
 db 70,70,89,139,139,222,167,48,83,83,97,146,70,83,70,70
 db 139,139,139,139,139,139,139,139,139,139,70,70,146,146,146,139
 db 254,167,167,181,181,167,153,195,181,70,125,167,139,208,181,195
 db 167,195,181,167,153,181,167,236,167,167,153,70,70,70,117,139
 db 83,139,139,125,139,139,70,139,139,56,56,125,56,208,139,139
 db 139,139,83,125,70,139,125,181,125,125,125,84,65,84,146,139
 db 167,139,139,139,139,195,181,139,139,139,139,139,139,139,139,139
 db 139,139,139,139,139,139,139,139,139,139,139,139,139,139,139,139
 db 139,100,139,139,139,139,139,153,139,139,139,139,139,139,139,139
 db 139,146,139,139,139,139,139,139,139,137,139,139,139,139,139,139
 db 139,139,139,137,139,139,139,139,139,139,139,139,139,139,139,139
 db 139,139,139,139,139,139,146,139,139,139,139,139,139,139,139,139
 db 139,70,139,139,139,139,139,139,139,139,139,139,139,139,139,139
 db 139,139,139,139,139,139,139,139,139,139,139,139,139,139,139,139
pill_r12: db 15
 db 0,1,3
 db 1,1,6
 db 2,1,7
 db 3,1,8
 db 4,1,9
 db 5,1,10
 db 6,3,11
 db 9,6,12
 db 15,3,11
 db 18,1,10
 db 19,1,9
 db 20,1,8
 db 21,1,7
 db 22,1,6
 db 23,1,3
pill_r15: db 17
 db 0,1,4
 db 1,1,7
 db 2,1,8
 db 3,1,10
 db 4,1,11
 db 5,2,12
 db 7,1,13
 db 8,3,14
 db 11,8,15
 db 19,3,14
 db 22,1,13
 db 23,2,12
 db 25,1,11
 db 26,1,10
 db 27,1,8
 db 28,1,7
 db 29,1,4
pill_r19: db 23
 db 0,1,4
 db 1,1,7
 db 2,1,9
 db 3,1,11
 db 4,1,12
 db 5,1,13
 db 6,1,14
 db 7,1,15
 db 8,2,16
 db 10,2,17
 db 12,3,18
 db 15,8,19
 db 23,3,18
 db 26,2,17
 db 28,2,16
 db 30,1,15
 db 31,1,14
 db 32,1,13
 db 33,1,12
 db 34,1,11
 db 35,1,9
 db 36,1,7
 db 37,1,4
; lay_std: Anzahl, dann je Taste x,y (Wort), Breite, Höhe, Code, Stil
lay_std: db 19
 dw 232,58
 db 38,38,16,1
 dw 278,58
 db 38,38,17,1
 dw 324,58
 db 38,38,18,1
 dw 370,58
 db 38,38,14,2
 dw 232,102
 db 38,38,7,0
 dw 278,102
 db 38,38,8,0
 dw 324,102
 db 38,38,9,0
 dw 370,102
 db 38,38,13,2
 dw 232,146
 db 38,38,4,0
 dw 278,146
 db 38,38,5,0
 dw 324,146
 db 38,38,6,0
 dw 370,146
 db 38,38,12,2
 dw 232,190
 db 38,38,1,0
 dw 278,190
 db 38,38,2,0
 dw 324,190
 db 38,38,3,0
 dw 370,190
 db 38,38,11,2
 dw 232,234
 db 84,38,0,0
 dw 324,234
 db 38,38,10,0
 dw 370,234
 db 38,38,15,2
; lay_sci: Anzahl, dann je Taste x,y (Wort), Breite, Höhe, Code, Stil
lay_sci: db 49
 dw 12,106
 db 36,30,19,3
 dw 52,106
 db 36,30,20,3
 dw 92,106
 db 36,30,21,3
 dw 132,106
 db 36,30,22,3
 dw 172,106
 db 36,30,23,3
 dw 212,106
 db 36,30,24,3
 dw 252,106
 db 36,30,16,1
 dw 292,106
 db 36,30,17,1
 dw 332,106
 db 36,30,18,1
 dw 372,106
 db 36,30,14,2
 dw 12,140
 db 36,30,25,3
 dw 52,140
 db 36,30,26,3
 dw 92,140
 db 36,30,27,3
 dw 132,140
 db 36,30,28,3
 dw 172,140
 db 36,30,29,3
 dw 212,140
 db 36,30,30,3
 dw 252,140
 db 36,30,7,0
 dw 292,140
 db 36,30,8,0
 dw 332,140
 db 36,30,9,0
 dw 372,140
 db 36,30,13,2
 dw 12,174
 db 36,30,31,3
 dw 52,174
 db 36,30,32,3
 dw 92,174
 db 36,30,33,3
 dw 132,174
 db 36,30,34,3
 dw 172,174
 db 36,30,35,3
 dw 212,174
 db 36,30,36,3
 dw 252,174
 db 36,30,4,0
 dw 292,174
 db 36,30,5,0
 dw 332,174
 db 36,30,6,0
 dw 372,174
 db 36,30,12,2
 dw 12,208
 db 36,30,37,3
 dw 52,208
 db 36,30,38,3
 dw 92,208
 db 36,30,39,3
 dw 132,208
 db 36,30,40,3
 dw 172,208
 db 36,30,41,3
 dw 212,208
 db 36,30,42,3
 dw 252,208
 db 36,30,1,0
 dw 292,208
 db 36,30,2,0
 dw 332,208
 db 36,30,3,0
 dw 372,208
 db 36,30,11,2
 dw 12,242
 db 36,30,43,3
 dw 52,242
 db 36,30,44,3
 dw 92,242
 db 36,30,45,3
 dw 132,242
 db 36,30,46,3
 dw 172,242
 db 36,30,47,3
 dw 212,242
 db 36,30,48,3
 dw 252,242
 db 76,30,0,0
 dw 332,242
 db 36,30,10,0
 dw 372,242
 db 36,30,15,2
; lay_conv: Anzahl, dann je Taste x,y (Wort), Breite, Höhe, Code, Stil
lay_conv: db 26
 dw 232,58
 db 38,38,16,1
 dw 278,58
 db 38,38,17,1
 dw 324,58
 db 38,38,18,1
 dw 370,58
 db 38,38,14,2
 dw 232,102
 db 38,38,7,0
 dw 278,102
 db 38,38,8,0
 dw 324,102
 db 38,38,9,0
 dw 370,102
 db 38,38,13,2
 dw 232,146
 db 38,38,4,0
 dw 278,146
 db 38,38,5,0
 dw 324,146
 db 38,38,6,0
 dw 370,146
 db 38,38,12,2
 dw 232,190
 db 38,38,1,0
 dw 278,190
 db 38,38,2,0
 dw 324,190
 db 38,38,3,0
 dw 370,190
 db 38,38,11,2
 dw 232,234
 db 84,38,0,0
 dw 324,234
 db 38,38,10,0
 dw 370,234
 db 38,38,15,2
 dw 8,74
 db 24,24,50,4
 dw 194,74
 db 24,24,51,4
 dw 8,120
 db 24,24,52,4
 dw 194,120
 db 24,24,53,4
 dw 8,188
 db 24,24,54,4
 dw 194,188
 db 24,24,55,4
 dw 63,250
 db 100,24,56,1
cat_count equ 11
cat_table: ; name, erste Einheit, Anzahl, Temperatur?
 dw cat_n_len,0
 db 9,0
 dw cat_n_area,9
 db 8,0
 dw cat_n_vol,17
 db 9,0
 dw cat_n_mass,26
 db 8,0
 dw cat_n_temp,34
 db 3,1
 dw cat_n_speed,37
 db 5,0
 dw cat_n_time,42
 db 7,0
 dw cat_n_data,49
 db 8,0
 dw cat_n_energy,57
 db 6,0
 dw cat_n_press,63
 db 7,0
 dw cat_n_angle,70
 db 3,0
unit_names:
 dw un_len_mm
 dw un_len_cm
 dw un_len_m
 dw un_len_km
 dw un_len_in
 dw un_len_ft
 dw un_len_yd
 dw un_len_mi
 dw un_len_sm
 dw un_area_cm2
 dw un_area_m2
 dw un_area_a
 dw un_area_ha
 dw un_area_km2
 dw un_area_ft2
 dw un_area_ac
 dw un_area_mi2
 dw un_vol_ml
 dw un_vol_l
 dw un_vol_m3
 dw un_vol_cup
 dw un_vol_pt
 dw un_vol_galus
 dw un_vol_galuk
 dw un_vol_ft3
 dw un_vol_bbl
 dw un_mass_mg
 dw un_mass_g
 dw un_mass_kg
 dw un_mass_t
 dw un_mass_oz
 dw un_mass_lb
 dw un_mass_st
 dw un_mass_ztr
 dw un_temp_c
 dw un_temp_f
 dw un_temp_k
 dw un_speed_ms
 dw un_speed_kmh
 dw un_speed_mph
 dw un_speed_kn
 dw un_speed_fts
 dw un_time_ms
 dw un_time_s
 dw un_time_min
 dw un_time_h
 dw un_time_d
 dw un_time_wk
 dw un_time_yr
 dw un_data_bit
 dw un_data_b
 dw un_data_kb
 dw un_data_mb
 dw un_data_gb
 dw un_data_kib
 dw un_data_mib
 dw un_data_gib
 dw un_energy_j
 dw un_energy_kj
 dw un_energy_cal
 dw un_energy_kcal
 dw un_energy_wh
 dw un_energy_kwh
 dw un_press_pa
 dw un_press_hpa
 dw un_press_kpa
 dw un_press_bar
 dw un_press_atm
 dw un_press_psi
 dw un_press_mmhg
 dw un_angle_deg
 dw un_angle_rad
 dw un_angle_gon
cat_n_len: db 76,138,110,103,101,0
un_len_mm: db 77,105,108,108,105,109,101,116,101,114,0
un_len_cm: db 90,101,110,116,105,109,101,116,101,114,0
un_len_m: db 77,101,116,101,114,0
un_len_km: db 75,105,108,111,109,101,116,101,114,0
un_len_in: db 90,111,108,108,32,40,105,110,41,0
un_len_ft: db 70,117,167,32,40,102,116,41,0
un_len_yd: db 89,97,114,100,0
un_len_mi: db 77,101,105,108,101,0
un_len_sm: db 83,101,101,109,101,105,108,101,0
cat_n_area: db 70,108,138,99,104,101,0
un_area_cm2: db 99,109,94,50,0
un_area_m2: db 109,94,50,0
un_area_a: db 65,114,0
un_area_ha: db 72,101,107,116,97,114,0
un_area_km2: db 107,109,94,50,0
un_area_ft2: db 81,117,97,100,114,97,116,102,117,167,0
un_area_ac: db 65,99,114,101,0
un_area_mi2: db 81,117,97,100,114,97,116,109,101,105,108,101,0
cat_n_vol: db 86,111,108,117,109,101,110,0
un_vol_ml: db 77,105,108,108,105,108,105,116,101,114,0
un_vol_l: db 76,105,116,101,114,0
un_vol_m3: db 109,94,51,0
un_vol_cup: db 84,97,115,115,101,32,40,85,83,41,0
un_vol_pt: db 80,105,110,116,32,40,85,83,41,0
un_vol_galus: db 71,97,108,108,111,110,101,32,40,85,83,41,0
un_vol_galuk: db 71,97,108,108,111,110,101,32,40,85,75,41,0
un_vol_ft3: db 75,117,98,105,107,102,117,167,0
un_vol_bbl: db 66,97,114,114,101,108,32,40,133,108,41,0
cat_n_mass: db 71,101,119,105,99,104,116,0
un_mass_mg: db 77,105,108,108,105,103,114,97,109,109,0
un_mass_g: db 71,114,97,109,109,0
un_mass_kg: db 75,105,108,111,103,114,97,109,109,0
un_mass_t: db 84,111,110,110,101,0
un_mass_oz: db 85,110,122,101,0
un_mass_lb: db 80,102,117,110,100,32,40,108,98,41,0
un_mass_st: db 83,116,111,110,101,0
un_mass_ztr: db 90,101,110,116,110,101,114,0
cat_n_temp: db 84,101,109,112,101,114,97,116,117,114,0
un_temp_c: db 161,67,32,40,67,101,108,115,105,117,115,41,0
un_temp_f: db 161,70,32,40,70,97,104,114,101,110,104,101,105,116,41,0
un_temp_k: db 75,101,108,118,105,110,0
cat_n_speed: db 84,101,109,112,111,0
un_speed_ms: db 109,47,115,0
un_speed_kmh: db 107,109,47,104,0
un_speed_mph: db 109,112,104,0
un_speed_kn: db 75,110,111,116,101,110,0
un_speed_fts: db 102,116,47,115,0
cat_n_time: db 90,101,105,116,0
un_time_ms: db 77,105,108,108,105,115,101,107,117,110,100,101,0
un_time_s: db 83,101,107,117,110,100,101,0
un_time_min: db 77,105,110,117,116,101,0
un_time_h: db 83,116,117,110,100,101,0
un_time_d: db 84,97,103,0
un_time_wk: db 87,111,99,104,101,0
un_time_yr: db 74,97,104,114,32,40,51,54,53,32,84,46,41,0
cat_n_data: db 68,97,116,101,110,0
un_data_bit: db 66,105,116,0
un_data_b: db 66,121,116,101,0
un_data_kb: db 75,105,108,111,98,121,116,101,0
un_data_mb: db 77,101,103,97,98,121,116,101,0
un_data_gb: db 71,105,103,97,98,121,116,101,0
un_data_kib: db 75,105,66,0
un_data_mib: db 77,105,66,0
un_data_gib: db 71,105,66,0
cat_n_energy: db 69,110,101,114,103,105,101,0
un_energy_j: db 74,111,117,108,101,0
un_energy_kj: db 75,105,108,111,106,111,117,108,101,0
un_energy_cal: db 75,97,108,111,114,105,101,0
un_energy_kcal: db 75,105,108,111,107,97,108,111,114,105,101,0
un_energy_wh: db 87,97,116,116,115,116,117,110,100,101,0
un_energy_kwh: db 75,105,108,111,119,97,116,116,115,116,117,110,100,101,0
cat_n_press: db 68,114,117,99,107,0
un_press_pa: db 80,97,115,99,97,108,0
un_press_hpa: db 72,101,107,116,111,112,97,115,99,97,108,0
un_press_kpa: db 75,105,108,111,112,97,115,99,97,108,0
un_press_bar: db 66,97,114,0
un_press_atm: db 65,116,109,111,115,112,104,138,114,101,0
un_press_psi: db 112,115,105,0
un_press_mmhg: db 109,109,72,103,0
cat_n_angle: db 87,105,110,107,101,108,0
un_angle_deg: db 71,114,97,100,0
un_angle_rad: db 82,97,100,105,97,110,116,0
un_angle_gon: db 71,111,110,0
