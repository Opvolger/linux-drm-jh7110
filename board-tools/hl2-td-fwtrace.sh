# Usage (on the board): [DEMO=new_demo] hl2-td-fwtrace.sh <secs after demo start> <trace secs>
# Runs hl2-td.sh and captures the PowerVR firmware trace (Kick TA/3D, UFO checks) into /tmp/fwtrace.txt.
# Parse with: python3 board-tools/fwtrace-parse.py fwtrace.txt v   (firmware ticks: ~0.667 us, 1.5 MHz)
L=~/games/hl2-source-togl/hl2/console.log; off=$(stat -c %s $L)
D=/sys/kernel/debug/dri/18000000.gpu/pvr_fw
DEMO=${DEMO:-new_demo} bash ~/hl2-td.sh "${EXTRA:-}" > /tmp/td-trace-result.txt 2>&1 &
until tail -c +$off $L | grep -aq "Redownloading all lightmaps"; do sleep 0.5; done
sleep $1; sudo sh -c "echo 0x2 > $D/trace_mask"; sleep $2; sudo sh -c "echo 0 > $D/trace_mask"
sudo cat $D/trace_0 > /tmp/fwtrace.txt
wait; tail -1 /tmp/td-trace-result.txt
