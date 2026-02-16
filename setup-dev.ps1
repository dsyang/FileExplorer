<#
.SYNOPSIS
    One-time development environment setup script for FileExplorer.

.DESCRIPTION
    This script sets up the development environment by:
    - Installing Build Tools for Visual Studio 2022 with .NET desktop build tools
    - Downloading NuGet CLI
    - Checking DevExpress NuGet source configuration
    - Running NuGet restore on the solution

.EXAMPLE
    .\setup-dev.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

# Define paths
$ToolsDir = Join-Path $PSScriptRoot ".tools"
$NuGetExe = Join-Path $ToolsDir "nuget.exe"
$SolutionFile = Join-Path $PSScriptRoot "FileExplorer.sln"

# Helper function for colored output
function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) {
        Write-Output $args
    }
    $host.UI.RawUI.ForegroundColor = $fc
}

Write-Host ""
Write-ColorOutput Yellow "=========================================="
Write-ColorOutput Yellow "  FileExplorer Development Setup"
Write-ColorOutput Yellow "=========================================="
Write-Host ""

# Step 1: Check/Install Build Tools for Visual Studio 2022
Write-ColorOutput Cyan "[1/4] Checking Build Tools for Visual Studio 2022..."
$vsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$buildToolsInstalled = $false

if (Test-Path $vsWhere) {
    $instances = & $vsWhere -products * -requires Microsoft.VisualStudio.Workload.ManagedDesktopBuildTools -property installationPath
    if ($instances) {
        Write-ColorOutput Green "Build Tools for Visual Studio 2022 is already installed."
        $buildToolsInstalled = $true
    }
}

if (-not $buildToolsInstalled) {
    Write-ColorOutput Yellow "Build Tools for Visual Studio 2022 not found. Installing..."
    Write-Host "This may take several minutes..."
    
    try {
        $wingetArgs = @(
            "install",
            "Microsoft.VisualStudio.2022.BuildTools",
            "--override",
            "--wait --passive --add Microsoft.VisualStudio.Workload.ManagedDesktopBuildTools --add Microsoft.Net.ComponentGroup.4.8.DeveloperTools"
        )
        
        & winget @wingetArgs
        
        if ($LASTEXITCODE -eq 0) {
            Write-ColorOutput Green "Build Tools for Visual Studio 2022 installed successfully."
        } else {
            Write-ColorOutput Red "Warning: winget returned exit code $LASTEXITCODE"
            Write-ColorOutput Yellow "Please check if Build Tools were installed correctly."
        }
    }
    catch {
        Write-ColorOutput Red "Error installing Build Tools: $_"
        Write-ColorOutput Yellow "You may need to install manually from: https://visualstudio.microsoft.com/downloads/"
    }
}

# Step 2: Download NuGet CLI
Write-Host ""
Write-ColorOutput Cyan "[2/4] Checking NuGet CLI..."

if (-not (Test-Path $ToolsDir)) {
    New-Item -ItemType Directory -Path $ToolsDir | Out-Null
    Write-ColorOutput Yellow "Created .tools directory."
}

if (Test-Path $NuGetExe) {
    Write-ColorOutput Green "NuGet CLI is already present at $NuGetExe"
} else {
    Write-ColorOutput Yellow "Downloading NuGet CLI..."
    $nugetUrl = "https://dist.nuget.org/win-x86-commandline/latest/nuget.exe"
    
    try {
        Invoke-WebRequest -Uri $nugetUrl -OutFile $NuGetExe
        Write-ColorOutput Green "NuGet CLI downloaded successfully to $NuGetExe"
    }
    catch {
        Write-ColorOutput Red "Error downloading NuGet CLI: $_"
        exit 1
    }
}

# Step 3: Check DevExpress NuGet source
Write-Host ""
Write-ColorOutput Cyan "[3/4] Checking DevExpress NuGet source configuration..."

$nugetSources = & $NuGetExe sources list
$devExpressConfigured = $nugetSources -match "devexpress"

if ($devExpressConfigured) {
    Write-ColorOutput Green "DevExpress NuGet source is configured."
} else {
    Write-ColorOutput Yellow "WARNING: DevExpress NuGet source is NOT configured!"
    Write-Host ""
    Write-ColorOutput Yellow "DevExpress is a commercial library that requires a license key."
    Write-ColorOutput Yellow "To add the DevExpress NuGet source, run:"
    Write-Host ""
    Write-ColorOutput White "  $NuGetExe sources add -Name DevExpress -Source https://nuget.devexpress.com/<YOUR-FEED-URL>/api"
    Write-Host ""
    Write-ColorOutput Yellow "You can find your feed URL in the DevExpress portal after logging in."
    Write-ColorOutput Yellow "For more info, visit: https://docs.devexpress.com/GeneralInformation/116042/"
    Write-Host ""
    Write-ColorOutput Yellow "Note: The build may fail without DevExpress packages."
    Write-Host ""
}

# Step 4: Run NuGet restore
Write-Host ""
Write-ColorOutput Cyan "[4/4] Running NuGet restore..."

try {
    & $NuGetExe restore $SolutionFile
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorOutput Green "NuGet restore completed successfully."
    } else {
        Write-ColorOutput Yellow "Warning: NuGet restore returned exit code $LASTEXITCODE"
        if (-not $devExpressConfigured) {
            Write-ColorOutput Yellow "This might be due to missing DevExpress NuGet source configuration."
        }
    }
}
catch {
    Write-ColorOutput Red "Error running NuGet restore: $_"
    exit 1
}

# Print summary
Write-Host ""
Write-ColorOutput Yellow "=========================================="
Write-ColorOutput Yellow "  Setup Complete!"
Write-ColorOutput Yellow "=========================================="
Write-Host ""
Write-ColorOutput Green "Your development environment is now set up."
Write-Host ""
Write-ColorOutput Cyan "Next steps:"
Write-ColorOutput White "  1. Build the project:"
Write-ColorOutput White "     .\build.ps1"
Write-Host ""
Write-ColorOutput White "  2. Build in Release mode:"
Write-ColorOutput White "     .\build.ps1 -Configuration Release"
Write-Host ""
Write-ColorOutput White "  3. Clean and rebuild:"
Write-ColorOutput White "     .\build.ps1 -Rebuild"
Write-Host ""
Write-ColorOutput White "  4. Run the application:"
Write-ColorOutput White "     .\FileExplorer\bin\Debug\net4.8\FileExplorer.exe"
Write-Host ""
