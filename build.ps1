<#
.SYNOPSIS
    Build script for FileExplorer.

.DESCRIPTION
    This script builds the FileExplorer solution using MSBuild.
    It automatically locates MSBuild, runs NuGet restore, and builds the solution.

.PARAMETER Configuration
    Build configuration: Debug or Release (default: Debug)

.PARAMETER Clean
    Clean the solution before building

.PARAMETER Rebuild
    Rebuild the solution (clean + build)

.EXAMPLE
    .\build.ps1
    Build in Debug mode

.EXAMPLE
    .\build.ps1 -Configuration Release
    Build in Release mode

.EXAMPLE
    .\build.ps1 -Clean
    Clean and build in Debug mode

.EXAMPLE
    .\build.ps1 -Rebuild
    Rebuild in Debug mode (full rebuild)
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateSet("Debug", "Release")]
    [string]$Configuration = "Debug",
    
    [Parameter()]
    [switch]$Clean,
    
    [Parameter()]
    [switch]$Rebuild
)

$ErrorActionPreference = "Stop"

# Define paths
$ScriptRoot = $PSScriptRoot
$SolutionFile = Join-Path $ScriptRoot "FileExplorer.sln"
$NuGetExe = Join-Path $ScriptRoot ".tools\nuget.exe"
$OutputPath = Join-Path $ScriptRoot "FileExplorer\bin\$Configuration\net4.8"
$ExePath = Join-Path $OutputPath "FileExplorer.exe"

# Helper function for colored output
function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) {
        Write-Output $args
    }
    $host.UI.RawUI.ForegroundColor = $fc
}

# Function to find MSBuild
function Find-MSBuild {
    Write-ColorOutput Cyan "Locating MSBuild..."
    
    # Try using vswhere first
    $vsWherePath = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    
    if (Test-Path $vsWherePath) {
        Write-Host "Using vswhere to locate MSBuild..."
        $msbuildPath = & $vsWherePath -latest -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe | Select-Object -First 1
        
        if ($msbuildPath -and (Test-Path $msbuildPath)) {
            Write-ColorOutput Green "Found MSBuild at: $msbuildPath"
            return $msbuildPath
        }
    }
    
    # Fallback to well-known paths
    Write-Host "Searching well-known paths..."
    $possiblePaths = @(
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe"
    )
    
    foreach ($path in $possiblePaths) {
        if (Test-Path $path) {
            Write-ColorOutput Green "Found MSBuild at: $path"
            return $path
        }
    }
    
    # Last resort: check PATH
    $msbuildInPath = Get-Command msbuild.exe -ErrorAction SilentlyContinue
    if ($msbuildInPath) {
        Write-ColorOutput Green "Found MSBuild in PATH: $($msbuildInPath.Source)"
        return $msbuildInPath.Source
    }
    
    Write-ColorOutput Red "ERROR: Could not find MSBuild.exe"
    Write-ColorOutput Yellow "Please ensure Build Tools for Visual Studio 2022 is installed."
    Write-ColorOutput Yellow "Run .\setup-dev.ps1 to set up the development environment."
    exit 1
}

# Print header
Write-Host ""
Write-ColorOutput Yellow "=========================================="
Write-ColorOutput Yellow "  Building FileExplorer"
Write-ColorOutput Yellow "=========================================="
Write-Host ""
Write-ColorOutput Cyan "Configuration: $Configuration"
if ($Rebuild) {
    Write-ColorOutput Cyan "Build Type: Rebuild"
} elseif ($Clean) {
    Write-ColorOutput Cyan "Build Type: Clean + Build"
} else {
    Write-ColorOutput Cyan "Build Type: Incremental Build"
}
Write-Host ""

# Check if solution file exists
if (-not (Test-Path $SolutionFile)) {
    Write-ColorOutput Red "ERROR: Solution file not found at $SolutionFile"
    exit 1
}

# Check/run NuGet restore
Write-ColorOutput Cyan "Running NuGet restore..."
if (-not (Test-Path $NuGetExe)) {
    Write-ColorOutput Yellow "WARNING: NuGet CLI not found at $NuGetExe"
    Write-ColorOutput Yellow "Run .\setup-dev.ps1 to download NuGet CLI."
    Write-ColorOutput Yellow "Attempting to continue without NuGet restore..."
} else {
    try {
        & $NuGetExe restore $SolutionFile -NonInteractive
        if ($LASTEXITCODE -eq 0) {
            Write-ColorOutput Green "NuGet restore completed successfully."
        } else {
            Write-ColorOutput Yellow "Warning: NuGet restore returned exit code $LASTEXITCODE"
        }
    }
    catch {
        Write-ColorOutput Yellow "Warning: NuGet restore failed: $_"
    }
}

Write-Host ""

# Find MSBuild
$msbuildPath = Find-MSBuild
Write-Host ""

# Determine MSBuild target
$target = "Build"
if ($Rebuild) {
    $target = "Rebuild"
} elseif ($Clean) {
    $target = "Clean;Build"
}

# Build the solution
Write-ColorOutput Cyan "Building solution with target: $target"
Write-Host ""

$msbuildArgs = @(
    $SolutionFile,
    "/t:$target",
    "/p:Configuration=$Configuration",
    "/p:Platform=`"Any CPU`"",
    "/v:minimal",
    "/m",
    "/nologo"
)

try {
    & $msbuildPath @msbuildArgs
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-ColorOutput Green "=========================================="
        Write-ColorOutput Green "  Build Succeeded!"
        Write-ColorOutput Green "=========================================="
        Write-Host ""
        Write-ColorOutput Cyan "Output path: $OutputPath"
        
        if (Test-Path $ExePath) {
            Write-ColorOutput Cyan "Executable: $ExePath"
            Write-Host ""
            Write-ColorOutput Green "You can now run the application:"
            Write-ColorOutput White "  $ExePath"
        } else {
            Write-ColorOutput Yellow "Warning: Executable not found at expected path."
        }
        Write-Host ""
    } else {
        Write-Host ""
        Write-ColorOutput Red "=========================================="
        Write-ColorOutput Red "  Build Failed!"
        Write-ColorOutput Red "=========================================="
        Write-Host ""
        Write-ColorOutput Red "Build returned exit code: $LASTEXITCODE"
        Write-Host ""
        exit $LASTEXITCODE
    }
}
catch {
    Write-Host ""
    Write-ColorOutput Red "=========================================="
    Write-ColorOutput Red "  Build Failed!"
    Write-ColorOutput Red "=========================================="
    Write-Host ""
    Write-ColorOutput Red "Error: $_"
    Write-Host ""
    exit 1
}
