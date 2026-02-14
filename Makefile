# Makefile for Low-Power SoC Project
# Automates synthesis and implementation flow

.PHONY: all clean synthesis openroad help dirs

# Directories
RTL_DIR = rtl
OUTPUT_DIR = output
RESULTS_DIR = results
LIB_DIR = lib

# Tools
YOSYS = yosys
OPENROAD = openroad

# Default target
all: dirs synthesis

# Create necessary directories
dirs:
	@echo "Creating output directories..."
	@mkdir -p $(OUTPUT_DIR)
	@mkdir -p $(RESULTS_DIR)
	@mkdir -p $(LIB_DIR)

# Run synthesis with Yosys
synthesis: dirs
	@echo "========================================="
	@echo "Running Yosys Synthesis"
	@echo "========================================="
	$(YOSYS) -s run_yosys.ys
	@echo ""
	@echo "Synthesis complete!"
	@echo "Netlist: $(OUTPUT_DIR)/netlist.v"
	@echo "Area report: $(OUTPUT_DIR)/area_report.txt"

# Run OpenROAD flow (requires PDK setup)
openroad: synthesis
	@echo "========================================="
	@echo "Running OpenROAD Flow"
	@echo "========================================="
	$(OPENROAD) -exit openroad_flow.tcl
	@echo ""
	@echo "OpenROAD flow complete!"
	@echo "Results in: $(RESULTS_DIR)/"

# Syntax check only
check: dirs
	@echo "Checking Verilog syntax..."
	$(YOSYS) -p "read_verilog $(RTL_DIR)/*.v; hierarchy -check"

# View netlist
view-netlist: synthesis
	@echo "Netlist contents:"
	@cat $(OUTPUT_DIR)/netlist.v

# View reports
reports: synthesis
	@echo "========================================="
	@echo "Area Report"
	@echo "========================================="
	@cat $(OUTPUT_DIR)/area_report.txt

# Clean generated files
clean:
	@echo "Cleaning generated files..."
	@rm -rf $(OUTPUT_DIR)
	@rm -rf $(RESULTS_DIR)
	@echo "Clean complete!"

# Help
help:
	@echo "Low-Power SoC Makefile"
	@echo "======================"
	@echo ""
	@echo "Targets:"
	@echo "  all        - Create directories and run synthesis (default)"
	@echo "  synthesis  - Run Yosys synthesis"
	@echo "  openroad   - Run complete OpenROAD flow"
	@echo "  check      - Syntax check Verilog files"
	@echo "  reports    - Display synthesis reports"
	@echo "  clean      - Remove generated files"
	@echo "  help       - Show this help message"
	@echo ""
	@echo "Usage:"
	@echo "  make           # Run synthesis"
	@echo "  make openroad  # Run full flow"
	@echo "  make clean     # Clean up"
