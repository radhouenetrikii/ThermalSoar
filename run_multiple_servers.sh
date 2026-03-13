#!/bin/bash

# Define the MAVSDK server path
MAVSDK_SERVER_PATH="/home/radhouene/.local/lib/python3.10/site-packages/mavsdk/bin/mavsdk_server"

# Define starting MAVSDK and MAVLink ports
START_SDK_PORT=50051
START_MAVLINK_PORT=14541

# Start Terminator
terminator --geometry=1200x800 &

# Wait for Terminator to open
sleep 2  

# Split window into a 2x2 grid
xdotool search --sync --onlyvisible --class terminator windowactivate
sleep 1
xdotool key ctrl+shift+o  # First vertical split (left & right)
sleep 1
xdotool key ctrl+shift+Tab  # Move back to the first (left) pane
sleep 1
xdotool key ctrl+shift+e  # Split left pane horizontally
sleep 1
xdotool key ctrl+Tab  # Move to the right pane
sleep 1
xdotool key ctrl+shift+e  # Split right pane horizontally
sleep 1

# Start MAVSDK servers in each pane
for i in {0..3}; do
    SDK_PORT=$((START_SDK_PORT + i))
    MAVLINK_PORT=$((START_MAVLINK_PORT + i))

    xdotool type --delay 1 "$MAVSDK_SERVER_PATH -p $SDK_PORT udp://:$MAVLINK_PORT"
    xdotool key Return
    sleep 1

    # Move to the next pane
    if [ "$i" -lt 3 ]; then
        xdotool key ctrl+shift+Tab
        sleep 1
    fi
done

echo "All MAVSDK servers started in a 2x2 Terminator layout."
