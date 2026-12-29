.PHONY: test
test:
	mkdir -p build
	iverilog -g2012 -s DemoTB -o build/demo rtl/*.v sim/DemoTB.sv
	cp sim/suma.mem build/instructions.mem
	cd build && vvp demo
