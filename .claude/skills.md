# FileExplorer Development Skills

This file contains common development tasks and workflows for the FileExplorer project.

## Building the Project

### Standard Debug Build
```powershell
.\build.ps1
```

### Release Build
```powershell
.\build.ps1 -Configuration Release
```

### Clean Build (removes previous build artifacts)
```powershell
.\build.ps1 -Clean
```

### Full Rebuild (clean + build)
```powershell
.\build.ps1 -Rebuild
```

### Combining Options
```powershell
# Clean and build in Release mode
.\build.ps1 -Configuration Release -Clean
```

## Running the Application

After building, the executable is located at:
```
FileExplorer\bin\<Configuration>\net4.8\FileExplorer.exe
```

**To run:**
```powershell
# Debug build
.\FileExplorer\bin\Debug\net4.8\FileExplorer.exe

# Release build
.\FileExplorer\bin\Release\net4.8\FileExplorer.exe
```

## Adding a New Preview Extension

To create a new preview extension (e.g., for a new file type):

### 1. Create a new project

Create a new directory for your extension:
```powershell
mkdir FileExplorer.Extension.MyPreview
cd FileExplorer.Extension.MyPreview
```

### 2. Create the .csproj file

Create `FileExplorer.Extension.MyPreview.csproj`:
```xml
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <TargetFramework>net4.8</TargetFramework>
    <UseWPF>true</UseWPF>
  </PropertyGroup>

  <ItemGroup>
    <ProjectReference Include="..\FileExplorer.Extension\FileExplorer.Extension.csproj" />
  </ItemGroup>
    
  <ItemGroup>
    <PackageReference Include="DevExpress.Wpf.Core" Version="25.1.*">
      <ExcludeAssets>runtime</ExcludeAssets>
    </PackageReference>
    <!-- Add other NuGet packages as needed -->
  </ItemGroup>

  <ItemGroup>
    <Reference Include="System.ComponentModel.Composition" />
  </ItemGroup>

  <Target Name="PostBuild" AfterTargets="PostBuildEvent">
    <Exec Command="xcopy /y &quot;$(TargetDir)*.dll&quot; &quot;$(SolutionDir)FileExplorer\bin\$(ConfigurationName)\$(TargetFramework)\PreviewExtensions\$(ProjectName)\&quot;" />
  </Target>

</Project>
```

### 3. Implement the extension interface

Create your preview control (e.g., `MyPreviewControl.xaml` and `MyPreviewControl.xaml.cs`).

The control must implement the interface from `FileExplorer.Extension` and use MEF export attributes:
```csharp
using System.ComponentModel.Composition;
using FileExplorer.Extension;

[Export(typeof(IPreviewExtension))]
public class MyPreviewExtension : IPreviewExtension
{
    // Implement interface members
    // Priority, Name, SupportedExtensions, CreatePreviewControl(), etc.
}
```

### 4. Add project to solution

Edit `FileExplorer.sln` to add your project:
```
Project("{9A19103F-16F7-4668-BE54-9A1E7A4F7556}") = "FileExplorer.Extension.MyPreview", "FileExplorer.Extension.MyPreview\FileExplorer.Extension.MyPreview.csproj", "{GUID}"
EndProject
```

Add build configurations in the `GlobalSection(ProjectConfigurationPlatforms)` section.

### 5. Build and test

```powershell
.\build.ps1
```

The post-build event will automatically copy your extension DLLs to:
```
FileExplorer\bin\Debug\net4.8\PreviewExtensions\FileExplorer.Extension.MyPreview\
```

## NuGet Package Management

### Adding a Package to a Project

Using the .tools\nuget.exe:
```powershell
.\.tools\nuget.exe install <PackageName> -OutputDirectory packages
```

Or edit the .csproj file directly and add to `<ItemGroup>`:
```xml
<PackageReference Include="PackageName" Version="x.y.z" />
```

Then restore:
```powershell
.\.tools\nuget.exe restore FileExplorer.sln
```

### Updating a Package

Edit the version in the .csproj file, then:
```powershell
.\.tools\nuget.exe restore FileExplorer.sln
```

### Setting Up DevExpress NuGet Feed

DevExpress is a commercial library. To access DevExpress packages:

1. Log in to your DevExpress account
2. Get your NuGet feed URL from the portal
3. Add the feed:

```powershell
.\.tools\nuget.exe sources add -Name DevExpress -Source https://nuget.devexpress.com/<YOUR-FEED-URL>/api
```

For more information: https://docs.devexpress.com/GeneralInformation/116042/

## Debugging Without Visual Studio

Since this project doesn't require Visual Studio IDE, here are alternative debugging approaches:

### Option 1: Using dnSpy (Recommended)

1. Download dnSpy from: https://github.com/dnSpy/dnSpy/releases
2. Open FileExplorer.exe in dnSpy
3. Set breakpoints in the decompiled code
4. Run with debugging (F5)

dnSpy provides a full debugging experience including:
- Setting breakpoints
- Stepping through code
- Inspecting variables
- Modifying values at runtime

### Option 2: WinDbg with SOS

1. Install WinDbg from Windows SDK
2. Attach to the running FileExplorer.exe process
3. Load SOS extension: `.loadby sos clr`
4. Use commands like `!dumpstack`, `!dumpheap`, etc.

### Option 3: Attach Visual Studio Debugger (if available)

If you have Visual Studio installed but don't want to open the solution:
1. Start FileExplorer.exe
2. In VS: Debug → Attach to Process
3. Select FileExplorer.exe
4. You can now set breakpoints in opened code files

### Option 4: Enhanced Logging with NLog

Enable verbose logging to troubleshoot issues:

1. Locate or create `NLog.config` in the application directory
2. Set logging level to `Trace` or `Debug`:

```xml
<nlog>
  <targets>
    <target name="file" type="File" fileName="logs/fileexplorer-${shortdate}.log" />
  </targets>
  <rules>
    <logger name="*" minlevel="Trace" writeTo="file" />
  </rules>
</nlog>
```

3. Run the application and check the logs directory

### Debug Build vs Release Build

- **Debug builds** include debugging symbols (.pdb files) and are not optimized
- **Release builds** are optimized and may be harder to debug
- Always use Debug builds when debugging

## Troubleshooting

### Build Fails with MSBuild Not Found

Run the setup script to install Build Tools:
```powershell
.\setup-dev.ps1
```

### Build Fails with Missing DevExpress Packages

1. Ensure DevExpress NuGet source is configured (see NuGet section above)
2. Run NuGet restore:
```powershell
.\.tools\nuget.exe restore FileExplorer.sln
```

### Extension Not Loading

1. Check that the extension DLL is in the correct directory:
   ```
   FileExplorer\bin\<Configuration>\net4.8\PreviewExtensions\<ProjectName>\
   ```
2. Verify the extension implements the correct interface and has MEF export attributes
3. Check for exceptions in the application logs

### Post-Build Event Fails

The xcopy post-build event might fail if the target directory doesn't exist. This is usually fine on the first build - subsequent builds will succeed.

## Code Style and Conventions

- Use C# latest language version (set in .csproj: `<LangVersion>latest</LangVersion>`)
- Follow standard C# naming conventions
- Use MVVM pattern for UI logic
- Leverage DevExpress MVVM code generators where appropriate
- Keep extension projects lightweight - reference shared runtime DLLs from main app

## Testing Changes

1. Build the project: `.\build.ps1`
2. Run the application to verify functionality
3. Test with various file types if modifying preview extensions
4. Check logs for any errors or warnings
