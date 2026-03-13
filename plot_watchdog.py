import matplotlib.pyplot as plt
from pyulog import ULog
import numpy as np

ulg_path = '/home/radhouene/Documents/PX4-Autopilot-FV_test/build/px4_sitl_default/rootfs/log/2026-03-03/23_19_22.ulg'
ulog = ULog(ulg_path)

data = {d.name: d for d in ulog.data_list}
auto_ctrl = data['autosoaring_control'].data
att_sp = data['vehicle_attitude_setpoint'].data

t_auto = auto_ctrl['timestamp'] / 1e6
last_active_time = t_auto[-1]

t_att = att_sp['timestamp'] / 1e6
throttle = att_sp['thrust_body[0]']

# Plotting the Failsafe for the paper
plt.figure(figsize=(10, 6))

# Plot throttle
plt.plot(t_att, throttle, label='Throttle Setpoint', color='blue', linewidth=2)

# Draw vertical line for signal loss
plt.axvline(x=last_active_time, color='red', linestyle='--', linewidth=2, label='Companion Computer Link Lost')

# Draw vertical line for throttle restore
switch_time = None
for i in range(len(t_att)):
    if t_att[i] > last_active_time and throttle[i] > 0.01:
        switch_time = t_att[i]
        break

if switch_time:
    plt.axvline(x=switch_time, color='green', linestyle='--', linewidth=2, label=f'Watchdog Triggered ($\Delta t = {switch_time - last_active_time:.3f} s$)')

# Add shading
plt.axvspan(t_att[0], switch_time, color='yellow', alpha=0.2, label='Gliding Mode (0% Throttle)')
plt.axvspan(switch_time, t_att[-1], color='gray', alpha=0.2, label='Powered Mission (Auto-Recovery)')

plt.xlabel("Time (seconds)", fontsize=12)
plt.ylabel("Throttle Setpoint", fontsize=12)
plt.title("Inboard Staleness Watchdog Failure Injection Recovery", fontsize=14)

# Zoom in on the event (5 seconds before signal loss, 5 seconds after recovery)
plt.xlim([last_active_time - 5, switch_time + 5])
plt.ylim([-0.05, 1.05])
plt.grid(True, linestyle=':', alpha=0.7)
plt.legend(loc='upper left')

plt.tight_output = plt.savefig('/home/radhouene/Documents/PX4-Autopilot-FV_test/watchdog_plot.png', dpi=300, bbox_inches='tight')
print("Plot saved to /home/radhouene/Documents/PX4-Autopilot-FV_test/watchdog_plot.png")
