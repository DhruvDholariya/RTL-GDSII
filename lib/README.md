# Library Directory

This directory should contain the technology library files for synthesis and implementation.

## Required Files

For SkyWater 130nm PDK:

- `sky130_fd_sc_hd__tt_025C_1v80.lib` - Liberty timing file (typical corner)

## Obtaining the Library Files

### Option 1: Install SkyWater PDK

```bash
git clone https://github.com/google/skywater-pdk.git
cd skywater-pdk
make timing
```

Then copy the required `.lib` file to this directory.

### Option 2: Download Pre-built Libraries

Visit: https://github.com/google/skywater-pdk-libs-sky130_fd_sc_hd

### Option 3: Use Alternative PDK

You can use any other PDK by:

1. Placing the `.lib` file in this directory
2. Updating the library path in `run_yosys.ys`
3. Updating the library path in `openroad_flow.tcl`

## File Locations

After installation, the library file should be at:

```
lib/sky130_fd_sc_hd__tt_025C_1v80.lib
```

## Note

The synthesis scripts are configured to use SkyWater 130nm by default. If you use a different PDK, update the library references in:

- `run_yosys.ys` (line: `abc -liberty lib/...`)
- `openroad_flow.tcl` (line: `read_liberty ...`)
