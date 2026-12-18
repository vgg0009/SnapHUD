$dir = Split-Path -Parent $PROFILE
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$scriptPath = Join-Path $dir 'GamingHUD.ps1'

@'
#Requires -Version 5.1
param(
    [int]$RefreshMs         = 600,
    [int]$RamGentlePct      = 72,
    [int]$RamPanicPct       = 90,
    [switch]$BoostPriority,
    [switch]$AllowGpuReset,
    [switch]$HalfMsTimer
)

$ErrorActionPreference = 'SilentlyContinue'

if (-not ('WinHUDXe5' -as [type])) {
    $cs = 'using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; ' +
          'public class WinInfoXe5 { public IntPtr Hwnd; public uint Pid; public string Title; public bool Hung; } ' +
          'public static class WinHUDXe5 { ' +
          'public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam); ' +
          '[StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)] public class MEMORYSTATUSEX { public uint dwLength; public uint dwMemoryLoad; public ulong ullTotalPhys; public ulong ullAvailPhys; public ulong ullTotalPageFile; public ulong ullAvailPageFile; public ulong ullTotalVirtual; public ulong ullAvailVirtual; public ulong ullAvailExtendedVirtual; public MEMORYSTATUSEX() { dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX)); } } ' +
          '[StructLayout(LayoutKind.Sequential)] public struct PERFORMANCE_INFORMATION { public uint cb; public IntPtr CommitTotal; public IntPtr CommitLimit; public IntPtr CommitPeak; public IntPtr PhysicalTotal; public IntPtr PhysicalAvailable; public IntPtr SystemCache; public IntPtr KernelTotal; public IntPtr KernelPaged; public IntPtr KernelNonpaged; public IntPtr PageSize; public uint HandleCount; public uint ProcessCount; public uint ThreadCount; } ' +
          '[StructLayout(LayoutKind.Sequential)] public struct PROCESS_POWER_THROTTLING_STATE { public uint Version; public uint ControlMask; public uint StateMask; } ' +
          '[StructLayout(LayoutKind.Sequential)] public struct FILETIME { public uint dwLowDateTime; public uint dwHighDateTime; } ' +
          '[StructLayout(LayoutKind.Sequential)] public struct SYSTEM_POWER_STATUS { public byte ACLineStatus; public byte BatteryFlag; public byte BatteryLifePercent; public byte SystemStatusFlag; public uint BatteryLifeTime; public uint BatteryFullLifeTime; } ' +
          '[DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool GlobalMemoryStatusEx([In, Out] MEMORYSTATUSEX lpBuffer); ' +
          '[DllImport("psapi.dll", SetLastError = true)] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool GetPerformanceInfo(out PERFORMANCE_INFORMATION pInfo, uint cb); ' +
          '[DllImport("kernel32.dll", SetLastError = true)] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool SetProcessInformation(IntPtr hProcess, int cls, ref PROCESS_POWER_THROTTLING_STATE state, uint size); ' +
          '[DllImport("kernel32.dll", SetLastError = true)] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool GetSystemTimes(out FILETIME idle, out FILETIME kernel, out FILETIME user); ' +
          '[DllImport("kernel32.dll")] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool GetSystemPowerStatus(out SYSTEM_POWER_STATUS sps); ' +
          '[DllImport("ntdll.dll", SetLastError = true)] public static extern int NtSetTimerResolution(uint desired, bool set, out uint current); ' +
          '[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow(); ' +
          '[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid); ' +
          '[DllImport("user32.dll")] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool IsHungAppWindow(IntPtr hWnd); ' +
          '[DllImport("user32.dll")] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool IsWindowVisible(IntPtr hWnd); ' +
          '[DllImport("user32.dll")] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam); ' +
          '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowTextLength(IntPtr hWnd); ' +
          '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount); ' +
          '[DllImport("psapi.dll")] [return: MarshalAs(UnmanagedType.Bool)] public static extern bool EmptyWorkingSet(IntPtr hProc); ' +
          '[DllImport("kernel32.dll")] public static extern IntPtr GetCurrentProcess(); ' +
          '[DllImport("user32.dll")] public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr extra); ' +
          '[DllImport("kernel32.dll", SetLastError = true)] public static extern IntPtr GetStdHandle(int nStdHandle); ' +
          '[DllImport("kernel32.dll", SetLastError = true)] public static extern bool GetConsoleMode(IntPtr h, out uint mode); ' +
          '[DllImport("kernel32.dll", SetLastError = true)] public static extern bool SetConsoleMode(IntPtr h, uint mode); ' +
          'public static bool SetEcoQoS(IntPtr hProc, bool enable) { PROCESS_POWER_THROTTLING_STATE s = new PROCESS_POWER_THROTTLING_STATE(); s.Version = 1; s.ControlMask = 1; s.StateMask = enable ? 1u : 0u; return SetProcessInformation(hProc, 4, ref s, (uint)Marshal.SizeOf(typeof(PROCESS_POWER_THROTTLING_STATE))); } ' +
          'public static void EnableVT() { try { IntPtr h = GetStdHandle(-11); uint m; if (GetConsoleMode(h, out m)) { SetConsoleMode(h, m | 0x0004); } } catch {} } ' +
          'public static List<WinInfoXe5> GetTopWindows() { List<WinInfoXe5> list = new List<WinInfoXe5>(24); HashSet<uint> seen = new HashSet<uint>(); EnumWindows(delegate(IntPtr hWnd, IntPtr lParam) { if (!IsWindowVisible(hWnd)) { return true; } int len = GetWindowTextLength(hWnd); if (len <= 0) { return true; } uint pid; GetWindowThreadProcessId(hWnd, out pid); if (pid == 0 || seen.Contains(pid)) { return true; } StringBuilder sb = new StringBuilder(len + 1); GetWindowText(hWnd, sb, sb.Capacity); string title = sb.ToString(); if (title == "Program Manager") { return true; } seen.Add(pid); WinInfoXe5 w = new WinInfoXe5(); w.Hwnd = hWnd; w.Pid = pid; w.Title = title; w.Hung = IsHungAppWindow(hWnd); list.Add(w); return true; }, IntPtr.Zero); return list; } ' +
          'private static ulong _lastIdle, _lastKernel, _lastUser; ' +
          'private static ulong ToU64(FILETIME ft) { return ((ulong)ft.dwHighDateTime << 32) | ft.dwLowDateTime; } ' +
          'public static int GetCpuPercent() { FILETIME i, k, u; if (!GetSystemTimes(out i, out k, out u)) { return 0; } ulong idle = ToU64(i), kernel = ToU64(k), user = ToU64(u); ulong iDiff = idle - _lastIdle, kDiff = kernel - _lastKernel, uDiff = user - _lastUser; _lastIdle = idle; _lastKernel = kernel; _lastUser = user; ulong total = kDiff + uDiff; if (total == 0) { return 0; } double pct = (total - iDiff) * 100.0 / total; if (pct < 0) { pct = 0; } if (pct > 100) { pct = 100; } return (int)Math.Round(pct); } ' +
          'public static void ResetGpuDriver() { const uint KEYUP = 0x0002; byte[] keys = new byte[] { 0x5B, 0x11, 0x10, 0x42 }; try { for (int i = 0; i < keys.Length; i++) { keybd_event(keys[i], 0, 0, UIntPtr.Zero); } } finally { for (int i = keys.Length - 1; i >= 0; i--) { keybd_event(keys[i], 0, KEYUP, UIntPtr.Zero); } } } }'
    Add-Type -TypeDefinition $cs
}

