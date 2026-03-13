uint64 timestamp          # time since system start (microseconds)

bool glide_mode_enabled       # True: throttle=0, follow mission waypoints (glide)
bool thermal_mode_enabled     # True: throttle=0, loiter at thermal center or current position

float32 loiter_radius_m       # Loiter radius [m]; 0 = use NAV_LOITER_RAD default
float32 loiter_lat            # Thermal center latitude [deg]; 0 = use current position
float32 loiter_lon            # Thermal center longitude [deg]; 0 = use current position
