[VirusTotal report](https://www.virustotal.com/gui/home/upload)
<img width="3461" height="383" alt="image" src="https://github.com/user-attachments/assets/730c0c83-ed86-431a-990b-76fc697ea940" />
# SnapHUD (v1.0)

A lightweight, single-file Windows 10/11 gaming HUD, telemetry monitor, and background optimizer packed into one plain-text .bat file. Double-click it and it auto-detects your hardware, keeps background apps out of your game's way, trims unused RAM without lag spikes, and prints a full post-game report when you quit.

**No installers. No permanent registry edits. No hidden background services. Zero installs required.**

## WHY I BUILT THIS

Most "PC optimizer" tools online are either sketchy closed-source .exe files you can't inspect, or bloated apps that eat 200+ MB of RAM just to tell you your RAM is full.

I wanted something fast, transparent, and actually useful on my own laptop (Intel Core i7-1355U, 16 GB RAM, Intel Iris Xe, 60 Hz). Everything started as a simple PowerShell monitor, then slowly evolved into a zero-WMI Win32 tool using an alternate terminal buffer, 24-bit gradient bars, EcoQoS E-core steering, and a single double-click .bat launcher that anyone can run or read in Notepad.

## QUICK START

### For Regular Users (No Terminal Skills Needed)

Download SnapHUD (v1.0).bat from this repository.

Double-click SnapHUD (v1.0).bat.

If Windows shows a blue SmartScreen popup ("Windows protected your PC"), click More info -> Run anyway. This happens for custom .bat scripts downloaded from the internet.

Play your game. Press Q (or Ctrl+C) when you're done to restore every setting and see your Post-Game Session Report.

### For Power Users (Optional Admin Mode)
Right-click SnapHUD (v1.0).bat -> Run as administrator if you want:

Full priority and EcoQoS control on elevated apps

Access to ACPI thermal sensors (when exposed by your motherboard/laptop)

Live frame-time hooking if you install Intel PresentMon

## FEATURES

### Automatic Hardware Detection
Runs cleanly on any Windows 10 or Windows 11 PC without editing a single config line:

**CPU Topology** Automatically detects core/thread count. On Intel 12th, 13th, and 14th Gen hybrid CPUs (and Core Ultra), it calculates the exact P-Core vs E-Core split and shows both live. On AMD Ryzen or older non-hybrid Intel CPUs, it switches cleanly to a standard core/thread readout.

**RAM Scaling** Automatically adjusts gentle and panic trim thresholds based on your installed memory:

- **10 GB RAM or less** Gentle trim at 70%, panic at 88%

- **20 GB RAM or less** Gentle trim at 72%, panic at 90%

- **Over 20 GB RAM** Gentle trim at 80%, panic at 93%

**GPU Detection** Uses fast nvidia-smi for GPU utilization and temperature on NVIDIA systems, and falls back to Windows 3D engine counters + ACPI thermal zones on Intel and AMD systems.

**Laptop vs. Desktop** Detects battery status automatically via GetSystemPowerStatus.

### EcoQoS Background Steering (E)
On Windows 11, SnapHUD uses the official Win32 SetProcessInformation API (PROCESS_POWER_THROTTLING_EXECUTION_SPEED) to place heavy background apps (browsers, launchers, updaters) into Efficiency Mode (EcoQoS) while a game is focused.

Keeps your fast P-cores clear for your game without risky hard CPU affinity locks (which some anti-cheats dislike).

Immediately restores any app the moment you alt-tab back to it or close the game.

Restores all apps automatically when you press Q.

### Gentle Rolling RAM Cleaner (C / T)
Instead of calling EmptyWorkingSet on 50 processes at once (which causes a massive burst of hard page faults and a noticeable stutter), SnapHUD trims only the top 2 largest idle background apps every 10 seconds when RAM crosses your gentle threshold:

- Skips the foreground game/window.

- Skips protected Windows, audio, GPU driver, and Discord processes.

- Applies a 45-second per-app cooldown so the same app isn't constantly reloaded.

- Pauses automatic gentle trims whenever total CPU load is 85% or higher (unless RAM hits the panic threshold).

- Still gives you a manual T key whenever you want to trim right now.

### AC-Aware Power Plan and 0.5 ms Timer (H)

Switches to Ultimate Performance (reusing an existing plan instead of creating duplicates) when plugged in.

Automatically reverts to your original power plan if you unplug a laptop charger, preventing unnecessary battery drain and thermal throttling.

Optionally enables 0.5 ms kernel timer resolution (NtSetTimerResolution) while plugged in or in Game Mode, and cleanly releases it on exit.

### Adaptive Freeze Watchdog
Uses Win32 IsHungAppWindow (a non-blocking kernel flag instead of slow message-queue polling) so a frozen game can never freeze the HUD itself:

Adaptive hang timer scales down under heavy load (20s normal, 18s busy, 15s critical).

Lowers the hung app's priority and trims background RAM if a full deadlock is detected.

Automatically restarts explorer.exe if your Windows taskbar crashes.

Optional GPU driver reset (Win+Ctrl+Shift+B) behind the G key (off by default so it can't unexpectedly crash DX11/DX12 games).

### Low-Overhead Live Telemetry

Runs inside the alternate screen buffer (like htop/btop) so your terminal scrollback stays completely untouched when you exit.

Flushes each frame in a single StringBuilder write with 24-bit TrueColor ANSI gradient bars.

Uses C# EnumWindows instead of scanning all 200-400 background processes every frame.

Moves slow sensors (GPU %, Temp, Ping, optional PresentMon) into a background runspace so the main UI loop stays crisp (around 1-3 ms typical overhead).

Live meters included:

- CPU %, Peak %, and Sparkline

- Live P-Core vs E-Core split (Intel hybrid CPUs)

- Live CPU GHz and Peak GHz

- RAM %, Peak %, Hardware Speed (MT/s), and live Pages/sec pressure

- GPU 3D % and Peak %

- Disk Read/Write (MB/s)

- Network Download/Upload (MB/s)

- Live Ping and Jitter (1.1.1.1) + drop counter

- Kernel process / thread / handle counts (GetPerformanceInfo)

- [THROTTLE] badge when CPU load is 60% or higher and clock drops below 92% of base

- SnapHUD's own live RAM usage (HUD: XXM) and tick latency (ms)

### Full Post-Game Session Report
When you press Q (or Ctrl+C), SnapHUD cleanly exits the alternate screen buffer and prints a complete session recap:

- Session duration, sample count, AC vs. Battery time, and Game Mode time

- Total CPU avg/peak and total time throttled

- P-Core and E-Core averages and peaks (on hybrid Intel CPUs)

- Clock speed min / avg / peak (GHz)

- RAM avg/peak, MT/s speed, and peak Pages/sec

- Total RAM trim passes, MB reclaimed, EcoQoS steers, and watchdog rescues

- GPU avg/peak and FPS stats (when PresentMon is active)

- Peak disk read/write speeds

- Total network MB downloaded/uploaded + Ping min/avg/max/jitter/drops

- Top CPU app and top RAM app of the session

- SnapHUD's average tick latency and final RAM footprint

- Read-only Windows 11 gaming tips (checks Game Mode, Game Bar background capture, and Optimizations for Windowed Games without changing any of them)

## LIVE CONTROLS AND HOTKEYS

| Key | Action |
| --- | --- |

| **T** | Trigger a manual RAM trim right now
 |

| **C** | Toggle automatic rolling RAM cleaning ON/OFF
 |

| **E** | Toggle EcoQoS background steering ON/OFF
 |

| **A** | Toggle Auto-Game Mode ON/OFF
 |

| **B** | Toggle AboveNormal priority boost on the active window
 |

| **H** | Toggle the 0.5 ms kernel timer ON/OFF (AC / desktops only)
 |

| **G** | Arm/disarm automatic GPU driver reset (Win+Ctrl+Shift+B)
 |

| **S** | Cycle the app table sort order: RAM -> CPU -> FPS
 |

| **R** | Reset all session peaks, averages, and timers
 |

| **P** | Pause / Resume screen updates
 |

| **Q** | Quit cleanly, restore every setting, and print the Post-Game Report
 |


Closing the window or pressing Ctrl+C also triggers the cleanup block.

## CUSTOMIZING YOUR GAME LIST

By default, Auto-Game Mode (A) recognizes:
RobloxPlayerBeta, javaw, Minecraft.Windows, VALORANT-Win64-Shipping, FortniteClient-Win64-Shipping, cs2, RocketLeague, LeagueClient, Overwatch, GenshinImpact, gta5, Terraria.

To add your own games:

1. Open SnapHUD (v1.0).bat in Notepad.
2. Find $GameList near the top.
3. Add your game's process name (without .exe), matching what shows in Task Manager -> Details.
4. Save the file.

## OPTIONAL: REAL FPS TRACKING WITH INTEL PRESENTMON

SnapHUD includes an optional hook for Intel PresentMon (PresentMon.exe):

Grab the standalone console release (PresentMon-x64.exe) from the official GameTechDev/PresentMon GitHub Releases page.

Rename it to PresentMon.exe and place it in C:\Windows\System32\ (or anywhere on your system PATH).

Run SnapHUD (v1.0).bat as Administrator.

Note: Games render straight into the FPS column; browsers often render WebGL in a separate hidden GPU child process whose PID doesn't match the visible window.

## SAFETY AND HOW TO VERIFY IT YOURSELF

You should never blindly run random .bat files from the internet. Here's how to verify SnapHUD in under a minute:

Read the entire source: Right-click SnapHUD (v1.0).bat -> Edit (Notepad). It is 100% plain text, with no compiled blobs, no Base64 strings, and no obfuscation.

Search (Ctrl+F) for red flags:

Zero web downloads (curl, wget, Invoke-WebRequest, DownloadFile, URLs).

Zero file deletions (del, rmdir, Remove-Item).

Zero startup/persistence entries (CurrentVersion\Run, schtasks).

Zero security changes (never touches Windows Defender or Core Isolation).

Only local APIs: Every native call goes straight to documented Windows libraries (kernel32.dll, user32.dll, psapi.dll, ntdll.dll). The single iex call at the top strictly executes the PowerShell section inside that same file after its marker line.

Full restoration: All changes made during a session (power plan, timer resolution, foreground priority, and EcoQoS state) are reverted in the finally block on exit.

## HONEST EXPECTATIONS

Let's be real: no script can magically double your FPS or add fake hardware.

What SnapHUD actually improves is:

- System responsiveness and smoothness (especially on laptops and 8-16 GB PCs)

- 1% lows and fewer random micro-stutters caused by background apps fighting for CPU cores or RAM

- Power/thermal consistency (keeps clocks up on AC, backs off on battery)

- Freeze recovery when a window stops responding

If your PC is already plugged in, cool, and running only a single game with tons of free RAM, raw average FPS gains will be small (around 0%-3%). Where it shines is keeping real-world gaming with Discord, browsers, and Windows background tasks open feeling fast and stable.

## REQUIREMENTS

- Windows 10 or Windows 11 (64-bit)

Windows PowerShell 5.1 (built into Windows by default) or PowerShell 7+

- Admin rights are optional (only required for PresentMon, some thermal sensors, and boosting elevated processes)

## IDEAS / ROADMAP

- External games.txt config so you don't have to edit the .bat file to add games

- Optional hud_history.csv auto-logger to compare sessions over time

- Compact translucent always-on-top corner overlay mode (WPF)

- Standalone compiled lightweight build once the feature set settles

## LICENSE

MIT License - free to use, modify, learn from, and share.[VirusTotal report](https://www.virustotal.com/gui/home/upload)
<img width="3461" height="383" alt="image" src="https://github.com/user-attachments/assets/730c0c83-ed86-431a-990b-76fc697ea940" />
# SnapHUD (v1.0)

A lightweight, single-file Windows 10/11 gaming HUD, telemetry monitor, and background optimizer packed into one plain-text .bat file. Double-click it and it auto-detects your hardware, keeps background apps out of your game's way, trims unused RAM without lag spikes, and prints a full post-game report when you quit.

**No installers. No permanent registry edits. No hidden background services. Zero installs required.**

## WHY I BUILT THIS

Most "PC optimizer" tools online are either sketchy closed-source .exe files you can't inspect, or bloated apps that eat 200+ MB of RAM just to tell you your RAM is full.

I wanted something fast, transparent, and actually useful on my own laptop (Intel Core i7-1355U, 16 GB RAM, Intel Iris Xe, 60 Hz). Everything started as a simple PowerShell monitor, then slowly evolved into a zero-WMI Win32 tool using an alternate terminal buffer, 24-bit gradient bars, EcoQoS E-core steering, and a single double-click .bat launcher that anyone can run or read in Notepad.

## QUICK START

### For Regular Users (No Terminal Skills Needed)

Download SnapHUD (v1.0).bat from this repository.

Double-click SnapHUD (v1.0).bat.

If Windows shows a blue SmartScreen popup ("Windows protected your PC"), click More info -> Run anyway. This happens for custom .bat scripts downloaded from the internet.

Play your game. Press Q (or Ctrl+C) when you're done to restore every setting and see your Post-Game Session Report.

### For Power Users (Optional Admin Mode)
Right-click SnapHUD (v1.0).bat -> Run as administrator if you want:

Full priority and EcoQoS control on elevated apps

Access to ACPI thermal sensors (when exposed by your motherboard/laptop)

Live frame-time hooking if you install Intel PresentMon

## FEATURES

### Automatic Hardware Detection
Runs cleanly on any Windows 10 or Windows 11 PC without editing a single config line:

**CPU Topology** Automatically detects core/thread count. On Intel 12th, 13th, and 14th Gen hybrid CPUs (and Core Ultra), it calculates the exact P-Core vs E-Core split and shows both live. On AMD Ryzen or older non-hybrid Intel CPUs, it switches cleanly to a standard core/thread readout.

**RAM Scaling** Automatically adjusts gentle and panic trim thresholds based on your installed memory:

- **10 GB RAM or less** Gentle trim at 70%, panic at 88%

- **20 GB RAM or less** Gentle trim at 72%, panic at 90%

- **Over 20 GB RAM** Gentle trim at 80%, panic at 93%

**GPU Detection** Uses fast nvidia-smi for GPU utilization and temperature on NVIDIA systems, and falls back to Windows 3D engine counters + ACPI thermal zones on Intel and AMD systems.

**Laptop vs. Desktop** Detects battery status automatically via GetSystemPowerStatus.

### EcoQoS Background Steering (E)
On Windows 11, SnapHUD uses the official Win32 SetProcessInformation API (PROCESS_POWER_THROTTLING_EXECUTION_SPEED) to place heavy background apps (browsers, launchers, updaters) into Efficiency Mode (EcoQoS) while a game is focused.

Keeps your fast P-cores clear for your game without risky hard CPU affinity locks (which some anti-cheats dislike).

Immediately restores any app the moment you alt-tab back to it or close the game.

Restores all apps automatically when you press Q.

### Gentle Rolling RAM Cleaner (C / T)
Instead of calling EmptyWorkingSet on 50 processes at once (which causes a massive burst of hard page faults and a noticeable stutter), SnapHUD trims only the top 2 largest idle background apps every 10 seconds when RAM crosses your gentle threshold:

- Skips the foreground game/window.

- Skips protected Windows, audio, GPU driver, and Discord processes.

- Applies a 45-second per-app cooldown so the same app isn't constantly reloaded.

- Pauses automatic gentle trims whenever total CPU load is 85% or higher (unless RAM hits the panic threshold).

- Still gives you a manual T key whenever you want to trim right now.

### AC-Aware Power Plan and 0.5 ms Timer (H)

Switches to Ultimate Performance (reusing an existing plan instead of creating duplicates) when plugged in.

Automatically reverts to your original power plan if you unplug a laptop charger, preventing unnecessary battery drain and thermal throttling.

Optionally enables 0.5 ms kernel timer resolution (NtSetTimerResolution) while plugged in or in Game Mode, and cleanly releases it on exit.

### Adaptive Freeze Watchdog
Uses Win32 IsHungAppWindow (a non-blocking kernel flag instead of slow message-queue polling) so a frozen game can never freeze the HUD itself:

Adaptive hang timer scales down under heavy load (20s normal, 18s busy, 15s critical).

Lowers the hung app's priority and trims background RAM if a full deadlock is detected.

Automatically restarts explorer.exe if your Windows taskbar crashes.

Optional GPU driver reset (Win+Ctrl+Shift+B) behind the G key (off by default so it can't unexpectedly crash DX11/DX12 games).

### Low-Overhead Live Telemetry

Runs inside the alternate screen buffer (like htop/btop) so your terminal scrollback stays completely untouched when you exit.

Flushes each frame in a single StringBuilder write with 24-bit TrueColor ANSI gradient bars.

Uses C# EnumWindows instead of scanning all 200-400 background processes every frame.

Moves slow sensors (GPU %, Temp, Ping, optional PresentMon) into a background runspace so the main UI loop stays crisp (around 1-3 ms typical overhead).

Live meters included:

- CPU %, Peak %, and Sparkline

- Live P-Core vs E-Core split (Intel hybrid CPUs)

- Live CPU GHz and Peak GHz

- RAM %, Peak %, Hardware Speed (MT/s), and live Pages/sec pressure

- GPU 3D % and Peak %

- Disk Read/Write (MB/s)

- Network Download/Upload (MB/s)

- Live Ping and Jitter (1.1.1.1) + drop counter

- Kernel process / thread / handle counts (GetPerformanceInfo)

- [THROTTLE] badge when CPU load is 60% or higher and clock drops below 92% of base

- SnapHUD's own live RAM usage (HUD: XXM) and tick latency (ms)

### Full Post-Game Session Report
When you press Q (or Ctrl+C), SnapHUD cleanly exits the alternate screen buffer and prints a complete session recap:

- Session duration, sample count, AC vs. Battery time, and Game Mode time

- Total CPU avg/peak and total time throttled

- P-Core and E-Core averages and peaks (on hybrid Intel CPUs)

- Clock speed min / avg / peak (GHz)

- RAM avg/peak, MT/s speed, and peak Pages/sec

- Total RAM trim passes, MB reclaimed, EcoQoS steers, and watchdog rescues

- GPU avg/peak and FPS stats (when PresentMon is active)

- Peak disk read/write speeds

- Total network MB downloaded/uploaded + Ping min/avg/max/jitter/drops

- Top CPU app and top RAM app of the session

- SnapHUD's average tick latency and final RAM footprint

- Read-only Windows 11 gaming tips (checks Game Mode, Game Bar background capture, and Optimizations for Windowed Games without changing any of them)

## LIVE CONTROLS AND HOTKEYS

| Key | Action |
| --- | --- |

| **T** | Trigger a manual RAM trim right now
 |

| **C** | Toggle automatic rolling RAM cleaning ON/OFF
 |

| **E** | Toggle EcoQoS background steering ON/OFF
 |

| **A** | Toggle Auto-Game Mode ON/OFF
 |

| **B** | Toggle AboveNormal priority boost on the active window
 |

| **H** | Toggle the 0.5 ms kernel timer ON/OFF (AC / desktops only)
 |

| **G** | Arm/disarm automatic GPU driver reset (Win+Ctrl+Shift+B)
 |

| **S** | Cycle the app table sort order: RAM -> CPU -> FPS
 |

| **R** | Reset all session peaks, averages, and timers
 |

| **P** | Pause / Resume screen updates
 |

| **Q** | Quit cleanly, restore every setting, and print the Post-Game Report
 |


Closing the window or pressing Ctrl+C also triggers the cleanup block.

## CUSTOMIZING YOUR GAME LIST

By default, Auto-Game Mode (A) recognizes:
RobloxPlayerBeta, javaw, Minecraft.Windows, VALORANT-Win64-Shipping, FortniteClient-Win64-Shipping, cs2, RocketLeague, LeagueClient, Overwatch, GenshinImpact, gta5, Terraria.

To add your own games:

1. Open SnapHUD (v1.0).bat in Notepad.
2. Find $GameList near the top.
3. Add your game's process name (without .exe), matching what shows in Task Manager -> Details.
4. Save the file.

## OPTIONAL: REAL FPS TRACKING WITH INTEL PRESENTMON

SnapHUD includes an optional hook for Intel PresentMon (PresentMon.exe):

Grab the standalone console release (PresentMon-x64.exe) from the official GameTechDev/PresentMon GitHub Releases page.

Rename it to PresentMon.exe and place it in C:\Windows\System32\ (or anywhere on your system PATH).

Run SnapHUD (v1.0).bat as Administrator.

Note: Games render straight into the FPS column; browsers often render WebGL in a separate hidden GPU child process whose PID doesn't match the visible window.

## SAFETY AND HOW TO VERIFY IT YOURSELF

You should never blindly run random .bat files from the internet. Here's how to verify SnapHUD in under a minute:

Read the entire source: Right-click SnapHUD (v1.0).bat -> Edit (Notepad). It is 100% plain text, with no compiled blobs, no Base64 strings, and no obfuscation.

Search (Ctrl+F) for red flags:

Zero web downloads (curl, wget, Invoke-WebRequest, DownloadFile, URLs).

Zero file deletions (del, rmdir, Remove-Item).

Zero startup/persistence entries (CurrentVersion\Run, schtasks).

Zero security changes (never touches Windows Defender or Core Isolation).

Only local APIs: Every native call goes straight to documented Windows libraries (kernel32.dll, user32.dll, psapi.dll, ntdll.dll). The single iex call at the top strictly executes the PowerShell section inside that same file after its marker line.

Full restoration: All changes made during a session (power plan, timer resolution, foreground priority, and EcoQoS state) are reverted in the finally block on exit.

## HONEST EXPECTATIONS

Let's be real: no script can magically double your FPS or add fake hardware.

What SnapHUD actually improves is:

- System responsiveness and smoothness (especially on laptops and 8-16 GB PCs)

- 1% lows and fewer random micro-stutters caused by background apps fighting for CPU cores or RAM

- Power/thermal consistency (keeps clocks up on AC, backs off on battery)

- Freeze recovery when a window stops responding

If your PC is already plugged in, cool, and running only a single game with tons of free RAM, raw average FPS gains will be small (around 0%-3%). Where it shines is keeping real-world gaming with Discord, browsers, and Windows background tasks open feeling fast and stable.

## REQUIREMENTS

- Windows 10 or Windows 11 (64-bit)

Windows PowerShell 5.1 (built into Windows by default) or PowerShell 7+

- Admin rights are optional (only required for PresentMon, some thermal sensors, and boosting elevated processes)

## IDEAS / ROADMAP

- External games.txt config so you don't have to edit the .bat file to add games

- Optional hud_history.csv auto-logger to compare sessions over time

- Compact translucent always-on-top corner overlay mode (WPF)

- Standalone compiled lightweight build once the feature set settles

## LICENSE

MIT License - free to use, modify, learn from, and share.
