VERILATOR = verilator
TOP       = processor_tb
BUILD     = obj_dir
BIN       = $(BUILD)/V$(TOP)

SRCS = \
	tb/processor_tb.sv \
	02_Processor_Design/processor.sv \
	02_Processor_Design/pc.sv \
	02_Processor_Design/instruction_memory.sv \
	02_Processor_Design/register_file.sv \
	02_Processor_Design/immediate.sv \
	02_Processor_Design/control.sv \
	02_Processor_Design/alu.sv \
	02_Processor_Design/data_memory.sv

.PHONY: sim clean

sim: $(BIN)
	./$(BIN)

$(BIN): $(SRCS) 02_Processor_Design/program.hex
	$(VERILATOR) --binary --timing -Wall --top-module $(TOP) -Mdir $(BUILD) $(SRCS)

clean:
	rm -rf $(BUILD)
