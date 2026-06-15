# Makefile for NoC Mesh Router Simulation (WSL Environment)

RTL_DIR = ../rtl
TB_DIR = .

# Source files
SRCS = $(RTL_DIR)/fifo_buffer.v $(RTL_DIR)/arbiter.v $(RTL_DIR)/noc_router.v
TB_SRC = $(TB_DIR)/tb_noc_router.v

# Output files
SIM_OUT = sim.vvp
VCD_OUT = simulation.vcd

.PHONY: all compile run clean

all: compile run

compile: $(SIM_OUT)

$(SIM_OUT): $(SRCS) $(TB_SRC)
	iverilog -o $(SIM_OUT) -g2012 -I$(RTL_DIR) $(SRCS) $(TB_SRC)

run: $(SIM_OUT)
	vvp $(SIM_OUT)

clean:
	rm -f $(SIM_OUT) $(VCD_OUT)
