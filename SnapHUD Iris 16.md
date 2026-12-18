# SnapHUD Intel Iris Edition

A specialized edition of SnapHUD built for Intel-powered laptops with integrated graphics.

Designed around 12th and 13th Gen Intel Core processors, Intel Iris Xe Graphics, and 16 GB of RAM, this edition focuses on lightweight gaming monitoring and performance management for everyday laptop gaming.

## Why this edition exists

Integrated graphics share system memory and power resources with the CPU. On a laptop, gaming performance can also change depending on battery mode, temperature, and background activity.

SnapHUD Intel Iris Edition focuses on this kind of setup. It brings performance information together in one readable HUD so you can see what your laptop is doing while you play.

Whether you're playing Minecraft, Roblox, Terraria, or another game, the goal is to make performance easier to understand and manage.

## Target hardware

| Component | Designed for |
| --- | --- |
| CPU | 12th and 13th Gen Intel Core |
| Graphics | Intel Iris Xe Graphics |
| RAM | 16 GB |
| Device | Windows laptops with integrated graphics |
| Operating system | Windows 10 / Windows 11 |

This edition is tuned around the target configuration. Other hardware may work, but compatibility and performance can vary. Intel Core generation alone does not guarantee Iris Xe graphics support.

## Features

### Live performance HUD

Keep important system measurements together in a lightweight terminal dashboard.

The main SnapHUD project includes monitoring for

- CPU utilization and estimated clock speed
- CPU core information on supported hardware
- RAM usage and available memory
- Intel integrated GPU utilization where Windows exposes the required counters
- Disk activity
- Network activity and connection latency
- Battery and AC power status

Some measurements depend on your Windows version, hardware, and available sensors.

### Laptop-focused performance management

This edition is designed with laptop gaming in mind.

The main SnapHUD project includes optional performance management features such as

- AC-aware power plan switching
- Background application efficiency management through Windows EcoQoS
- Optional working-set trimming
- Foreground application priority adjustments
- Detection of unresponsive windows

Actual results depend on your system and workload. Working-set trimming can cause applications to reload memory and may introduce stutters. Test optional settings individually and leave them disabled if they make performance worse.

### Gaming session reports

Review your performance after a gaming session.

SnapHUD's session reporting includes averages and peaks for available measurements, helping you spot patterns such as high memory usage or sustained CPU load.

### Optional FPS monitoring

The main SnapHUD project supports optional integration with Intel PresentMon for frame measurements.

PresentMon is a separate tool. Available metrics depend on the installed version and integration.

Get it from the [official Intel PresentMon repository](https://github.com/GameTechDev/PresentMon).

## Quick start

1. Download the Intel Iris Edition batch file from this repository.
2. Read the file in a text editor if you want to inspect its contents.
3. Double-click the batch file to launch SnapHUD.
4. Start your game.
5. Use the available HUD controls to adjust the display or optional features.
6. Quit from the HUD when you're finished and review the session report.

Start with normal user permissions. Some optional features may require additional permissions or compatible hardware.

## What to expect

SnapHUD is designed to help you understand system activity and experiment with supported performance settings.

It cannot add GPU memory, remove hardware limits, or guarantee higher FPS.

Integrated graphics use shared system RAM. Memory speed, cooling, laptop power limits, game settings, and the laptop manufacturer's configuration can all affect performance.

For a useful comparison, run the same game scene with the same settings and power source before and after changing an optional setting.

## Important notes

- Save your work before experimenting with performance settings.
- Use a trusted download from the project repository.
- Avoid changing several settings at once when comparing results.
- Some temperature readings may be unavailable or may represent a system thermal zone instead of the CPU or GPU itself.
- Power and priority changes can affect other applications. Check the session report and verify that your original settings are restored after quitting.
- This edition's behavior depends on the included script. Check the release notes for features supported by your specific version.

## Feedback

Have an Intel laptop with Iris Xe graphics and 16 GB of RAM?

If you try this edition, feedback is welcome.

When reporting a problem, please include

- Your Intel CPU model
- Your GPU name
- Your Windows version
- What happened
- Any relevant error message

Remove personal information from screenshots and logs before sharing them.

## License

SnapHUD is distributed under the MIT License. See the repository's license information for details.

## Thanks

Thanks for checking out SnapHUD Intel Iris Edition!

This edition is part of my ongoing work on SnapHUD, a project exploring lightweight gaming monitoring and performance tools for Windows.

If you find it useful, consider leaving a star or sharing your feedback.
