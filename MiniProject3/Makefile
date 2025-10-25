PROJECT = top
SOURCES = src/top.sv src/game_control.sv src/rules.sv src/memory.sv src/display.sv src/ws2812b.sv
MEMORY_FILE = init.txt
TOP_MODULE = top
ICEBREAKER_DEVICE = up5k
ICEBREAKER_PIN_DEF = iceBlinkPico.pcf
ICEBREAKER_PACKAGE = sg48

# FPGA pipeline
%.json: $(SOURCES) $(MEMORY_FILE)
	yosys -l yosys.log -p "synth_ice40 -top $(TOP_MODULE) -json $(PROJECT).json" $(SOURCES)

%.asc: %.json $(ICEBREAKER_PIN_DEF) 
	nextpnr-ice40 --pcf-allow-unconstrained -l nextpnr.log --freq 12 --package $(ICEBREAKER_PACKAGE) --$(ICEBREAKER_DEVICE) --asc $@ --pcf $(ICEBREAKER_PIN_DEF) --json $<

%.bin: %.asc
	icepack $< $@

build: $(PROJECT).bin

prog: $(PROJECT).bin
	dfu-util --device 1d50:6146 --alt 0 -D $< -R

sim:
	if exist sim_build rmdir /s /q sim_build
	mkdir sim_build
	iverilog -g2012 -o sim_build/sim.vvp sim/testbench.sv $(SOURCES)
	vvp sim_build/sim.vvp
	type ws2812b_commands.csv
	if exist top.vcd gtkwave top.vcd

lint:
	iverilog -g2012 -tnull $(SOURCES)
	echo ✓ All files passed syntax check

clean:
	if exist $(PROJECT).json del /Q $(PROJECT).json
	if exist $(PROJECT).asc del /Q $(PROJECT).asc
	if exist $(PROJECT).bin del /Q $(PROJECT).bin
	if exist yosys.log del /Q yosys.log
	if exist nextpnr.log del /Q nextpnr.log
	if exist *.vcd del /Q *.vcd
	if exist ws2812b_commands.txt del /Q ws2812b_commands.txt
	if exist sim_build rmdir /s /q sim_build
	if exist *.history del /Q *.history
	if exist *.xml del /Q *.xml

force: clean build

.PHONY: build prog sim sim-only wave lint clean force