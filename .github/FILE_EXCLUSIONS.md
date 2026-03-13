# File Formats NOT Pushed to GitHub (ThermalSoar)

## What .gitignore Excludes

| Category | Patterns | Why |
|----------|----------|-----|
| **Build outputs** | `build*/`, `*.o`, `*.a`, `*.so`, `cmake-build-*/`, `bin/`, `CMakeCache.txt`, `compile_commands.json`, etc. | Generated; can be rebuilt |
| **Backup files** | `*.backup`, `*~`, `*.orig`, `*.autosave` | Editor/development leftovers |
| **Python cache** | `*.pyc` | Bytecode cache |
| **Logs** | `log/`, `/logs`, `*.log` | Runtime/build logs |
| **Generated code** | `*.pb.cc`, `*.pb.h`, `*_pb2.py`, `*.generated.h` | Protobuf/CMake generated |
| **Root figures** | `/*.png` | Your analysis plots (e.g. `*_analysis.png`, `watchdog_plot.png`) |
| **Figure dirs** | `**/figures/`, `**/experiments_and_results/figures/` | Experiment output folders |
| **Flight logs** | `*.ulg` | PX4 flight logs (binary, can be large) |
| **Captures** | `*.pcapng` | Network capture files |
| **IDE/config** | `.idea`, `.vscode`, `*.creator`, etc. | Editor-specific |

## Included (OK to Push)

- **Model thumbnails**: `Tools/simulation/gz/models/*/thumbnails/*.png` – part of PX4 assets
- **Docs PDFs**: `src/modules/ekf2/EKF/documentation/*.pdf` – upstream documentation
- **Source**: `.cpp`, `.h`, `.py`, `.sdf`, `.yaml`, `.msg`, etc.

## Before Push

```bash
git status                    # Verify no build/backup/figures staged
git rm --cached <file>        # Unstage a file if needed
```
