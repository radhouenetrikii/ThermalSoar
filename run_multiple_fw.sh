#!/bin/bash

# Run all Python scripts in separate background processes
/bin/python3 /home/radhouene/Documents/servers/server.py &
sleep 5
/bin/python3 /home/radhouene/Documents/servers/server2.py &
sleep 5
/bin/python3 /home/radhouene/Documents/servers/server3.py &
sleep 5
/bin/python3 /home/radhouene/Documents/servers/server4.py &
sleep 5
/bin/python3 /home/radhouene/Documents/servers/server5.py &
sleep 5
# Wait for all background processes to complete
wait
