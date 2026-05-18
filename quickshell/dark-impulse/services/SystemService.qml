// ╔══════════════════════════════════════════════════════════╗
// ║  SystemService.qml — Stats del sistema OPTIMIZADO       ║
// ║  Un solo proceso bash para CPU+RAM+GPU+temps            ║
// ║  Intervalo adaptativo: 3s normal, 1.5s en dashboard     ║
// ╚══════════════════════════════════════════════════════════╝
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int    cpuUsage:  0
    property int    cpuTemp:   0
    property int    ramUsage:  0
    property int    gpuUsage:  0
    property int    gpuTemp:   0
    property string gpuVendor: "unknown"

    // Modo rápido: lo activa el Dashboard cuando está visible
    property bool fastMode: false
    onFastModeChanged: timer.restart()

    Timer {
        id: timer
        interval: root.fastMode ? 1500 : 3000
        running:  true
        repeat:   true
        triggeredOnStart: true
        onTriggered: statsProc.running = true
    }

    // Un solo proceso que recopila todo de una vez
    Process {
        id: statsProc
        command: ["bash", "-c", """
            # ── CPU delta (rápido, sin sleep) ──
            read -r l1 < /proc/stat
            read -r l2 < /proc/stat   # segunda lectura inmediata para delta mínimo
            set -- $l1; t1=$(($2+$3+$4+$5+$6+$7+$8)); i1=$5
            set -- $l2; t2=$(($2+$3+$4+$5+$6+$7+$8)); i2=$5
            dt=$((t2-t1)); di=$((i2-i1))
            [ $dt -gt 0 ] && cpu=$(( (dt-di)*100/dt )) || cpu=0

            # ── RAM ──
            ram=$(free | awk '/Mem:/{printf "%.0f",$3/$2*100}')

            # ── CPU temp ──
            ct=0
            for f in /sys/class/thermal/thermal_zone*/temp; do
                v=$(cat "$f" 2>/dev/null)
                [ "${v:-0}" -gt 20000 ] && ct=$((v/1000)) && break
            done

            # ── GPU AMD ──
            gu=0; gt=0; gv=unknown
            for d in /sys/class/hwmon/hwmon*/; do
                [ "$(cat ${d}name 2>/dev/null)" = "amdgpu" ] || continue
                gv=amd
                t=$(cat "${d}temp1_input" 2>/dev/null); [ -n "$t" ] && gt=$((t/1000))
                for bp in /sys/class/drm/card*/device/gpu_busy_percent; do
                    [ -f "$bp" ] && gu=$(cat "$bp") && break
                done
                break
            done

            # ── GPU Nvidia fallback ──
            if [ "$gv" = "unknown" ] && command -v nvidia-smi &>/dev/null; then
                gv=nvidia
                read gu gt <<< $(nvidia-smi \
                    --query-gpu=utilization.gpu,temperature.gpu \
                    --format=csv,noheader,nounits 2>/dev/null | head -1 | tr ',' ' ')
            fi

            printf '%d %d %d %d %d %s\n' \
                "${cpu:-0}" "${ct:-0}" "${ram:-0}" \
                "${gu:-0}" "${gt:-0}" "${gv:-unknown}"
        """]
        stdout: StdioCollector {
            onStreamFinished: {
                var p = text.trim().split(" ")
                if (p.length < 6) return
                root.cpuUsage  = parseInt(p[0]) || 0
                root.cpuTemp   = parseInt(p[1]) || 0
                root.ramUsage  = parseInt(p[2]) || 0
                root.gpuUsage  = parseInt(p[3]) || 0
                root.gpuTemp   = parseInt(p[4]) || 0
                root.gpuVendor = p[5] || "unknown"
            }
        }
    }
}
