v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
T {SPARX Top (for Top-Level LVS)} 870 -1720 0 0 1 1 {}
T {SPDX-FileCopyrightText: 2025-2026 The SPARX Team
SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
} 1920 -220 0 0 0.4 0.4 {}
T {The branch-line couplers and the Wilkinson divider are one metal net at DC (core).
A TopMetal2 lvsres in each detector, RF and LO feed gives every port its own net.
The bandpass filter blocks DC, so the LO feed ends in a stub (lo_bpf).} 60 -180 0 0 0.4 0.4 {}
N 1040 -1300 1040 -1240 {lab=#net1}
N 1040 -1180 1040 -900 {lab=#net2}
N 1440 -1300 1440 -1240 {lab=#net3}
N 1440 -1180 1440 -900 {lab=#net2}
N 1040 -900 1040 -620 {lab=#net2}
N 1040 -560 1040 -500 {lab=#net4}
N 1440 -900 1440 -620 {lab=#net2}
N 1440 -560 1440 -500 {lab=#net5}
N 1040 -900 1440 -900 {lab=#net2}
N 1640 -900 1720 -900 {lab=#net2}
N 1640 -800 1640 -760 {lab=vss}
N 1720 -1000 1720 -900 {lab=#net2}
N 1720 -1100 1720 -1060 {lab=vrf}
N 1720 -1100 1880 -1100 {lab=vrf}
N 1840 -1180 1880 -1180 {lab=vss}
N 1840 -1020 1880 -1020 {lab=vss}
N 560 -900 760 -900 {lab=vlo}
N 760 -800 760 -760 {lab=lo_bpf}
N 560 -980 600 -980 {lab=vss}
N 560 -820 600 -820 {lab=vss}
N 1020 -1500 1020 -1460 {lab=vref1}
N 1060 -1500 1060 -1460 {lab=vout1}
N 1240 -1380 1380 -1380 {lab=vdd1}
N 1420 -1500 1420 -1460 {lab=vout2}
N 1460 -1500 1460 -1460 {lab=vref2}
N 940 -1380 980 -1380 {lab=vss}
N 940 -1500 940 -1380 {lab=vss}
N 1500 -1380 1540 -1380 {lab=vss}
N 1540 -1500 1540 -1380 {lab=vss}
N 1240 -1500 1240 -1380 {lab=vdd1}
N 1100 -1380 1240 -1380 {lab=vdd1}
N 1020 -340 1020 -300 {lab=vref3}
N 1060 -340 1060 -300 {lab=vout3}
N 1240 -420 1380 -420 {lab=vdd2}
N 1420 -340 1420 -300 {lab=vout4}
N 1460 -340 1460 -300 {lab=vref4}
N 940 -420 980 -420 {lab=vss}
N 940 -420 940 -300 {lab=vss}
N 1500 -420 1540 -420 {lab=vss}
N 1540 -420 1540 -300 {lab=vss}
N 1240 -420 1240 -300 {lab=vdd2}
N 1100 -420 1240 -420 {lab=vdd2}
N 1640 -900 1640 -860 {lab=#net2}
N 1440 -900 1640 -900 {lab=#net2}
N 760 -900 760 -860 {lab=vlo}
C {title-3.sym} 0 0 0 0 {name=l4 author="Simon Dorrer" rev=1.0 lock=true}
C {sparx_powdet_sbd.sym} 1040 -1380 1 1 {name=x1}
C {sparx_powdet_sbd.sym} 1440 -1380 3 0 {name=x2}
C {sparx_powdet_sbd.sym} 1040 -420 1 0 {name=x3}
C {sparx_powdet_sbd.sym} 1440 -420 3 1 {name=x4}
C {sg13g2_pr/lvsres.sym} 1040 -1240 0 0 {name=R2
w=7.2e-6
l=2e-6
spiceprefix=R
layer=TopMetal2
model=lvsres
}
C {sg13g2_pr/lvsres.sym} 1440 -1240 0 0 {name=R3
w=7.2e-6
l=2e-6
spiceprefix=R
layer=TopMetal2
model=lvsres
}
C {sg13g2_pr/lvsres.sym} 1040 -620 0 0 {name=R4
w=7.2e-6
l=2e-6
spiceprefix=R
layer=TopMetal2
model=lvsres
}
C {sg13g2_pr/lvsres.sym} 1440 -620 0 0 {name=R5
w=7.2e-6
l=2e-6
spiceprefix=R
layer=TopMetal2
model=lvsres
}
C {sg13g2_pr/lvsres.sym} 1720 -1060 0 0 {name=R6
w=7.2e-6
l=2e-6
spiceprefix=R
layer=TopMetal2
model=lvsres
}
C {sg13g2_pr/lvsres.sym} 760 -800 2 1 {name=R7
w=7.2e-6
l=2e-6
spiceprefix=R
layer=TopMetal2
model=lvsres
}
C {sg13g2_pr/rsil.sym} 1640 -830 0 0 {name=R1
w=0.5e-6
l=2.5e-6
model=rsil
body=vss
spiceprefix=X
 m=1
  mm_ok=1
value="expr_eng(  ( 9.0e-6 / @w + 7.0 * ( @l ) / ( @w + 1.0e-8 ) ) / @m  )"
}
C {lab_pin.sym} 1640 -760 3 0 {name=p19 sig_type=std_logic lab=vss
}
C {lab_pin.sym} 760 -760 3 0 {name=p10 sig_type=std_logic lab=lo_bpf
}
C {ipin.sym} 1880 -1100 2 0 {name=p2 lab=vrf}
C {iopin.sym} 1880 -1180 2 1 {name=p4 lab=vss}
C {iopin.sym} 1880 -1020 2 1 {name=p9 lab=vss}
C {ipin.sym} 560 -900 0 0 {name=p11 lab=vlo}
C {iopin.sym} 560 -980 2 0 {name=p5 lab=vss}
C {iopin.sym} 560 -820 2 0 {name=p7 lab=vss}
C {opin.sym} 1060 -1500 3 0 {name=p3 lab=vout1}
C {iopin.sym} 1240 -1500 3 0 {name=p6 lab=vdd1}
C {opin.sym} 1020 -1500 1 1 {name=p12 lab=vref1}
C {opin.sym} 1460 -1500 1 1 {name=p1 lab=vref2}
C {opin.sym} 1420 -1500 3 0 {name=p8 lab=vout2}
C {iopin.sym} 940 -1500 3 0 {name=p15 lab=vss}
C {iopin.sym} 1540 -1500 3 0 {name=p16 lab=vss}
C {opin.sym} 1060 -300 3 1 {name=p21 lab=vout3}
C {iopin.sym} 1240 -300 3 1 {name=p22 lab=vdd2}
C {opin.sym} 1020 -300 1 0 {name=p23 lab=vref3}
C {opin.sym} 1460 -300 1 0 {name=p24 lab=vref4}
C {opin.sym} 1420 -300 3 1 {name=p25 lab=vout4}
C {iopin.sym} 940 -300 3 1 {name=p26 lab=vss}
C {iopin.sym} 1540 -300 3 1 {name=p27 lab=vss}
