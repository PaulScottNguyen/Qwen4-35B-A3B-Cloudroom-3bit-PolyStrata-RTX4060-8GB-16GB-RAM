[CmdletBinding()]
param(
    [string]$OutputPath = ".\resource-monitor.csv",
    [ValidateRange(1, 30)]
    [int]$IntervalSeconds = 1,
    [ValidateRange(0, 16)]
    [int]$GpuIndex = 0,
    [string[]]$EngineProcessNames = @("strata-poly")
)

$ErrorActionPreference = "Stop"

$fullOutputPath = [System.IO.Path]::GetFullPath($OutputPath)
$outputDirectory = Split-Path -Parent $fullOutputPath
if ($outputDirectory -and -not (Test-Path -LiteralPath $outputDirectory)) {
    New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null
}
if (Test-Path -LiteralPath $fullOutputPath) {
    throw "Output file already exists: $fullOutputPath`nChoose a new filename so old samples are not mixed with this run."
}

$columns = @(
    "timestamp_local",
    "gpu_index",
    "gpu_memory_used_mib",
    "gpu_memory_total_mib",
    "gpu_utilization_percent",
    "gpu_power_w",
    "gpu_temperature_c",
    "system_ram_used_gib",
    "system_ram_total_gib",
    "engine_working_set_gib",
    "engine_process_count",
    "pagefile_used_mib",
    "pagefile_allocated_mib"
)

Write-Host "Resource monitoring started."
Write-Host "Output: $fullOutputPath"
Write-Host "GPU index: $GpuIndex"
Write-Host "Engine process names: $($EngineProcessNames -join ', ')"
Write-Host "Sampling every $IntervalSeconds second(s). Press Ctrl+C to stop."
Write-Host ""

while ($true) {
    $timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffK"

    $ramUsedGiB = $null
    $ramTotalGiB = $null
    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem
        $ramTotalGiB = [math]::Round(([double]$os.TotalVisibleMemorySize / 1048576), 3)
        $ramFreeGiB = [double]$os.FreePhysicalMemory / 1048576
        $ramUsedGiB = [math]::Round(($ramTotalGiB - $ramFreeGiB), 3)
    }
    catch {
        Write-Warning "Could not read system RAM counters: $($_.Exception.Message)"
    }

    $engineWorkingSetGiB = $null
    $engineProcessCount = 0
    try {
        $engineProcesses = @(Get-Process -Name $EngineProcessNames -ErrorAction SilentlyContinue)
        $engineProcessCount = $engineProcesses.Count
        if ($engineProcessCount -gt 0) {
            $workingSetBytes = ($engineProcesses | Measure-Object -Property WorkingSet64 -Sum).Sum
            $engineWorkingSetGiB = [math]::Round(([double]$workingSetBytes / 1GB), 3)
        }
    }
    catch {
        Write-Warning "Could not read engine process memory: $($_.Exception.Message)"
    }

    $gpuMemoryUsedMiB = $null
    $gpuMemoryTotalMiB = $null
    $gpuUtilizationPercent = $null
    $gpuPowerW = $null
    $gpuTemperatureC = $null
    try {
        $gpuOutput = & nvidia-smi -i $GpuIndex --query-gpu=memory.used,memory.total,utilization.gpu,power.draw,temperature.gpu --format=csv,noheader,nounits 2>$null
        if ($LASTEXITCODE -eq 0 -and $gpuOutput) {
            $parts = @(($gpuOutput | Select-Object -First 1) -split ",\s*")
            if ($parts.Count -ge 5) {
                $parsed = 0.0
                if ([double]::TryParse($parts[0], [ref]$parsed)) { $gpuMemoryUsedMiB = [math]::Round($parsed, 1) }
                if ([double]::TryParse($parts[1], [ref]$parsed)) { $gpuMemoryTotalMiB = [math]::Round($parsed, 1) }
                if ([double]::TryParse($parts[2], [ref]$parsed)) { $gpuUtilizationPercent = [math]::Round($parsed, 1) }
                if ([double]::TryParse($parts[3], [ref]$parsed)) { $gpuPowerW = [math]::Round($parsed, 1) }
                if ([double]::TryParse($parts[4], [ref]$parsed)) { $gpuTemperatureC = [math]::Round($parsed, 1) }
            }
        }
    }
    catch {
        Write-Warning "Could not query NVIDIA GPU counters. Confirm nvidia-smi is available."
    }

    $pagefileUsedMiB = $null
    $pagefileAllocatedMiB = $null
    try {
        $pagefiles = @(Get-CimInstance -ClassName Win32_PageFileUsage -ErrorAction Stop)
        if ($pagefiles.Count -gt 0) {
            $pagefileUsedMiB = [math]::Round([double](($pagefiles | Measure-Object -Property CurrentUsage -Sum).Sum), 1)
            $pagefileAllocatedMiB = [math]::Round([double](($pagefiles | Measure-Object -Property AllocatedBaseSize -Sum).Sum), 1)
        }
    }
    catch {
        # Pagefile counters may not be available on every Windows configuration.
    }

    $row = [pscustomobject]@{
        timestamp_local = $timestamp
        gpu_index = $GpuIndex
        gpu_memory_used_mib = $gpuMemoryUsedMiB
        gpu_memory_total_mib = $gpuMemoryTotalMiB
        gpu_utilization_percent = $gpuUtilizationPercent
        gpu_power_w = $gpuPowerW
        gpu_temperature_c = $gpuTemperatureC
        system_ram_used_gib = $ramUsedGiB
        system_ram_total_gib = $ramTotalGiB
        engine_working_set_gib = $engineWorkingSetGiB
        engine_process_count = $engineProcessCount
        pagefile_used_mib = $pagefileUsedMiB
        pagefile_allocated_mib = $pagefileAllocatedMiB
    }

    if (-not (Test-Path -LiteralPath $fullOutputPath)) {
        $row | Export-Csv -LiteralPath $fullOutputPath -NoTypeInformation -Encoding UTF8
    }
    else {
        $row | Export-Csv -LiteralPath $fullOutputPath -NoTypeInformation -Append -Encoding UTF8
    }

    Start-Sleep -Seconds $IntervalSeconds
}
