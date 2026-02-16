# FileExplorer - AI Assistant Context

## Project Overview

FileExplorer is a WPF-based Windows file manager application targeting .NET Framework 4.8. It's a fork of [omeryanar/FileExplorer](https://github.com/omeryanar/FileExplorer) with enhanced features and extensibility through a plugin system.

The application provides a modern, feature-rich alternative to Windows Explorer with tabbed browsing, advanced filtering, custom columns, batch rename, and extensible preview panes.

## Solution Structure

The solution contains 7 projects:

### 1. **FileExplorer** (Main Application)
- **Type**: WPF Application (WinExe)
- **Target Framework**: net4.8
- **Purpose**: Main application with UI, view models, and core functionality
- **Output**: `FileExplorer\bin\<Configuration>\net4.8\FileExplorer.exe`

### 2. **FileExplorer.Extension**
- **Type**: Class Library
- **Target Framework**: netstandard2.0
- **Purpose**: Shared interfaces and base classes for preview extensions
- **Referenced by**: All extension projects

### 3. **FileExplorer.Extension.ImagePreview**
- **Type**: Class Library
- **Target Framework**: net4.8
- **Purpose**: Preview plugin for image files (supports AVIF, HEIC, WEBP, SVG, etc.)
- **Key Dependencies**: PhotoSauce.MagicScaler, DevExpress.Wpf.Core

### 4. **FileExplorer.Extension.TextPreview**
- **Type**: Class Library
- **Target Framework**: net4.8
- **Purpose**: Text file preview plugin with syntax highlighting
- **Key Dependencies**: AvalonEdit, DevExpress.Wpf.Core

### 5. **FileExplorer.Extension.PdfPreview**
- **Type**: Class Library
- **Target Framework**: net4.8
- **Purpose**: PDF file preview plugin
- **Key Dependencies**: DevExpress.Wpf.PdfViewer

### 6. **FileExplorer.Extension.RichTextPreview**
- **Type**: Class Library
- **Target Framework**: net4.8
- **Purpose**: Preview plugin for rich text files (RTF, DOC, DOCX, HTML, EPUB)
- **Key Dependencies**: DevExpress.Wpf.Core (RichEditControl)

### 7. **FileExplorer.Extension.SpreadSheetPreview**
- **Type**: Class Library
- **Target Framework**: net4.8
- **Purpose**: Preview plugin for spreadsheets (XLS, XLSX, CSV)
- **Key Dependencies**: DevExpress.Wpf.Core (SpreadsheetControl)

## Build Commands

### Initial Setup
```powershell
.\setup-dev.ps1
```
This one-time setup script will:
- Install Build Tools for Visual Studio 2022
- Download NuGet CLI
- Check DevExpress NuGet source configuration
- Run NuGet restore

### Building

**Debug build:**
```powershell
.\build.ps1
```

**Release build:**
```powershell
.\build.ps1 -Configuration Release
```

**Clean build:**
```powershell
.\build.ps1 -Clean
```

**Full rebuild:**
```powershell
.\build.ps1 -Rebuild
```

**Running the application:**
```powershell
.\FileExplorer\bin\Debug\net4.8\FileExplorer.exe
```

## Key Dependencies

### Commercial Dependencies
- **DevExpress v25.1** - Commercial UI controls and document processing
  - Requires a valid license key
  - Used for: DataGrid, themes, PDF viewer, rich text editor, spreadsheet viewer
  - NuGet feed must be configured with your license

### Open Source Dependencies
- **Vanara** (v4.2.1) - Windows Shell interop and P/Invoke wrappers
- **LiteDB** (v5.0.21) - Embedded NoSQL database for settings
- **NLog** (v6.0.5) - Logging framework
- **Onova** (v2.6.13) - Auto-updater framework
- **PhotoSauce.MagicScaler** (v0.15.0) - High-performance image processing
- **TagLibSharp** (v2.3.0) - Audio/video metadata reading
- **AvalonEdit** (v6.3.1) - Text editor with syntax highlighting
- **Hardcodet.NotifyIcon.Wpf** (v2.0.1) - System tray icon support

## Architecture Notes

### Extension System
- Extensions use **MEF** (System.ComponentModel.Composition) for plugin discovery
- Extension projects have post-build events that xcopy DLLs:
  ```
  xcopy /y "$(TargetDir)*.dll" "$(SolutionDir)FileExplorer\bin\$(ConfigurationName)\$(TargetFramework)\PreviewExtensions\$(ProjectName)\"
  ```
- Extensions are loaded from `PreviewExtensions\<ProjectName>\` directories next to the main executable
- Each extension implements interfaces from `FileExplorer.Extension` project

### MVVM Pattern
- Uses **DevExpress MVVM** with code generators
- XAML views with code-behind
- ViewModels handle business logic
- Commands bound through DevExpress MVVM infrastructure

### WPF Features
- DevExpress WPF controls (DataGrid, Ribbon, Themes)
- Custom window chrome and styling
- Drag & drop support
- Context menus (custom and Windows shell integration)

## Important File Locations

- **Solution File**: `FileExplorer.sln` (at repository root)
- **Main Project**: `FileExplorer\FileExplorer.csproj`
- **Extension Interface**: `FileExplorer.Extension\FileExplorer.Extension.csproj`
- **Build Scripts**: `build.ps1`, `setup-dev.ps1` (at repository root)
- **Output**: `FileExplorer\bin\<Configuration>\net4.8\`

## Platform Requirements

- **Windows-only** (WPF application)
- **Requires**: .NET Framework 4.8
- **Development**: Visual Studio Build Tools 2022 or later
- **Build**: MSBuild with .NET desktop build tools workload

## Notes for AI Assistants

1. This is a **Windows-only** WPF application - no cross-platform considerations needed
2. **DevExpress is commercial** - warn users they need a license to build
3. Extension projects must follow the pattern: target net4.8, UseWPF, reference FileExplorer.Extension, add DevExpress.Wpf.Core with ExcludeAssets=runtime, add post-build xcopy event
4. The application uses **legacy .NET Framework 4.8**, not modern .NET 6+
5. Build scripts are PowerShell-only, designed for Windows development
6. No Visual Studio IDE is required - command-line build tools are sufficient
