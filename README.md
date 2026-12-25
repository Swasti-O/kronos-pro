# Kronos Pro (v3.2) — KDE Plasma 6 Orbital Chronograph Widget


> **Looking for Windows 10/11?** Grab the standalone `.exe` / `.msi` desktop app from **[Kronos Pro for Windows](https://github.com/Swasti-O/kronos-pro-windows)**!

**Kronos Pro** is a highly customizable, watch-inspired orbital clock, productivity timer, and real-time hardware telemetry widget engineered natively for **KDE Plasma 6**.

| Triple-Ring Dial & Live Telemetry Pills | Interactive Sapphire Calendar & Pomodoro Crown |
| :---: | :---: |
| ![Kronos Pro Dial Preview](preview.png) | ![Kronos Pro Interactive Mode](preview-features.png) |

| Asymmetric Split Dial & Custom Telemetry Arcs | Interactive Mouse Drag-and-Drop & Scroll-Resize Mode |

| :---: | :---: |
| ![Kronos Pro v3.2 Asymmetric Layout](preview-layout.png) | ![Kronos Pro v3.2 Drag and Drop Mode](preview-dragmode.png) |

## What's New in v3.2
* **Interactive Mouse Drag-and-Drop Canvas Mode:** Toggle *Interactive mouse drag-and-drop mode* in *Geometry & Layout* to grab and drag the **Clock Rings**, **Telemetry Sensor Rings**, and **Hour/Date Typography** directly on your desktop, complete with a floating **`✓ DONE EDITING`** lock pill.
* **Live Scroll-Wheel Resizing, Spacing & Arc Sweeping:**
  * **Scroll** over **Clock Rings**, **Sensors**, or **Date** handles to resize each group's diameter or text scale independently.
  * **`Shift + Scroll`** over **Clock Rings** or **Sensors** to adjust ring spacing live, or over **Date** to resize the hero center digits (`Hero digit size`) independently.
  * **`Ctrl + Scroll`** over **Clock Rings** or **Sensors** to sweep each group's arc angle (`20°`–`360°`) independently on the canvas.
* **Fully Decoupled Clock & Sensor Geometry:** Independent sliders for **Sensor ring diameter** (`0.15`–`0.52`), **Sensor ring spacing** (`6 px`–`40 px`), and **Sensor ring arc** (`0°`–`360°`) so telemetry arcs scale, space, and sweep independently from the clock dial.

## Highlights & Features
* **Triple-Ring & Classic Dial Modes:** Choose between the two-ring layout (`Minute` + `Second` rings with oversized center `Hour` typography) or **Triple-Ring Mode** (`Hour` + `Minute` + `Second` concentric rings with hero `Date` typography in the center hub).
* **6 Dial Styles & 4 Capsule Bezel Styles:** Mix and match *Original Kronos*, *Classic Vernier*, *Minimalist Dots*, *Swiss Railway*, *Radar Crosshair*, and *Solid Arc* tracks with *Double Chronograph Bezel*, *Classic Single Border*, *Minimalist Borderless Pill*, or *Solid Accent Badge* capsules.
* **7 Live System Telemetry Rings + Moving Symbol Pills:** Monitor **CPU**, **RAM**, **Battery**, **GPU**, **CPU Temperature**, **Network Throughput (`DL + UL`)**, and **Disk I/O** via native `KSysGuard Sensors`, complete with miniature moving symbol pills (`⚙`, `▦`, `⚡`, `◈`, `🌡`, `⇅`, `⛁`) riding each arc tip, interactive hover tooltips, and automatic warning pulses on high load or low battery.
* **Interactive Watch-Crown Click Actions:**
  * **Orbital Pomodoro Focus Timer:** Reverse-sweeping countdown with tactile **scroll-wheel crown adjustment** directly on the Hour, Minute, and Second capsules.
  * **Circular Sapphire Crystal Calendar:** Frosted-glass circular month popup with **scroll-wheel month and year navigation**.
  * **Chronograph Stopwatch:** Live hundredths-of-a-second lap timer (`CHRONO`) with `START / PAUSE / EXIT` controls.

## Installation

### Method 1: Install via Plasma GUI
1. Download `kronos-pro-v3.2.plasmoid` from the [Releases](../../releases) page.
2. Right-click your KDE Plasma desktop and select **Add Widgets...**
3. Click **Get New Widgets... → Install Widget From Local File...** and select `kronos-pro-v3.2.plasmoid`.

### Method 2: Install via Terminal (`kpackagetool6`)
```bash
kpackagetool6 --type Plasma/Applet --install kronos-pro-v3.2.plasmoid
```
*(To upgrade an existing installation, replace `--install` with `--upgrade`.)*

## License
Licensed under the **GNU General Public License v3.0 (GPLv3)**. See [LICENSE](LICENSE) for full details.
