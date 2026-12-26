# Simulation with Verilator, waveforms with GTKWave
#
#   make sim     build and run the testbench, producing $(TB).vcd
#   make wave    run the simulation, then open the waveform in GTKWave
#   make lint    check the RTL with all warnings on
#   make clean   remove build output and waveforms
#
# UVM (needs the newer Verilator, see UVM_VERILATOR below)
#   make uvm UVM_TEST=<test>       build and run the UVM testbench
#   make uvm-wave UVM_TEST=<test>  run it, then open $(UVM_WAVE) in GTKWave
#   make uvm-pp                    only generate the defines and preprocess, to inspect the output
#
#   BUILD="RENAME_UNIT -ROB"       turn blocks on/off on top of the defaults in $(UVM_BLST)
#   UVM_ARGS="+UVM_VERBOSITY=UVM_HIGH"  extra arguments for the simulation run

TB ?= free_list_tb

# Sources for each testbench. The package must come first.
free_list_tb_SRCS := \
	src/rtl/cpu_param_pkg.sv \
	src/connections/FreeListInterface.sv \
	src/rtl/free_list.sv \
	src/verification/free_list_tb.sv

SRCS := $($(TB)_SRCS)
ifeq ($(strip $(SRCS)),)
$(error No sources listed for '$(TB)'. Add $(TB)_SRCS to the Makefile)
endif

OBJ := obj_dir/$(TB)
BIN := $(OBJ)/V$(TB)

VFLAGS := --timing --timescale 1ns/1ps --top-module $(TB) -Wno-fatal

.PHONY: sim wave lint clean uvm uvm-wave uvm-pp FORCE

sim: $(BIN)
	./$(BIN)

$(BIN): $(SRCS) Makefile
	@mkdir -p $(OBJ)
	verilator --binary -j 0 --trace --trace-structs $(VFLAGS) --Mdir $(OBJ) $(SRCS)

wave: sim
	gtkwave $(TB).vcd

lint:
	verilator --lint-only -Wall $(VFLAGS) $(SRCS)

clean:
	rm -rf obj_dir *.vcd *.fst

#----------------------------------------------------------------------
# UVM testbench
#
#   1. generate   $(UVM_BLST) + BUILD          -> $(UVM_DEFINES)
#   2. preprocess UVM + defines + RTL + tb     -> $(UVM_PP)  (your code only, macros expanded)
#   3. compile    UVM library + $(UVM_PP)      -> $(UVM_BIN)
#   4. run        $(UVM_BIN) +UVM_TESTNAME=... $(UVM_ARGS)
#
# Steps 1 and 2 only rewrite their output when its contents change, so make
# recompiles (about 2 minutes) only when the code that gets compiled changed.
#
# Every .sv/.svh under src/verification/uvm is picked up automatically:
#   - each folder is added as an include dir, so `include "x.svh"` works from anywhere
#   - files named *_pkg.sv are compiled first, then the other .sv files
#   - .svh files are only compiled through `include, never directly
#----------------------------------------------------------------------
UVM_VERILATOR ?= /home/jjoslin0994/verilator/verilator/bin/verilator
UVM_DIR       ?= /home/jjoslin0994/verilator/verilator/test_regress/t/uvm
UVM_PKG       ?= $(UVM_DIR)/uvm_pkg_all_v2020_3_2_nodpi.svh

UVM_TOP  ?= tb_top
UVM_TEST ?=
UVM_ARGS ?=
UVM_WAVE ?= $(UVM_TOP).vcd

# Build list: which blocks are built. BUILD overrides its defaults.
BUILD    ?=
UVM_BLST ?= src/Meta/build_defines/core.blst
UVM_GEN  := src/Meta/build_defines/gen_build_defines.py

UVM_TB_DIR := src/verification/uvm

# Design under test, in compile order. Add RTL here as more modules get UVM tests.
UVM_RTL := \
	src/rtl/cpu_param_pkg.sv \
	src/connections/FreeListInterface.sv \
	src/rtl/free_list.sv

UVM_INCDIRS := $(shell find $(UVM_TB_DIR) -type d)
UVM_TB_PKGS := $(sort $(shell find $(UVM_TB_DIR) -name '*_pkg.sv'))
UVM_TB_SRCS := $(sort $(filter-out $(UVM_TB_PKGS),$(shell find $(UVM_TB_DIR) -name '*.sv')))
UVM_TB_ALL  := $(shell find $(UVM_TB_DIR) -name '*.sv' -o -name '*.svh')

UVM_OBJ     := obj_dir/uvm
UVM_BIN     := $(UVM_OBJ)/V$(UVM_TOP)
UVM_DEFINES := $(UVM_OBJ)/gen/$(basename $(notdir $(UVM_BLST)))_build_defines.svh
UVM_PP_ALL  := $(UVM_OBJ)/pp/all_pp.sv
UVM_PP      := $(UVM_OBJ)/pp/build_pp.sv

UVM_PP_FLAGS := +incdir+$(UVM_DIR) $(addprefix +incdir+,$(UVM_INCDIRS))
UVM_FLAGS    := --binary -j 0 --trace --trace-structs --timescale 1ns/1ps -Wno-fatal --top-module $(UVM_TOP)

uvm: $(UVM_BIN)
	./$(UVM_BIN) $(if $(UVM_TEST),+UVM_TESTNAME=$(UVM_TEST)) +UVM_NO_RELNOTES $(UVM_ARGS)

uvm-pp: $(UVM_PP)
	@echo "preprocessed: $(UVM_PP)"

uvm-wave: uvm
	gtkwave $(UVM_WAVE)

# 1. Runs every time, because make can't see when BUILD changes.
#    The script leaves the header alone when nothing changed.
$(UVM_DEFINES): $(UVM_BLST) $(UVM_GEN) FORCE
	@python3 $(UVM_GEN) $(UVM_BLST) --build="$(BUILD)" --out $@

# 2. Preprocess everything in one pass, so the UVM macros used by the tb get expanded,
#    then keep only the part that isn't the UVM library. `line markers stay in,
#    so compile errors still point at your original files and lines.
$(UVM_PP): $(UVM_DEFINES) $(UVM_PKG) $(UVM_RTL) $(UVM_TB_ALL) Makefile
	@test -n "$(UVM_TB_SRCS)" || { echo "No .sv files under $(UVM_TB_DIR) yet (need a module $(UVM_TOP))"; exit 1; }
	@mkdir -p $(dir $@)
	$(UVM_VERILATOR) -E $(UVM_PP_FLAGS) $(UVM_PKG) $(UVM_DEFINES) $(UVM_RTL) $(UVM_TB_PKGS) $(UVM_TB_SRCS) > $(UVM_PP_ALL)
	@awk -v uvm="$(UVM_PKG)" '/^`line [0-9]+ "/ { f = $$3; gsub(/"/, "", f); in_uvm = (f == uvm) } !in_uvm' $(UVM_PP_ALL) > $@.tmp
	@if cmp -s $@.tmp $@; then rm $@.tmp; else mv $@.tmp $@; fi

# 3. Compile the untouched UVM library, then the preprocessed design and testbench
$(UVM_BIN): $(UVM_PP) $(UVM_PKG)
	@mkdir -p $(UVM_OBJ)
	$(UVM_VERILATOR) $(UVM_FLAGS) --Mdir $(UVM_OBJ) $(UVM_PKG) $(UVM_PP)

FORCE:
