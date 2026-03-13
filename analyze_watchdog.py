import numpy as np
from pyulog import ULog

ulg_path = '/home/radhouene/Documents/PX4-Autopilot-FV_test/build/px4_sitl_default/rootfs/log/2026-03-03/23_19_22.ulg'
ulog = ULog(ulg_path)

data = {d.name: d for d in ulog.data_list}
auto_ctrl = data['autosoaring_control'].data
status = data['vehicle_status'].data

t_auto = auto_ctrl['timestamp'] / 1e6
thermal_flag = auto_ctrl['thermal_mode_enabled']

t_status = status['timestamp'] / 1e6
nav_state = status['nav_state']

print("--- Analysis of Watchdog Timing ---")

# Find when the companion computer STOPPED sending thermal_mode_enabled=True
# Or when the messages just stopped arriving altogether
last_active_time = None
for i in range(len(t_auto)):
    if thermal_flag[i] == 1:
        last_active_time = t_auto[i]

if last_active_time is None:
    print("No thermal_mode_enabled=1 found in this log.")
else:
    print(f"Last autosoaring message received at t = {last_active_time:.3f} s")
    
    # Find when nav_state switched from 18 (AUTO_LOITER) to 3 (AUTO_MISSION) AFTER this time
    switch_time = None
    for i in range(len(t_status)):
        if t_status[i] > last_active_time:
            # If we were in mode 18 and switch to something else
            if nav_state[i] != 18:
                switch_time = t_status[i]
                print(f"PX4 switched mode (nav_state={nav_state[i]}) at t = {switch_time:.3f} s")
                break
                
    if switch_time:
        print(f"\n=> Watchdog Reaction Time: {switch_time - last_active_time:.3f} seconds!")
