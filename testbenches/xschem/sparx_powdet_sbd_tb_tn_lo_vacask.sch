v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
T {VACASK Transient-Noise Testbench for the SBD-Based Power Detector, LO Sweep} 180 -1710 0 0 1 1 {}
T {SPDX-FileCopyrightText: 2026 The SPARX Team
SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
} 1920 -220 0 0 0.4 0.4 {}
N 740 -380 740 -360 {
lab=GND}
N 960 -460 960 -380 {lab=GND}
N 960 -540 960 -520 {lab=#net1}
N 960 -740 960 -680 {lab=rfin}
N 960 -620 960 -600 {lab=src}
N 1340 -380 1500 -380 {lab=GND}
N 1340 -880 1340 -800 {lab=vdd}
N 740 -380 960 -380 {lab=GND}
N 1600 -600 1740 -600 {lab=out_cm}
N 1780 -550 1780 -380 {lab=GND}
N 1780 -670 1780 -610 {lab=out}
N 1500 -720 1500 -560 {lab=ref}
N 1500 -560 1740 -560 {lab=ref}
N 740 -460 740 -380 {lab=GND}
N 740 -880 740 -520 {lab=vdd}
N 1600 -380 1780 -380 {lab=GND}
N 1600 -440 1600 -380 {lab=GND}
N 1500 -380 1600 -380 {lab=GND}
N 1500 -440 1500 -380 {lab=GND}
N 1500 -560 1500 -500 {lab=ref}
N 1600 -600 1600 -500 {lab=out_cm}
N 1600 -760 1600 -600 {lab=out_cm}
N 960 -740 1260 -740 {lab=rfin}
N 1340 -680 1340 -380 {lab=GND}
N 960 -380 1340 -380 {lab=GND}
N 740 -880 1340 -880 {lab=vdd}
N 1420 -760 1600 -760 {lab=out_cm}
N 1420 -720 1500 -720 {lab=ref}
C {devices/vsource.sym} 740 -490 0 0 {name=vdd value="dc=1.5"}
C {devices/res.sym} 960 -650 0 0 {name=Rs value=50}
C {devices/lab_pin.sym} 960 -620 0 0 {name=p21 sig_type=std_logic lab=src}
C {devices/vsource.sym} 960 -570 0 0 {name=vin3 value="type=\\"sine\\" sinedc=0 ampl=ampl_rf freq="freq_rf""}
C {devices/vsource.sym} 960 -490 0 0 {name=vin2 value="type=\\"sine\\" sinedc=0 ampl=ampl_lo freq="freq_lo""}
C {simulator_commands_shown.sym} 1900 -1350 0 0 {
name=Libs_VACASK
simulator=vacask
only_toplevel=false
value="
include \\"sg13g2_vacask_common.lib\\"
include \\"cornerMOSlv.lib\\" section=mos_tt
include \\"cornerRES.lib\\" section=res_typ
include \\"cornerCAP.lib\\" section=cap_typ
include \\"cornerDIO.lib\\" section=dio_tt
"
      }
C {simulator_commands.sym} 150 -1360 0 0 {
name=Script_VACASK
simulator=vacask
only_toplevel=false
value="
control
  // The noisescale ladder of sparx_powdet_sbd_tb_tn_vacask at nine LO levels,
  // with the same settings for the same reasons. The levels are points of the
  // LO sweep grid of the NF bench (1 mV to 1.4 V, 20 points), so the plot
  // script compares against hbnoise, pnoise and the small-signal noise at the
  // dc operating point at exactly the same drive, with the same hbac
  // conversion. Run the NF bench first. About 24 minutes for the fabricated
  // design.
  var freq_lo=159G
  var freq_rf=161G
  var ampl_rf=0
  var ampl_lo=0
  save v(\\"out\\")
  options strictsave=1
  options tran_noiselte=1e6
  options gmin=1e-15 tran_itl=50 reltol=1e-4 vntol=1e-9 abstol=1e-15

  analysis sparx_powdet_sbd_tb_tn_lo_vacask op

  alter model(\\"dmain_mod\\") rsw=1e-3
  alter model(\\"drev_mod\\") rsw=1e-3
  alter model(\\"dsub_mod\\") rsw=1e-3

  // One alter per LO level, then its three rungs. The plot script reads the
  // levels and the noisescale values back out of this netlist. The deck
  // reproduces its results exactly, but any added analysis changes the noise
  // realization of every level, by up to 0.65 dB in the noise figure.
  alter instance(\\"vin2\\") ampl=2.14374m
  analysis powdet_tnlo_a1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_a2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_a3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=9.85177m
  analysis powdet_tnlo_b1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_b2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_b3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=21.1196m
  analysis powdet_tnlo_c1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_c2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_c3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=97.0573m
  analysis powdet_tnlo_d1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_d2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_d3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=304.639m
  analysis powdet_tnlo_e1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_e2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_e3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=653.065m
  analysis powdet_tnlo_f1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_f2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_f3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=1.4
  analysis powdet_tnlo_g1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_g2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_g3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=4.59561m
  analysis powdet_tnlo_h1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_h2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_h3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1
  alter instance(\\"vin2\\") ampl=45.2748m
  analysis powdet_tnlo_i1 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.01
  analysis powdet_tnlo_i2 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.0316227766
  analysis powdet_tnlo_i3 tran stop=100n step=0.1p maxstep=0.15p noisefmax=20G noisefmin=10M oversample=3 noiseseed=1 noisemode=\\"sde\\" noisescale=0.1

  postprocess(PYTHON, \\"../plot_simulations/plot_sparx_powdet_sbd_tb_tn_lo_vacask.py\\")
endc
"}
C {sparx_powdet_sbd.sym} 1340 -740 0 0 {name=xdemod1}
C {capa.sym} 1500 -470 0 0 {name=C1
m=1
value=5p}
C {capa.sym} 1600 -470 0 0 {name=C2
m=1
value=5p}
C {title-3.sym} 0 0 0 0 {name=l4 author="Simon Dorrer" rev=1.0 lock=true}
C {devices/launcher.sym} 1640 -1300 0 0 {name=h5
descr="annotate OP" 
tclcommand="set show_hidden_texts 1; xschem annotate_op"
}
C {devices/gnd.sym} 740 -360 0 0 {name=l1 lab=GND}
C {devices/lab_pin.sym} 960 -740 0 0 {name=p11 sig_type=std_logic lab=rfin}
C {devices/lab_pin.sym} 1600 -760 0 1 {name=p12 sig_type=std_logic lab=out_cm}
C {spice_probe.sym} 960 -740 0 0 {name=p14 attrs=""}
C {spice_probe.sym} 1600 -760 0 0 {name=p15 attrs=""}
C {devices/lab_pin.sym} 1500 -720 0 1 {name=p16 sig_type=std_logic lab=ref}
C {spice_probe.sym} 1500 -720 0 0 {name=p17 attrs=""}
C {devices/lab_pin.sym} 740 -880 0 0 {name=p18 sig_type=std_logic lab=vdd}
C {vcvs.sym} 1780 -580 0 0 {name=E2 value=1}
C {spice_probe.sym} 1780 -670 0 0 {name=p19 attrs=""}
C {devices/lab_pin.sym} 1780 -670 0 1 {name=p20 sig_type=std_logic lab=out}
C {noconn.sym} 1780 -640 0 0 {name=l7}
C {sparx_powdet_sbd_pex.sym} 1340 -1000 0 0 {name=xdemod2
spice_ignore=true
spectre_ignore=true}
C {launcher.sym} 1640 -1360 0 0 {name=h2
descr="Simulate VACASK"
tclcommand="
# Setup the default simulation commands if not already set up
# for example by already launched simulations.
set_sim_defaults
puts $sim(spectre,0,cmd)

# change the simulator to be used (#0 in spectre category is VACASK)
set sim(spectre,default) 0
xschem set netlist_type spectre

# Create FET and BIP .save file
mkdir -p $netlist_dir
write_data [save_params] $netlist_dir/[file rootname [file tail [xschem get current_name]]].save

# run netlist and simulation
xschem netlist
simulate
"}
