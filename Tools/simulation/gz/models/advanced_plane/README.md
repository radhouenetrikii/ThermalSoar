# Advanced Plane Model

This model uses a custom LiftDrag plugin for advanced aerodynamic simulation.

## Setup

This model uses the `libLiftDragAdvanced.so` plugin. For Gazebo to find your plugin, you need to ensure it's in a location where Gazebo can discover it.

### Option 1: Install to system plugin directory (Recommended)

```bash
# Copy your plugin to Gazebo's plugin directory
sudo cp /path/to/your/plugin/build/libLiftDragAdvanced.so /usr/lib/x86_64-linux-gnu/gz-sim-6/plugins/
```

### Option 2: Use LD_LIBRARY_PATH

```bash
# Add your plugin directory to the library path
export LD_LIBRARY_PATH=/path/to/your/plugin/build:$LD_LIBRARY_PATH
```

### Option 3: Use GZ_SIM_PLUGIN_PATH

```bash
# Set Gazebo's plugin search path
export GZ_SIM_PLUGIN_PATH=/path/to/your/plugin/build:$GZ_SIM_PLUGIN_PATH
```

## Building the Plugin

If you need to build the plugin from source:

1. Build your plugin in the `build` directory
2. Install it to a location where Gazebo can find it (see options above)

## Example

```bash
# Build your plugin
cd /path/to/your/plugin
mkdir build && cd build
cmake .. && make

# Install to system directory (recommended)
sudo cp libLiftDragAdvanced.so /usr/lib/x86_64-linux-gnu/gz-sim-6/plugins/

# Or set environment variable
export GZ_SIM_PLUGIN_PATH=/path/to/your/plugin/build:$GZ_SIM_PLUGIN_PATH

# Then run your simulation
gz sim advanced_plane_world.sdf
```
