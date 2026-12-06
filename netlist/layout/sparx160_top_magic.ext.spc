* NGSPICE file created from sparx160_top.ext - technology: ihp-sg13g2

.subckt sparx160_top vlo vss vrf vref1 vout1 vdd1 vout2 vref2 vref4 vout4 vdd2 vout3
+ vref3
X0 a_121260_48087# vss cap_cmim l=10u w=10u
X1 vdd2 vss cap_cmim l=10u w=10u
X2 a_70744_44996# vss cap_cmim l=10u w=10u
X3 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X4 vss vss vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=11.94647n ps=6.74176m w=2.5u l=0.13u
X5 a_70744_44996# vss cap_cmim l=10u w=10u
X6 a_121260_48087# vss cap_cmim l=10u w=10u
X7 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X8 vdd1 dw_72936_208969# vref1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X9 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X10 vdd1 vss cap_cmim l=10u w=10u
X11 vss vss vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0 ps=0 w=2.5u l=0.13u
X12 vdd2 vss cap_cmim l=10u w=10u
R0 powdet_sbd_3.rfin a_176646_104500# 0.003056
X13 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X14 a_121260_207647# vss cap_cmim l=10u w=10u
X15 a_70744_210708# vss cap_cmim l=10u w=10u
X16 vdd1 vss cap_cmim l=10u w=10u
X17 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X18 a_121260_207647# vss cap_cmim l=10u w=10u
X19 a_70744_210708# vss cap_cmim l=10u w=10u
X20 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X21 a_70744_44996# vss cap_cmim l=10u w=10u
X22 a_70744_210708# vss cap_cmim l=10u w=10u
X23 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X24 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X25 a_121260_48087# vss cap_cmim l=10u w=10u
X26 a_73046_209053# a_70744_210708# vss rsil l=2.5u w=0.5u
X27 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X28 a_121260_48087# vss cap_cmim l=10u w=10u
X29 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X30 vdd2 vss cap_cmim l=10u w=10u
X31 vss dw_72936_46287# vref3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X32 a_121260_48087# vss cap_cmim l=10u w=10u
X33 a_121260_48087# vss cap_cmim l=10u w=10u
X34 vdd2 vss cap_cmim l=10u w=10u
X35 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X36 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X37 vdd2 vss cap_cmim l=10u w=10u
X38 vdd1 vss cap_cmim l=10u w=10u
X39 vdd2 vss cap_cmim l=10u w=10u
X40 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X41 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X42 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X43 vss vss vss vss sg13_lv_nmos ad=0.85p pd=5.68u as=0 ps=0 w=2.5u l=0.13u
X44 vdd2 vss cap_cmim l=10u w=10u
X45 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X46 vdd1 vss cap_cmim l=10u w=10u
X47 a_121260_207647# vss cap_cmim l=10u w=10u
X48 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X49 vss dw_72936_208969# vref1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X50 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X51 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X52 vdd2 vss cap_cmim l=9u w=6.8u
X53 vdd1 vss cap_cmim l=10u w=10u
X54 a_70744_44996# vss cap_cmim l=10u w=10u
X55 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X56 a_70744_210708# vss cap_cmim l=10u w=10u
X57 vss dw_122176_208969# vref2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X58 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X59 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X60 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X61 a_121260_207647# vss cap_cmim l=10u w=10u
X62 vdd1 vss cap_cmim l=10u w=10u
X63 vref4 dw_122176_46287# vss rppd l=1.5u w=0.5u
X64 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X65 vdd2 vss cap_cmim l=10u w=10u
X66 powdet_sbd_3.rfin a_121018_209053# cap_cmim l=10u w=10u
X67 a_121260_207647# vss cap_cmim l=10u w=10u
X68 a_121260_48087# vss cap_cmim l=10u w=10u
X69 vdd1 vss cap_cmim l=10u w=10u
X70 a_70744_44996# a_73046_46371# vss rsil l=2.5u w=0.5u
X71 vdd1 vss cap_cmim l=10u w=10u
X72 a_121260_48087# vss cap_cmim l=10u w=10u
X73 a_121260_207647# vss cap_cmim l=10u w=10u
X74 vdd2 vss cap_cmim l=10u w=10u
X75 a_70744_44996# vss cap_cmim l=10u w=10u
X76 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X77 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X78 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X79 a_121260_48087# vss cap_cmim l=10u w=10u
X80 vdd2 vss cap_cmim l=10u w=10u
X81 vdd1 vss cap_cmim l=10u w=10u
X82 a_121260_207647# vss cap_cmim l=10u w=10u
X83 vdd1 vss cap_cmim l=10u w=10u
X84 vdd2 vss cap_cmim l=10u w=10u
X85 vdd1 vss cap_cmim l=10u w=10u
X86 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X87 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X88 a_70744_210708# vss cap_cmim l=10u w=10u
X89 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X90 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X91 vdd1 vss cap_cmim l=10u w=10u
X92 vref3 dw_72936_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X93 a_121260_48087# vdd2 vss rhigh l=2u w=0.5u
X94 a_70744_210708# vss cap_cmim l=10u w=10u
X95 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X96 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X97 vdd2 vss cap_cmim l=9u w=6.8u
X98 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X99 a_70744_44996# vss cap_cmim l=10u w=10u
X100 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X101 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X102 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X103 vdd2 vss cap_cmim l=10u w=10u
X104 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X105 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X106 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X107 a_121260_207647# vss cap_cmim l=10u w=10u
X108 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X109 vdd2 vss cap_cmim l=10u w=10u
X110 a_121260_207647# vss cap_cmim l=10u w=10u
X111 a_70744_210708# vss cap_cmim l=10u w=10u
X112 vdd2 vss cap_cmim l=10u w=10u
X113 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X114 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X115 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
R1 powdet_sbd_2.rfin a_176646_104500# 0.003056
X116 vdd2 vss cap_cmim l=10u w=10u
X117 vdd1 vss cap_cmim l=10u w=10u
X118 vdd2 vss cap_cmim l=10u w=10u
X119 a_70744_210708# vss cap_cmim l=10u w=10u
X120 dw_120908_46287# vout4 vss rppd l=1.5u w=0.5u
X121 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X122 a_121260_207647# vss cap_cmim l=10u w=10u
X123 a_70744_44996# vss cap_cmim l=10u w=10u
X124 vdd1 vss cap_cmim l=9u w=6.8u
X125 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X126 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X127 a_121260_48087# vss cap_cmim l=10u w=10u
X128 vdd1 vdd1 vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=86.8902p ps=0.53664m w=5u l=0.13u
X129 vdd2 vss cap_cmim l=10u w=10u
X130 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X131 vdd1 vss cap_cmim l=10u w=10u
X132 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X133 vdd2 vss cap_cmim l=10u w=10u
X134 vdd1 vss cap_cmim l=10u w=10u
X135 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X136 a_70744_210708# vss cap_cmim l=10u w=10u
X137 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X138 vdd1 vss cap_cmim l=10u w=10u
X139 vdd2 vss cap_cmim l=10u w=10u
X140 a_70744_44996# vss cap_cmim l=10u w=10u
X141 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X142 vdd1 vss cap_cmim l=10u w=10u
X143 powdet_sbd_0.rfin a_121018_46371# cap_cmim l=10u w=10u
X144 a_121260_48087# vss cap_cmim l=10u w=10u
X145 vdd2 vss cap_cmim l=10u w=10u
X146 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X147 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X148 a_74212_208217# dw_74204_208969# vss schottky_nbl1 l=1.2u w=2.655u
X149 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X150 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X151 a_121260_48087# vss cap_cmim l=10u w=10u
X152 a_121260_48087# a_122184_47517# vss rsil l=2.5u w=0.5u
X153 a_70744_44996# vss cap_cmim l=10u w=10u
X154 vdd2 vss cap_cmim l=10u w=10u
X155 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X156 a_70744_44996# vss cap_cmim l=10u w=10u
X157 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X158 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X159 a_121260_207647# vss cap_cmim l=10u w=10u
X160 vdd1 vss cap_cmim l=10u w=10u
X161 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X162 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X163 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X164 powdet_sbd_2.rfin a_74212_208217# cap_cmim l=10u w=10u
X165 a_70744_210708# vss cap_cmim l=10u w=10u
X166 a_121260_48087# vss cap_cmim l=10u w=10u
X167 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X168 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X169 a_74212_208217# a_70744_210708# vss rsil l=2.5u w=0.5u
X170 a_121260_48087# vss cap_cmim l=10u w=10u
X171 vdd2 vss cap_cmim l=9u w=6.8u
X172 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X173 vdd1 vss cap_cmim l=10u w=10u
X174 vdd1 dw_122176_208969# vref2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X175 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X176 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X177 a_70744_210708# vss cap_cmim l=10u w=10u
X178 a_70744_210708# vss cap_cmim l=10u w=10u
X179 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X180 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X181 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X182 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X183 vdd2 vss cap_cmim l=10u w=10u
X184 a_70744_44996# vss cap_cmim l=10u w=10u
X185 a_121260_48087# vss cap_cmim l=10u w=10u
X186 a_121260_207647# vss cap_cmim l=10u w=10u
X187 a_121260_48087# vss cap_cmim l=10u w=10u
X188 a_70744_210708# vss cap_cmim l=10u w=10u
X189 vdd2 vss cap_cmim l=10u w=10u
X190 a_121260_48087# vss cap_cmim l=10u w=10u
X191 a_121260_48087# vss cap_cmim l=10u w=10u
X192 vref4 dw_122176_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X193 vdd1 vss cap_cmim l=10u w=10u
X194 vdd1 vss cap_cmim l=10u w=10u
X195 a_121260_207647# vss cap_cmim l=10u w=10u
X196 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X197 vdd2 vss cap_cmim l=10u w=10u
X198 vdd1 vss cap_cmim l=9u w=6.8u
X199 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X200 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X201 a_73046_209053# dw_72936_208969# vss schottky_nbl1 l=1.2u w=2.655u
X202 vdd1 vss cap_cmim l=10u w=10u
X203 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X204 vref4 dw_122176_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X205 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X206 a_70744_44996# vss cap_cmim l=10u w=10u
X207 vdd1 vss cap_cmim l=10u w=10u
X208 a_121260_207647# vss cap_cmim l=10u w=10u
X209 dw_72936_208969# vref1 vss rppd l=1.5u w=0.5u
X210 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X211 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X212 vdd1 vss cap_cmim l=10u w=10u
X213 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X214 vss a_176646_104500# vss rsil l=2.5u w=0.5u
X215 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X216 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X217 vdd2 vss cap_cmim l=10u w=10u
X218 a_70744_210708# vss cap_cmim l=10u w=10u
X219 a_121260_207647# vss cap_cmim l=10u w=10u
X220 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X221 a_70744_210708# vss cap_cmim l=10u w=10u
X222 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X223 vdd2 vdd2 vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=86.8902p ps=0.53664m w=5u l=0.13u
X224 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X225 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X226 vdd2 vss cap_cmim l=10u w=10u
X227 vdd1 vss cap_cmim l=10u w=10u
X228 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X229 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X230 vdd2 vss cap_cmim l=10u w=10u
X231 vdd2 vss cap_cmim l=10u w=10u
X232 vdd2 vss cap_cmim l=10u w=10u
X233 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X234 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X235 vdd1 vss cap_cmim l=10u w=10u
X236 a_70744_44996# vss cap_cmim l=10u w=10u
X237 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X238 vdd1 vdd1 vdd1 vdd1 sg13_lv_pmos ad=1.7p pd=10.68u as=0 ps=0 w=5u l=0.13u
X239 vdd1 vss cap_cmim l=10u w=10u
X240 a_70744_44996# vss cap_cmim l=10u w=10u
X241 a_121260_207647# vss cap_cmim l=10u w=10u
X242 vref3 dw_72936_46287# vss rppd l=1.5u w=0.5u
X243 a_70744_210708# vss cap_cmim l=10u w=10u
X244 vdd2 vss cap_cmim l=10u w=10u
X245 vdd2 vss cap_cmim l=10u w=10u
X246 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X247 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X248 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X249 a_122184_47517# dw_122176_46287# vss schottky_nbl1 l=1.2u w=2.655u
X250 vdd2 vss cap_cmim l=10u w=10u
X251 a_121260_207647# vss cap_cmim l=10u w=10u
X252 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X253 a_121260_207647# vss cap_cmim l=10u w=10u
X254 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X255 a_121260_207647# vss cap_cmim l=10u w=10u
X256 a_70744_210708# vss cap_cmim l=10u w=10u
X257 vdd2 vss cap_cmim l=10u w=10u
X258 vdd2 vss cap_cmim l=10u w=10u
X259 a_121260_48087# vss cap_cmim l=10u w=10u
X260 vdd2 dw_72936_46287# vref3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X261 vdd2 vss cap_cmim l=10u w=10u
X262 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X263 vdd2 vss cap_cmim l=10u w=10u
X264 vdd1 vss cap_cmim l=10u w=10u
X265 vdd2 a_70744_44996# vss rhigh l=2u w=0.5u
X266 vdd2 vdd2 vdd2 vdd2 sg13_lv_pmos ad=1.7p pd=10.68u as=0 ps=0 w=5u l=0.13u
X267 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X268 vss vss vss vss sg13_lv_nmos ad=0.85p pd=5.68u as=0 ps=0 w=2.5u l=0.13u
X269 vdd1 vss cap_cmim l=10u w=10u
X270 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X271 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X272 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X273 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X274 vdd2 vss cap_cmim l=10u w=10u
X275 a_70744_44996# vss cap_cmim l=10u w=10u
X276 vss vss vss vss sg13_lv_nmos ad=0.85p pd=5.68u as=0 ps=0 w=2.5u l=0.13u
X277 vdd1 vss cap_cmim l=10u w=10u
X278 a_70744_44996# vss cap_cmim l=10u w=10u
X279 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X280 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X281 a_70744_44996# vss cap_cmim l=10u w=10u
X282 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X283 a_121260_48087# vss cap_cmim l=10u w=10u
X284 vdd1 vss cap_cmim l=10u w=10u
X285 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X286 a_70744_44996# a_74212_47517# vss rsil l=2.5u w=0.5u
X287 vdd1 vss cap_cmim l=10u w=10u
X288 a_121018_209053# a_121260_207647# vss rsil l=2.5u w=0.5u
X289 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X290 a_70744_210708# vss cap_cmim l=10u w=10u
X291 vdd1 vss cap_cmim l=10u w=10u
X292 vdd1 vss cap_cmim l=10u w=10u
R2 a_176646_104500# powdet_sbd_1.rfin 0.003056
X293 a_70744_210708# vss cap_cmim l=10u w=10u
X294 vdd1 vss cap_cmim l=10u w=10u
X295 vref1 dw_72936_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X296 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X297 a_121260_207647# vdd1 vss rhigh l=2u w=0.5u
X298 a_121018_209053# dw_120908_208969# vss schottky_nbl1 l=1.2u w=2.655u
X299 a_70744_44996# vss cap_cmim l=10u w=10u
X300 vdd1 vss cap_cmim l=10u w=10u
X301 a_70744_44996# vss cap_cmim l=10u w=10u
X302 a_121260_48087# vss cap_cmim l=10u w=10u
X303 a_122184_208217# dw_122176_208969# vss schottky_nbl1 l=1.2u w=2.655u
X304 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X305 vdd2 vss cap_cmim l=10u w=10u
X306 a_70744_44996# vss cap_cmim l=10u w=10u
X307 vdd1 vss cap_cmim l=9u w=6.8u
X308 a_70744_210708# vss cap_cmim l=10u w=10u
X309 a_121260_48087# vss cap_cmim l=10u w=10u
X310 a_121260_207647# vss cap_cmim l=10u w=10u
X311 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X312 vdd2 vss cap_cmim l=10u w=10u
X313 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X314 vdd2 vss cap_cmim l=10u w=10u
X315 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X316 vdd1 vss cap_cmim l=10u w=10u
X317 vss vss vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0 ps=0 w=2.5u l=0.13u
X318 a_122184_208217# a_121260_207647# vss rsil l=2.5u w=0.5u
X319 vdd1 vss cap_cmim l=10u w=10u
X320 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X321 vref3 dw_72936_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X322 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X323 vdd1 vss cap_cmim l=10u w=10u
X324 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X325 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X326 a_70744_210708# vss cap_cmim l=10u w=10u
X327 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X328 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X329 dw_122176_208969# vref2 vss rppd l=1.5u w=0.5u
X330 vdd1 vss cap_cmim l=10u w=10u
X331 vdd2 vdd2 vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0 ps=0 w=5u l=0.13u
X332 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X333 vdd1 vss cap_cmim l=10u w=10u
X334 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X335 vdd2 vss cap_cmim l=10u w=10u
X336 a_121260_48087# vss cap_cmim l=10u w=10u
X337 vdd1 vss cap_cmim l=10u w=10u
X338 a_70744_210708# vss cap_cmim l=10u w=10u
X339 vref1 dw_72936_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X340 a_121260_207647# vss cap_cmim l=10u w=10u
X341 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X342 vdd2 vss cap_cmim l=10u w=10u
X343 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X344 a_70744_44996# vss cap_cmim l=10u w=10u
X345 vout2 dw_120908_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X346 a_70744_44996# vss cap_cmim l=10u w=10u
X347 vdd2 vss cap_cmim l=10u w=10u
X348 a_121260_48087# vss cap_cmim l=10u w=10u
X349 vref2 dw_122176_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X350 vdd2 vss cap_cmim l=10u w=10u
X351 a_121260_48087# vss cap_cmim l=10u w=10u
X352 a_121260_207647# vss cap_cmim l=10u w=10u
X353 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X354 a_121260_207647# vss cap_cmim l=10u w=10u
X355 a_70744_44996# vss cap_cmim l=10u w=10u
X356 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X357 a_70744_210708# vss cap_cmim l=10u w=10u
X358 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X359 a_70744_44996# vss cap_cmim l=10u w=10u
X360 vdd2 vss cap_cmim l=10u w=10u
X361 vdd1 vss cap_cmim l=10u w=10u
R3 vlo m7_30234_127182# 0.003056
X362 vdd1 vss cap_cmim l=10u w=10u
X363 a_70744_210708# vss cap_cmim l=10u w=10u
X364 vss dw_122176_46287# vref4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X365 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X366 a_70744_210708# vss cap_cmim l=10u w=10u
X367 a_73046_46371# dw_72936_46287# vss schottky_nbl1 l=1.2u w=2.655u
X368 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X369 vdd1 vss cap_cmim l=10u w=10u
R4 a_176646_104500# vrf 0.003056
X370 a_121260_48087# vss cap_cmim l=10u w=10u
X371 vss vss vss vss sg13_lv_nmos ad=0.85p pd=5.68u as=0 ps=0 w=2.5u l=0.13u
X372 vout2 dw_120908_208969# vss rppd l=1.5u w=0.5u
X373 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X374 vdd2 dw_122176_46287# vref4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X375 a_121260_207647# vss cap_cmim l=10u w=10u
X376 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X377 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X378 vdd2 vss cap_cmim l=10u w=10u
X379 vout1 dw_74204_208969# vss rppd l=1.5u w=0.5u
X380 vdd2 vss cap_cmim l=10u w=10u
X381 vdd1 dw_74204_208969# vout1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X382 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X383 vdd1 vss cap_cmim l=10u w=10u
X384 vdd2 vdd2 vdd2 vdd2 sg13_lv_pmos ad=1.7p pd=10.68u as=0 ps=0 w=5u l=0.13u
X385 a_121260_48087# vss cap_cmim l=10u w=10u
X386 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X387 a_74212_47517# dw_74204_46287# vss schottky_nbl1 l=1.2u w=2.655u
X388 vdd2 vss cap_cmim l=10u w=10u
X389 a_121260_207647# vss cap_cmim l=10u w=10u
X390 vdd2 vss cap_cmim l=10u w=10u
X391 vdd1 vss cap_cmim l=9u w=6.8u
X392 dw_74204_46287# vout3 vss rppd l=1.5u w=0.5u
X393 a_121260_207647# vss cap_cmim l=10u w=10u
X394 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X395 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X396 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X397 vdd1 vss cap_cmim l=10u w=10u
X398 vdd2 vss cap_cmim l=10u w=10u
X399 a_121018_46371# dw_120908_46287# vss schottky_nbl1 l=1.2u w=2.655u
X400 a_70744_44996# vss cap_cmim l=10u w=10u
X401 a_70744_210708# vss cap_cmim l=10u w=10u
X402 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X403 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X404 vdd1 vdd1 vdd1 vdd1 sg13_lv_pmos ad=1.7p pd=10.68u as=0 ps=0 w=5u l=0.13u
X405 a_121260_207647# vss cap_cmim l=10u w=10u
X406 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X407 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X408 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X409 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X410 a_121260_207647# vss cap_cmim l=10u w=10u
X411 vdd2 vss cap_cmim l=10u w=10u
X412 vdd1 vss cap_cmim l=10u w=10u
X413 vdd2 vss cap_cmim l=10u w=10u
X414 vdd1 a_70744_210708# vss rhigh l=2u w=0.5u
X415 vss dw_74204_208969# vout1 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X416 vdd1 vss cap_cmim l=10u w=10u
X417 vdd1 vss cap_cmim l=10u w=10u
X418 a_70744_210708# vss cap_cmim l=10u w=10u
X419 a_121260_48087# vss cap_cmim l=10u w=10u
X420 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X421 a_121260_48087# vss cap_cmim l=10u w=10u
X422 vdd1 vss cap_cmim l=10u w=10u
X423 a_70744_210708# vss cap_cmim l=10u w=10u
X424 vss dw_120908_208969# vout2 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X425 a_70744_44996# vss cap_cmim l=10u w=10u
X426 vdd1 vdd1 vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0 ps=0 w=5u l=0.13u
X427 vdd2 vss cap_cmim l=10u w=10u
X428 vdd1 vss cap_cmim l=10u w=10u
X429 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X430 vdd1 vss cap_cmim l=10u w=10u
X431 vout4 dw_120908_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X432 a_121260_48087# a_121018_46371# vss rsil l=2.5u w=0.5u
X433 a_70744_44996# vss cap_cmim l=10u w=10u
X434 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X435 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X436 vdd2 vss cap_cmim l=9u w=6.8u
X437 a_70744_44996# vss cap_cmim l=10u w=10u
X438 a_121260_207647# vss cap_cmim l=10u w=10u
X439 vout4 dw_120908_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X440 vdd1 dw_120908_208969# vout2 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X441 a_121260_207647# vss cap_cmim l=10u w=10u
X442 vss dw_120908_46287# vout4 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X443 vdd2 vss cap_cmim l=10u w=10u
X444 vout3 dw_74204_46287# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X445 a_70744_210708# vss cap_cmim l=10u w=10u
R5 a_176646_104500# powdet_sbd_0.rfin 0.003056
X446 vout2 dw_120908_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X447 vdd1 vss cap_cmim l=10u w=10u
X448 vout3 dw_74204_46287# vdd2 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X449 vss dw_74204_46287# vout3 vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X450 vdd2 vss cap_cmim l=10u w=10u
X451 vdd2 dw_120908_46287# vout4 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X452 vout1 dw_74204_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X453 vss vss vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0 ps=0 w=2.5u l=0.13u
X454 vdd1 vss cap_cmim l=10u w=10u
X455 a_121260_48087# vss cap_cmim l=10u w=10u
X456 vout1 dw_74204_208969# vss vss sg13_lv_nmos ad=0.475p pd=2.88u as=0.475p ps=2.88u w=2.5u l=0.13u
X457 vdd2 vss cap_cmim l=10u w=10u
X458 vdd2 dw_74204_46287# vout3 vdd2 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X459 vdd1 vss cap_cmim l=10u w=10u
X460 a_70744_44996# vss cap_cmim l=10u w=10u
X461 a_70744_44996# vss cap_cmim l=10u w=10u
X462 powdet_sbd_1.rfin a_74212_47517# cap_cmim l=10u w=10u
X463 vref2 dw_122176_208969# vdd1 vdd1 sg13_lv_pmos ad=0.95p pd=5.38u as=0.95p ps=5.38u w=5u l=0.13u
X464 a_70744_210708# vss cap_cmim l=10u w=10u
.ends