[WinHUDXe5]::EnableVT()

$E    = [char]27
$RST  = "$E[0m"; $BOLD = "$E[1m"; $DIM = "$E[2m"; $WHT = "$E[97m"; $GRY = "$E[90m"
$CYN  = "$E[38;2;0;220;255m"; $GRN = "$E[38;2;45;235;135m"; $YLW = "$E[38;2;255;205;65m"
$RED  = "$E[38;2;255;75;95m"; $MAG = "$E[38;2;195;110;255m"; $EOL = "$E[K"
$Sparks  = @('▁','▂','▃','▄','▅','▆','▇','█')
$Threads = [Environment]::ProcessorCount

$Protected = [System.Collections.Generic.HashSet[string]]::new(
    [string[]]@('System','Idle','csrss','dwm','explorer','svchost','powershell','WindowsTerminal','ApplicationFrameHost','audiodg','igfxEM','igfxCUIService','IntelGraphicsSoftware','conhost','wininit','services','lsass','Discord'),
    [System.StringComparer]::OrdinalIgnoreCase
)

$GameProcs = [System.Collections.Generic.HashSet[string]]::new(
    [string[]]@('RobloxPlayerBeta','javaw','Minecraft.Windows','VALORANT-Win64-Shipping','FortniteClient-Win64-Shipping','cs2','RocketLeague','LeagueClient','Overwatch','GenshinImpact','gta5','Terraria'),
    [System.StringComparer]::OrdinalIgnoreCase
)

function Rgb([int]$r, [int]$g, [int]$b) { return "$E[38;2;$r;$g;${b}m" }

function Get-GradientColor([double]$t) {
    $c = [math]::Max(0, [math]::Min(1, $t))
    if ($c -lt 0.5) {
        $u = $c * 2.0
        return Rgb ([int](45 + 210 * $u)) ([int](235 - 30 * $u)) ([int](135 - 70 * $u))
    } else {
        $u = ($c - 0.5) * 2.0
        return Rgb 255 ([int](205 - 130 * $u)) ([int](65 + 30 * $u))
    }
}

function Get-GradBar([double]$pct, [int]$len = 22) {
    $c = [math]::Max(0, [math]::Min(100, $pct))
    $f = [int][math]::Floor(($c / 100.0) * $len)
    $out = [System.Text.StringBuilder]::new(220)
    for ($i = 0; $i -lt $len; $i++) {
        if ($i -lt $f) {
            [void]$out.Append((Get-GradientColor ($i / [double][math]::Max(1, $len - 1))))
            [void]$out.Append('█')
        } else { [void]$out.Append("$GRY░") }
    }
    [void]$out.Append($RST)
    return $out.ToString()
}

function Get-Mem {
    $m = [WinHUDXe5+MEMORYSTATUSEX]::new()
    [void][WinHUDXe5]::GlobalMemoryStatusEx($m)
    [pscustomobject]@{
        TotalGB = [math]::Round($m.ullTotalPhys / 1GB, 1)
        UsedGB  = [math]::Round(($m.ullTotalPhys - $m.ullAvailPhys) / 1GB, 1)
        FreeMB  = [math]::Round($m.ullAvailPhys / 1MB, 0)
        Pct     = [int]$m.dwMemoryLoad
    }
}

function Get-KernelStats {
    $pi = [WinHUDXe5+PERFORMANCE_INFORMATION]::new()
    $sz = [uint32][System.Runtime.InteropServices.Marshal]::SizeOf([type][WinHUDXe5+PERFORMANCE_INFORMATION])
    if ([WinHUDXe5]::GetPerformanceInfo([ref]$pi, $sz)) {
        [pscustomobject]@{ Procs = $pi.ProcessCount; Threads = $pi.ThreadCount; Handles = $pi.HandleCount }
    } else {
        [pscustomobject]@{ Procs = 0; Threads = 0; Handles = 0 }
    }
}

function Get-PowerState {
    $s = [WinHUDXe5+SYSTEM_POWER_STATUS]::new()
    if (-not [WinHUDXe5]::GetSystemPowerStatus([ref]$s)) {
        return [pscustomobject]@{ OnAC = $true; Text = 'AC' }
    }
    $onAc = ($s.ACLineStatus -eq 1)
    $pct  = if ($s.BatteryLifePercent -le 100) { " $($s.BatteryLifePercent)%" } else { '' }
    [pscustomobject]@{ OnAC = $onAc; Text = "$(if ($onAc) {'AC'} else {'BAT'})$pct" }
}

