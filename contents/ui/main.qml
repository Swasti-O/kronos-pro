import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    readonly property var cfg: Plasmoid.configuration
    readonly property color sysAccent: Kirigami.Theme.highlightColor
    readonly property color effHourColor: cfg.syncPlasmaAccent ? sysAccent : cfg.hourColor
    readonly property color effBorderColor: cfg.syncPlasmaAccent ? Qt.rgba(sysAccent.r, sysAccent.g, sysAccent.b, 0.65) : cfg.capsuleBorderColor
    readonly property string effCpuColor: cfg.syncPlasmaAccent ? sysAccent.toString() : cfg.cpuRingColor
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    fullRepresentation: Item {
        id: stage
        implicitWidth: 420; implicitHeight: 420
        Layout.minimumWidth: 120; Layout.minimumHeight: 120
        readonly property real uScale: Math.max(0.25, Math.min(stage.width / 420.0, stage.height / 420.0))

        property date now: new Date()
        property real animPhase: 0.0
        property bool swMode: false
        property bool swRunning: false
        property real swElapsedMs: 0
        property double swLastTick: 0

        property bool pomoMode: false
        property bool pomoRunning: false
        property bool pomoDone: false
        property string hoveredSensorText: ""
        property color hoveredSensorColor: "#ffffff"
        property real hoverX: 0
        property real hoverY: 0
        property real pomoRemMs: (root.cfg.pomodoroMinutes || 25) * 60000
        property double pomoLastTick: 0

        Sensors.Sensor { id: cpuSensor; sensorId: "cpu/all/usage"; enabled: root.visible && root.cfg.showCpuRing }
        Sensors.Sensor { id: ramSensor; sensorId: "memory/physical/usedPercent"; enabled: root.visible && root.cfg.showRamRing }
        Sensors.Sensor { id: gpuSensor; sensorId: "gpu/all/usage"; enabled: root.visible && root.cfg.showGpuRing }
        Sensors.Sensor { id: tempSensor; sensorId: "cpu/all/averageTemperature"; enabled: root.visible && root.cfg.showTempRing }
        Sensors.Sensor { id: netDlSensor; sensorId: "network/all/download"; enabled: root.visible && root.cfg.showNetRing }
        Sensors.Sensor { id: netUlSensor; sensorId: "network/all/upload"; enabled: root.visible && root.cfg.showNetRing }
        Sensors.Sensor { id: diskReadSensor; sensorId: "disk/all/read"; enabled: root.visible && root.cfg.showDiskRing }
        Sensors.Sensor { id: diskWriteSensor; sensorId: "disk/all/write"; enabled: root.visible && root.cfg.showDiskRing }
        Plasma5Support.DataSource { id: pmSource; engine: "powermanagement"; connectedSources: root.visible && root.cfg.showBatRing ? ["Battery"] : [] }

        readonly property real cpuFrac: Math.min(1.0, Math.max(0.0, (cpuSensor.value || 0) / 100.0))
        readonly property real ramFrac: Math.min(1.0, Math.max(0.0, (ramSensor.value || 0) / 100.0))
        readonly property real gpuFrac: Math.min(1.0, Math.max(0.0, (gpuSensor.value || 0) / 100.0))
        readonly property real tempVal: tempSensor.value || 0
        readonly property real tempFrac: Math.min(1.0, Math.max(0.0, tempVal / 100.0))
        readonly property real netBytes: (netDlSensor.value || 0) + (netUlSensor.value || 0)
        readonly property real netFrac: Math.min(1.0, Math.max(0.0, netBytes / (25 * 1024 * 1024)))
        readonly property real diskBytes: (diskReadSensor.value || 0) + (diskWriteSensor.value || 0)
        readonly property real diskFrac: Math.min(1.0, Math.max(0.0, diskBytes / (100 * 1024 * 1024)))
        readonly property bool hasBat: pmSource.data["Battery"] && pmSource.data["Battery"]["Has Battery"] === true
        readonly property bool batDischarging: hasBat && pmSource.data["Battery"]["State"] === "Discharging"
        readonly property real batFrac: hasBat ? Math.min(1.0, Math.max(0.0, (pmSource.data["Battery"]["Percent"] || 0) / 100.0)) : 0.0

        function fmtBytes(b) {
            if (b >= 1048576) return (b / 1048576).toFixed(1) + " MB/s"
            return Math.round(b / 1024) + " KB/s"
        }

        function adjustPomoMs(deltaMs) {
            if (!stage.pomoMode) return
            stage.pomoDone = false
            stage.pomoRemMs = Math.max(1000, Math.min(86399000, stage.pomoRemMs + deltaMs))
            ringCanvas.requestPaint()
        }
        function worldTimeStr(d) {
            var utcMs = d.getTime() + (d.getTimezoneOffset() * 60000)
            var wd = new Date(utcMs + (root.cfg.worldTzOffsetMin || 0) * 60000)
            var h = wd.getHours(); var m = wd.getMinutes()
            return (root.cfg.worldTzLabel || "UTC") + "  " + (h < 10 ? "0" + h : "" + h) + ":" + (m < 10 ? "0" + m : "" + m)
        }

        readonly property int dispMin: pomoMode ? (Math.floor(pomoRemMs / 60000) % 60) : (swMode ? (Math.floor(swElapsedMs / 60000) % 60) : now.getMinutes())
        readonly property int dispSec: pomoMode ? (Math.floor(pomoRemMs / 1000) % 60) : (swMode ? (Math.floor(swElapsedMs / 1000) % 60) : now.getSeconds())
        readonly property real secFrac: pomoMode ? ((pomoRemMs % 60000) / 60000.0) : (swMode ? ((swElapsedMs % 60000) / 60000.0) : ((now.getSeconds() + now.getMilliseconds() / 1000.0) / 60.0))
        readonly property real hrFrac: {
            var h24 = now.getHours() + now.getMinutes() / 60.0
            if (pomoMode) return Math.min(1.0, (pomoRemMs / 3600000.0) / 24.0)
            if (swMode) return ((swElapsedMs / 3600000.0) % 24) / 24.0
            return root.cfg.use24h ? (h24 / 24.0) : ((h24 % 12.0) / 12.0)
        }
        readonly property real minFrac: pomoMode ? ((pomoRemMs % 3600000) / 3600000.0) : (swMode ? ((swElapsedMs % 3600000) / 3600000.0) : ((now.getMinutes() + secFrac) / 60.0))
        readonly property bool hasAura: (root.cfg.auraStyle || "none") !== "none"
        readonly property bool fastTick: (root.cfg.smoothSweep && root.cfg.showSeconds) || stage.swRunning || stage.pomoRunning || hasAura

        Timer {
            interval: stage.fastTick ? (root.cfg.liteMode ? 66 : 33) : 250
            running: root.visible; repeat: true; triggeredOnStart: true
            onTriggered: {
                var t = Date.now()
                if (stage.swRunning) stage.swElapsedMs += (t - stage.swLastTick)
                stage.swLastTick = t
                if (stage.pomoRunning) {
                    stage.pomoRemMs = Math.max(0, stage.pomoRemMs - (t - stage.pomoLastTick))
                    if (stage.pomoRemMs === 0) { stage.pomoRunning = false; stage.pomoDone = true }
                }
                stage.pomoLastTick = t; stage.now = new Date()
                stage.animPhase = (t % 60000) / 1000.0
                if (stage.hasAura) auraCanvas.requestPaint()
                ringCanvas.requestPaint()
            }
        }
        QQC2.Popup {
            id: calPopup
            property int viewYear: stage.now.getFullYear()
            property int viewMonth: stage.now.getMonth()
            onOpened: { viewYear = stage.now.getFullYear(); viewMonth = stage.now.getMonth() }
            width: Math.round(310 * stage.uScale); height: width
            x: dial.x + dial.cx - width * 0.5; y: dial.y + dial.cy - height * 0.5
            padding: 0; modal: false; closePolicy: QQC2.Popup.CloseOnEscape | QQC2.Popup.CloseOnPressOutside
            enter: Transition { NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 160 } NumberAnimation { property: "scale"; from: 0.88; to: 1.0; duration: 180; easing.type: Easing.OutBack } }
            exit: Transition { NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 120 } }
            background: Rectangle {
                radius: width * 0.5; color: Qt.rgba(0.06, 0.07, 0.09, 0.96)
                border.color: root.effHourColor; border.width: Math.max(1.5, 1.8 * stage.uScale)
                Rectangle {
                    anchors.fill: parent; anchors.margins: Math.max(4, 6 * stage.uScale); radius: width * 0.5
                    color: "transparent"; border.color: root.effBorderColor; border.width: 1; opacity: 0.55
                }
            }
            contentItem: Item {
                MouseArea {
                    anchors.fill: parent; acceptedButtons: Qt.NoButton
                    onWheel: (w) => {
                        var dir = w.angleDelta.y > 0 ? -1 : 1
                        if (w.modifiers & Qt.ShiftModifier) { calPopup.viewYear += dir }
                        else {
                            calPopup.viewMonth += dir
                            if (calPopup.viewMonth < 0) { calPopup.viewMonth = 11; calPopup.viewYear-- }
                            else if (calPopup.viewMonth > 11) { calPopup.viewMonth = 0; calPopup.viewYear++ }
                        }
                    }
                }
                Column {
                    anchors.centerIn: parent; width: parent.width * 0.68; spacing: 6 * stage.uScale
                    RowLayout {
                        width: parent.width
                        Text {
                            text: "‹"; color: root.effHourColor; font.pixelSize: Math.round(18 * stage.uScale); font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: { if (calPopup.viewMonth === 0) { calPopup.viewMonth = 11; calPopup.viewYear-- } else calPopup.viewMonth-- } }
                        }
                        Text {
                            Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                            text: Qt.formatDate(new Date(calPopup.viewYear, calPopup.viewMonth, 1), "MMM yyyy").toUpperCase()
                            color: "#ffffff"; font.family: root.cfg.dateFont; font.pixelSize: Math.round(12 * stage.uScale * (root.cfg.dateSize || 1.0)); font.bold: true; font.letterSpacing: 1.8 * stage.uScale
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { calPopup.viewYear = stage.now.getFullYear(); calPopup.viewMonth = stage.now.getMonth() } onWheel: (w) => { calPopup.viewYear += (w.angleDelta.y > 0 ? -1 : 1) } }
                        }
                        Text {
                            text: "›"; color: root.effHourColor; font.pixelSize: Math.round(18 * stage.uScale); font.bold: true
                            MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: { if (calPopup.viewMonth === 11) { calPopup.viewMonth = 0; calPopup.viewYear++ } else calPopup.viewMonth++ } }
                        }
                    }
                    Grid {
                        columns: 7; width: parent.width; rowSpacing: 3 * stage.uScale
                        readonly property real cellW: width / 7
                        Repeater {
                            model: ["S", "M", "T", "W", "T", "F", "S"]
                            Text { width: parent.cellW; horizontalAlignment: Text.AlignHCenter; text: modelData; color: root.effHourColor; opacity: 0.85; font.family: root.cfg.ringFont; font.pixelSize: Math.round(9 * stage.uScale); font.bold: true }
                        }
                        Repeater {
                            model: 42
                            Item {
                                width: parent.cellW; height: Math.round(20 * stage.uScale * (root.cfg.dateSize || 1.0))
                                readonly property int firstDow: new Date(calPopup.viewYear, calPopup.viewMonth, 1).getDay()
                                readonly property int daysInMonth: new Date(calPopup.viewYear, calPopup.viewMonth + 1, 0).getDate()
                                readonly property int dayNum: index - firstDow + 1
                                readonly property bool valid: dayNum >= 1 && dayNum <= daysInMonth
                                readonly property bool isToday: valid && calPopup.viewYear === stage.now.getFullYear() && calPopup.viewMonth === stage.now.getMonth() && dayNum === stage.now.getDate()
                                Rectangle {
                                    visible: parent.isToday; anchors.centerIn: parent; width: Math.round(19 * stage.uScale); height: width; radius: width * 0.5
                                    color: root.effHourColor
                                }
                                Text {
                                    visible: parent.valid; anchors.centerIn: parent; text: parent.dayNum
                                    color: parent.isToday ? "#0e0f12" : "#e4e4e7"; font.family: root.cfg.ringFont
                                    font.pixelSize: Math.round(10 * stage.uScale * (root.cfg.dateSize || 1.0)); font.weight: parent.isToday ? Font.Black : Font.Medium
                                }
                            }
                        }
                    }
                }
            }
        }
        Item {
            id: dial; width: 420 * stage.uScale; height: 420 * stage.uScale
            readonly property string pos: root.cfg.position || "bottom-left"
            readonly property real pad: (root.cfg.edgeMargin || 0) * stage.uScale
            x: pos.indexOf("left") !== -1 ? pad : (pos.indexOf("right") !== -1 ? Math.max(0, stage.width - width - pad) : (stage.width - width) * 0.5)
            y: pos.indexOf("top") !== -1 ? pad : (pos.indexOf("bottom") !== -1 ? Math.max(0, stage.height - height - pad) : (stage.height - height) * 0.5)
            readonly property real baseCx: width * 0.56; readonly property real baseCy: height * 0.48
            readonly property real cx: baseCx + (root.cfg.ringOffsetX || 0) * stage.uScale
            readonly property real cy: baseCy + (root.cfg.ringOffsetY || 0) * stage.uScale
            readonly property real scx: baseCx + (root.cfg.sysOffsetX || 0) * stage.uScale
            readonly property real scy: baseCy + (root.cfg.sysOffsetY || 0) * stage.uScale
            readonly property real minR: width * root.cfg.ringDiameter
            readonly property real hrR: Math.max(48 * stage.uScale, minR - root.cfg.ringGap * stage.uScale)
            readonly property real secR: minR + root.cfg.ringGap * stage.uScale
            readonly property real sysR: width * (root.cfg.sysDiameter || 0.40)
            readonly property real focusAngle: root.cfg.focusAngleDeg * Math.PI / 180.0
            readonly property real effArcDeg: root.cfg.arcSweepDeg === 0 ? 234 : root.cfg.arcSweepDeg
            readonly property real halfArc: (effArcDeg * 0.5) * Math.PI / 180.0
            readonly property real sysEffArcDeg: (root.cfg.sysArcSweepDeg || 0) === 0 ? 234 : root.cfg.sysArcSweepDeg
            readonly property real sysHalfArc: (sysEffArcDeg * 0.5) * Math.PI / 180.0

            MouseArea {
                anchors.fill: parent; hoverEnabled: true
                cursorShape: stage.hoveredSensorText !== "" ? Qt.WhatsThisCursor : (root.cfg.clickAction === "none" ? Qt.ArrowCursor : Qt.PointingHandCursor)
                onExited: stage.hoveredSensorText = ""
                onPositionChanged: (m) => {
                    stage.hoverX = m.x; stage.hoverY = m.y
                    var dx = m.x - dial.scx; var dy = m.y - dial.scy
                    var dist = Math.hypot(dx, dy); var s = stage.uScale
                    var outerR = dial.sysR
                    var step = root.cfg.sysRingGap * s; var hitTol = Math.max(8 * s, step * 0.48)
                    var startA = dial.focusAngle - dial.sysHalfArc * 0.85; var span = dial.sysHalfArc * 1.7
                    var mAng = Math.atan2(dy, dx)
                    var relA = Math.atan2(Math.sin(mAng - startA), Math.cos(mAng - startA))
                    if (relA < 0) relA += Math.PI * 2
                    var rings = []
                    if (root.cfg.showCpuRing) { outerR += step; rings.push({ r: outerR, f: stage.cpuFrac, c: root.effCpuColor, t: "CPU USAGE  ·  " + Math.round(stage.cpuFrac * 100) + "%" }) }
                    if (root.cfg.showRamRing) { outerR += step; rings.push({ r: outerR, f: stage.ramFrac, c: root.cfg.ramRingColor, t: "RAM MEMORY  ·  " + Math.round(stage.ramFrac * 100) + "%" }) }
                    if (root.cfg.showBatRing && stage.hasBat) { outerR += step; rings.push({ r: outerR, f: stage.batFrac, c: root.cfg.batRingColor, t: "BATTERY  ·  " + Math.round(stage.batFrac * 100) + "%" }) }
                    if (root.cfg.showGpuRing) { outerR += step; rings.push({ r: outerR, f: stage.gpuFrac, c: root.cfg.gpuRingColor, t: "GPU USAGE  ·  " + Math.round(stage.gpuFrac * 100) + "%" }) }
                    if (root.cfg.showTempRing) { outerR += step; rings.push({ r: outerR, f: stage.tempFrac, c: root.cfg.tempRingColor, t: "CPU TEMP  ·  " + Math.round(stage.tempVal) + "°C" }) }
                    if (root.cfg.showNetRing) { outerR += step; rings.push({ r: outerR, f: stage.netFrac, c: root.cfg.netRingColor, t: "NETWORK  ·  " + stage.fmtBytes(stage.netBytes).toUpperCase() }) }
                    if (root.cfg.showDiskRing) { outerR += step; rings.push({ r: outerR, f: stage.diskFrac, c: root.cfg.diskRingColor, t: "DISK I/O  ·  " + stage.fmtBytes(stage.diskBytes).toUpperCase() }) }
                    var found = ""; var fCol = "#ffffff"
                    for (var i = 0; i < rings.length; i++) {
                        var tipA = startA + span * rings[i].f
                        var tipDist = Math.hypot(m.x - (dial.scx + Math.cos(tipA) * rings[i].r), m.y - (dial.scy + Math.sin(tipA) * rings[i].r))
                        if (tipDist <= 16 * s || (Math.abs(dist - rings[i].r) <= hitTol && relA <= span + 0.12)) {
                            found = rings[i].t; fCol = rings[i].c; break
                        }
                    }
                    stage.hoveredSensorText = found; stage.hoveredSensorColor = fCol
                }
                onClicked: {
                    if (root.cfg.clickAction === "stopwatch") {
                        stage.pomoMode = false; stage.pomoRunning = false
                        if (!stage.swMode) { stage.swMode = true; stage.swRunning = true; stage.swLastTick = Date.now() }
                        else { stage.swRunning = !stage.swRunning; stage.swLastTick = Date.now() }
                    } else if (root.cfg.clickAction === "pomodoro") {
                        stage.swMode = false; stage.swRunning = false
                        if (!stage.pomoMode) { stage.pomoMode = true; stage.pomoDone = false; stage.pomoRemMs = (root.cfg.pomodoroMinutes || 25) * 60000; stage.pomoRunning = true; stage.pomoLastTick = Date.now() }
                        else { stage.pomoRunning = !stage.pomoRunning; stage.pomoLastTick = Date.now() }
                    } else if (root.cfg.clickAction === "calendar") { calPopup.visible ? calPopup.close() : calPopup.open() }
                }
            }
            Canvas {
                id: auraCanvas
                x: -240 * stage.uScale; y: -240 * stage.uScale
                width: parent.width + 480 * stage.uScale; height: parent.height + 480 * stage.uScale
                antialiasing: true
                visible: stage.hasAura
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    var aStyle = root.cfg.auraStyle || "none"
                    if (aStyle === "none") return
                    var s = stage.uScale; ctx.translate(240 * s, 240 * s)
                    var t = stage.animPhase
                    var baseCol = Qt.color(root.effHourColor)
                    var secCol = Qt.color(root.cfg.minuteRingColor || "#ffffff")
                    var maxR = dial.secR + 55 * s
                    ctx.save()

                    if (aStyle === "fiber" || aStyle === "warp" || aStyle === "sparks") {
                        var rays = aStyle === "warp" ? 28 : 22
                        for (var r = 0; r < rays; r++) {
                            var ang = (r / rays) * Math.PI * 2 + (aStyle === "fiber" ? t * 0.35 : 0)
                            var p = ((t * (aStyle === "warp" ? 0.85 : 0.55) + r * 0.17) % 1.0)
                            var r1 = (24 + p * (maxR - 45 * s))
                            var r2 = r1 + (aStyle === "warp" ? 36 * s * p : 22 * s)
                            var grad = ctx.createLinearGradient(dial.cx + Math.cos(ang) * r1, dial.cy + Math.sin(ang) * r1, dial.cx + Math.cos(ang) * r2, dial.cy + Math.sin(ang) * r2)
                            var hueCol = aStyle === "fiber" ? Qt.hsla(((r / rays) + t * 0.12) % 1.0, 0.85, 0.62, 1.0) : (r % 2 === 0 ? baseCol : secCol)
                            grad.addColorStop(0, "transparent")
                            grad.addColorStop(0.5, Qt.rgba(hueCol.r, hueCol.g, hueCol.b, (1.0 - p) * 0.65))
                            grad.addColorStop(1, "transparent")
                            ctx.strokeStyle = grad; ctx.lineWidth = (aStyle === "warp" ? 2.2 : 1.6) * s
                            ctx.beginPath(); ctx.moveTo(dial.cx + Math.cos(ang) * r1, dial.cy + Math.sin(ang) * r1)
                            ctx.lineTo(dial.cx + Math.cos(ang) * r2, dial.cy + Math.sin(ang) * r2); ctx.stroke()
                        }
                    } else if (aStyle === "pulse" || aStyle === "plasma" || aStyle === "aurora") {
                        var waves = aStyle === "plasma" ? 4 : 3
                        for (var w = 0; w < waves; w++) {
                            var wp = ((t * 0.45 + w / waves) % 1.0)
                            var wr = 20 * s + wp * maxR
                            var wCol = (w % 2 === 0) ? baseCol : secCol
                            ctx.strokeStyle = Qt.rgba(wCol.r, wCol.g, wCol.b, (1.0 - wp) * 0.42)
                            ctx.lineWidth = (aStyle === "plasma" ? 4.5 : 2.0) * s
                            ctx.beginPath()
                            if (aStyle === "aurora") {
                                for (var a = 0; a <= 64; a++) {
                                    var th = (a / 64) * Math.PI * 2
                                    var wob = Math.sin(th * 4 + t * 2.2 + w) * 10 * s
                                    var px = dial.cx + Math.cos(th) * (wr + wob)
                                    var py = dial.cy + Math.sin(th) * (wr + wob)
                                    if (a === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py)
                                }
                            } else {
                                ctx.arc(dial.cx, dial.cy, wr, 0, Math.PI * 2)
                            }
                            ctx.stroke()
                        }
                    } else if (aStyle === "constellation" || aStyle === "nebula") {
                        var pts = []
                        var cnt = 16
                        for (var k = 0; k < cnt; k++) {
                            var ka = (k / cnt) * Math.PI * 2 + t * (k % 2 === 0 ? 0.25 : -0.18)
                            var kr = (65 + ((k * 37) % 115)) * s + Math.sin(t * 1.6 + k) * 8 * s
                            pts.push({ x: dial.cx + Math.cos(ka) * kr, y: dial.cy + Math.sin(ka) * kr })
                        }
                        for (var i = 0; i < pts.length; i++) {
                            ctx.fillStyle = Qt.rgba(baseCol.r, baseCol.g, baseCol.b, 0.72)
                            ctx.beginPath(); ctx.arc(pts[i].x, pts[i].y, 2.0 * s, 0, Math.PI * 2); ctx.fill()
                            if (aStyle === "constellation") {
                                for (var j = i + 1; j < pts.length; j++) {
                                    var d = Math.hypot(pts[i].x - pts[j].x, pts[i].y - pts[j].y)
                                    if (d < 85 * s) {
                                        ctx.strokeStyle = Qt.rgba(secCol.r, secCol.g, secCol.b, (1.0 - d / (85 * s)) * 0.35)
                                        ctx.lineWidth = 1.0 * s
                                        ctx.beginPath(); ctx.moveTo(pts[i].x, pts[i].y); ctx.lineTo(pts[j].x, pts[j].y); ctx.stroke()
                                    }
                                }
                            }
                        }
                    } else {
                        var pCnt = 26
                        for (var m = 0; m < pCnt; m++) {
                            var seed = (m * 73.13) % 1.0
                            var life = (t * (0.28 + seed * 0.35) + seed) % 1.0
                            var px2, py2, alpha
                            if (aStyle === "matrix") {
                                px2 = dial.cx + ((m - pCnt * 0.5) * 14 * s)
                                py2 = dial.cy - maxR + life * (maxR * 2)
                                alpha = Math.sin(life * Math.PI) * 0.65
                            } else if (aStyle === "embers" || aStyle === "blossom") {
                                var drift = Math.sin(t * 2.0 + m) * 22 * s
                                px2 = dial.cx + Math.cos(m * 2.4) * (maxR * 0.85) + drift
                                py2 = dial.cy + maxR * 0.8 - life * (maxR * 1.6)
                                alpha = Math.sin(life * Math.PI) * 0.7
                            } else {
                                var sa = m * 2.39996 + t * 0.3
                                var sr = (25 + life * (maxR - 20 * s))
                                px2 = dial.cx + Math.cos(sa) * sr
                                py2 = dial.cy + Math.sin(sa) * sr
                                alpha = Math.sin(life * Math.PI) * 0.75
                            }
                            var pCol = (m % 3 === 0) ? secCol : baseCol
                            ctx.fillStyle = Qt.rgba(pCol.r, pCol.g, pCol.b, alpha)
                            ctx.beginPath(); ctx.arc(px2, py2, (1.5 + seed * 1.6) * s, 0, Math.PI * 2); ctx.fill()
                        }
                    }
                    ctx.restore()
                }
            }
            Canvas {
                id: ringCanvas; x: -240 * stage.uScale; y: -240 * stage.uScale; width: parent.width + 480 * stage.uScale; height: parent.height + 480 * stage.uScale; antialiasing: true
                visible: root.cfg.showRings; opacity: root.cfg.ringOpacity
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset(); var s = stage.uScale; ctx.translate(240 * s, 240 * s)
                    if ((root.cfg.glowIntensity || 0) > 0.01) {
                        var gc = Qt.color(root.effHourColor)
                        var grad = ctx.createRadialGradient(dial.cx, dial.cy, 8 * s, dial.cx, dial.cy, dial.secR + 48 * s)
                        grad.addColorStop(0, Qt.rgba(gc.r, gc.g, gc.b, 0.32 * root.cfg.glowIntensity))
                        grad.addColorStop(0.6, Qt.rgba(gc.r, gc.g, gc.b, 0.10 * root.cfg.glowIntensity))
                        grad.addColorStop(1, "transparent")
                        ctx.fillStyle = grad; ctx.beginPath(); ctx.arc(dial.cx, dial.cy, dial.secR + 48 * s, 0, Math.PI * 2); ctx.fill()
                    }
                    function drawTrack(radius, progress, colStr, steps, is12h) {
                        steps = steps || 60
                        var rot = -progress * Math.PI * 2; var st = root.cfg.ringStyle || "kronos"
                        if (st === "vernier" || st === "arc" || st === "radar" || st === "tachymeter") {
                            ctx.save(); ctx.beginPath(); ctx.arc(dial.cx, dial.cy, radius, dial.focusAngle - dial.halfArc, dial.focusAngle + dial.halfArc)
                            ctx.strokeStyle = colStr; ctx.globalAlpha = (st === "arc" ? 0.55 : 0.25); ctx.lineWidth = Math.max(1, (st === "arc" ? 2.2 : 1.2) * s); ctx.stroke(); ctx.restore()
                        }
                        if (st === "railroad") {
                            ctx.save(); ctx.strokeStyle = colStr; ctx.globalAlpha = 0.32; ctx.lineWidth = 1.0 * s
                            ctx.beginPath(); ctx.arc(dial.cx, dial.cy, radius - 3 * s, dial.focusAngle - dial.halfArc, dial.focusAngle + dial.halfArc); ctx.stroke()
                            ctx.beginPath(); ctx.arc(dial.cx, dial.cy, radius + 3 * s, dial.focusAngle - dial.halfArc, dial.focusAngle + dial.halfArc); ctx.stroke(); ctx.restore()
                        }
                        if (st === "arc") return
                        ctx.save(); var lblPx = Math.max(5, Math.round((st === "kronos" ? 7.8 : 8.5) * s * root.cfg.tickLabelSize))
                        ctx.font = "600 " + lblPx + "px '" + root.cfg.ringFont + "'"; ctx.textAlign = "center"; ctx.textBaseline = "middle"
                        var majStep = steps === 12 ? 1 : (steps === 24 ? 2 : 5)
                        var romans = ["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"]
                        var prevX = null, prevY = null
                        for (var i = 0; i < steps; i++) {
                            var a = dial.focusAngle + (i / steps) * Math.PI * 2 + rot
                            var diff = Math.atan2(Math.sin(a - dial.focusAngle), Math.cos(a - dial.focusAngle))
                            if (Math.abs(diff) > dial.halfArc * 0.96) { prevX = null; continue }
                            var fade = dial.halfArc >= Math.PI * 0.98 ? 1.0 : 1.0 - Math.pow(Math.abs(diff) / (dial.halfArc * 0.96), 2.2)
                            var maj = (i % majStep === 0)
                            var dispVal = (is12h && i === 0) ? 12 : i
                            var cxp = dial.cx + Math.cos(a) * radius; var cyp = dial.cy + Math.sin(a) * radius
                            if (st === "vernier" || st === "swiss" || st === "radar" || st === "tachymeter" || st === "guilloche" || st === "fluted" || st === "railroad") {
                                var off = (st === "swiss" && maj ? 6 : (st === "radar" && maj ? 7 : (st === "guilloche" ? (maj ? 8 : 4) : (st === "fluted" ? 5 : (maj ? 4 : 2))))) * s
                                ctx.beginPath(); ctx.moveTo(dial.cx + Math.cos(a) * (radius - off), dial.cy + Math.sin(a) * (radius - off))
                                ctx.lineTo(dial.cx + Math.cos(a) * (radius + off), dial.cy + Math.sin(a) * (radius + off))
                                ctx.strokeStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.9 : 0.42); ctx.lineWidth = Math.max(1, (st === "swiss" && maj ? 2.6 : (st === "fluted" ? 2.0 : (maj ? 1.5 : 1.0))) * s); ctx.stroke()
                                if (((st === "radar") ? (i % 15 === 0) : maj) && root.cfg.showTickLabels) {
                                    var lr = radius - (12 + 3 * root.cfg.tickLabelSize) * s
                                    ctx.save(); ctx.translate(dial.cx + Math.cos(a) * lr, dial.cy + Math.sin(a) * lr); ctx.rotate(a + Math.PI / 2)
                                    ctx.fillStyle = colStr; ctx.globalAlpha = fade * 0.9; ctx.fillText(dispVal < 10 ? "0" + dispVal : "" + dispVal, 0, 0); ctx.restore()
                                }
                            } else if (st === "orbital" || st === "constellation") {
                                var nr = (maj ? 2.8 : 1.5) * s
                                ctx.beginPath(); ctx.arc(cxp, cyp, nr, 0, Math.PI * 2); ctx.fillStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.95 : 0.5); ctx.fill()
                                if (st === "constellation" && prevX !== null) {
                                    ctx.beginPath(); ctx.moveTo(prevX, prevY); ctx.lineTo(cxp, cyp); ctx.strokeStyle = colStr; ctx.globalAlpha = fade * 0.35; ctx.lineWidth = 1.0 * s; ctx.stroke()
                                }
                                prevX = cxp; prevY = cyp
                            } else if (st === "roman" || st === "binary") {
                                ctx.save(); ctx.translate(cxp, cyp); ctx.rotate(a + Math.PI / 2)
                                ctx.fillStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.95 : 0.45)
                                var txt = st === "roman" ? (maj ? romans[Math.floor((i / steps) * 12) % 12] : "·") : ((i % 2 === 0) ? "1" : "0")
                                ctx.fillText(txt, 0, 0); ctx.restore()
                            } else if (st === "turbine") {
                                ctx.beginPath(); ctx.moveTo(dial.cx + Math.cos(a - 0.04) * (radius - 4 * s), dial.cy + Math.sin(a - 0.04) * (radius - 4 * s))
                                ctx.lineTo(dial.cx + Math.cos(a + 0.04) * (radius + 4 * s), dial.cy + Math.sin(a + 0.04) * (radius + 4 * s))
                                ctx.strokeStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.9 : 0.45); ctx.lineWidth = (maj ? 2.0 : 1.2) * s; ctx.stroke()
                            }
                            else if (st === "segments" || st === "quantum" || st === "morse") {
                                var segSpan = (st === "morse" ? (i % 3 === 0 ? 0.032 : 0.012) : 0.032)
                                ctx.beginPath(); ctx.arc(dial.cx, dial.cy, radius, a - segSpan, a + segSpan)
                                ctx.strokeStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.95 : 0.5)
                                ctx.lineWidth = (st === "quantum" ? (maj ? 3.2 : 1.4) : 2.4) * s; ctx.stroke()
                            } else if (st === "compass" || st === "artdeco") {
                                var clen = (i % 15 === 0 ? 9 : (maj ? 5 : 2.5)) * s
                                ctx.beginPath(); ctx.moveTo(dial.cx + Math.cos(a) * (radius - clen), dial.cy + Math.sin(a) * (radius - clen))
                                ctx.lineTo(dial.cx + Math.cos(a) * (radius + clen), dial.cy + Math.sin(a) * (radius + clen))
                                ctx.strokeStyle = colStr; ctx.globalAlpha = fade * (i % 15 === 0 ? 1.0 : 0.55); ctx.lineWidth = (i % 15 === 0 ? 2.2 : 1.1) * s; ctx.stroke()
                            } else if (st === "diamond" || st === "hexagon" || st === "circuit") {
                                var sz = (maj ? 3.2 : 1.8) * s
                                ctx.save(); ctx.translate(cxp, cyp); ctx.rotate(a)
                                ctx.strokeStyle = colStr; ctx.fillStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.9 : 0.5); ctx.lineWidth = 1.2 * s
                                ctx.beginPath()
                                if (st === "diamond") { ctx.moveTo(0, -sz); ctx.lineTo(sz, 0); ctx.lineTo(0, sz); ctx.lineTo(-sz, 0); ctx.closePath(); ctx.fill() }
                                else if (st === "hexagon") { for (var h = 0; h < 6; h++) { var ha = h * Math.PI / 3; if (h === 0) ctx.moveTo(Math.cos(ha)*sz, Math.sin(ha)*sz); else ctx.lineTo(Math.cos(ha)*sz, Math.sin(ha)*sz) } ctx.closePath(); ctx.stroke() }
                                else { ctx.arc(0, 0, sz * 0.8, 0, Math.PI * 2); ctx.stroke(); if (maj) { ctx.moveTo(sz, 0); ctx.lineTo(sz + 5 * s, 0); ctx.stroke() } }
                                ctx.restore()
                            } else if (st === "ecg" || st === "spiral") {
                                var rOff = st === "spiral" ? ((i / steps) * 10 - 5) * s : (maj ? Math.sin(i * 1.7) * 5 * s : 0)
                                ctx.beginPath(); ctx.arc(dial.cx + Math.cos(a) * (radius + rOff), dial.cy + Math.sin(a) * (radius + rOff), (maj ? 2.1 : 1.3) * s, 0, Math.PI * 2)
                                ctx.fillStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.95 : 0.55); ctx.fill()
                            } else {
                                var dotR = (st === "dots" && maj ? 2.4 : (maj ? 1.9 : 1.3)) * s
                                ctx.beginPath(); ctx.arc(cxp, cyp, dotR, 0, Math.PI * 2)
                                ctx.fillStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.95 : 0.55); ctx.fill()
                                if (st === "kronos" && root.cfg.showTickLabels) {
                                    var lr2 = radius - (9 + 2.5 * root.cfg.tickLabelSize) * s
                                    ctx.save(); ctx.translate(dial.cx + Math.cos(a) * lr2, dial.cy + Math.sin(a) * lr2); ctx.rotate(a + Math.PI / 2)
                                    ctx.fillStyle = colStr; ctx.globalAlpha = fade * (maj ? 0.95 : 0.72); ctx.fillText(dispVal < 10 ? "0" + dispVal : "" + dispVal, 0, 0); ctx.restore()
                                }
                            }
                        }
                        ctx.restore()
                    }
                    var pulse = 0.55 + 0.45 * Math.sin(Date.now() / 260.0)
                    var alCol = root.cfg.alertColor || "#ff2a55"
                    var alOn = root.cfg.enableAlerts !== false
                    var ldLim = (root.cfg.loadAlertPct || 85) / 100.0
                    var tpLim = root.cfg.tempAlertC || 80
                    var btLim = (root.cfg.lowBatAlertPct || 20) / 100.0
                    var useCaps = (root.cfg.sysLabelStyle || "capsule") === "capsule"
                    function drawGauge(radius, frac, colStr, labelStr, symStr, isAlert) {
                        var c = isAlert ? alCol : colStr
                        var startA = dial.focusAngle - dial.sysHalfArc * 0.85; var span = dial.sysHalfArc * 1.7
                        var tipA = startA + span * frac
                        ctx.save(); ctx.lineCap = "round"; ctx.lineWidth = Math.max(1.5, (isAlert ? root.cfg.sysRingWidth * 1.25 : root.cfg.sysRingWidth) * s)
                        ctx.beginPath(); ctx.arc(dial.scx, dial.scy, radius, startA, startA + span); ctx.strokeStyle = c; ctx.globalAlpha = isAlert ? 0.28 : 0.18; ctx.stroke()
                        if (frac > 0.005) { ctx.beginPath(); ctx.arc(dial.scx, dial.scy, radius, startA, tipA); ctx.globalAlpha = isAlert ? pulse : 0.9; ctx.stroke() }
                        if (useCaps) {
                            var px = dial.scx + Math.cos(tipA) * radius; var py = dial.scy + Math.sin(tipA) * radius
                            var fPx = Math.max(6, Math.round(7.5 * s))
                            ctx.font = "700 " + fPx + "px '" + root.cfg.ringFont + "'"
                            var tw = ctx.measureText(symStr).width
                            var pw = tw + 11 * s; var ph = 14 * s; var pr = ph * 0.5
                            ctx.globalAlpha = isAlert ? pulse : 0.96
                            ctx.fillStyle = root.cfg.capsuleFillColor
                            ctx.beginPath(); ctx.roundedRect(px - pw * 0.5, py - ph * 0.5, pw, ph, pr, pr); ctx.fill()
                            ctx.lineWidth = Math.max(1.0, 1.1 * s); ctx.strokeStyle = c; ctx.stroke()
                            if ((root.cfg.capsuleStyle || "double") === "double") {
                                ctx.lineWidth = Math.max(0.6, 0.7 * s); ctx.globalAlpha = 0.55
                                ctx.beginPath(); ctx.roundedRect(px - pw * 0.5 + 1.8 * s, py - ph * 0.5 + 1.8 * s, pw - 3.6 * s, ph - 3.6 * s, Math.max(1, pr - 1.8 * s), Math.max(1, pr - 1.8 * s)); ctx.stroke()
                            }
                            ctx.globalAlpha = 1.0; ctx.fillStyle = isAlert ? c : root.cfg.capsuleTextColor
                            ctx.textAlign = "center"; ctx.textBaseline = "middle"
                            ctx.fillText(symStr, px, py + 0.4 * s)
                        } else {
                            var endA = startA + span + 0.09
                            ctx.font = "700 " + Math.max(6, Math.round(7.5 * s)) + "px '" + root.cfg.ringFont + "'"
                            ctx.fillStyle = c; ctx.globalAlpha = isAlert ? pulse : 0.85; ctx.textAlign = "center"; ctx.textBaseline = "middle"
                            ctx.fillText((isAlert ? "! " : "") + labelStr, dial.scx + Math.cos(endA) * radius, dial.scy + Math.sin(endA) * radius)
                        }
                        ctx.restore()
                    }
                    if (root.cfg.showHourRing) { var hSteps = (stage.swMode || stage.pomoMode || root.cfg.use24h) ? 24 : 12; drawTrack(dial.hrR, stage.hrFrac, root.effHourColor.toString(), hSteps, true) }
                    drawTrack(dial.minR, stage.minFrac, root.cfg.minuteRingColor, 60, false)
                    if (root.cfg.showSeconds || stage.swMode || stage.pomoMode) { drawTrack(dial.secR, stage.secFrac, root.cfg.secondRingColor, 60, false) }
                    var outerR = dial.sysR
                    var step = root.cfg.sysRingGap * s
                    if (root.cfg.showCpuRing) { outerR += step; drawGauge(outerR, stage.cpuFrac, root.effCpuColor, "CPU " + Math.round(stage.cpuFrac * 100) + "%", "⚙ " + Math.round(stage.cpuFrac * 100) + "%", alOn && stage.cpuFrac >= ldLim) }
                    if (root.cfg.showRamRing) { outerR += step; drawGauge(outerR, stage.ramFrac, root.cfg.ramRingColor, "RAM " + Math.round(stage.ramFrac * 100) + "%", "▦ " + Math.round(stage.ramFrac * 100) + "%", alOn && stage.ramFrac >= ldLim) }
                    if (root.cfg.showBatRing && stage.hasBat) { outerR += step; drawGauge(outerR, stage.batFrac, root.cfg.batRingColor, "BAT " + Math.round(stage.batFrac * 100) + "%", "⚡ " + Math.round(stage.batFrac * 100) + "%", alOn && stage.batDischarging && stage.batFrac <= btLim) }
                    if (root.cfg.showGpuRing) { outerR += step; drawGauge(outerR, stage.gpuFrac, root.cfg.gpuRingColor, "GPU " + Math.round(stage.gpuFrac * 100) + "%", "◈ " + Math.round(stage.gpuFrac * 100) + "%", alOn && stage.gpuFrac >= ldLim) }
                    if (root.cfg.showTempRing) { outerR += step; drawGauge(outerR, stage.tempFrac, root.cfg.tempRingColor, Math.round(stage.tempVal) + "°C", "🌡 " + Math.round(stage.tempVal) + "°", alOn && stage.tempVal >= tpLim) }
                    if (root.cfg.showNetRing) { outerR += step; drawGauge(outerR, stage.netFrac, root.cfg.netRingColor, "NET " + stage.fmtBytes(stage.netBytes), "⇅ " + stage.fmtBytes(stage.netBytes).replace("/s", ""), false) }
                    if (root.cfg.showDiskRing) { outerR += step; drawGauge(outerR, stage.diskFrac, root.cfg.diskRingColor, "IO " + stage.fmtBytes(stage.diskBytes), "⛁ " + stage.fmtBytes(stage.diskBytes).replace("/s", ""), false) }
                }
            }
            Column {
                id: dateCol
                anchors.left: parent.left; anchors.leftMargin: dial.baseCx + root.cfg.hourOffsetX * stage.uScale
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: root.cfg.hourOffsetY * stage.uScale
                spacing: root.cfg.dateGap * stage.uScale
                Text {
                    visible: root.cfg.showHourRing || (root.cfg.showCenterHour !== false)
                    readonly property int h24: stage.now.getHours(); readonly property int h12: (h24 % 12 === 0) ? 12 : (h24 % 12)
                    readonly property int swHrs: Math.floor(stage.swElapsedMs / 3600000); readonly property int pmHrs: Math.floor(stage.pomoRemMs / 3600000)
                    readonly property string dateNumStr: Qt.formatDate(stage.now, "dd")
                    readonly property bool asDate: root.cfg.showHourRing && !stage.swMode && !stage.pomoMode
                    text: asDate ? dateNumStr : (stage.pomoMode ? (pmHrs < 10 ? "0" + pmHrs : "" + pmHrs) : (stage.swMode ? (swHrs < 10 ? "0" + swHrs : "" + swHrs) : (root.cfg.use24h ? (h24 < 10 ? "0" + h24 : "" + h24) : (h12 < 10 ? "0" + h12 : "" + h12))))
                    color: root.effHourColor; font.family: root.cfg.hourFont; font.pixelSize: Math.max(14, Math.round(96 * stage.uScale * (root.cfg.hourSize || 1.0))); font.weight: Font.Black; renderType: Text.QtRendering
                    style: root.cfg.showShadow ? Text.Outline : Text.Normal; styleColor: Qt.rgba(0, 0, 0, 0.35)
                }
                Column {
                    visible: root.cfg.showDate && !stage.swMode && !stage.pomoMode; spacing: 2 * stage.uScale; leftPadding: 4 * stage.uScale
                    Text { text: Qt.formatDate(stage.now, root.cfg.showHourRing ? "MMM yyyy" : "d MMM yyyy").toUpperCase(); color: root.cfg.dateColor; font.family: root.cfg.dateFont; opacity: 0.85; font.pixelSize: Math.max(7, Math.round(12 * stage.uScale * (root.cfg.dateSize || 1.0))); font.letterSpacing: 2 * stage.uScale; renderType: Text.QtRendering; style: root.cfg.showShadow ? Text.Outline : Text.Normal; styleColor: Qt.rgba(0, 0, 0, 0.45) }
                    Text { text: Qt.formatDate(stage.now, "dddd").toUpperCase(); color: root.cfg.dateColor; font.family: root.cfg.dateFont; font.pixelSize: Math.max(9, Math.round(20 * stage.uScale * (root.cfg.dateSize || 1.0))); font.weight: Font.Bold; renderType: Text.QtRendering; style: root.cfg.showShadow ? Text.Outline : Text.Normal; styleColor: Qt.rgba(0, 0, 0, 0.45) }
                    Text { visible: !root.cfg.use24h; text: stage.now.getHours() >= 12 ? "P M" : "A M"; color: root.cfg.dateColor; font.family: root.cfg.dateFont; opacity: 0.8; font.pixelSize: Math.max(7, Math.round(10 * stage.uScale * (root.cfg.dateSize || 1.0))); font.letterSpacing: 2.5 * stage.uScale; renderType: Text.QtRendering; style: root.cfg.showShadow ? Text.Outline : Text.Normal; styleColor: Qt.rgba(0, 0, 0, 0.45) }
                    Text { visible: root.cfg.showWorldClock; text: stage.worldTimeStr(stage.now); color: root.effHourColor; font.family: root.cfg.ringFont; font.pixelSize: Math.max(7, Math.round(10.5 * stage.uScale * (root.cfg.dateSize || 1.0))); font.weight: Font.Bold; font.letterSpacing: 1.5 * stage.uScale; renderType: Text.QtRendering; style: root.cfg.showShadow ? Text.Outline : Text.Normal; styleColor: Qt.rgba(0, 0, 0, 0.45) }
                    Text { visible: (root.cfg.customTagline || "").length > 0; text: root.cfg.customTagline.toUpperCase(); color: root.cfg.dateColor; font.family: root.cfg.dateFont; opacity: 0.75; font.pixelSize: Math.max(7, Math.round(9.5 * stage.uScale * (root.cfg.dateSize || 1.0))); font.letterSpacing: 2.0 * stage.uScale; renderType: Text.QtRendering; style: root.cfg.showShadow ? Text.Outline : Text.Normal; styleColor: Qt.rgba(0, 0, 0, 0.45) }
                }
                Column {
                    visible: stage.swMode; spacing: 6 * stage.uScale; leftPadding: 4 * stage.uScale
                    Text { readonly property int cs: Math.floor((stage.swElapsedMs % 1000) / 10); text: "CHRONO  ." + (cs < 10 ? "0" + cs : cs); color: root.cfg.dateColor; font.family: root.cfg.dateFont; font.pixelSize: Math.max(8, Math.round(14 * stage.uScale)); font.weight: Font.Bold; font.letterSpacing: 1.5 * stage.uScale }
                    Row {
                        spacing: 6 * stage.uScale
                        Rectangle {
                            width: 54 * stage.uScale; height: 22 * stage.uScale; radius: height / 2; color: root.cfg.capsuleFillColor; border.color: root.effBorderColor; border.width: 1
                            Text { anchors.centerIn: parent; text: stage.swRunning ? "PAUSE" : "START"; color: root.cfg.capsuleTextColor; font.pixelSize: Math.max(7, Math.round(9.5 * stage.uScale)); font.weight: Font.Bold }
                            MouseArea { anchors.fill: parent; onClicked: { stage.swRunning = !stage.swRunning; stage.swLastTick = Date.now() } }
                        }
                        Rectangle {
                            width: 50 * stage.uScale; height: 22 * stage.uScale; radius: height / 2; color: root.cfg.capsuleFillColor; border.color: root.effBorderColor; border.width: 1
                            Text { anchors.centerIn: parent; text: "EXIT"; color: root.cfg.capsuleTextColor; font.pixelSize: Math.max(7, Math.round(9.5 * stage.uScale)); font.weight: Font.Bold }
                            MouseArea { anchors.fill: parent; onClicked: { stage.swRunning = false; stage.swElapsedMs = 0; stage.swMode = false; ringCanvas.requestPaint() } }
                        }
                    }
                }
                Column {
                    visible: stage.pomoMode; spacing: 6 * stage.uScale; leftPadding: 4 * stage.uScale
                    Text { readonly property int pTotMin: Math.round(stage.pomoRemMs / 60000); text: stage.pomoDone ? "FOCUS COMPLETE!" : ("POMODORO  " + (pTotMin >= 60 ? (Math.floor(pTotMin / 60) + "H " + (pTotMin % 60) + "M") : (pTotMin + "M"))); color: stage.pomoDone ? root.effHourColor : root.cfg.dateColor; font.family: root.cfg.dateFont; font.pixelSize: Math.max(8, Math.round(14 * stage.uScale)); font.weight: Font.Bold; font.letterSpacing: 1.5 * stage.uScale }
                    Row {
                        spacing: 6 * stage.uScale
                        Rectangle {
                            width: 54 * stage.uScale; height: 22 * stage.uScale; radius: height / 2; color: root.cfg.capsuleFillColor; border.color: root.effBorderColor; border.width: 1
                            Text { anchors.centerIn: parent; text: stage.pomoRunning ? "PAUSE" : "START"; color: root.cfg.capsuleTextColor; font.pixelSize: Math.max(7, Math.round(9.5 * stage.uScale)); font.weight: Font.Bold }
                            MouseArea { anchors.fill: parent; onClicked: { if (stage.pomoDone) { stage.pomoDone = false; stage.pomoRemMs = (root.cfg.pomodoroMinutes || 25) * 60000 } stage.pomoRunning = !stage.pomoRunning; stage.pomoLastTick = Date.now() } }
                        }
                        Rectangle {
                            width: 50 * stage.uScale; height: 22 * stage.uScale; radius: height / 2; color: root.cfg.capsuleFillColor; border.color: root.effBorderColor; border.width: 1
                            Text { anchors.centerIn: parent; text: "EXIT"; color: root.cfg.capsuleTextColor; font.pixelSize: Math.max(7, Math.round(9.5 * stage.uScale)); font.weight: Font.Bold }
                            MouseArea { anchors.fill: parent; onClicked: { stage.pomoRunning = false; stage.pomoDone = false; stage.pomoMode = false; ringCanvas.requestPaint() } }
                        }
                    }
                }
            }
            readonly property string capSt: root.cfg.capsuleStyle || "double"
            readonly property bool dragActive: Boolean(root.cfg.dragLayoutMode)
            Component.onCompleted: { if (root.cfg.dragLayoutMode) root.cfg.dragLayoutMode = false }

            Rectangle {
                visible: dial.dragActive; z: 99
                anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter; anchors.topMargin: 8 * stage.uScale
                width: doneLbl.width + 22 * stage.uScale; height: 24 * stage.uScale; radius: height / 2
                color: "#11161d"; border.color: "#1ae6a8"; border.width: 1.5 * stage.uScale
                Text { id: doneLbl; anchors.centerIn: parent; text: "✓ DONE EDITING"; color: "#1ae6a8"; font.pixelSize: Math.max(9, Math.round(10 * stage.uScale)); font.bold: true }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cfg.dragLayoutMode = false }
            }

            Rectangle {
                visible: dial.dragActive; z: 90
                readonly property real rad: dial.sysR + 36 * stage.uScale
                width: rad * 2; height: rad * 2; radius: rad; x: dial.scx - rad; y: dial.scy - rad
                color: Qt.rgba(0.1, 0.85, 0.65, 0.08); border.color: "#1ae6a8"; border.width: 1.5 * stage.uScale
                Text { anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter; anchors.topMargin: 6 * stage.uScale; text: "✥ SENSORS"; color: "#1ae6a8"; font.pixelSize: Math.max(8, Math.round(9 * stage.uScale)); font.bold: true }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.SizeAllCursor
                    property real sx: 0; property real sy: 0; property int ox: 0; property int oy: 0
                    onPressed: (m) => { var pt = mapToItem(dial, m.x, m.y); sx = pt.x; sy = pt.y; ox = root.cfg.sysOffsetX || 0; oy = root.cfg.sysOffsetY || 0 }
                    onPositionChanged: (m) => { if (!pressed) return; var pt = mapToItem(dial, m.x, m.y); root.cfg.sysOffsetX = Math.max(-240, Math.min(240, Math.round(ox + (pt.x - sx) / stage.uScale))); root.cfg.sysOffsetY = Math.max(-240, Math.min(240, Math.round(oy + (pt.y - sy) / stage.uScale))); ringCanvas.requestPaint() }
                    onWheel: (w) => { if (w.modifiers & Qt.ControlModifier) { var a = w.angleDelta.y > 0 ? 4 : -4; root.cfg.sysArcSweepDeg = Math.max(20, Math.min(360, Math.round(((root.cfg.sysArcSweepDeg || 234)) + a))); } else if (w.modifiers & Qt.ShiftModifier) { var g = w.angleDelta.y > 0 ? 1 : -1; root.cfg.sysRingGap = Math.max(6, Math.min(40, Math.round((root.cfg.sysRingGap || 12) + g))); } else { var d = w.angleDelta.y > 0 ? 0.01 : -0.01; root.cfg.sysDiameter = Math.max(0.15, Math.min(0.52, Number(((root.cfg.sysDiameter || 0.40) + d).toFixed(2)))); } ringCanvas.requestPaint() }
                }
            }

            Rectangle {
                visible: dial.dragActive; z: 91
                readonly property real rad: dial.secR + 10 * stage.uScale
                width: rad * 2; height: rad * 2; radius: rad; x: dial.cx - rad; y: dial.cy - rad
                color: Qt.rgba(0.25, 0.72, 1.0, 0.08); border.color: "#40b8ff"; border.width: 1.5 * stage.uScale
                Text { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 6 * stage.uScale; text: "✥ CLOCK RINGS"; color: "#40b8ff"; font.pixelSize: Math.max(8, Math.round(9 * stage.uScale)); font.bold: true }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.SizeAllCursor
                    property real sx: 0; property real sy: 0; property int ox: 0; property int oy: 0
                    onPressed: (m) => { var pt = mapToItem(dial, m.x, m.y); sx = pt.x; sy = pt.y; ox = root.cfg.ringOffsetX || 0; oy = root.cfg.ringOffsetY || 0 }
                    onPositionChanged: (m) => { if (!pressed) return; var pt = mapToItem(dial, m.x, m.y); root.cfg.ringOffsetX = Math.max(-240, Math.min(240, Math.round(ox + (pt.x - sx) / stage.uScale))); root.cfg.ringOffsetY = Math.max(-240, Math.min(240, Math.round(oy + (pt.y - sy) / stage.uScale))); ringCanvas.requestPaint() }
                    onWheel: (w) => { if (w.modifiers & Qt.ControlModifier) { var a = w.angleDelta.y > 0 ? 4 : -4; root.cfg.arcSweepDeg = Math.max(20, Math.min(360, Math.round(((root.cfg.arcSweepDeg || 234)) + a))); } else if (w.modifiers & Qt.ShiftModifier) { var g = w.angleDelta.y > 0 ? 1 : -1; root.cfg.ringGap = Math.max(12, Math.min(80, Math.round((root.cfg.ringGap || 30) + g))); } else { var d = w.angleDelta.y > 0 ? 0.01 : -0.01; root.cfg.ringDiameter = Math.max(0.15, Math.min(0.48, Number(((root.cfg.ringDiameter || 0.34) + d).toFixed(2)))); } ringCanvas.requestPaint() }
                }
            }

            Rectangle {
                visible: dial.dragActive; z: 92
                x: dateCol.x - 8 * stage.uScale; y: dateCol.y - 6 * stage.uScale
                width: Math.max(70 * stage.uScale, dateCol.width + 16 * stage.uScale); height: Math.max(50 * stage.uScale, dateCol.height + 12 * stage.uScale)
                radius: 10 * stage.uScale; color: Qt.rgba(1.0, 0.78, 0.2, 0.10); border.color: "#ffc733"; border.width: 1.5 * stage.uScale
                Text { anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 4 * stage.uScale; text: "✥ DATE"; color: "#ffc733"; font.pixelSize: Math.max(8, Math.round(8.5 * stage.uScale)); font.bold: true }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.SizeAllCursor
                    property real sx: 0; property real sy: 0; property int ox: 0; property int oy: 0
                    onPressed: (m) => { var pt = mapToItem(dial, m.x, m.y); sx = pt.x; sy = pt.y; ox = root.cfg.hourOffsetX || 0; oy = root.cfg.hourOffsetY || 0 }
                    onPositionChanged: (m) => { if (!pressed) return; var pt = mapToItem(dial, m.x, m.y); root.cfg.hourOffsetX = Math.max(-240, Math.min(240, Math.round(ox + (pt.x - sx) / stage.uScale))); root.cfg.hourOffsetY = Math.max(-240, Math.min(240, Math.round(oy + (pt.y - sy) / stage.uScale))) }
                    onWheel: (w) => { if (w.modifiers & Qt.ShiftModifier) { var h = w.angleDelta.y > 0 ? 0.05 : -0.05; root.cfg.hourSize = Math.max(0.40, Math.min(2.00, Number(((root.cfg.hourSize || 1.0) + h).toFixed(2)))); } else { var d = w.angleDelta.y > 0 ? 0.05 : -0.05; root.cfg.dateSize = Math.max(0.50, Math.min(2.50, Number(((root.cfg.dateSize || 1.0) + d).toFixed(2)))); } }
                }
            }
            Rectangle {
                id: hrCap; visible: root.cfg.showHourRing
                readonly property real px: dial.cx + Math.cos(dial.focusAngle) * dial.hrR; readonly property real py: dial.cy + Math.sin(dial.focusAngle) * dial.hrR
                readonly property int h24: stage.now.getHours(); readonly property int h12: (h24 % 12 === 0) ? 12 : (h24 % 12)
                readonly property int swHrs: Math.floor(stage.swElapsedMs / 3600000); readonly property int pmHrs: Math.floor(stage.pomoRemMs / 3600000)
                readonly property int hv: stage.pomoMode ? pmHrs : (stage.swMode ? swHrs : (root.cfg.use24h ? h24 : h12))
                width: 44 * stage.uScale; height: 32 * stage.uScale; x: px - width / 2; y: py - height / 2; radius: height / 2
                color: dial.capSt === "accent" ? root.effHourColor : root.cfg.capsuleFillColor
                border.color: minHover.containsMouse || hrHover.containsMouse ? root.effHourColor : root.effBorderColor
                border.width: dial.capSt === "pill" || dial.capSt === "accent" ? 0 : Math.max(1, (hrHover.containsMouse ? 1.8 : 1.3) * stage.uScale)
                scale: hrHover.containsMouse ? 1.07 : 1.0; Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutQuad } }
                Rectangle {
                    visible: dial.capSt === "double"; anchors.fill: parent; anchors.margins: Math.max(2, 3 * stage.uScale); radius: height / 2
                    color: "transparent"; border.color: hrHover.containsMouse ? root.effHourColor : root.effBorderColor; border.width: Math.max(0.8, 0.9 * stage.uScale); opacity: 0.7
                }
                MouseArea { id: hrHover; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton; cursorShape: stage.pomoMode ? Qt.SizeVerCursor : Qt.ArrowCursor; onWheel: (w) => { if (stage.pomoMode) stage.adjustPomoMs((w.angleDelta.y > 0 ? 1 : -1) * 3600000) } }
                Text { anchors.centerIn: parent; text: hrCap.hv < 10 ? "0" + hrCap.hv : "" + hrCap.hv; color: dial.capSt === "accent" ? "#111113" : root.effHourColor; font.family: root.cfg.ringFont; font.pixelSize: Math.max(9, Math.round(18 * stage.uScale)); font.weight: Font.Black; renderType: Text.QtRendering }
            }
            Rectangle {
                id: minCap; readonly property real px: dial.cx + Math.cos(dial.focusAngle) * dial.minR; readonly property real py: dial.cy + Math.sin(dial.focusAngle) * dial.minR
                width: (root.cfg.showHourRing ? 40 : 48) * stage.uScale; height: (root.cfg.showHourRing ? 30 : 36) * stage.uScale; x: px - width / 2; y: py - height / 2; radius: height / 2
                color: dial.capSt === "accent" ? root.effHourColor : root.cfg.capsuleFillColor
                border.color: minHover.containsMouse ? root.effHourColor : root.effBorderColor
                border.width: dial.capSt === "pill" || dial.capSt === "accent" ? 0 : Math.max(1, (minHover.containsMouse ? 1.8 : 1.2) * stage.uScale)
                scale: minHover.containsMouse ? 1.07 : 1.0; Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutQuad } }
                Rectangle {
                    visible: dial.capSt === "double"; anchors.fill: parent; anchors.margins: Math.max(2, 3 * stage.uScale); radius: height / 2
                    color: "transparent"; border.color: minHover.containsMouse ? root.effHourColor : root.effBorderColor; border.width: Math.max(0.8, 0.9 * stage.uScale); opacity: 0.7
                }
                MouseArea { id: minHover; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton; cursorShape: stage.pomoMode ? Qt.SizeVerCursor : Qt.ArrowCursor; onWheel: (w) => { if (stage.pomoMode) stage.adjustPomoMs((w.angleDelta.y > 0 ? 1 : -1) * 60000) } }
                Text { anchors.centerIn: parent; text: stage.dispMin < 10 ? "0" + stage.dispMin : "" + stage.dispMin; color: dial.capSt === "accent" ? "#111113" : root.cfg.capsuleTextColor; font.family: root.cfg.ringFont; font.pixelSize: Math.max(8, Math.round(17 * stage.uScale)); font.weight: Font.Bold; renderType: Text.QtRendering }
            }
            Rectangle {
                id: secCap; visible: root.cfg.showSeconds || stage.swMode || stage.pomoMode; readonly property real px: dial.cx + Math.cos(dial.focusAngle) * dial.secR; readonly property real py: dial.cy + Math.sin(dial.focusAngle) * dial.secR
                width: (root.cfg.showHourRing ? 34 : 38) * stage.uScale; height: (root.cfg.showHourRing ? 26 : 28) * stage.uScale; x: px - width / 2; y: py - height / 2; radius: height / 2
                color: dial.capSt === "accent" ? Qt.darker(root.effHourColor, 1.15) : root.cfg.capsuleFillColor
                border.color: secHover.containsMouse ? root.effHourColor : root.effBorderColor
                border.width: dial.capSt === "pill" || dial.capSt === "accent" ? 0 : Math.max(1, (secHover.containsMouse ? 1.6 : 1.0) * stage.uScale)
                scale: secHover.containsMouse ? 1.07 : 1.0; Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutQuad } }
                Rectangle {
                    visible: dial.capSt === "double"; anchors.fill: parent; anchors.margins: Math.max(1.8, 2.5 * stage.uScale); radius: height / 2
                    color: "transparent"; border.color: secHover.containsMouse ? root.effHourColor : root.effBorderColor; border.width: Math.max(0.7, 0.8 * stage.uScale); opacity: 0.7
                }
                MouseArea { id: secHover; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton; cursorShape: stage.pomoMode ? Qt.SizeVerCursor : Qt.ArrowCursor; onWheel: (w) => { if (stage.pomoMode) stage.adjustPomoMs((w.angleDelta.y > 0 ? 1 : -1) * 5000) } }
                Text { anchors.centerIn: parent; text: stage.dispSec < 10 ? "0" + stage.dispSec : "" + stage.dispSec; color: dial.capSt === "accent" ? "#111113" : root.cfg.capsuleTextColor; font.family: root.cfg.ringFont; font.pixelSize: Math.max(7, Math.round(13 * stage.uScale)); font.weight: Font.Medium; renderType: Text.QtRendering }
            }
            Rectangle {
                id: sensorTip
                visible: stage.hoveredSensorText !== ""
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 120 } }
                width: tipTxt.implicitWidth + 18 * stage.uScale
                height: 22 * stage.uScale; radius: height * 0.5
                x: Math.max(4, Math.min(dial.width - width - 4, stage.hoverX - width * 0.5))
                y: Math.max(4, stage.hoverY - height - 12 * stage.uScale)
                color: Qt.rgba(0.07, 0.08, 0.10, 0.95)
                border.color: stage.hoveredSensorColor; border.width: Math.max(1.0, 1.2 * stage.uScale)
                Text {
                    id: tipTxt; anchors.centerIn: parent; text: stage.hoveredSensorText
                    color: "#ffffff"; font.family: root.cfg.ringFont
                    font.pixelSize: Math.max(7, Math.round(9.5 * stage.uScale)); font.weight: Font.Bold; font.letterSpacing: 1.0 * stage.uScale
                }
            }
        }
    }
}
