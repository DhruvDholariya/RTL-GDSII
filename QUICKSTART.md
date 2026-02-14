# Low-Power SoC - Quick Reference

## 🚀 Quick Commands

### Synthesis
```bash
cd "c:\Users\uer\Downloads\Sanket Project"
make synthesis
```

### View Reports
```bash
make reports
```

### Simulation (requires Icarus Verilog)
```bash
iverilog -o sim.out tb/tb_soc.v rtl/*.v
vvp sim.out
gtkwave tb_soc.vcd  # View waveforms
```

### Clean
```bash
make clean
```

---

## 📋 File Checklist

### RTL Modules (rtl/)
- ✅ `rv32i_cpu.v` - CPU core (FSM-based)
- ✅ `soc_memory.v` - 1KB memory
- ✅ `uart.v` - UART peripheral
- ✅ `gpio.v` - GPIO peripheral
- ✅ `low_power_soc.v` - Top module

### Scripts
- ✅ `run_yosys.ys` - Yosys synthesis
- ✅ `openroad_flow.tcl` - OpenROAD flow
- ✅ `constraints.sdc` - Timing constraints
- ✅ `Makefile` - Build automation

### Documentation
- ✅ `README.md` - Full documentation
- ✅ `tb/tb_soc.v` - Testbench

---

## 🎯 Memory Map

| Address | Peripheral | Size |
|---------|-----------|------|
| 0x0000_0000 | Memory | 1KB |
| 0x1000_0000 | UART | 16B |
| 0x2000_0000 | GPIO | 16B |

---

## ⚙️ Key Parameters

- **Clock**: 100 MHz (10ns period)
- **Memory**: 256 words × 32 bits
- **GPIO**: 8-bit bidirectional
- **Technology**: SkyWater 130nm (configurable)

---

## 📊 Expected Outputs

After `make synthesis`:
- `output/netlist.v` - Gate-level netlist
- `output/area_report.txt` - Area statistics
- `output/netlist.json` - JSON netlist

---

## 🔧 Prerequisites

1. **Yosys** - Synthesis
   ```bash
   sudo apt-get install yosys
   ```

2. **OpenROAD** - Physical design (optional)
   - See: https://github.com/The-OpenROAD-Project/OpenROAD

3. **SkyWater PDK** - Technology library (optional)
   - See: `lib/README.md`

---

## 💡 Next Steps

1. Run syntax check: `make check`
2. Run synthesis: `make synthesis`
3. View reports: `make reports`
4. (Optional) Setup PDK and run full flow: `make openroad`

---

For detailed information, see [README.md](README.md)