function Get-NetBytes {
    $rx = [long]0; $tx = [long]0
    foreach ($ni in [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
        if ($ni.OperationalStatus -eq 'Up' -and $ni.NetworkInterfaceType -ne 'Loopback') {
            $st = $ni.GetIPStatistics()
            $rx += $st.BytesReceived; $tx += $st.BytesSent
        }
    }
    return @($rx, $tx)
}

function Add-Hist($q, [double]$pct, [int]$max = 16) {
    $q.Enqueue($Sparks[[math]::Min(7, [math]::Max(0, [math]::Floor($pct / 12.5)))])
    if ($q.Count -gt $max) { [void]$q.Dequeue() }
}

function Fmt-Sec([double]$sec) {
    return [TimeSpan]::FromSeconds([math]::Max(0, [math]::Round($sec))).ToString('hh\:mm\:ss')
}

# Read-only Windows 11 gaming settings audit
$winTips = @()
$gmVal = (Get-ItemProperty 'HKCU:\Software\Microsoft\GameBar' -Name 'AutoGameModeEnabled' -ErrorAction SilentlyContinue).AutoGameModeEnabled
if ($gmVal -eq 0) { $winTips += 'Enable Game Mode (Settings > Gaming > Game Mode)' }
$capVal = (Get-ItemProperty 'HKCU:\System\GameConfigStore' -Name 'GameDVR_Enabled' -ErrorAction SilentlyContinue).GameDVR_Enabled
if ($capVal -eq 1) { $winTips += 'Turn off Game Bar background capture (Settings > Gaming > Captures)' }
$hwVal = (Get-ItemProperty 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences' -Name 'DirectXUserGlobalSettings' -ErrorAction SilentlyContinue).DirectXUserGlobalSettings
if (-not ($hwVal -match 'SwapEffectUpgradeEnable=1')) { $winTips += 'Enable Optimizations for windowed games (Settings > System > Display > Graphics)' }

$cpuCim  = Get-CimInstance Win32_Processor | Select-Object -First 1
$maxClk  = if ($cpuCim.MaxClockSpeed -gt 0) { [int]$cpuCim.MaxClockSpeed } else { 1700 }
$ramInfo = Get-CimInstance Win32_PhysicalMemory | Select-Object -First 1
$ramMTs  = if ($ramInfo.ConfiguredClockSpeed -gt 0) { [int]$ramInfo.ConfiguredClockSpeed } elseif ($ramInfo.Speed -gt 0) { [int]$ramInfo.Speed } else { 0 }
$ramTag  = if ($ramMTs -gt 0) { "$ramMTs MT/s" } else { 'N/A' }
$hz      = 60

$perfClk  = try { $c = [System.Diagnostics.PerformanceCounter]::new('Processor Information', '% Processor Performance', '_Total'); [void]$c.NextValue(); $c } catch { $null }
$pageCnt  = try { $c = [System.Diagnostics.PerformanceCounter]::new('Memory', 'Pages/sec'); [void]$c.NextValue(); $c } catch { $null }
$diskRead = try { $c = [System.Diagnostics.PerformanceCounter]::new('PhysicalDisk', 'Disk Read Bytes/sec', '_Total'); [void]$c.NextValue(); $c } catch { $null }
$diskWrt  = try { $c = [System.Diagnostics.PerformanceCounter]::new('PhysicalDisk', 'Disk Write Bytes/sec', '_Total'); [void]$c.NextValue(); $c } catch { $null }

$pCounters = @(); $eCounters = @()
for ($ti = 0; $ti -lt [math]::Min(4, $Threads); $ti++) {
    try { $pc = [System.Diagnostics.PerformanceCounter]::new('Processor', '% Processor Time', "$ti"); [void]$pc.NextValue(); $pCounters += $pc } catch {}
}
for ($ti = 4; $ti -lt $Threads; $ti++) {
    try { $ec = [System.Diagnostics.PerformanceCounter]::new('Processor', '% Processor Time', "$ti"); [void]$ec.NextValue(); $eCounters += $ec } catch {}
}

[System.GC]::Collect()
[void][WinHUDXe5]::EmptyWorkingSet([WinHUDXe5]::GetCurrentProcess())

[Console]::Write("$E[?1049h$E[2J$E[H$E[?25l")
$selfProc = Get-Process -Id $PID
try { $selfProc.PriorityClass = 'Normal' } catch {}
$hudMB = [math]::Round($selfProc.WorkingSet64 / 1MB, 1)

$origPlan = (powercfg /getactivescheme) -replace '.*GUID:\s*([a-f0-9-]+).*', '$1'
$ultPlan  = (powercfg /list | Select-String 'Ultimate Performance' | Select-Object -First 1) -replace '.*GUID:\s*([a-f0-9-]+).*', '$1'
if (-not $ultPlan) {
    powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>$null | Out-Null
    $ultPlan = (powercfg /list | Select-String 'Ultimate Performance' | Select-Object -First 1) -replace '.*GUID:\s*([a-f0-9-]+).*', '$1'
}

$planActive = 'ORIG'; $curRes = [uint32]0; $timerOn = $false
$doBoost = [bool]$BoostPriority; $doGpuReset = [bool]$AllowGpuReset; $wantTimer = [bool]$HalfMsTimer
$autoClean = $true; $autoGame = $true; $doEcoSteer = $true; $paused = $false
$sortModes = @('RAM', 'CPU', 'FPS'); $sortIdx = 0
$ecoPids = @{}

$shared = [hashtable]::Synchronized(@{
    Gpu = 0; Temp = '...'; Ping = -1; Jitter = 0; Stop = $false;
    PmActive = $false; FpsMap = [hashtable]::Synchronized(@{})
})

$sensorPs = [powershell]::Create()
[void]$sensorPs.AddScript({
    param($s)
    $pmCmd = Get-Command PresentMon, PresentMon64, presentmon -ErrorAction SilentlyContinue | Select-Object -First 1
    $pmProc = $null
    if ($pmCmd) {
        try {
            $psi = [System.Diagnostics.ProcessStartInfo]::new($pmCmd.Source, '--output_stdout --stop_existing_session --no_console_stats --terminate_on_proc_exit')
            $psi.RedirectStandardOutput = $true; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
            $pmProc = [System.Diagnostics.Process]::Start($psi)
            $s.PmActive = $true
        } catch {}
    }
    $pinger = [System.Net.NetworkInformation.Ping]::new()
    $lastPing = -1
    while (-not $s.Stop) {
        try {
            if ($pmProc -and -not $pmProc.HasExited) {
                $reads = 0
                while ($reads -lt 64 -and $pmProc.StandardOutput.Peek() -ge 0) {
                    $line = $pmProc.StandardOutput.ReadLine()
                    if ($line -match '^\s*[^,]+,(\d+),.*?,(\d+\.\d+),') {
                        $pidVal = [int]$matches[1]; $msFrame = [double]$matches[2]
                        if ($msFrame -gt 0.1) { $s.FpsMap[$pidVal] = [int][math]::Round(1000.0 / $msFrame) }
                    }
                    $reads++
                }
            }
            $rep = $pinger.Send('1.1.1.1', 800)
            if ($rep.Status -eq 'Success') {
                $ms = [int]$rep.RoundtripTime
                if ($lastPing -ge 0) { $s.Jitter = [math]::Abs($ms - $lastPing) }
                $lastPing = $ms; $s.Ping = $ms
            } else { $s.Ping = -2 }
            $gRaw = (Get-Counter '\GPU Engine(*engtype_3D)\Utilization Percentage' -ErrorAction SilentlyContinue).CounterSamples.CookedValue
            $s.Gpu = [int][math]::Min(100, ($gRaw | Measure-Object -Sum).Sum)
            $tRaw = (Get-CimInstance MSAcpi_ThermalZoneTemperature -Namespace 'root/wmi' -ErrorAction SilentlyContinue | Select-Object -First 1).CurrentTemperature
            $s.Temp = if ($tRaw) { "$([math]::Round(($tRaw / 10) - 273.15, 0))°C" } else { 'Locked' }
        } catch {}
        Start-Sleep -Seconds 3
    }
    $pinger.Dispose()
    if ($pmProc -and -not $pmProc.HasExited) { try { $pmProc.Kill() } catch {} }
}).AddArgument($shared)
$null = $sensorPs.BeginInvoke()

[void][WinHUDXe5]::GetCpuPercent()
$startTime = [DateTime]::Now
$startNet  = Get-NetBytes
$lastNet   = $startNet; $lastNetEnd = $startNet
$prevCpu   = @{}; $trimCooldown = @{}
$cpuHist   = [System.Collections.Generic.Queue[string]]::new()
$ramHist   = [System.Collections.Generic.Queue[string]]::new()
$gpuHist   = [System.Collections.Generic.Queue[string]]::new()
$ghzHist   = [System.Collections.Generic.Queue[string]]::new()
$sb        = [System.Text.StringBuilder]::new(6144)

$lastGentleTrim = [DateTime]::MinValue; $lastPanicTrim = [DateTime]::MinValue
$lastGpuReset = [DateTime]::MinValue; $lastSelfCheck = [DateTime]::Now
$lastSelfTrim = [DateTime]::Now; $lastExplorer = [DateTime]::Now
$lastEcoSweep = [DateTime]::MinValue; $lastBeat = [DateTime]::Now
$hangStart = $null; $hangPid = 0; $boostedPid = 0; $boostedOrig = $null
$trimCount = 0; $freedTotal = 0; $saves = 0; $ecoCount = 0

$pkCpu = 0; $pkRam = 0; $pkGpu = 0; $pkGhz = 0.0; $minGhz = 99.0
$pkP = 0; $pkE = 0; $sumP = 0.0; $sumE = 0.0
$sumCpu = 0.0; $sumGhz = 0.0; $sumRam = 0.0; $sumGpu = 0.0
$pkPg = 0; $pkDiskR = 0.0; $pkDiskW = 0.0
$sumPing = 0.0; $pingCnt = 0; $minPing = 9999; $pkPing = 0; $pkJitter = 0; $pingDrops = 0
$throttleSec = 0.0; $gameSec = 0.0; $acSec = 0.0
$topCpuApp = '—'; $topCpuVal = 0.0; $topRamApp = '—'; $topRamVal = 0
$fpsSum = 0.0; $fpsCnt = 0; $pkFps = 0; $minFps = 9999
$tickSum = 0.0; $tickCnt = 0; $loopMs = 0
$lastEvent = "Ready (i7-1355U | $ramTag | EcoQoS E-Core Steering ON)"
$forceTrim = $false; $gameModeActive = $false

function Restore-EcoPids {
    foreach ($epid in @($ecoPids.Keys)) {
        try {
            $ep = Get-Process -Id $epid -ErrorAction SilentlyContinue
            if ($ep) { [void][WinHUDXe5]::SetEcoQoS($ep.Handle, $false); $ep.Dispose() }
        } catch {}
        $ecoPids.Remove($epid)
    }
}

try {
    while ($true) {
        while ([Console]::KeyAvailable) {
            switch ([Console]::ReadKey($true).Key) {
                'Q' { throw 'USER_QUIT' }
                'T' { $forceTrim = $true }
                'E' {
                    $doEcoSteer = -not $doEcoSteer
                    if (-not $doEcoSteer) { Restore-EcoPids }
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') E-Core Steering -> $(if ($doEcoSteer) {'ON'} else {'OFF'})"
                }
                'C' {
                    $autoClean = -not $autoClean
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') Auto-Clean -> $(if ($autoClean) {'ON'} else {'OFF'})"
                }
                'A' {
                    $autoGame = -not $autoGame
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') Auto-Game Profile -> $(if ($autoGame) {'ON'} else {'OFF'})"
                }
                'S' {
                    $sortIdx = ($sortIdx + 1) % $sortModes.Count
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') Sort -> $($sortModes[$sortIdx])"
                }
                'R' {
                    $pkCpu = 0; $pkRam = 0; $pkGpu = 0; $pkGhz = 0.0; $minGhz = 99.0
                    $pkP = 0; $pkE = 0; $sumP = 0.0; $sumE = 0.0
                    $sumCpu = 0.0; $sumGhz = 0.0; $sumRam = 0.0; $sumGpu = 0.0
                    $pkPg = 0; $pkDiskR = 0.0; $pkDiskW = 0.0
                    $sumPing = 0.0; $pingCnt = 0; $minPing = 9999; $pkPing = 0; $pkJitter = 0; $pingDrops = 0
                    $throttleSec = 0.0; $gameSec = 0.0; $acSec = 0.0
                    $topCpuApp = '—'; $topCpuVal = 0.0; $topRamApp = '—'; $topRamVal = 0
                    $fpsSum = 0.0; $fpsCnt = 0; $pkFps = 0; $minFps = 9999
                    $tickSum = 0.0; $tickCnt = 0; $startTime = [DateTime]::Now
                    $startNet = Get-NetBytes; $lastNet = $startNet
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') Session stats reset"
                }
                'H' {
                    $wantTimer = -not $wantTimer
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') 0.5ms Timer (AC) -> $(if ($wantTimer) {'ON'} else {'OFF'})"
                }
                'B' {
                    $doBoost = -not $doBoost
                    if (-not $doBoost -and $boostedPid -ne 0 -and $boostedOrig) {
                        try { $bp = Get-Process -Id $boostedPid -ErrorAction SilentlyContinue; if ($bp) { $bp.PriorityClass = $boostedOrig; $bp.Dispose() } } catch {}
                        $boostedPid = 0; $boostedOrig = $null
                    }
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') Priority Boost -> $(if ($doBoost) {'ON'} else {'OFF'})"
                }
                'G' {
                    $doGpuReset = -not $doGpuReset
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') Auto GPU Reset -> $(if ($doGpuReset) {'ARMED'} else {'OFF'})"
                }
                'P' {
                    $paused = -not $paused
                    $lastEvent = "$(Get-Date -f 'HH:mm:ss') $(if ($paused) {'Paused'} else {'Resumed'})"
                }
            }
        }
        if ($paused) { Start-Sleep -Milliseconds 150; continue }

        $tStart   = [DateTime]::Now
        $driftSec = [math]::Max(0.05, ($tStart - $lastBeat).TotalSeconds)
        $lastBeat = $tStart

        $pwr = Get-PowerState
        if ($pwr.OnAC) { $acSec += $driftSec }

        $fgHwnd = [WinHUDXe5]::GetForegroundWindow()
        $fgPid  = [uint32]0
        [void][WinHUDXe5]::GetWindowThreadProcessId($fgHwnd, [ref]$fgPid)
        $fgProc = if ($fgPid -gt 0) { Get-Process -Id ([int]$fgPid) -ErrorAction SilentlyContinue } else { $null }
        $fgName = if ($fgProc) { $fgProc.ProcessName } else { 'Desktop' }

        # Un-throttle focused app immediately if it was steered to E-cores
        if ($ecoPids.ContainsKey([int]$fgPid) -and $fgProc) {
            try { [void][WinHUDXe5]::SetEcoQoS($fgProc.Handle, $false) } catch {}
            $ecoPids.Remove([int]$fgPid)
        }

        $inGame = ($autoGame -and $GameProcs.Contains($fgName))
        if ($inGame) { $gameSec += $driftSec }
        if ($inGame -and -not $gameModeActive) {
            $gameModeActive = $true
            $lastEvent = "$(Get-Date -f 'HH:mm:ss') GAME MODE ON: $fgName"
        } elseif (-not $inGame -and $gameModeActive) {
            $gameModeActive = $false
            Restore-EcoPids
            $lastEvent = "$(Get-Date -f 'HH:mm:ss') Game mode paused (restored E-core apps)"
        }

        $effBoost = ($doBoost -or $gameModeActive)
        $effTimer = (($wantTimer -or $gameModeActive) -and $pwr.OnAC)

        # Safe EcoQoS E-core steering for heavy background apps while gaming
        if ($doEcoSteer -and $gameModeActive -and ($tStart - $lastEcoSweep).TotalSeconds -ge 8) {
            $lastEcoSweep = $tStart
            $allP = Get-Process
            $steered = 0
            foreach ($ep in ($allP | Where-Object {
                $_.Id -ne $PID -and $_.Id -ne [int]$fgPid -and $_.WorkingSet64 -gt 80MB -and
                -not $Protected.Contains($_.ProcessName) -and -not $GameProcs.Contains($_.ProcessName) -and
                -not $ecoPids.ContainsKey($_.Id)
            } | Sort-Object WorkingSet64 -Descending | Select-Object -First 4)) {
                try {
                    if ([WinHUDXe5]::SetEcoQoS($ep.Handle, $true)) {
                        $ecoPids[$ep.Id] = $ep.ProcessName
                        $steered++; $ecoCount++
                    }
                } catch {}
            }
            foreach ($p in $allP) { $p.Dispose() }
            if ($steered -gt 0) { $lastEvent = "$(Get-Date -f 'HH:mm:ss') Steered $steered bg app(s) -> E-cores" }
        }

        if ($pwr.OnAC -and $ultPlan -and $planActive -ne 'ULT') {
            powercfg /setactive $ultPlan | Out-Null; $planActive = 'ULT'
            $lastEvent = "$(Get-Date -f 'HH:mm:ss') AC -> Ultimate Performance"
        } elseif (-not $pwr.OnAC -and $origPlan -and $planActive -ne 'ORIG') {
            powercfg /setactive $origPlan | Out-Null; $planActive = 'ORIG'
            $lastEvent = "$(Get-Date -f 'HH:mm:ss') Battery -> Reverted power plan"
        }
        if ($effTimer -ne $timerOn) {
            [void][WinHUDXe5]::NtSetTimerResolution(5000, $effTimer, [ref]$curRes)
            $timerOn = $effTimer
        }

        $cpu     = [WinHUDXe5]::GetCpuPercent()
        $perfPct = if ($perfClk) { $perfClk.NextValue() } else { 100 }
        $ghz     = [math]::Round(($maxClk * ($perfPct / 100.0)) / 1000.0, 2)
        if ($ghz -le 0) { $ghz = [math]::Round($maxClk / 1000.0, 2) }
        $ghzPct  = [math]::Min(100, ($ghz / 5.0) * 100.0)

        $pPct = 0; $ePct = 0
        if ($pCounters.Count -gt 0) {
            $ps = 0.0; foreach ($c in $pCounters) { $ps += $c.NextValue() }
            $pPct = [int][math]::Min(100, [math]::Max(0, [math]::Round($ps / $pCounters.Count)))
        }
        if ($eCounters.Count -gt 0) {
            $es = 0.0; foreach ($c in $eCounters) { $es += $c.NextValue() }
            $ePct = [int][math]::Min(100, [math]::Max(0, [math]::Round($es / $eCounters.Count)))
        }

        $throttled = ($cpu -ge 60 -and $ghz -lt 2.05)
        if ($throttled) { $throttleSec += $driftSec }

        $mem     = Get-Mem
        $ramPct  = $mem.Pct
        $pagesPs = if ($pageCnt) { [int][math]::Round($pageCnt.NextValue()) } else { 0 }
        $diskR   = if ($diskRead) { [math]::Round($diskRead.NextValue() / 1MB, 1) } else { 0 }
        $diskW   = if ($diskWrt)  { [math]::Round($diskWrt.NextValue() / 1MB, 1) } else { 0 }
        $gpu     = [int]$shared.Gpu
        $temp    = [string]$shared.Temp
        $pingMs  = [int]$shared.Ping
        $jitter  = [int]$shared.Jitter
        $kStats  = Get-KernelStats

        if ($cpu -gt $pkCpu) { $pkCpu = $cpu }
        if ($pPct -gt $pkP) { $pkP = $pPct }
        if ($ePct -gt $pkE) { $pkE = $ePct }
        if ($ramPct -gt $pkRam) { $pkRam = $ramPct }
        if ($gpu -gt $pkGpu) { $pkGpu = $gpu }
        if ($ghz -gt $pkGhz) { $pkGhz = $ghz }
        if ($ghz -lt $minGhz -and $ghz -gt 0.2) { $minGhz = $ghz }
        if ($pagesPs -gt $pkPg) { $pkPg = $pagesPs }
        if ($diskR -gt $pkDiskR) { $pkDiskR = $diskR }
        if ($diskW -gt $pkDiskW) { $pkDiskW = $diskW }
        if ($jitter -gt $pkJitter) { $pkJitter = $jitter }
        $sumCpu += $cpu; $sumP += $pPct; $sumE += $ePct; $sumGhz += $ghz; $sumRam += $ramPct; $sumGpu += $gpu
        if ($pingMs -ge 0) {
            $sumPing += $pingMs; $pingCnt++
            if ($pingMs -lt $minPing) { $minPing = $pingMs }
            if ($pingMs -gt $pkPing) { $pkPing = $pingMs }
        } elseif ($pingMs -eq -2) { $pingDrops++ }

        $curNet = Get-NetBytes
        $dlMB   = [math]::Max(0, [math]::Round((($curNet[0] - $lastNet[0]) / 1MB) / $driftSec, 2))
        $ulMB   = [math]::Max(0, [math]::Round((($curNet[1] - $lastNet[1]) / 1MB) / $driftSec, 2))
        $lastNet = $curNet; $lastNetEnd = $curNet

        if ($boostedPid -ne 0 -and ($boostedPid -ne [int]$fgPid -or -not $effBoost)) {
            try { $bp = Get-Process -Id $boostedPid -ErrorAction SilentlyContinue; if ($bp) { $bp.PriorityClass = $boostedOrig; $bp.Dispose() } } catch {}
            $boostedPid = 0; $boostedOrig = $null
        }

        $dynLimit = if ($cpu -gt 85 -or $ramPct -gt 85) { 15 } elseif ($cpu -gt 65 -or $ramPct -gt 70) { 18 } else { 20 }
        $hangSec  = 0
        if ($fgProc -and [int]$fgPid -ne $PID -and -not $Protected.Contains($fgName)) {
            if ([WinHUDXe5]::IsHungAppWindow($fgHwnd)) {
                if ($hangPid -ne [int]$fgPid -or -not $hangStart) { $hangPid = [int]$fgPid; $hangStart = $tStart }
                $hangSec = [math]::Round(($tStart - $hangStart).TotalSeconds, 1)
            } else {
                $hangStart = $null; $hangPid = 0
                if ($effBoost -and $boostedPid -ne [int]$fgPid) {
                    try {
                        $boostedOrig = $fgProc.PriorityClass
                        $fgProc.PriorityClass = 'AboveNormal'
                        $boostedPid = [int]$fgPid
                        $lastEvent = "$(Get-Date -f 'HH:mm:ss') Boosted $fgName -> AboveNormal"
                    } catch {}
                }
            }
        } else { $hangStart = $null; $hangPid = 0 }

        $sysFreeze = ($driftSec -ge $dynLimit)
        if ($hangSec -ge $dynLimit -or $sysFreeze) {
            if ($fgProc -and $hangSec -ge $dynLimit) {
                try { $fgProc.PriorityClass = 'Idle' } catch {}
                try { [void][WinHUDXe5]::EmptyWorkingSet($fgProc.Handle) } catch {}
            }
            foreach ($p in (Get-Process)) {
                if ($p.Id -ne $PID -and $p.Id -ne [int]$fgPid -and $p.WorkingSet64 -gt 40MB -and -not $Protected.Contains($p.ProcessName)) {
                    try { [void][WinHUDXe5]::EmptyWorkingSet($p.Handle) } catch {}
                }
                $p.Dispose()
            }
            if ($doGpuReset -and ($tStart - $lastGpuReset).TotalSeconds -gt 25) {
                [WinHUDXe5]::ResetGpuDriver(); $lastGpuReset = $tStart
            }
            $saves++; $hangStart = $null
            $lastEvent = "$(Get-Date -f 'HH:mm:ss') Rescue #$saves on $fgName"
        }
        if ($fgProc) { $fgProc.Dispose() }

        $doPanic  = ($autoClean -and $ramPct -ge $RamPanicPct -and ($tStart - $lastPanicTrim).TotalSeconds -ge 8)
        $doGentle = ($autoClean -and $ramPct -ge $RamGentlePct -and $cpu -lt 85 -and ($tStart - $lastGentleTrim).TotalSeconds -ge 10)
        if ($forceTrim -or $doPanic -or $doGentle) {
            $wasForce = $forceTrim; $forceTrim = $false
            $before = $mem.FreeMB
            $allP = Get-Process
            $candidates = $allP | Where-Object {
                $_.Id -ne $PID -and $_.Id -ne [int]$fgPid -and $_.WorkingSet64 -gt 60MB -and -not $Protected.Contains($_.ProcessName) -and
                ($wasForce -or $doPanic -or -not $trimCooldown.ContainsKey($_.Id) -or ($tStart - $trimCooldown[$_.Id]).TotalSeconds -ge 45)
            } | Sort-Object WorkingSet64 -Descending

            $picked = if ($wasForce -or $doPanic) { $candidates | Select-Object -First 10 } else { $candidates | Select-Object -First 2 }
            $trimmedNames = @()
            foreach ($tp in $picked) {
                try {
                    [void][WinHUDXe5]::EmptyWorkingSet($tp.Handle)
                    $trimCooldown[$tp.Id] = $tStart
                    $trimmedNames += $tp.ProcessName
                } catch {}
            }
            foreach ($p in $allP) { $p.Dispose() }

            if ($trimCooldown.Count -gt 64) {
                $stale = @($trimCooldown.Keys | Where-Object { ($tStart - $trimCooldown[$_]).TotalSeconds -gt 120 })
                foreach ($sk in $stale) { $trimCooldown.Remove($sk) }
            }

            if ($trimmedNames.Count -gt 0) {
                Start-Sleep -Milliseconds 20
                $gained = [math]::Max(0, (Get-Mem).FreeMB - $before)
                $freedTotal += $gained; $trimCount++
                if ($doPanic) { $lastPanicTrim = $tStart } else { $lastGentleTrim = $tStart }
                $tag = if ($doPanic) { 'PANIC' } elseif ($wasForce) { 'MANUAL' } else { 'GENTLE' }
                $lastEvent = "$(Get-Date -f 'HH:mm:ss') $tag ($($trimmedNames -join ',')) +$gained MB"
            }
        }

        if (($tStart - $lastSelfCheck).TotalSeconds -ge 5) {
            $lastSelfCheck = $tStart
            $selfProc.Refresh()
            $hudMB = [math]::Round($selfProc.WorkingSet64 / 1MB, 1)
        }
        if (($tStart - $lastSelfTrim).TotalSeconds -ge 25) {
            $lastSelfTrim = $tStart
            [System.GC]::Collect(0, [System.GCCollectionMode]::Optimized)
            [void][WinHUDXe5]::EmptyWorkingSet([WinHUDXe5]::GetCurrentProcess())
        }
        if (($tStart - $lastExplorer).TotalSeconds -ge 6) {
            $lastExplorer = $tStart
            if (-not (Get-Process -Name 'explorer' -ErrorAction SilentlyContinue)) {
                Start-Process 'explorer.exe'; $saves++
                $lastEvent = "$(Get-Date -f 'HH:mm:ss') Restarted explorer.exe"
            }
        }

        Add-Hist $cpuHist $cpu; Add-Hist $ghzHist $ghzPct; Add-Hist $ramHist $ramPct; Add-Hist $gpuHist $gpu

        $wins = [WinHUDXe5]::GetTopWindows()
        $newCpu = @{}; $fpsMap = $shared.FpsMap
        $rows = foreach ($w in $wins) {
            $p = Get-Process -Id ([int]$w.Pid) -ErrorAction SilentlyContinue
            if (-not $p) { continue }
            $curSec = try { $p.TotalProcessorTime.TotalSeconds } catch { 0 }
            $newCpu[$p.Id] = $curSec
            $appCpu = 0.0
            if ($prevCpu.ContainsKey($p.Id)) {
                $appCpu = [math]::Max(0, [math]::Min(100, (($curSec - $prevCpu[$p.Id]) / ($driftSec * $Threads)) * 100))
            }
            $fpsVal = if ($fpsMap.ContainsKey($p.Id)) { [int]$fpsMap[$p.Id] } else { -1 }
            $rMB = [math]::Round($p.WorkingSet64 / 1MB, 0)
            $rCpu = [math]::Round($appCpu, 1)
            if ($rCpu -gt $topCpuVal) { $topCpuVal = $rCpu; $topCpuApp = $p.ProcessName }
            if ($rMB -gt $topRamVal)  { $topRamVal = $rMB;  $topRamApp = $p.ProcessName }
            if ($fpsVal -ge 0 -and $w.Pid -eq $fgPid) {
                $fpsSum += $fpsVal; $fpsCnt++
                if ($fpsVal -gt $pkFps) { $pkFps = $fpsVal }
                if ($fpsVal -lt $minFps) { $minFps = $fpsVal }
            }
            $rowObj = [pscustomobject]@{
                Name  = $p.ProcessName
                State = if ($w.Hung) { 'HANG' } else { 'OK' }
                Cpu   = $rCpu
                Fps   = $fpsVal
                Prio  = $(try { $p.PriorityClass.ToString() } catch { '?' })
                RamMB = $rMB
                IsFg  = ($w.Pid -eq $fgPid)
                Title = if ($w.Title) { $w.Title } else { '' }
                Eco   = $ecoPids.ContainsKey($p.Id)
            }
            $p.Dispose()
            $rowObj
        }
        $prevCpu = $newCpu

        $sortMode = $sortModes[$sortIdx]
        $sorted = switch ($sortMode) {
            'CPU' { $rows | Sort-Object Cpu -Descending }
            'FPS' { $rows | Sort-Object Fps -Descending }
            default { $rows | Sort-Object RamMB -Descending }
        }
        $sorted = $sorted | Select-Object -First 6

        $up      = ($tStart - $startTime).ToString('hh\:mm\:ss')
        $avgMs   = if ($tickCnt -gt 0) { [math]::Round($tickSum / $tickCnt, 1) } else { $loopMs }
        $pmBadge = if ($shared.PmActive) { "${GRN}LIVE$RST" } else { "${GRY}OFF$RST" }
        $tBadge  = if ($timerOn) { "${GRN}0.5$RST" } else { "${GRY}STD$RST" }
        $bBadge  = if ($effBoost) { "${GRN}ON$RST" } else { "${GRY}OFF$RST" }
        $gBadge  = if ($doGpuReset) { "${YLW}ARM$RST" } else { "${GRY}OFF$RST" }
        $cBadge  = if ($autoClean) { "${GRN}ON$RST" } else { "${GRY}OFF$RST" }
        $eBadge  = if ($doEcoSteer) { "${GRN}ON$RST" } else { "${GRY}OFF$RST" }
        $aBadge  = if ($gameModeActive) { "${MAG}GM$RST" } elseif ($autoGame) { "${GRN}ON$RST" } else { "${GRY}OFF$RST" }
        $pTag    = if ($planActive -eq 'ULT') { "${YLW}ULT$RST" } else { "${GRY}ECO$RST" }
        $pingStr = if ($pingMs -ge 0) {
            $pCol = if ($pingMs -gt 100) { $RED } elseif ($pingMs -gt 50) { $YLW } else { $GRN }
            "${pCol}${pingMs}ms${RST}${DIM}(±${jitter})${RST}"
        } elseif ($pingMs -eq -2) { "${RED}DROP$RST" } else { "${GRY}...$RST" }
        $throtBadge = if ($throttled) { " ${RED}${BOLD}[THROTTLE]${RST}" } else { '' }
        $shield  = if ($sysFreeze) { "${RED}${BOLD}DEADLOCK RESCUE$RST" }
                   elseif ($hangSec -gt 0) { "${YLW}${BOLD}HANG $fgName ($hangSec/${dynLimit}s)$RST" }
                   else { "${GRN}SHIELD OK${RST} ${DIM}(${dynLimit}s|S:$saves)$RST" }

        [void]$sb.Clear()
        [void]$sb.Append("$E[H")
        [void]$sb.Append("${CYN}${BOLD}╭──────────────────────────────────────────────────────────────────────────────╮${RST}$EOL`n")
        [void]$sb.Append("${CYN}${BOLD}│${RST} ${WHT}${BOLD}i7-1355U/Xe FINAL${RST} ${DIM}│${RST} ${GRN}${hz}Hz${RST} ${DIM}│${RST} $up ${DIM}│${RST} HUD:${WHT}${hudMB}M${RST} ${DIM}│${RST} ${loopMs}ms${DIM}(${avgMs})${RST} ${DIM}│${RST} $($pwr.Text) $pTag ${CYN}${BOLD}│${RST}$EOL`n")
        [void]$sb.Append("${CYN}${BOLD}╰──────────────────────────────────────────────────────────────────────────────╯${RST}$EOL`n")
        [void]$sb.Append(" $shield ${DIM}│${RST} Focus: ${YLW}${BOLD}$fgName${RST}$throtBadge ${DIM}│${RST} FPS:$pmBadge ${DIM}│${RST} Timer:$tBadge$EOL`n")
        [void]$sb.Append(" ${MAG}RAM${RST}: ${WHT}$ramTag${RST} ${DIM}│${RST} Pg/s:${WHT}$pagesPs${RST} ${DIM}│${RST} Trim:$trimCount(${WHT}+${freedTotal}M${RST}) ${DIM}│${RST} Ping:$pingStr$EOL`n")
        [void]$sb.Append(" ${CYN}SYS${RST}: $($kStats.Procs)p/$($kStats.Threads)t/$($kStats.Handles)h ${DIM}│${RST} Dsk R:${WHT}$diskR${RST} W:${WHT}$diskW${RST} ${DIM}│${RST} Net:${GRN}↓$dlMB${RST} ${CYN}↑$ulMB${RST} ${DIM}│${RST} $temp$EOL`n")
        [void]$sb.Append(" ${GRY}──────────────────────────────────────────────────────────────────────────────${RST}$EOL`n")

        $cc = Get-GradientColor ($cpu / 100.0); $kc = Get-GradientColor ($ghzPct / 100.0)
        $rc = Get-GradientColor ($ramPct / 100.0); $gc = Get-GradientColor ($gpu / 100.0)
        $peCol = Get-GradientColor ($pPct / 100.0); $ecCol = Get-GradientColor ($ePct / 100.0)
        [void]$sb.Append((" ${WHT}CPU${RST} [{0}] $cc{1,3}%${RST} ${DIM}PK{2,3}%${RST} $cc{3}${RST}$EOL`n" -f (Get-GradBar $cpu 22), $cpu, $pkCpu, (-join $cpuHist)))
        [void]$sb.Append((" ${WHT}P/E${RST}  P-Core: $peCol{0,3}%${RST} (2C/4T)  ${DIM}│${RST}  E-Core: $ecCol{1,3}%${RST} (8C/8T)  ${DIM}│${RST}  Eco:{2}$EOL`n" -f $pPct, $ePct, $ecoPids.Count))
        [void]$sb.Append((" ${WHT}GHz${RST} [{0}] $kc{1,4:N2}${RST} ${DIM}PK{2,4:N2}${RST} $kc{3}${RST}$EOL`n" -f (Get-GradBar $ghzPct 22), $ghz, $pkGhz, (-join $ghzHist)))
        [void]$sb.Append((" ${WHT}RAM${RST} [{0}] $rc{1,3}%${RST} ${DIM}PK{2,3}%${RST} $rc{3}${RST} ${DIM}{4}/{5}G${RST}$EOL`n" -f (Get-GradBar $ramPct 22), $ramPct, $pkRam, (-join $ramHist), $mem.UsedGB, $mem.TotalGB))
        [void]$sb.Append((" ${WHT}GPU${RST} [{0}] $gc{1,3}%${RST} ${DIM}PK{2,3}%${RST} $gc{3}${RST}$EOL`n" -f (Get-GradBar $gpu 22), $gpu, $pkGpu, (-join $gpuHist)))
        [void]$sb.Append(" ${GRY}──────────────────────────────────────────────────────────────────────────────${RST}$EOL`n")
        [void]$sb.Append((" ${CYN}{0,-17} {1,-5} {2,5} {3,5} {4,-11} {5,7}  {6}${RST} ${DIM}[$sortMode]${RST}$EOL`n" -f 'APP', 'STATE', 'CPU%', 'FPS', 'PRIORITY', 'RAM(MB)', 'TITLE'))

        $n = 0
        foreach ($r in $sorted) {
            $t = if ($r.Title.Length -gt 18) { $r.Title.Substring(0, 15) + '...' } else { $r.Title }
            $fpsStr = if ($r.Fps -ge 0) { "$($r.Fps)" } else { '-' }
            $prefix = if ($r.IsFg) { '▸' } elseif ($r.Eco) { '·' } else { ' ' }
            $nm = "$prefix$($r.Name)"
            if ($nm.Length -gt 17) { $nm = $nm.Substring(0, 17) }
            $rowCol = if ($r.State -eq 'HANG') { $RED } elseif ($r.IsFg) { $WHT + $BOLD } elseif ($r.Eco) { $DIM + $GRN } else { $GRY }
            [void]$sb.Append((" $rowCol{0,-17} {1,-5} {2,4:N1}% {3,5} {4,-11} {5,7}  {6}${RST}$EOL`n" -f $nm, $r.State, $r.Cpu, $fpsStr, $r.Prio, $r.RamMB, $t))
            $n++
        }
        for (; $n -lt 6; $n++) { [void]$sb.Append("$EOL`n") }

        [void]$sb.Append(" ${GRY}──────────────────────────────────────────────────────────────────────────────${RST}$EOL`n")
        [void]$sb.Append(" ${DIM}LOG:${RST} $lastEvent$EOL`n")
        [void]$sb.Append(" ${WHT}[T]${RST}Trim ${WHT}[C]${RST}Cln:$cBadge ${WHT}[E]${RST}Eco:$eBadge ${WHT}[A]${RST}Gm:$aBadge ${WHT}[B]${RST}Bst:$bBadge ${WHT}[H]${RST}0.5:$tBadge ${WHT}[G]${RST}GPU:$gBadge ${WHT}[S]${RST}Srt ${WHT}[Q]${RST}Quit$EOL")

        [Console]::Write($sb.ToString())

        $loopMs = [int][math]::Round(([DateTime]::Now - $tStart).TotalMilliseconds)
        $tickSum += $loopMs; $tickCnt++
        $sleep = $RefreshMs - $loopMs
        if ($sleep -gt 10) { Start-Sleep -Milliseconds $sleep }
    }
} catch {
    if ($_.Exception.Message -ne 'USER_QUIT') { throw }
} finally {
    $shared.Stop = $true
    try { $sensorPs.Stop(); $sensorPs.Dispose() } catch {}
    foreach ($c in @($perfClk, $pageCnt, $diskRead, $diskWrt) + $pCounters + $eCounters) { if ($c) { try { $c.Dispose() } catch {} } }
    Restore-EcoPids
    if ($timerOn) { [void][WinHUDXe5]::NtSetTimerResolution(5000, $false, [ref]$curRes) }
    if ($origPlan) { powercfg /setactive $origPlan | Out-Null }
    if ($boostedPid -ne 0 -and $boostedOrig) {
        try { $bp = Get-Process -Id $boostedPid -ErrorAction SilentlyContinue; if ($bp) { $bp.PriorityClass = $boostedOrig; $bp.Dispose() } } catch {}
    }
    [Console]::Write("$RST$E[?25h$E[?1049l")

    $durSec   = [math]::Max(1, ([DateTime]::Now - $startTime).TotalSeconds)
    $batSec   = [math]::Max(0, $durSec - $acSec)
    $nSamp    = [math]::Max(1, $tickCnt)
    $avgCpu   = [math]::Round($sumCpu / $nSamp, 1)
    $avgP     = [math]::Round($sumP / $nSamp, 1)
    $avgE     = [math]::Round($sumE / $nSamp, 1)
    $avgGhz   = [math]::Round($sumGhz / $nSamp, 2)
    $minGhzS  = if ($minGhz -lt 99) { "$minGhz" } else { '—' }
    $avgRam   = [math]::Round($sumRam / $nSamp, 1)
    $avgGpu   = [math]::Round($sumGpu / $nSamp, 1)
    $avgTick  = [math]::Round($tickSum / $nSamp, 1)
    $totDl    = [math]::Max(0, [math]::Round(($lastNetEnd[0] - $startNet[0]) / 1MB, 1))
    $totUl    = [math]::Max(0, [math]::Round(($lastNetEnd[1] - $startNet[1]) / 1MB, 1))
    $pingLine = if ($pingCnt -gt 0) {
        "min $minPing / avg $([math]::Round($sumPing / $pingCnt, 0)) / max $pkPing ms (±$pkJitter ms max jitter) | drops: $pingDrops"
    } else { "no samples (drops: $pingDrops)" }
    $fpsLine  = if ($fpsCnt -gt 0) {
        "min $minFps / avg $([math]::Round($fpsSum / $fpsCnt, 0)) / peak $pkFps FPS"
    } else { "PresentMon not installed (winget install Intel.PresentMon)" }

    Write-Host "`n╔══════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host ("║  POST-GAME SESSION REPORT   │  Duration: {0}  │  Samples: {1,-6} ║" -f (Fmt-Sec $durSec), $tickCnt) -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ("  POWER     : AC {0}  │  Battery {1}  │  Game Mode: {2}" -f (Fmt-Sec $acSec), (Fmt-Sec $batSec), (Fmt-Sec $gameSec)) -ForegroundColor Yellow
    Write-Host ("  CPU TOTAL : avg {0}%  │  peak {1}%  │  Throttled: {2}" -f $avgCpu, $pkCpu, (Fmt-Sec $throttleSec)) -ForegroundColor White
    Write-Host ("  P / E     : P-Core avg {0}% (pk {1}%)  │  E-Core avg {2}% (pk {3}%)" -f $avgP, $pkP, $avgE, $pkE) -ForegroundColor White
    Write-Host ("  CLOCK GHz : min {0}  │  avg {1}  │  peak {2} GHz" -f $minGhzS, $avgGhz, $pkGhz) -ForegroundColor White
    Write-Host ("  RAM       : avg {0}%  │  peak {1}%  │  Speed: {2}  │  Peak Pg/s: {3}" -f $avgRam, $pkRam, $ramTag, $pkPg) -ForegroundColor Magenta
    Write-Host ("  CLEANER   : {0} trims (+{1} MB)  │  E-Core steers: {2}  │  Rescues: {3}" -f $trimCount, $freedTotal, $ecoCount, $saves) -ForegroundColor Magenta
    Write-Host ("  GPU 3D    : avg {0}%  │  peak {1}%  │  FPS: {2}" -f $avgGpu, $pkGpu, $fpsLine) -ForegroundColor Green
    Write-Host ("  STORAGE   : Peak Read {0} MB/s  │  Peak Write {1} MB/s" -f $pkDiskR, $pkDiskW) -ForegroundColor Gray
    Write-Host ("  NETWORK   : ↓ {0} MB  │  ↑ {1} MB  │  Ping: {2}" -f $totDl, $totUl, $pingLine) -ForegroundColor Cyan
    Write-Host ("  TOP APPS  : Peak CPU: {0} ({1}%)  │  Peak RAM: {2} ({3} MB)" -f $topCpuApp, $topCpuVal, $topRamApp, $topRamVal) -ForegroundColor Yellow
    Write-Host ("  HUD LOAD  : avg tick {0} ms  │  final RAM {1} MB" -f $avgTick, $hudMB) -ForegroundColor DarkGray
    if ($winTips.Count -gt 0) {
        Write-Host "`n  WINDOWS 11 GAMING TIPS:" -ForegroundColor Yellow
        foreach ($tip in $winTips) { Write-Host "   - $tip" -ForegroundColor Gray }
    }
    Write-Host ""
}
'@ | Set-Content -Path $scriptPath -Encoding UTF8

if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
if (-not (Select-String -Path $PROFILE -Pattern 'GamingHUD\.ps1' -Quiet)) {
    Add-Content -Path $PROFILE -Value "`nfunction hud { & '$scriptPath' @args }"
}
. $PROFILE
Write-Host "Upgraded! Run: hud" -ForegroundColor Green
