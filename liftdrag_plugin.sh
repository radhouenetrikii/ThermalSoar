#!/bin/bash

# Advanced LiftDrag Plugin - Build and Environment Setup Script
# This script can build the plugin and/or set up environment variables

# Get the directory where this script is located (PX4-Autopilot-FV root)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag"
PLUGIN_ADVANCED_DIR="$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag_advanced"
GZ_MSGS_DIR="$SCRIPT_DIR/Tools/simulation/gz/GZ_Msgs"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to show usage
show_usage() {
    echo -e "${BLUE}Usage: $0 [OPTION]${NC}"
    echo ""
    echo -e "${BLUE}Options:${NC}"
    echo -e "  ${YELLOW}build${NC}     - Build the plugin and custom messages (default)"
    echo -e "  ${YELLOW}setup${NC}     - Only set up environment variables"
    echo -e "  ${YELLOW}install${NC}   - Build everything and ask about permanent setup"
    echo -e "  ${YELLOW}auto${NC}      - Build everything and make permanent automatically"
    echo -e "  ${YELLOW}env${NC}       - Create environment setup script"
    echo -e "  ${YELLOW}permanent${NC} - Show permanent setup instructions"
    echo -e "  ${YELLOW}help${NC}      - Show this help message"
    echo ""
    echo -e "${BLUE}Examples:${NC}"
    echo -e "  ${YELLOW}$0${NC}           # Build everything and set up environment"
    echo -e "  ${YELLOW}$0 build${NC}     # Build everything and set up environment"
    echo -e "  ${YELLOW}$0 setup${NC}     # Only set up environment variables"
    echo -e "  ${YELLOW}$0 install${NC}   # Build everything and ask about permanent setup"
    echo -e "  ${YELLOW}$0 auto${NC}      # Build everything and make permanent automatically"
    echo -e "  ${YELLOW}$0 env${NC}       # Create environment setup script"
    echo -e "  ${YELLOW}$0 permanent${NC} # Show permanent setup instructions"
    echo ""
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to setup environment
setup_environment() {
    echo -e "${BLUE}Setting up environment variables...${NC}"

    # Check if GZ_Msgs directory exists
    if [ ! -d "$GZ_MSGS_DIR" ]; then
        echo -e "${RED}Error: GZ_Msgs directory not found at: $GZ_MSGS_DIR${NC}"
        echo -e "${YELLOW}Please ensure you're running this from the PX4-Autopilot-FV root directory${NC}"
        return 1
    fi

    # Check if messages are built
    MSGS_BUILD_DIR="$GZ_MSGS_DIR/build/msgs-nsgs_genmsg"
    if [ ! -d "$MSGS_BUILD_DIR" ]; then
        echo -e "${YELLOW}Warning: Custom messages not built yet.${NC}"
        echo -e "${YELLOW}Please build the messages first:${NC}"
        echo -e "${BLUE}  $0 build${NC}"
        echo ""
    fi

    # Check if plugin is built
    PLUGIN_BUILD_DIR="$PLUGIN_DIR/build"
    if [ ! -d "$PLUGIN_BUILD_DIR" ] || [ ! -f "$PLUGIN_BUILD_DIR/libLiftDrag1.so" ]; then
        echo -e "${YELLOW}Warning: Plugin not built yet.${NC}"
        echo -e "${YELLOW}Please build the plugin first:${NC}"
        echo -e "${BLUE}  $0 build${NC}"
        echo ""
    fi

    # Set custom messages path
    if [ -d "$MSGS_BUILD_DIR" ]; then
        export IT_CUSTOM_MSG="$MSGS_BUILD_DIR"
        export GZ_DESCRIPTOR_PATH="$MSGS_BUILD_DIR"
        export PYTHONPATH="$MSGS_BUILD_DIR/../python:$PYTHONPATH"
        echo -e "${GREEN}✓ IT_CUSTOM_MSG set to: $IT_CUSTOM_MSG${NC}"
        echo -e "${GREEN}✓ GZ_DESCRIPTOR_PATH set to: $GZ_DESCRIPTOR_PATH${NC}"
        echo -e "${GREEN}✓ PYTHONPATH updated with: $MSGS_BUILD_DIR/../python${NC}"
    else
        echo -e "${YELLOW}⚠ IT_CUSTOM_MSG not set (messages not built)${NC}"
    fi

    # Set plugin path for regular liftdrag
    if [ -d "$PLUGIN_BUILD_DIR" ] && [ -f "$PLUGIN_BUILD_DIR/libLiftDrag1.so" ]; then
        export GZ_SIM_PLUGIN_PATH="$PLUGIN_BUILD_DIR:${GZ_SIM_PLUGIN_PATH:-}"
        export GZ_PLUGIN_PATH="$PLUGIN_BUILD_DIR:${GZ_PLUGIN_PATH:-}"
        echo -e "${GREEN}✓ GZ_SIM_PLUGIN_PATH updated with: $PLUGIN_BUILD_DIR${NC}"
        echo -e "${GREEN}✓ GZ_PLUGIN_PATH updated with: $PLUGIN_BUILD_DIR${NC}"
    else
        echo -e "${YELLOW}⚠ Regular liftdrag plugin not found${NC}"
    fi

    # Set plugin path for advanced liftdrag
    PLUGIN_ADVANCED_BUILD_DIR="$PLUGIN_ADVANCED_DIR/build"
    if [ -d "$PLUGIN_ADVANCED_BUILD_DIR" ] && [ -f "$PLUGIN_ADVANCED_BUILD_DIR/libLiftDragAdvanced1.so" ]; then
        export GZ_SIM_PLUGIN_PATH="$PLUGIN_ADVANCED_BUILD_DIR:${GZ_SIM_PLUGIN_PATH:-}"
        export GZ_PLUGIN_PATH="$PLUGIN_ADVANCED_BUILD_DIR:${GZ_PLUGIN_PATH:-}"
        echo -e "${GREEN}✓ GZ_SIM_PLUGIN_PATH updated with: $PLUGIN_ADVANCED_BUILD_DIR${NC}"
        echo -e "${GREEN}✓ GZ_PLUGIN_PATH updated with: $PLUGIN_ADVANCED_BUILD_DIR${NC}"
    else
        echo -e "${YELLOW}⚠ Advanced liftdrag plugin not found${NC}"
    fi

    # Also set LD_LIBRARY_PATH as backup for both plugins
    if [ -d "$PLUGIN_BUILD_DIR" ] && [ -f "$PLUGIN_BUILD_DIR/libLiftDrag1.so" ]; then
        export LD_LIBRARY_PATH="$PLUGIN_BUILD_DIR:${LD_LIBRARY_PATH:-}"
        echo -e "${GREEN}✓ LD_LIBRARY_PATH updated with: $PLUGIN_BUILD_DIR${NC}"
    fi
    if [ -d "$PLUGIN_ADVANCED_BUILD_DIR" ] && [ -f "$PLUGIN_ADVANCED_BUILD_DIR/libLiftDragAdvanced1.so" ]; then
        export LD_LIBRARY_PATH="$PLUGIN_ADVANCED_BUILD_DIR:${LD_LIBRARY_PATH:-}"
        echo -e "${GREEN}✓ LD_LIBRARY_PATH updated with: $PLUGIN_ADVANCED_BUILD_DIR${NC}"
    fi

    echo ""
    echo -e "${GREEN}Environment setup complete!${NC}"
    echo ""
    echo -e "${BLUE}To use these settings in your current shell, run:${NC}"
    echo -e "${YELLOW}  source liftdrag_plugin.sh setup${NC}"
    echo ""
    echo -e "${BLUE}To make these settings permanent, add to your ~/.bashrc:${NC}"
    echo -e "${YELLOW}  echo 'source $SCRIPT_DIR/liftdrag_plugin.sh setup' >> ~/.bashrc${NC}"
    echo ""
    echo -e "${BLUE}Now you can run Gazebo with your plugin:${NC}"
    echo -e "${YELLOW}  gz sim Tools/simulation/gz/models/advanced_plane/model.sdf${NC}"
    echo ""

    # Show current environment
    echo -e "${BLUE}Current environment variables:${NC}"
    if [ ! -z "$IT_CUSTOM_MSG" ]; then
        echo -e "  IT_CUSTOM_MSG: $IT_CUSTOM_MSG"
    fi
    if [ ! -z "$GZ_SIM_PLUGIN_PATH" ]; then
        echo -e "  GZ_SIM_PLUGIN_PATH: $GZ_SIM_PLUGIN_PATH"
    fi
    if [ ! -z "$LD_LIBRARY_PATH" ]; then
        echo -e "  LD_LIBRARY_PATH: $LD_LIBRARY_PATH"
    fi
}

# Function to build everything
build_plugin() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Advanced LiftDrag Plugin Builder${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    # Check dependencies
    echo -e "${BLUE}Checking dependencies...${NC}"

    if ! command_exists cmake; then
        echo -e "${RED}Error: cmake not found. Please install cmake.${NC}"
        exit 1
    fi

    if ! command_exists make; then
        echo -e "${RED}Error: make not found. Please install make.${NC}"
        exit 1
    fi

    echo -e "${GREEN}✓ Dependencies OK${NC}"
    echo ""

    # Step 1: Build custom messages
    echo -e "${BLUE}Step 1: Building custom messages...${NC}"

    if [ ! -d "$GZ_MSGS_DIR" ]; then
        echo -e "${RED}Error: GZ_Msgs directory not found at: $GZ_MSGS_DIR${NC}"
        echo -e "${YELLOW}Please ensure you're running this from the PX4-Autopilot-FV root directory${NC}"
        exit 1
    fi

    cd "$GZ_MSGS_DIR"

    # Clean and build messages
    if [ -d "build" ]; then
        echo -e "${YELLOW}Cleaning previous build...${NC}"
        rm -rf build
    fi

    echo -e "${BLUE}Creating build directory...${NC}"
    mkdir -p build && cd build

    echo -e "${BLUE}Configuring with CMake...${NC}"
    if ! cmake ..; then
        echo -e "${RED}Error: CMake configuration failed for custom messages${NC}"
        exit 1
    fi

    echo -e "${BLUE}Building custom messages...${NC}"
    if ! make; then
        echo -e "${RED}Error: Building custom messages failed${NC}"
        exit 1
    fi

    echo -e "${GREEN}✓ Custom messages built successfully${NC}"
    echo ""

    # Step 2: Build plugin
    echo -e "${BLUE}Step 2: Building plugin...${NC}"

    cd "$PLUGIN_DIR"

    # Clean and build plugin
    if [ -d "build" ]; then
        echo -e "${YELLOW}Cleaning previous build...${NC}"
        rm -rf build
    fi

    echo -e "${BLUE}Creating build directory...${NC}"
    mkdir -p build && cd build

    echo -e "${BLUE}Configuring with CMake...${NC}"
    if ! cmake ..; then
        echo -e "${RED}Error: CMake configuration failed for plugin${NC}"
        exit 1
    fi

    echo -e "${BLUE}Building plugin...${NC}"
    if ! make; then
        echo -e "${RED}Error: Building plugin failed${NC}"
        exit 1
    fi

    echo -e "${GREEN}✓ Plugin built successfully${NC}"
    echo ""

    # Step 2.5: Build advanced plugin
    echo -e "${BLUE}Step 2.5: Building advanced plugin...${NC}"

    cd "$PLUGIN_ADVANCED_DIR"

    # Clean and build advanced plugin
    if [ -d "build" ]; then
        echo -e "${YELLOW}Cleaning previous advanced plugin build...${NC}"
        rm -rf build
    fi

    echo -e "${BLUE}Creating advanced plugin build directory...${NC}"
    mkdir -p build && cd build

    echo -e "${BLUE}Configuring advanced plugin with CMake...${NC}"
    if ! cmake ..; then
        echo -e "${RED}Error: CMake configuration failed for advanced plugin${NC}"
        exit 1
    fi

    echo -e "${BLUE}Building advanced plugin...${NC}"
    if ! make; then
        echo -e "${RED}Error: Building advanced plugin failed${NC}"
        exit 1
    fi

    echo -e "${GREEN}✓ Advanced plugin built successfully${NC}"
    echo ""

    # Step 3: Setup environment
    echo -e "${BLUE}Step 3: Setting up environment...${NC}"
    setup_environment

    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Build Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${BLUE}Your plugin is ready to use. To run Gazebo:${NC}"
    echo -e "${YELLOW}  gz sim Tools/simulation/gz/models/advanced_plane/model.sdf${NC}"
    echo ""
    echo -e "${BLUE}To make the environment permanent, add to ~/.bashrc:${NC}"
    echo -e "${YELLOW}  echo 'source \$(pwd)/liftdrag_plugin.sh setup' >> ~/.bashrc${NC}"
}

# Function to make setup permanent automatically
make_permanent() {
    echo -e "${BLUE}Making environment variables permanent...${NC}"

    # Check if already in bashrc
    if grep -q "liftdrag_env.sh" ~/.bashrc; then
        echo -e "${YELLOW}Setup is already permanent in ~/.bashrc${NC}"
        return 0
    fi

    # Add to bashrc with absolute path
    echo "source $SCRIPT_DIR/liftdrag_env.sh" >> ~/.bashrc
    echo -e "${GREEN}✓ Added to ~/.bashrc${NC}"
    echo -e "${GREEN}✓ Setup is now permanent!${NC}"
    echo ""
    echo -e "${BLUE}Note: Changes will take effect in new terminals.${NC}"
    echo -e "${BLUE}To apply to current terminal, run: source ~/.bashrc${NC}"
}

# Function to show permanent setup instructions (manual option)
show_permanent_setup() {
    echo -e "${BLUE}To make the environment variables permanent:${NC}"
    echo ""
    echo -e "${YELLOW}Option 1: Automatic (recommended)${NC}"
    echo -e "  The script will automatically add the correct path to ~/.bashrc"
    echo ""
    echo -e "${YELLOW}Option 2: Manual - Add to ~/.bashrc yourself${NC}"
    echo -e "  echo 'source $SCRIPT_DIR/liftdrag_env.sh' >> ~/.bashrc"
    echo ""
    echo -e "${YELLOW}Option 3: Manual - Add environment variables directly to ~/.bashrc${NC}"
    echo -e "  echo 'export IT_CUSTOM_MSG=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Msgs/build/msgs-nsgs_genmsg\"' >> ~/.bashrc"
    echo -e "  echo 'export GZ_DESCRIPTOR_PATH=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Msgs/build/msgs-nsgs_genmsg\"' >> ~/.bashrc"
    echo -e "  echo 'export GZ_SIM_PLUGIN_PATH=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag/build:\$GZ_SIM_PLUGIN_PATH\"' >> ~/.bashrc"
    echo -e "  echo 'export GZ_PLUGIN_PATH=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag/build:\$GZ_PLUGIN_PATH\"' >> ~/.bashrc"
    echo -e "  echo 'export GZ_SIM_PLUGIN_PATH=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag_advanced/build:\$GZ_SIM_PLUGIN_PATH\"' >> ~/.bashrc"
    echo -e "  echo 'export GZ_PLUGIN_PATH=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag_advanced/build:\$GZ_PLUGIN_PATH\"' >> ~/.bashrc"
    echo -e "  echo 'export LD_LIBRARY_PATH=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag/build:\$LD_LIBRARY_PATH\"' >> ~/.bashrc"
    echo -e "  echo 'export LD_LIBRARY_PATH=\"$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag_advanced/build:\$LD_LIBRARY_PATH\"' >> ~/.bashrc"
    echo ""
    echo -e "${BLUE}After adding to ~/.bashrc:${NC}"
    echo -e "  ${YELLOW}source ~/.bashrc${NC}  # Apply to current terminal"
    echo -e "  ${YELLOW}or open a new terminal${NC}  # Changes will be automatic"
}

# Function to create environment setup script
create_env_script() {
    echo -e "${BLUE}Creating environment setup script...${NC}"

    ENV_SCRIPT="$SCRIPT_DIR/liftdrag_env.sh"

    cat > "$ENV_SCRIPT" << EOF
#!/bin/bash
# AutoSoaring LiftDrag Plugin Environment Setup
# Generated by liftdrag_plugin.sh
# This script sets up the environment variables for the LiftDrag plugin

# Get the directory where this script is located
SCRIPT_DIR="\$(cd "\$(dirname "\${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="\$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag"
PLUGIN_ADVANCED_DIR="\$SCRIPT_DIR/Tools/simulation/gz/GZ_Plugins/liftdrag_advanced"
GZ_MSGS_DIR="\$SCRIPT_DIR/Tools/simulation/gz/GZ_Msgs"

# Set custom messages path
MSGS_BUILD_DIR="\$GZ_MSGS_DIR/build/msgs-nsgs_genmsg"
if [ -d "\$MSGS_BUILD_DIR" ]; then
    export IT_CUSTOM_MSG="\$MSGS_BUILD_DIR"
    export GZ_DESCRIPTOR_PATH="\$MSGS_BUILD_DIR"
    export PYTHONPATH="\$MSGS_BUILD_DIR/../python:\$PYTHONPATH"
    echo "✓ Custom messages environment set up"
else
    echo "⚠ Warning: Custom messages not built yet. Run: ./liftdrag_plugin.sh build"
fi

# Set plugin path for regular liftdrag
PLUGIN_BUILD_DIR="\$PLUGIN_DIR/build"
if [ -d "\$PLUGIN_BUILD_DIR" ] && [ -f "\$PLUGIN_BUILD_DIR/libLiftDrag1.so" ]; then
    export GZ_SIM_PLUGIN_PATH="\$PLUGIN_BUILD_DIR:\${GZ_SIM_PLUGIN_PATH:-}"
    export GZ_PLUGIN_PATH="\$PLUGIN_BUILD_DIR:\${GZ_PLUGIN_PATH:-}"
    echo "✓ Regular LiftDrag plugin environment set up"
else
    echo "⚠ Warning: Regular LiftDrag plugin not built yet. Run: ./liftdrag_plugin.sh build"
fi

# Set plugin path for advanced liftdrag
PLUGIN_ADVANCED_BUILD_DIR="\$PLUGIN_ADVANCED_DIR/build"
if [ -d "\$PLUGIN_ADVANCED_BUILD_DIR" ] && [ -f "\$PLUGIN_ADVANCED_BUILD_DIR/libLiftDragAdvanced1.so" ]; then
    export GZ_SIM_PLUGIN_PATH="\$PLUGIN_ADVANCED_BUILD_DIR:\${GZ_SIM_PLUGIN_PATH:-}"
    export GZ_PLUGIN_PATH="\$PLUGIN_ADVANCED_BUILD_DIR:\${GZ_PLUGIN_PATH:-}"
    echo "✓ Advanced LiftDrag plugin environment set up"
else
    echo "⚠ Warning: Advanced LiftDrag plugin not built yet. Run: ./liftdrag_plugin.sh build"
fi

# Also set LD_LIBRARY_PATH as backup for both plugins
if [ -d "\$PLUGIN_BUILD_DIR" ] && [ -f "\$PLUGIN_BUILD_DIR/libLiftDrag1.so" ]; then
    export LD_LIBRARY_PATH="\$PLUGIN_BUILD_DIR:\${LD_LIBRARY_PATH:-}"
fi
if [ -d "\$PLUGIN_ADVANCED_BUILD_DIR" ] && [ -f "\$PLUGIN_ADVANCED_BUILD_DIR/libLiftDragAdvanced1.so" ]; then
    export LD_LIBRARY_PATH="\$PLUGIN_ADVANCED_BUILD_DIR:\${LD_LIBRARY_PATH:-}"
fi

echo "✓ LiftDrag plugin environment setup complete!"
echo "✓ You can now run Gazebo with your plugin"
EOF

    chmod +x "$ENV_SCRIPT"
    echo -e "${GREEN}✓ Environment setup script created: $ENV_SCRIPT${NC}"
    echo ""
    echo -e "${BLUE}To use this script:${NC}"
    echo -e "${YELLOW}  source $ENV_SCRIPT${NC}"
    echo ""
    echo -e "${BLUE}To make it permanent, add to your ~/.bashrc:${NC}"
    echo -e "${YELLOW}  echo 'source $ENV_SCRIPT' >> ~/.bashrc${NC}"
    echo ""
    echo -e "${BLUE}Or run it manually each time you need the plugin:${NC}"
    echo -e "${YELLOW}  source $ENV_SCRIPT${NC}"
}

# Function to install (build + make permanent)
install_plugin() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Installing LiftDrag Plugin${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    # Build everything
    build_plugin

    # Create environment script
    create_env_script

    # Ask user if they want to make it permanent
    echo ""
    echo -e "${BLUE}Do you want to make the environment variables permanent? (y/n)${NC}"
    read -p "> " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        make_permanent
    else
        echo -e "${YELLOW}Environment variables are set for this session only.${NC}"
        echo -e "${BLUE}To make them permanent later, run:${NC}"
        echo -e "${YELLOW}  ./liftdrag_plugin.sh permanent${NC}"
    fi

    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Installation Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${BLUE}Your plugin is now built and ready to use.${NC}"
    echo -e "${BLUE}Follow the permanent setup instructions above to make it permanent.${NC}"
    echo ""
    echo -e "${BLUE}To run Gazebo:${NC}"
    echo -e "${YELLOW}  gz sim Tools/simulation/gz/models/advanced_plane/model.sdf${NC}"
}

# Function to install automatically (build + make permanent)
install_auto() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Auto-Installing LiftDrag Plugin${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    # Build everything
    build_plugin

    # Create environment script
    create_env_script

    # Make permanent automatically
    make_permanent

    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Auto-Installation Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${BLUE}Your plugin is now built and permanently installed.${NC}"
    echo -e "${BLUE}Every new terminal will automatically have the environment set up.${NC}"
    echo ""
    echo -e "${BLUE}To run Gazebo:${NC}"
    echo -e "${YELLOW}  gz sim Tools/simulation/gz/models/advanced_plane/model.sdf${NC}"
}

# Main script logic
case "${1:-build}" in
    "build")
        build_plugin
        ;;
    "setup")
        setup_environment
        ;;
    "install")
        install_plugin
        ;;
    "auto")
        install_auto
        ;;
    "env")
        create_env_script
        ;;
    "permanent")
        show_permanent_setup
        ;;
    "help"|"-h"|"--help")
        show_usage
        ;;
    *)
        echo -e "${RED}Error: Unknown option '$1'${NC}"
        echo ""
        show_usage
        exit 1
        ;;
esac
