#!/bin/bash

# Script to launch 2 PX4 SITL instances - EACH IN ITS OWN WINDOW
# Based on run_instances_multiple.sh but only for 2 UAVs

echo "═══════════════════════════════════════════════════════"
echo "  🚀 Launching 2 PX4 SITL Instances (Separate Windows)"
echo "═══════════════════════════════════════════════════════"
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PX4_DIR="$SCRIPT_DIR"

# Check if we're in PX4 directory
if [ ! -f "$PX4_DIR/build/px4_sitl_default/bin/px4" ]; then
    echo "❌ Error: PX4 build not found!"
    echo "   Please run this script from PX4-Autopilot directory"
    echo "   Current directory: $PX4_DIR"
    exit 1
fi

# Configuration
MODEL="gz_advanced_plane"
AUTOSTART="4008"

echo "📋 Configuration:"
echo "   PX4 Directory: $PX4_DIR"
echo "   Model: $MODEL"
echo "   Autostart: $AUTOSTART"
echo ""

# Function to start a single PX4 instance in its own window
start_px4_in_window() {
    local instance=$1
    local pos_x=$2
    local pos_y=$3
    local pos_z=$4

    # PX4 MAVLink UDP ports are typically 14540 + instance (instance 0 => 14540).
    # Our autosoaring detection/MAVSDK setup uses UAV_ID 1=>14540 and UAV_ID 2=>14541,
    # so we launch PX4 instances 0 and 1 and label them UAV 1 and 2.
    local px4_port=$((14540 + instance))
    local uav_id=$((instance + 1))
    local mavsdk_port=$((50050 + uav_id))

    echo "🚁 Launching UAV $uav_id in new window..."
    echo "   Position: ($pos_x, $pos_y, $pos_z)"
    echo "   PX4 UDP Port: $px4_port"
    echo "   MAVSDK Port: $mavsdk_port"

    # Launch in new gnome-terminal window
    gnome-terminal --title="PX4 SITL - UAV $uav_id (Port: $px4_port)" -- bash -c "
        cd $PX4_DIR
        echo '═══════════════════════════════════════════════════════'
        echo '  🚁 PX4 SITL - UAV $uav_id'
        echo '═══════════════════════════════════════════════════════'
        echo ''
        echo '📋 Configuration:'
        echo '   UAV ID: $uav_id'
        echo '   PX4 Instance: $instance'
        echo '   PX4 UDP Port: $px4_port'
        echo '   MAVSDK Port: $mavsdk_port'
        echo '   Position: ($pos_x, $pos_y, $pos_z)'
        echo '   Model: $MODEL'
        echo ''
        echo '🚀 Starting PX4...'
        echo ''

        PX4_SYS_AUTOSTART=$AUTOSTART \
        PX4_GZ_MODEL_POSE='$pos_x,$pos_y,$pos_z' \
        PX4_SIM_MODEL=$MODEL \
        ./build/px4_sitl_default/bin/px4 -i $instance

        echo ''
        echo '❌ PX4 UAV $uav_id stopped'
        echo 'Press Enter to close this window...'
        read
    " &

    echo "   ✅ Window opened"
    echo ""
}

echo "🚀 Opening 2 terminal windows..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Start 2 PX4 instances, each in its own window with 3 second delay
start_px4_in_window 0 0 0 0
sleep 3

start_px4_in_window 1 0 5 0
sleep 3

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ All 2 PX4 instances launched in separate windows!"
echo ""
echo "📊 Instance Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  UAV   PX4 Port   MAVSDK Port   Position      Window"
echo "  ───   ────────   ───────────   ──────────   ────────"
echo "  1     14540      50051         (0, 0, 0)    Terminal 1"
echo "  2     14541      50052         (0, 5, 0)    Terminal 2"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 Next Steps:"
echo "   1. Wait for all UAVs to initialize (~15 seconds)"
echo "   2. Start Gazebo (optional): gz sim -v4 -r <world.sdf>"
echo "   3. Start your control system/MAVSDK scripts"
echo "   4. Run: /home/radhouene/autosoaring_multi/launch_2_uavs_test.sh"
echo ""
echo "🛑 To stop all instances:"
echo "   - Close each terminal window, OR"
echo "   - Run: pkill -9 px4"
echo ""
echo "═══════════════════════════════════════════════════════"
echo "  ✅ System Ready! Check the 2 terminal windows        "
echo "═══════════════════════════════════════════════════════"
