.PHONY: test compile clean

test_%: compile
	@cocotb_makefiles=$$(cocotb-config --makefiles) && \
	$(MAKE) -f "$$cocotb_makefiles/Makefile.sim" sim SIM=icarus \
		COCOTB_TOPLEVEL=gpu COCOTB_TEST_MODULES=test.test_$* \
		VERILOG_SOURCES=build/gpu.v SIM_BUILD=build/$* \
		COCOTB_RESULTS_FILE=build/$*/results.xml

compile: compile_alu
	sv2v -I src/* -w build/gpu.v
	echo "" >> build/gpu.v
	cat build/alu.v >> build/gpu.v
	echo '`timescale 1ns/1ns' > build/temp.v
	cat build/gpu.v >> build/temp.v
	mv build/temp.v build/gpu.v

compile_%: | build
	sv2v -w build/$*.v src/$*.sv

build:
	mkdir -p $@

clean:
	$(RM) -r build test/__pycache__ test/helpers/__pycache__
	$(RM) results.xml test/logs/log_*.txt

# TODO: Get gtkwave visualizaiton

show_%: %.vcd %.gtkw
	gtkwave $^
