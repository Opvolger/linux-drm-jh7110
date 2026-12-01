# Usage (on the board): [DEMO=new_demo] hl2-td.sh "<extra env>" [hl2 args]  -> one full timedemo (default demo "bench"), prints the result line
export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
EXTRA="$1"; shift; ARGS="${*:--w 1280 -h 720}"
systemctl --user stop hl2 2>/dev/null; sleep 2
systemd-run --user --unit=hl2 --collect -p WorkingDirectory=$HOME/games/hl2-source-togl -E WAYLAND_DISPLAY=wayland-0 -E XDG_RUNTIME_DIR=/run/user/1000 sh -c ". /opt/mesa-jh7110/env.sh; export SDL_VIDEODRIVER=wayland $EXTRA; exec ./hl2_launcher -game hl2 -fullscreen $ARGS -novid -condebug +timedemoquit ${DEMO:-bench} > \$HOME/hl2-td.log 2>&1" >/dev/null
start=$(date +%s); while systemctl --user is-active -q hl2; do sleep 5; [ $(( $(date +%s) - start )) -gt 700 ] && { systemctl --user stop hl2; echo TIMEOUT; break; }; done
grep -a 'frames .* seconds' ~/games/hl2-source-togl/hl2/console.log | tail -1
