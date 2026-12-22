VERILATOR = verilator
TOP       = processor_tb
BUILD     = obj_dir
BIN       = $(BUILD)/V$(TOP)

SRCS = \
	tb/processor_tb.sv \
	Processor_Design/processor.sv \
	Processor_Design/pc.sv \
	Processor_Design/instruction_memory.sv \
	Processor_Design/register_file.sv \
	Processor_Design/immediate.sv \
	Processor_Design/control.sv \
	Processor_Design/alu.sv \
	Processor_Design/data_memory.sv

.PHONY: sim clean

sim: $(BIN)
	./$(BIN)

$(BIN): $(SRCS) Processor_Design/program.hex
	$(VERILATOR) --binary --timing -Wall --top-module $(TOP) -Mdir $(BUILD) $(SRCS)

clean:
	rm -rf $(BUILD)

.PHONY: test alu-test
test: sim alu-test

alu-test: $(BUILD)/Valu_tb
	./$<

$(BUILD)/Valu_tb: tb/alu_tb.sv Processor_Design/alu.sv
	$(VERILATOR) --binary --timing -Wall --top-module alu_tb -Mdir $(BUILD) $^
