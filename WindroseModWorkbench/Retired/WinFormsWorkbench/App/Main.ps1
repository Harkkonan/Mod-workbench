param([switch]$SmokeTest)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName Microsoft.VisualBasic

$ErrorActionPreference = "Stop"

$AppName = "Windrose Mod Workbench"
$AppDir = [System.IO.Path]::GetFullPath((Split-Path -Parent $MyInvocation.MyCommand.Path))
$RootDir = Split-Path -Parent $AppDir
$ProjectDir = Split-Path -Parent $RootDir
$SettingsPath = Join-Path $RootDir "settings.json"
$StatusLogPath = Join-Path $RootDir "status.log"
$StartupErrorPath = Join-Path $RootDir "startup-error.log"
$SessionsRoot = Join-Path $ProjectDir "_analysis\WindroseModWorkbench\sessions"
$ExportsRoot = Join-Path $RootDir "Exports"
$PackageCacheRoot = Join-Path $RootDir "PackageCache"
$DefaultLogCopyPath = Join-Path $ProjectDir "UE4SS.log"

trap {
    $message = ($_ | Out-String)
    try { Set-Content -LiteralPath $StartupErrorPath -Value $message -Encoding UTF8 } catch {}
    try {
        [System.Windows.Forms.MessageBox]::Show($message, "$AppName failed to start", "OK", "Error") | Out-Null
    } catch {}
    exit 1
}

function New-DefaultSettings {
    $windrose = "C:\Program Files (x86)\Steam\steamapps\common\Windrose"
    $ue4ss = Join-Path $windrose "R5\Binaries\Win64\ue4ss"
    [pscustomobject]@{
        WindroseInstallPath = $windrose
        UE4SSPath = $ue4ss
        UE4SSModsPath = Join-Path $ue4ss "Mods"
        PaksModsPath = Join-Path $windrose "R5\Content\Paks\~mods"
        SelectedPakPath = ""
        SelectedRuntimeModPath = ""
        LastLogCopyPath = $DefaultLogCopyPath
        CompanionEndpoint = "ws://127.0.0.1:47437/"
        SessionsRoot = $SessionsRoot
        CurrentSessionPath = ""
    }
}

function Read-AppSettings {
    $defaults = New-DefaultSettings
    if (-not (Test-Path -LiteralPath $SettingsPath)) {
        $legacyPath = Join-Path $ProjectDir "WindrosePakWorkbench\settings.json"
        if (Test-Path -LiteralPath $legacyPath) {
            try {
                $legacy = Get-Content -Raw -LiteralPath $legacyPath | ConvertFrom-Json
                foreach ($prop in $defaults.PSObject.Properties.Name) {
                    if ($legacy.PSObject.Properties.Name -contains $prop) {
                        $defaults.$prop = $legacy.$prop
                    }
                }
            } catch {}
        }
        return $defaults
    }
    try {
        $loaded = Get-Content -Raw -LiteralPath $SettingsPath | ConvertFrom-Json
        foreach ($prop in $defaults.PSObject.Properties.Name) {
            if ($loaded.PSObject.Properties.Name -notcontains $prop) {
                $loaded | Add-Member -NotePropertyName $prop -NotePropertyValue $defaults.$prop -Force
            }
        }
        return $loaded
    } catch {
        return $defaults
    }
}

function Save-AppSettings($settings) {
    if (-not (Test-Path -LiteralPath $RootDir)) { New-Item -ItemType Directory -Path $RootDir | Out-Null }
    $settings | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $SettingsPath -Encoding UTF8
}

function Show-Info($message) {
    [System.Windows.Forms.MessageBox]::Show($message, $AppName, "OK", "Information") | Out-Null
}

function Show-ErrorMessage($message) {
    [System.Windows.Forms.MessageBox]::Show($message, $AppName, "OK", "Error") | Out-Null
}

function Add-Label($parent, $text, $x, $y, $w, $h) {
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $text
    $label.Location = New-Object System.Drawing.Point($x, $y)
    $label.Size = New-Object System.Drawing.Size($w, $h)
    $label.TextAlign = "MiddleLeft"
    $parent.Controls.Add($label)
    return $label
}

function Add-TextBox($parent, $x, $y, $w, $text) {
    $box = New-Object System.Windows.Forms.TextBox
    $box.Location = New-Object System.Drawing.Point($x, $y)
    $box.Size = New-Object System.Drawing.Size($w, 24)
    $box.Text = $text
    $box.Anchor = "Top,Left,Right"
    $parent.Controls.Add($box)
    return $box
}

function Add-Button($parent, $text, $x, $y, $w, $h) {
    $button = New-Object System.Windows.Forms.Button
    $button.Text = $text
    $button.Location = New-Object System.Drawing.Point($x, $y)
    $button.Size = New-Object System.Drawing.Size($w, $h)
    $button.UseVisualStyleBackColor = $true
    $parent.Controls.Add($button)
    return $button
}

function Select-Folder($currentPath, $description) {
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = $description
    $dialog.ShowNewFolderButton = $true
    if ($currentPath -and (Test-Path -LiteralPath $currentPath)) { $dialog.SelectedPath = $currentPath }
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { return $dialog.SelectedPath }
    return $currentPath
}

function Select-PakFile($currentPath) {
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = "Select a Windrose Pak file"
    $dialog.Filter = "Pak files (*.pak)|*.pak|All files (*.*)|*.*"
    if ($currentPath -and (Test-Path -LiteralPath $currentPath)) {
        $dialog.InitialDirectory = Split-Path -Parent $currentPath
        $dialog.FileName = Split-Path -Leaf $currentPath
    }
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { return $dialog.FileName }
    return $currentPath
}

function Select-ModPackage($currentPath) {
    $choice = [System.Windows.Forms.MessageBox]::Show(
        "Select Yes for a mod folder.`nSelect No for a .7z archive.",
        "Select mod source",
        [System.Windows.Forms.MessageBoxButtons]::YesNoCancel,
        [System.Windows.Forms.MessageBoxIcon]::Question
    )
    if ($choice -eq [System.Windows.Forms.DialogResult]::Cancel) { return $currentPath }
    if ($choice -eq [System.Windows.Forms.DialogResult]::Yes) {
        return Select-Folder $currentPath "Select a mod folder"
    }

    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = "Select a mod archive"
    $dialog.Filter = "7z archives (*.7z)|*.7z|Zip archives (*.zip)|*.zip|All files (*.*)|*.*"
    if ($currentPath -and (Test-Path -LiteralPath $currentPath)) {
        if ((Get-Item -LiteralPath $currentPath).PSIsContainer) {
            $dialog.InitialDirectory = $currentPath
        } else {
            $dialog.InitialDirectory = Split-Path -Parent $currentPath
            $dialog.FileName = Split-Path -Leaf $currentPath
        }
    }
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { return $dialog.FileName }
    return $currentPath
}

function Open-Path($path) {
    if (-not (Test-Path -LiteralPath $path)) { throw "Path not found: $path" }
    Start-Process -FilePath $path
}

function Get-7ZipPath {
    $local = Join-Path $ProjectDir "7-Zip\7z.exe"
    if (Test-Path -LiteralPath $local) { return $local }
    $command = Get-Command 7z.exe -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    throw "7-Zip was not found. Expected $local"
}

function Expand-ModArchiveToCache($archivePath) {
    if (-not (Test-Path -LiteralPath $archivePath)) { throw "Archive not found: $archivePath" }
    if (-not (Test-Path -LiteralPath $PackageCacheRoot)) { New-Item -ItemType Directory -Path $PackageCacheRoot | Out-Null }
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($archivePath)
    $safeName = [regex]::Replace($baseName, "[^A-Za-z0-9_.-]+", "_")
    $target = Join-Path $PackageCacheRoot $safeName
    $cacheRootFull = [System.IO.Path]::GetFullPath($PackageCacheRoot)
    $targetFull = [System.IO.Path]::GetFullPath($target)
    $cacheRootWithSlash = $cacheRootFull.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
    if (-not $targetFull.StartsWith($cacheRootWithSlash, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to extract outside the Workbench package cache."
    }
    if (Test-Path -LiteralPath $targetFull) { Remove-Item -LiteralPath $targetFull -Recurse -Force }
    New-Item -ItemType Directory -Path $targetFull | Out-Null

    $ext = [System.IO.Path]::GetExtension($archivePath).ToLowerInvariant()
    if ($ext -eq ".zip") {
        Expand-Archive -LiteralPath $archivePath -DestinationPath $targetFull -Force
    } else {
        $sevenZip = Get-7ZipPath
        & $sevenZip x "-o$targetFull" -y $archivePath | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "7-Zip could not extract $archivePath" }
    }
    return $targetFull
}

function Resolve-ModPackageRoot($path) {
    if ([string]::IsNullOrWhiteSpace($path)) { throw "Select a mod folder or archive first." }
    if (-not (Test-Path -LiteralPath $path)) { throw "Mod source not found: $path" }
    $item = Get-Item -LiteralPath $path
    if (-not $item.PSIsContainer) {
        $path = Expand-ModArchiveToCache $item.FullName
    }

    $candidates = @(Get-ChildItem -LiteralPath $path -Directory -Recurse -ErrorAction SilentlyContinue | Where-Object {
        (Test-Path -LiteralPath (Join-Path $_.FullName "Scripts")) -or
        @(Get-ChildItem -LiteralPath $_.FullName -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension.ToLowerInvariant() -in @(".pak", ".ucas", ".utoc") }).Count -gt 0
    })
    if ((Test-Path -LiteralPath (Join-Path $path "Scripts")) -or @(Get-ChildItem -LiteralPath $path -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension.ToLowerInvariant() -in @(".pak", ".ucas", ".utoc") }).Count -gt 0) {
        return $path
    }
    if ($candidates.Count -gt 0) { return $candidates[0].FullName }
    return $path
}

function Get-ModPackageDetails($path) {
    $root = Resolve-ModPackageRoot $path
    $files = @(Get-ChildItem -LiteralPath $root -File -Recurse -ErrorAction SilentlyContinue)
    $pakFiles = @($files | Where-Object { $_.Extension.ToLowerInvariant() -in @(".pak", ".ucas", ".utoc") })
    $readmes = @($files | Where-Object { $_.Name -match '(?i)(readme|install|instructions|changelog).*\.(txt|md)$' } | Sort-Object FullName)
    $hasScripts = Test-Path -LiteralPath (Join-Path $root "Scripts")
    $kind = if ($hasScripts) { "UE4SS runtime mod" } elseif ($pakFiles.Count -gt 0) { "Pak mod package" } else { "Unknown package" }
    [pscustomobject]@{
        Root = $root
        Name = Split-Path -Leaf $root
        Kind = $kind
        Version = Get-RuntimeModVersion $root
        FileCount = $files.Count
        PakFiles = $pakFiles
        Readmes = $readmes
        HasScripts = $hasScripts
    }
}

function Update-ModPackageDetails {
    $lstModPackageDetails.Items.Clear()
    $txtModPackageReadme.Text = ""
    $path = $txtRuntimeModSource.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($path)) { return }

    $details = Get-ModPackageDetails $path
    $script:SelectedModPackageRoot = $details.Root
    [void]$lstModPackageDetails.Items.Add("Name: $($details.Name)")
    [void]$lstModPackageDetails.Items.Add("Type: $($details.Kind)")
    [void]$lstModPackageDetails.Items.Add("Version: $($details.Version)")
    [void]$lstModPackageDetails.Items.Add("Root: $($details.Root)")
    [void]$lstModPackageDetails.Items.Add("Files: $($details.FileCount)")
    foreach ($file in $details.PakFiles) {
        [void]$lstModPackageDetails.Items.Add("Pak file: $($file.Name)")
    }
    foreach ($file in $details.Readmes) {
        [void]$lstModPackageDetails.Items.Add("Read: $($file.FullName)")
    }

    if ($details.Readmes.Count -gt 0) {
        $txtModPackageReadme.Text = Get-Content -Raw -LiteralPath $details.Readmes[0].FullName
    } else {
        $txtModPackageReadme.Text = "No README or install instruction file found in this package."
    }
}

function Write-AsciiTextFile($path, $lines) {
    $text = (($lines | ForEach-Object { [string]$_ }) -join [Environment]::NewLine) + [Environment]::NewLine
    [System.IO.File]::WriteAllText($path, $text, [System.Text.Encoding]::ASCII)
}

function Read-Ue4ssModLines($path) {
    if (-not (Test-Path -LiteralPath $path)) { return @() }
    $raw = [System.IO.File]::ReadAllText($path)
    $raw = $raw -replace "([01])\s*(?=[A-Za-z0-9_]+\s*:)", "`$1`r`n"
    return @($raw -split "\r?\n" | Where-Object { $_.Trim() -ne "" })
}

function Enable-Ue4ssRuntimeMod($modsPath, $modName) {
    if ([string]::IsNullOrWhiteSpace($modName)) { throw "Runtime mod name is blank." }
    if (-not (Test-Path -LiteralPath $modsPath)) { New-Item -ItemType Directory -Path $modsPath | Out-Null }
    foreach ($target in @((Join-Path $modsPath "mods.txt"), (Join-Path $modsPath "enabled.txt"))) {
        $lines = @(Read-Ue4ssModLines $target)
        $found = $false
        $newLines = foreach ($line in $lines) {
            if ($line -match "^\s*$([regex]::Escape($modName))\s*:") {
                $found = $true
                "$modName : 1"
            } else {
                $line
            }
        }
        if (-not $found) { $newLines += "$modName : 1" }
        Write-AsciiTextFile $target $newLines
    }
}

function Disable-Ue4ssRuntimeMod($modsPath, $modName) {
    if ([string]::IsNullOrWhiteSpace($modName)) { throw "Select a runtime mod first." }
    foreach ($target in @((Join-Path $modsPath "mods.txt"), (Join-Path $modsPath "enabled.txt"))) {
        if (-not (Test-Path -LiteralPath $target)) { continue }
        $lines = @(Read-Ue4ssModLines $target)
        $newLines = foreach ($line in $lines) {
            if ($line -match "^\s*$([regex]::Escape($modName))\s*:") {
                "$modName : 0"
            } else {
                $line
            }
        }
        Write-AsciiTextFile $target $newLines
    }
}

function Remove-Ue4ssRuntimeModEntries($modsPath, $modName) {
    foreach ($target in @((Join-Path $modsPath "mods.txt"), (Join-Path $modsPath "enabled.txt"))) {
        if (-not (Test-Path -LiteralPath $target)) { continue }
        $lines = @(Read-Ue4ssModLines $target)
        $newLines = @($lines | Where-Object { $_ -notmatch "^\s*$([regex]::Escape($modName))\s*:" })
        Write-AsciiTextFile $target $newLines
    }
}

function Get-Ue4ssRuntimeModEntries($modsPath) {
    $state = @{}
    foreach ($fileName in @("mods.txt", "enabled.txt")) {
        $path = Join-Path $modsPath $fileName
        foreach ($line in Read-Ue4ssModLines $path) {
            $trimmed = $line.Trim()
            if ($trimmed -eq "" -or $trimmed.StartsWith("#")) { continue }
            if ($trimmed -match "^\s*([^:]+?)\s*:\s*(\S+)\s*$") {
                $name = $matches[1].Trim()
                if (-not $state.ContainsKey($name)) {
                    $state[$name] = [ordered]@{ Name = $name; ModsTxt = ""; EnabledTxt = ""; FolderExists = $false }
                }
                if ($fileName -eq "mods.txt") { $state[$name].ModsTxt = $matches[2].Trim() }
                if ($fileName -eq "enabled.txt") { $state[$name].EnabledTxt = $matches[2].Trim() }
            }
        }
    }
    if (Test-Path -LiteralPath $modsPath) {
        foreach ($dir in Get-ChildItem -LiteralPath $modsPath -Directory -ErrorAction SilentlyContinue) {
            if (-not $state.ContainsKey($dir.Name)) {
                $state[$dir.Name] = [ordered]@{ Name = $dir.Name; ModsTxt = ""; EnabledTxt = ""; FolderExists = $true }
            } else {
                $state[$dir.Name].FolderExists = $true
            }
        }
    }
    return @($state.Values | ForEach-Object { [pscustomobject]$_ } | Sort-Object Name)
}

function Install-Ue4ssRuntimeMod($sourcePath, $modsPath) {
    if (-not (Test-Path -LiteralPath $sourcePath)) { throw "Runtime mod source folder not found: $sourcePath" }
    if (-not (Test-Path -LiteralPath (Join-Path $sourcePath "Scripts"))) {
        throw "Runtime mod source does not look valid. Expected a Scripts folder inside $sourcePath"
    }
    if (-not (Test-Path -LiteralPath $modsPath)) { New-Item -ItemType Directory -Path $modsPath | Out-Null }
    $modName = Split-Path -Leaf $sourcePath
    $targetPath = Join-Path $modsPath $modName
    if (-not (Test-Path -LiteralPath $targetPath)) { New-Item -ItemType Directory -Path $targetPath | Out-Null }
    Get-ChildItem -LiteralPath $sourcePath -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $targetPath -Recurse -Force
    }
    Enable-Ue4ssRuntimeMod $modsPath $modName
    return [pscustomobject]@{
        Name = $modName
        SourcePath = $sourcePath
        TargetPath = $targetPath
        SourceVersion = Get-RuntimeModVersion $sourcePath
        InstalledVersion = Get-RuntimeModVersion $targetPath
    }
}

function Get-RuntimeModVersion($modPath) {
    $mainPath = Join-Path $modPath "Scripts\main.lua"
    if (-not (Test-Path -LiteralPath $mainPath)) { return "not installed" }
    $match = Select-String -LiteralPath $mainPath -Pattern 'MOD_VERSION\s*=\s*"([^"]+)"' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($match -and $match.Matches.Count -gt 0) { return $match.Matches[0].Groups[1].Value }
    return "unknown"
}

function Get-RuntimeModInstallReport($sourcePath, $modsPath) {
    if ([string]::IsNullOrWhiteSpace($sourcePath)) { throw "Select a runtime mod source folder first." }
    $modName = Split-Path -Leaf $sourcePath
    $installedPath = Join-Path $modsPath $modName
    $sourceVersion = Get-RuntimeModVersion $sourcePath
    $installedVersion = Get-RuntimeModVersion $installedPath
    $entries = @(Get-Ue4ssRuntimeModEntries $modsPath | Where-Object { $_.Name -eq $modName })
    $modsTxt = "not listed"
    $enabledTxt = "not listed"
    if ($entries.Count -gt 0) {
        if ($entries[0].ModsTxt) { $modsTxt = $entries[0].ModsTxt }
        if ($entries[0].EnabledTxt) { $enabledTxt = $entries[0].EnabledTxt }
    }
    return [pscustomobject]@{
        Name = $modName
        SourcePath = $sourcePath
        InstalledPath = $installedPath
        SourceVersion = $sourceVersion
        InstalledVersion = $installedVersion
        ModsTxt = $modsTxt
        EnabledTxt = $enabledTxt
        MatchesProject = ($sourceVersion -ne "not installed" -and $sourceVersion -eq $installedVersion)
    }
}

function Uninstall-Ue4ssRuntimeMod($modsPath, $modName) {
    if ([string]::IsNullOrWhiteSpace($modName)) { throw "Select a runtime mod first." }
    $modsRoot = [System.IO.Path]::GetFullPath($modsPath)
    $targetPath = [System.IO.Path]::GetFullPath((Join-Path $modsPath $modName))
    $modsRootWithSlash = $modsRoot.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
    if (-not $targetPath.StartsWith($modsRootWithSlash, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to remove a folder outside the UE4SS Mods path."
    }
    Remove-Ue4ssRuntimeModEntries $modsPath $modName
    if (Test-Path -LiteralPath $targetPath) {
        Remove-Item -LiteralPath $targetPath -Recurse -Force
    }
    return $targetPath
}

function Write-Status($message) {
    $line = "[" + (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + "] " + $message
    if ($script:StatusBox) {
        $script:StatusBox.AppendText($line + [Environment]::NewLine)
        $script:StatusBox.SelectionStart = $script:StatusBox.TextLength
        $script:StatusBox.ScrollToCaret()
    }
    try { Add-Content -LiteralPath $StatusLogPath -Value $line -Encoding UTF8 } catch {}
}

function Get-UiSettings {
    [pscustomobject]@{
        WindroseInstallPath = $txtWindrose.Text.Trim()
        UE4SSPath = $txtUE4SS.Text.Trim()
        UE4SSModsPath = $txtUE4SSMods.Text.Trim()
        PaksModsPath = $txtPaksMods.Text.Trim()
        SelectedPakPath = $txtPak.Text.Trim()
        SelectedRuntimeModPath = $txtRuntimeModSource.Text.Trim()
        LastLogCopyPath = $txtCopiedLog.Text.Trim()
        CompanionEndpoint = $txtCompanionEndpoint.Text.Trim()
        SessionsRoot = $txtSessionsRoot.Text.Trim()
        CurrentSessionPath = $txtCurrentSession.Text.Trim()
    }
}

function Apply-SettingsToUi($settings) {
    $txtWindrose.Text = $settings.WindroseInstallPath
    $txtUE4SS.Text = $settings.UE4SSPath
    $txtUE4SSMods.Text = $settings.UE4SSModsPath
    $txtPaksMods.Text = $settings.PaksModsPath
    $txtPak.Text = $settings.SelectedPakPath
    $txtRuntimeModSource.Text = $settings.SelectedRuntimeModPath
    $txtCopiedLog.Text = $settings.LastLogCopyPath
    $txtCompanionEndpoint.Text = $settings.CompanionEndpoint
    $txtSessionsRoot.Text = $settings.SessionsRoot
    $txtCurrentSession.Text = $settings.CurrentSessionPath
}

function Get-PakBaseName($pakPath) {
    if ([string]::IsNullOrWhiteSpace($pakPath)) { return "" }
    return [System.IO.Path]::GetFileNameWithoutExtension($pakPath)
}

function Install-SelectedPak($pakPath, $paksModsPath) {
    if (-not (Test-Path -LiteralPath $pakPath)) { throw "Selected Pak file not found: $pakPath" }
    if ([System.IO.Path]::GetExtension($pakPath).ToLowerInvariant() -ne ".pak") { throw "Please select a .pak file." }
    if (-not (Test-Path -LiteralPath $paksModsPath)) { New-Item -ItemType Directory -Path $paksModsPath | Out-Null }

    $sourceDir = Split-Path -Parent $pakPath
    $baseName = Get-PakBaseName $pakPath
    $copied = @()
    foreach ($ext in @(".pak", ".ucas", ".utoc")) {
        $source = Join-Path $sourceDir ($baseName + $ext)
        if (Test-Path -LiteralPath $source) {
            $dest = Join-Path $paksModsPath (Split-Path -Leaf $source)
            Copy-Item -LiteralPath $source -Destination $dest -Force
            $copied += $dest
        }
    }
    if ($copied.Count -eq 0) { throw "No Pak files were copied." }
    return @($copied)
}

function Install-PakPackage($packageRoot, $paksModsPath) {
    if (-not (Test-Path -LiteralPath $packageRoot)) { throw "Pak package folder not found: $packageRoot" }
    if (-not (Test-Path -LiteralPath $paksModsPath)) { New-Item -ItemType Directory -Path $paksModsPath | Out-Null }
    $files = @(Get-ChildItem -LiteralPath $packageRoot -File -Recurse -ErrorAction SilentlyContinue | Where-Object {
        $_.Extension.ToLowerInvariant() -in @(".pak", ".ucas", ".utoc")
    } | Sort-Object FullName)
    if ($files.Count -eq 0) { throw "No .pak/.ucas/.utoc files found in $packageRoot" }
    $copied = @()
    foreach ($file in $files) {
        $dest = Join-Path $paksModsPath $file.Name
        Copy-Item -LiteralPath $file.FullName -Destination $dest -Force
        $copied += $dest
    }
    return @($copied)
}

function Get-InstalledPakFiles($paksModsPath) {
    if (-not (Test-Path -LiteralPath $paksModsPath)) { return @() }
    return @(Get-ChildItem -LiteralPath $paksModsPath -File -ErrorAction SilentlyContinue | Where-Object {
        $_.Extension.ToLowerInvariant() -in @(".pak", ".ucas", ".utoc")
    } | Sort-Object Name)
}

function Get-InstalledPakSummary($paksModsPath) {
    $files = @(Get-InstalledPakFiles $paksModsPath)
    if ($files.Count -eq 0) { return "No Pak files found in $paksModsPath" }
    $lines = @("Installed Pak files in ${paksModsPath}:")
    foreach ($file in $files) {
        $kb = [Math]::Round($file.Length / 1KB, 1)
        $lines += " - $($file.Name) ($kb KB)"
    }
    return ($lines -join [Environment]::NewLine)
}

function Get-PreGamePakCheck($paksModsPath) {
    $files = @(Get-InstalledPakFiles $paksModsPath)
    if ($files.Count -eq 0) { return "Pre-game Pak check:`nNo Pak files are installed in $paksModsPath" }
    $groups = $files | Group-Object { [System.IO.Path]::GetFileNameWithoutExtension($_.Name) } | Sort-Object Name
    $lines = @("Pre-game Pak check:", "Folder: $paksModsPath", "Pak families: $($groups.Count)", "")
    foreach ($group in $groups) {
        $exts = @($group.Group | ForEach-Object { $_.Extension.ToLowerInvariant() })
        $status = "OK"
        if ($exts -notcontains ".pak") {
            $status = "Missing .pak"
        } elseif (($exts -contains ".ucas") -xor ($exts -contains ".utoc")) {
            $status = "Sidecar mismatch"
        } elseif (($exts -contains ".ucas") -and ($exts -contains ".utoc")) {
            $status = "Pak + sidecars"
        } else {
            $status = "Pak only"
        }
        $names = ($group.Group | ForEach-Object { $_.Name }) -join ", "
        $lines += "[$status] $($group.Name): $names"
    }
    return ($lines -join [Environment]::NewLine)
}

function Uninstall-PakFamily($baseName, $paksModsPath) {
    if ([string]::IsNullOrWhiteSpace($baseName)) { throw "Select a Pak first." }
    if (-not (Test-Path -LiteralPath $paksModsPath)) { return @() }
    $removed = @()
    foreach ($ext in @(".pak", ".ucas", ".utoc")) {
        $path = Join-Path $paksModsPath ($baseName + $ext)
        if (Test-Path -LiteralPath $path) {
            Remove-Item -LiteralPath $path -Force
            $removed += $path
        }
    }
    return @($removed)
}

function Refresh-PakList {
    $lstPaks.Items.Clear()
    $ui = Get-UiSettings
    foreach ($file in Get-InstalledPakFiles $ui.PaksModsPath) {
        [void]$lstPaks.Items.Add($file.Name)
    }
    $txtPakSummary.Text = Get-InstalledPakSummary $ui.PaksModsPath
}

function Refresh-RuntimeModList {
    $lstRuntimeMods.Items.Clear()
    $ui = Get-UiSettings
    $entries = @(Get-Ue4ssRuntimeModEntries $ui.UE4SSModsPath)
    foreach ($entry in $entries) {
        $enabled = if ($entry.ModsTxt -eq "1" -or $entry.EnabledTxt -eq "1") { "enabled" } elseif ($entry.ModsTxt -eq "0" -or $entry.EnabledTxt -eq "0") { "disabled" } else { "unlisted" }
        $folder = if ($entry.FolderExists) { "folder" } else { "no folder" }
        $installedVersion = Get-RuntimeModVersion (Join-Path $ui.UE4SSModsPath $entry.Name)
        [void]$lstRuntimeMods.Items.Add("$($entry.Name) [$enabled, $folder, $installedVersion]")
    }
    if ($entries.Count -eq 0) {
        $txtRuntimeSummary.Text = "No UE4SS runtime mods found in $($ui.UE4SSModsPath)"
        return
    }
    $lines = @("UE4SS runtime mods in $($ui.UE4SSModsPath):", "")
    foreach ($entry in $entries) {
        $lines += "$($entry.Name)"
        $lines += "  installed version: $(Get-RuntimeModVersion (Join-Path $ui.UE4SSModsPath $entry.Name))"
        $lines += "  mods.txt: $(if ($entry.ModsTxt) { $entry.ModsTxt } else { 'not listed' })"
        $lines += "  enabled.txt: $(if ($entry.EnabledTxt) { $entry.EnabledTxt } else { 'not listed' })"
        $lines += "  folder: $($entry.FolderExists)"
        $lines += ""
    }
    $txtRuntimeSummary.Text = ($lines -join [Environment]::NewLine)
}

function Get-SelectedRuntimeModName {
    if ($lstRuntimeMods.SelectedItem) {
        return (([string]$lstRuntimeMods.SelectedItem) -split "\s+\[", 2)[0].Trim()
    }
    $source = $txtRuntimeModSource.Text.Trim()
    if ($source) { return Split-Path -Leaf $source }
    return ""
}

function Copy-LatestGameLogToProject($ue4ssPath, $targetPath) {
    $sourceLog = Join-Path $ue4ssPath "UE4SS.log"
    if (-not (Test-Path -LiteralPath $sourceLog)) { throw "UE4SS.log was not found at $sourceLog" }
    $targetDir = Split-Path -Parent $targetPath
    if (-not (Test-Path -LiteralPath $targetDir)) { New-Item -ItemType Directory -Path $targetDir | Out-Null }
    Copy-Item -LiteralPath $sourceLog -Destination $targetPath -Force
    $sourceInfo = Get-Item -LiteralPath $sourceLog
    $targetInfo = Get-Item -LiteralPath $targetPath
    return [pscustomobject]@{
        SourcePath = $sourceLog
        Path = $targetPath
        Bytes = $targetInfo.Length
        SourceLastWriteTime = $sourceInfo.LastWriteTime
        Message = "Copied latest game output log into the project for analysis:`n$targetPath"
    }
}

function Load-CopiedLog {
    $path = $txtCopiedLog.Text.Trim()
    if (-not (Test-Path -LiteralPath $path)) {
        $txtLogView.Text = "No copied UE4SS.log found at $path"
        return
    }
    $txtLogView.Text = Get-Content -Raw -LiteralPath $path
    Update-LogSearch
}

function Update-LogSearch {
    $needle = $txtLogSearch.Text
    $txtLogView.SelectAll()
    $txtLogView.SelectionBackColor = $txtLogView.BackColor
    $txtLogView.SelectionColor = $txtLogView.ForeColor
    $txtLogView.Select(0, 0)
    if ([string]::IsNullOrWhiteSpace($needle)) {
        $lblLogSearchStatus.Text = "Type text to find"
        return
    }
    $text = $txtLogView.Text
    $matches = [regex]::Matches($text, [regex]::Escape($needle), [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($match in $matches) {
        $txtLogView.Select($match.Index, $match.Length)
        $txtLogView.SelectionBackColor = [System.Drawing.Color]::FromArgb(255, 242, 153)
        $txtLogView.SelectionColor = [System.Drawing.Color]::Black
    }
    $txtLogView.Select(0, 0)
    $lblLogSearchStatus.Text = "$($matches.Count) match(es)"
}

function New-SessionName($label) {
    $safe = if ([string]::IsNullOrWhiteSpace($label)) { "ManualSession" } else { $label.Trim() }
    $safe = [regex]::Replace($safe, "[^A-Za-z0-9_.-]+", "_").Trim("_")
    if ([string]::IsNullOrWhiteSpace($safe)) { $safe = "ManualSession" }
    return "$(Get-Date -Format 'yyyy-MM-dd_HHmmss')_${safe}_v001"
}

function Ensure-CurrentSession {
    $ui = Get-UiSettings
    if (-not [string]::IsNullOrWhiteSpace($ui.CurrentSessionPath) -and (Test-Path -LiteralPath $ui.CurrentSessionPath)) {
        return $ui.CurrentSessionPath
    }
    return New-TestSession "ManualSession"
}

function New-TestSession($label) {
    $root = $txtSessionsRoot.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($root)) { $root = $SessionsRoot }
    if (-not (Test-Path -LiteralPath $root)) { New-Item -ItemType Directory -Path $root | Out-Null }
    $path = Join-Path $root (New-SessionName $label)
    New-Item -ItemType Directory -Path $path | Out-Null
    $txtCurrentSession.Text = $path

    $session = [pscustomobject]@{
        schema = "windrose.mod-workbench.session.v1"
        createdAt = (Get-Date).ToString("o")
        label = $label
        appName = $AppName
    }
    $session | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $path "session.json") -Encoding UTF8
    Save-AppSettings (Get-UiSettings)
    Write-InstalledPaksSnapshot $path
    Write-Status "Created test session: $path"
    return $path
}

function Write-InstalledPaksSnapshot($sessionPath) {
    $ui = Get-UiSettings
    $files = @(Get-InstalledPakFiles $ui.PaksModsPath | ForEach-Object {
        [pscustomobject]@{
            name = $_.Name
            fullName = $_.FullName
            length = $_.Length
            lastWriteTime = $_.LastWriteTime.ToString("o")
        }
    })
    $files | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $sessionPath "installed-paks.json") -Encoding UTF8
}

function Add-SessionEvent($category, $message) {
    $sessionPath = Ensure-CurrentSession
    $event = [pscustomobject]@{
        time = (Get-Date).ToString("o")
        category = $category
        message = $message
    }
    ($event | ConvertTo-Json -Compress) | Add-Content -LiteralPath (Join-Path $sessionPath "session-events.jsonl") -Encoding UTF8
    Write-Status "${category}: $message"
}

function Receive-CompanionMessages($endpoint, [int]$seconds) {
    $messages = New-Object System.Collections.Generic.List[string]
    $socket = [System.Net.WebSockets.ClientWebSocket]::new()
    $cts = [System.Threading.CancellationTokenSource]::new()
    $cts.CancelAfter([TimeSpan]::FromSeconds([Math]::Max(1, $seconds + 3)))
    try {
        $socket.ConnectAsync([System.Uri]::new($endpoint), $cts.Token).GetAwaiter().GetResult()
        $stopAt = (Get-Date).AddSeconds($seconds)
        $buffer = [byte[]]::new(65536)
        while ((Get-Date) -lt $stopAt -and $socket.State -eq [System.Net.WebSockets.WebSocketState]::Open) {
            $builder = [System.Text.StringBuilder]::new()
            $receive = $null
            do {
                $segment = [System.ArraySegment[byte]]::new($buffer)
                try {
                    $receive = $socket.ReceiveAsync($segment, $cts.Token).GetAwaiter().GetResult()
                } catch [System.OperationCanceledException] {
                    break
                }
                if ($receive.MessageType -eq [System.Net.WebSockets.WebSocketMessageType]::Close) { break }
                if ($receive.Count -gt 0) {
                    [void]$builder.Append([System.Text.Encoding]::UTF8.GetString($buffer, 0, $receive.Count))
                }
            } while ($receive -and -not $receive.EndOfMessage)
            if ($builder.Length -gt 0) { $messages.Add($builder.ToString()) }
        }
    } finally {
        try { $cts.Cancel() } catch {}
        try { $socket.Dispose() } catch {}
        try { $cts.Dispose() } catch {}
    }
    return @($messages)
}

function Get-CompanionCaptureSummary($messages) {
    $actors = 0
    $pois = 0
    $terrains = 0
    $player = $false
    foreach ($message in $messages) {
        try {
            $json = $message | ConvertFrom-Json
            $text = $message.ToLowerInvariant()
            if ($json.actors) { $actors += @($json.actors).Count }
            if ($json.pois) { $pois += @($json.pois).Count }
            if ($json.terrains) { $terrains += @($json.terrains).Count }
            if ($json.player -or $text.Contains("player")) { $player = $true }
        } catch {}
    }
    [pscustomobject]@{
        messageCount = @($messages).Count
        actors = $actors
        pois = $pois
        terrains = $terrains
        sawPlayer = $player
    }
}

function Capture-Companion($seconds) {
    $ui = Get-UiSettings
    Save-AppSettings $ui
    $sessionPath = Ensure-CurrentSession
    Write-Status "Starting Companion capture for ${seconds}s."
    $messages = @(Receive-CompanionMessages $ui.CompanionEndpoint $seconds)
    $eventsPath = Join-Path $sessionPath "companion-events.jsonl"
    foreach ($message in $messages) {
        $row = [pscustomobject]@{
            time = (Get-Date).ToString("o")
            raw = $message
        }
        ($row | ConvertTo-Json -Compress -Depth 20) | Add-Content -LiteralPath $eventsPath -Encoding UTF8
    }
    $summary = Get-CompanionCaptureSummary $messages
    $capture = [pscustomobject]@{
        schema = "windrose.mod-workbench.companion-capture.v1"
        capturedAt = (Get-Date).ToString("o")
        endpoint = $ui.CompanionEndpoint
        seconds = $seconds
        summary = $summary
        messages = $messages
    }
    $capture | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath (Join-Path $sessionPath "companion-map.json") -Encoding UTF8
    $txtSessionSummary.Text = "Captured ${seconds}s Companion feed into:`r`n$sessionPath`r`n`r`nMessages: $($summary.messageCount)`r`nActors: $($summary.actors)`r`nPOIs: $($summary.pois)`r`nIslands: $($summary.terrains)"
    Write-Status "Captured Companion feed: messages=$($summary.messageCount), actors=$($summary.actors), POIs=$($summary.pois), islands=$($summary.terrains)."
}

function Export-SessionEvidence {
    $sessionPath = Ensure-CurrentSession
    if (-not (Test-Path -LiteralPath $ExportsRoot)) { New-Item -ItemType Directory -Path $ExportsRoot | Out-Null }
    Write-InstalledPaksSnapshot $sessionPath
    $ui = Get-UiSettings
    if (Test-Path -LiteralPath $ui.LastLogCopyPath) {
        Copy-Item -LiteralPath $ui.LastLogCopyPath -Destination (Join-Path $sessionPath "ue4ss.log") -Force
    }
    $summary = @(
        "# Windrose Mod Workbench Session",
        "",
        "- Exported: $((Get-Date).ToString('o'))",
        "- Session: $sessionPath",
        "- Paks path: $($ui.PaksModsPath)",
        "- UE4SS path: $($ui.UE4SSPath)",
        "- Companion endpoint: $($ui.CompanionEndpoint)"
    )
    $summary | Set-Content -LiteralPath (Join-Path $sessionPath "summary.md") -Encoding UTF8
    $zipPath = Join-Path $ExportsRoot ((Split-Path -Leaf $sessionPath) + ".zip")
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    Compress-Archive -LiteralPath (Join-Path $sessionPath "*") -DestinationPath $zipPath -Force
    Write-Status "Exported session evidence: $zipPath"
    return $zipPath
}

$settings = Read-AppSettings
if (-not (Test-Path -LiteralPath $SettingsPath)) {
    Save-AppSettings $settings
}

$form = New-Object System.Windows.Forms.Form
$form.Text = $AppName
$form.Size = New-Object System.Drawing.Size(980, 720)
$form.StartPosition = "CenterScreen"
$form.MinimumSize = New-Object System.Drawing.Size(920, 640)

$title = Add-Label $form $AppName 16 12 450 30
$title.Font = New-Object System.Drawing.Font("Segoe UI", 15, [System.Drawing.FontStyle]::Bold)
$subtitle = Add-Label $form "General mod pipeline tool for paks, logs, Companion captures, and session evidence." 18 42 780 22

$tabs = New-Object System.Windows.Forms.TabControl
$tabs.Location = New-Object System.Drawing.Point(16, 76)
$tabs.Size = New-Object System.Drawing.Size(930, 560)
$tabs.Anchor = "Top,Left,Right,Bottom"
$form.Controls.Add($tabs)

$modsTab = New-Object System.Windows.Forms.TabPage
$modsTab.Text = "Mods"
$tabs.TabPages.Add($modsTab) | Out-Null

$runtimeTab = New-Object System.Windows.Forms.TabPage
$runtimeTab.Text = "Runtime Tools"
$tabs.TabPages.Add($runtimeTab) | Out-Null

$mapTab = New-Object System.Windows.Forms.TabPage
$mapTab.Text = "World Map"
$tabs.TabPages.Add($mapTab) | Out-Null

$logsTab = New-Object System.Windows.Forms.TabPage
$logsTab.Text = "Logs"
$tabs.TabPages.Add($logsTab) | Out-Null

$sessionsTab = New-Object System.Windows.Forms.TabPage
$sessionsTab.Text = "Test Sessions"
$tabs.TabPages.Add($sessionsTab) | Out-Null

$settingsTab = New-Object System.Windows.Forms.TabPage
$settingsTab.Text = "Settings"
$tabs.TabPages.Add($settingsTab) | Out-Null

# Settings
Add-Label $settingsTab "Windrose install" 18 20 130 24 | Out-Null
$txtWindrose = Add-TextBox $settingsTab 155 20 650 ""
$btnWindrose = Add-Button $settingsTab "Browse" 820 18 80 28

Add-Label $settingsTab "UE4SS" 18 58 130 24 | Out-Null
$txtUE4SS = Add-TextBox $settingsTab 155 58 650 ""
$btnUE4SS = Add-Button $settingsTab "Browse" 820 56 80 28

Add-Label $settingsTab "UE4SS Mods" 18 96 130 24 | Out-Null
$txtUE4SSMods = Add-TextBox $settingsTab 155 96 650 ""
$btnUE4SSMods = Add-Button $settingsTab "Browse" 820 94 80 28

Add-Label $settingsTab "Pak ~mods" 18 134 130 24 | Out-Null
$txtPaksMods = Add-TextBox $settingsTab 155 134 650 ""
$btnPaksMods = Add-Button $settingsTab "Browse" 820 132 80 28

Add-Label $settingsTab "Copied log" 18 172 130 24 | Out-Null
$txtCopiedLog = Add-TextBox $settingsTab 155 172 650 ""

Add-Label $settingsTab "Companion endpoint" 18 210 130 24 | Out-Null
$txtCompanionEndpoint = Add-TextBox $settingsTab 155 210 650 ""

Add-Label $settingsTab "Sessions folder" 18 248 130 24 | Out-Null
$txtSessionsRoot = Add-TextBox $settingsTab 155 248 650 ""
$btnSessionsRoot = Add-Button $settingsTab "Browse" 820 246 80 28

$btnSavePaths = Add-Button $settingsTab "Save Paths" 155 292 120 34
$btnOpenProject = Add-Button $settingsTab "Open Project" 285 292 120 34
$btnOpenPaks = Add-Button $settingsTab "Open Pak Folder" 415 292 130 34
$btnOpenUE4SS = Add-Button $settingsTab "Open UE4SS" 555 292 120 34

# Mods
Add-Label $modsTab "Selected Pak" 18 22 110 24 | Out-Null
$txtPak = Add-TextBox $modsTab 130 22 620 ""
$btnPak = Add-Button $modsTab "Browse" 765 20 80 28
$btnInstallPak = Add-Button $modsTab "Install" 18 62 95 32
$btnUninstallPak = Add-Button $modsTab "Uninstall" 123 62 95 32
$btnListPaks = Add-Button $modsTab "List" 228 62 95 32
$btnPreGameCheck = Add-Button $modsTab "Pre-game Check" 333 62 135 32

$lstPaks = New-Object System.Windows.Forms.ListBox
$lstPaks.Location = New-Object System.Drawing.Point(18, 110)
$lstPaks.Size = New-Object System.Drawing.Size(300, 370)
$lstPaks.Anchor = "Top,Left,Bottom"
$modsTab.Controls.Add($lstPaks)

$txtPakSummary = New-Object System.Windows.Forms.TextBox
$txtPakSummary.Multiline = $true
$txtPakSummary.ScrollBars = "Vertical"
$txtPakSummary.Location = New-Object System.Drawing.Point(335, 110)
$txtPakSummary.Size = New-Object System.Drawing.Size(560, 370)
$txtPakSummary.Anchor = "Top,Left,Right,Bottom"
$modsTab.Controls.Add($txtPakSummary)

# Runtime Tools
Add-Label $runtimeTab "Mod folder/archive" 18 22 110 24 | Out-Null
$txtRuntimeModSource = Add-TextBox $runtimeTab 130 22 620 ""
$btnRuntimeBrowse = Add-Button $runtimeTab "Select" 765 20 80 28
$btnRuntimeInspect = Add-Button $runtimeTab "Inspect" 850 20 70 28
$btnRuntimeInstall = Add-Button $runtimeTab "Install Selected" 18 62 130 32
$btnRuntimeDisable = Add-Button $runtimeTab "Disable" 158 62 95 32
$btnRuntimeUninstall = Add-Button $runtimeTab "Uninstall" 263 62 95 32
$btnRuntimeRefresh = Add-Button $runtimeTab "Refresh Installed" 368 62 120 32
$btnRuntimeOpenMods = Add-Button $runtimeTab "Open UE4SS Mods" 498 62 145 32
$btnRuntimeOpenLog = Add-Button $runtimeTab "Open Workbench Log" 18 100 150 32

$lstRuntimeMods = New-Object System.Windows.Forms.ListBox
$lstRuntimeMods.Location = New-Object System.Drawing.Point(18, 150)
$lstRuntimeMods.Size = New-Object System.Drawing.Size(320, 332)
$lstRuntimeMods.Anchor = "Top,Left,Bottom"
$runtimeTab.Controls.Add($lstRuntimeMods)

$lstModPackageDetails = New-Object System.Windows.Forms.ListBox
$lstModPackageDetails.Location = New-Object System.Drawing.Point(355, 150)
$lstModPackageDetails.Size = New-Object System.Drawing.Size(540, 130)
$lstModPackageDetails.Anchor = "Top,Left,Right"
$runtimeTab.Controls.Add($lstModPackageDetails)

$txtModPackageReadme = New-Object System.Windows.Forms.TextBox
$txtModPackageReadme.Multiline = $true
$txtModPackageReadme.ScrollBars = "Vertical"
$txtModPackageReadme.Location = New-Object System.Drawing.Point(355, 290)
$txtModPackageReadme.Size = New-Object System.Drawing.Size(540, 192)
$txtModPackageReadme.Anchor = "Top,Left,Right,Bottom"
$runtimeTab.Controls.Add($txtModPackageReadme)

$txtRuntimeSummary = New-Object System.Windows.Forms.TextBox
$txtRuntimeSummary.Multiline = $true
$txtRuntimeSummary.ScrollBars = "Vertical"
$txtRuntimeSummary.Location = New-Object System.Drawing.Point(18, 488)
$txtRuntimeSummary.Size = New-Object System.Drawing.Size(877, 38)
$txtRuntimeSummary.Anchor = "Top,Left,Right,Bottom"
$runtimeTab.Controls.Add($txtRuntimeSummary)

# World Map
Add-Label $mapTab "Companion capture" 18 20 160 24 | Out-Null
$btnCaptureQuick = Add-Button $mapTab "Quick" 18 58 90 34
$btnCapture5 = Add-Button $mapTab "5 sec" 118 58 90 34
$btnCapture10 = Add-Button $mapTab "10 sec" 218 58 90 34
$btnCapture20 = Add-Button $mapTab "20 sec" 318 58 90 34
$txtSessionSummary = New-Object System.Windows.Forms.TextBox
$txtSessionSummary.Multiline = $true
$txtSessionSummary.ScrollBars = "Vertical"
$txtSessionSummary.Location = New-Object System.Drawing.Point(18, 112)
$txtSessionSummary.Size = New-Object System.Drawing.Size(875, 370)
$txtSessionSummary.Anchor = "Top,Left,Right,Bottom"
$mapTab.Controls.Add($txtSessionSummary)

# Logs
$btnCopyLog = Add-Button $logsTab "Copy Latest Game Log" 18 18 160 32
$btnLoadLog = Add-Button $logsTab "Load Project Log" 188 18 130 32
Add-Label $logsTab "Search" 335 22 55 24 | Out-Null
$txtLogSearch = Add-TextBox $logsTab 390 20 240 ""
$lblLogSearchStatus = Add-Label $logsTab "Type text to find" 645 22 200 24
$txtLogView = New-Object System.Windows.Forms.RichTextBox
$txtLogView.Location = New-Object System.Drawing.Point(18, 64)
$txtLogView.Size = New-Object System.Drawing.Size(875, 420)
$txtLogView.Anchor = "Top,Left,Right,Bottom"
$txtLogView.Font = New-Object System.Drawing.Font("Consolas", 9)
$txtLogView.WordWrap = $false
$logsTab.Controls.Add($txtLogView)

# Test Sessions
Add-Label $sessionsTab "Session label" 18 22 110 24 | Out-Null
$txtSessionLabel = Add-TextBox $sessionsTab 130 22 300 "ManualSession"
$btnNewSession = Add-Button $sessionsTab "Create Session" 445 20 125 30
$btnMarkStart = Add-Button $sessionsTab "Mark Start" 18 64 105 32
$btnMarkNote = Add-Button $sessionsTab "Add Note" 133 64 105 32
$btnExportEvidence = Add-Button $sessionsTab "Export Evidence" 248 64 130 32
Add-Label $sessionsTab "Current session" 18 112 110 24 | Out-Null
$txtCurrentSession = Add-TextBox $sessionsTab 130 112 650 ""
$btnOpenSession = Add-Button $sessionsTab "Open" 795 110 80 28
$script:StatusBox = New-Object System.Windows.Forms.TextBox
$script:StatusBox.Multiline = $true
$script:StatusBox.ScrollBars = "Vertical"
$script:StatusBox.Location = New-Object System.Drawing.Point(18, 154)
$script:StatusBox.Size = New-Object System.Drawing.Size(875, 330)
$script:StatusBox.Anchor = "Top,Left,Right,Bottom"
$sessionsTab.Controls.Add($script:StatusBox)

Apply-SettingsToUi $settings

$btnWindrose.Add_Click({ $txtWindrose.Text = Select-Folder $txtWindrose.Text "Select the Windrose install folder" })
$btnUE4SS.Add_Click({ $txtUE4SS.Text = Select-Folder $txtUE4SS.Text "Select the UE4SS folder" })
$btnUE4SSMods.Add_Click({ $txtUE4SSMods.Text = Select-Folder $txtUE4SSMods.Text "Select the UE4SS Mods folder" })
$btnPaksMods.Add_Click({ $txtPaksMods.Text = Select-Folder $txtPaksMods.Text "Select the Pak ~mods folder" })
$btnSessionsRoot.Add_Click({ $txtSessionsRoot.Text = Select-Folder $txtSessionsRoot.Text "Select the sessions folder" })
$btnPak.Add_Click({ $txtPak.Text = Select-PakFile $txtPak.Text })
$btnRuntimeBrowse.Add_Click({
    try {
        $txtRuntimeModSource.Text = Select-ModPackage $txtRuntimeModSource.Text
        Update-ModPackageDetails
    } catch {
        Show-ErrorMessage $_.Exception.Message
        Write-Status "Inspect mod package failed: $($_.Exception.Message)"
    }
})
$btnRuntimeInspect.Add_Click({
    try {
        Update-ModPackageDetails
        Write-Status "Inspected mod package: $($txtRuntimeModSource.Text)"
    } catch {
        Show-ErrorMessage $_.Exception.Message
        Write-Status "Inspect mod package failed: $($_.Exception.Message)"
    }
})
$lstModPackageDetails.Add_SelectedIndexChanged({
    try {
        if ($lstModPackageDetails.SelectedItem -eq $null) { return }
        $line = [string]$lstModPackageDetails.SelectedItem
        if ($line.StartsWith("Read: ")) {
            $path = $line.Substring(6)
            if (Test-Path -LiteralPath $path) {
                $txtModPackageReadme.Text = Get-Content -Raw -LiteralPath $path
            }
        }
    } catch {
        $txtModPackageReadme.Text = $_.Exception.Message
    }
})

$btnSavePaths.Add_Click({
    try {
        Save-AppSettings (Get-UiSettings)
        Write-Status "Saved paths."
        Show-Info "Paths saved."
    } catch { Show-ErrorMessage $_.Exception.Message }
})

$btnOpenProject.Add_Click({ try { Open-Path $ProjectDir } catch { Show-ErrorMessage $_.Exception.Message } })
$btnOpenPaks.Add_Click({ try { if (-not (Test-Path -LiteralPath $txtPaksMods.Text)) { New-Item -ItemType Directory -Path $txtPaksMods.Text | Out-Null }; Open-Path $txtPaksMods.Text } catch { Show-ErrorMessage $_.Exception.Message } })
$btnOpenUE4SS.Add_Click({ try { Open-Path $txtUE4SS.Text } catch { Show-ErrorMessage $_.Exception.Message } })
$btnRuntimeOpenMods.Add_Click({ try { Open-Path $txtUE4SSMods.Text } catch { Show-ErrorMessage $_.Exception.Message } })
$btnRuntimeRefresh.Add_Click({ try { Refresh-RuntimeModList; Write-Status "Refreshed UE4SS runtime mod list." } catch { Show-ErrorMessage $_.Exception.Message } })
$btnRuntimeOpenLog.Add_Click({
    try {
        if (-not (Test-Path -LiteralPath $StatusLogPath)) { Set-Content -LiteralPath $StatusLogPath -Value "" -Encoding UTF8 }
        Open-Path $StatusLogPath
    } catch { Show-ErrorMessage $_.Exception.Message }
})

$btnRuntimeInstall.Add_Click({
    try {
        $ui = Get-UiSettings
        Update-ModPackageDetails
        $installSource = if ($script:SelectedModPackageRoot) { $script:SelectedModPackageRoot } else { $ui.SelectedRuntimeModPath }
        Save-AppSettings $ui
        $details = Get-ModPackageDetails $installSource
        if ($details.Kind -eq "Pak mod package") {
            $copied = @(Install-PakPackage $details.Root $ui.PaksModsPath)
            Refresh-PakList
            Refresh-RuntimeModList
            $message = "Pak package '$($details.Name)' installed. Copied $($copied.Count) file(s) to $($ui.PaksModsPath): $((($copied | ForEach-Object { Split-Path -Leaf $_ }) -join ', '))"
            Write-Status $message
            Show-Info $message
            return
        }
        if ($details.Kind -ne "UE4SS runtime mod") {
            throw "This package does not look like a UE4SS runtime mod or pak package. Inspect the README/install notes before installing."
        }
        $installed = Install-Ue4ssRuntimeMod $details.Root $ui.UE4SSModsPath
        $report = Get-RuntimeModInstallReport $details.Root $ui.UE4SSModsPath
        Refresh-RuntimeModList
        $status = if ($report.MatchesProject) { "installed latest selected version" } else { "installed but version mismatch" }
        $message = "Runtime mod '$($installed.Name)' $status. Source=$($report.SourceVersion); installed=$($report.InstalledVersion); mods.txt=$($report.ModsTxt); enabled.txt=$($report.EnabledTxt); path=$($installed.TargetPath)"
        Write-Status $message
        Show-Info $message
    } catch {
        Show-ErrorMessage $_.Exception.Message
        Write-Status "Install runtime mod failed: $($_.Exception.Message)"
    }
})

$btnRuntimeDisable.Add_Click({
    try {
        $ui = Get-UiSettings
        $modName = Get-SelectedRuntimeModName
        Disable-Ue4ssRuntimeMod $ui.UE4SSModsPath $modName
        Refresh-RuntimeModList
        Write-Status "Disabled runtime mod '$modName' in UE4SS mod lists."
    } catch {
        Show-ErrorMessage $_.Exception.Message
        Write-Status "Disable runtime mod failed: $($_.Exception.Message)"
    }
})

$btnRuntimeUninstall.Add_Click({
    try {
        $ui = Get-UiSettings
        $modName = Get-SelectedRuntimeModName
        if ([string]::IsNullOrWhiteSpace($modName)) { throw "Select a runtime mod first." }
        $answer = [System.Windows.Forms.MessageBox]::Show(
            "Uninstall '$modName' from UE4SS Mods?`n`nThis removes the mod folder and its mods.txt/enabled.txt entries.",
            $AppName,
            [System.Windows.Forms.MessageBoxButtons]::YesNo,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        )
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
        $removedPath = Uninstall-Ue4ssRuntimeMod $ui.UE4SSModsPath $modName
        Refresh-RuntimeModList
        Write-Status "Uninstalled runtime mod '$modName' from $removedPath."
    } catch {
        Show-ErrorMessage $_.Exception.Message
        Write-Status "Uninstall runtime mod failed: $($_.Exception.Message)"
    }
})

$btnInstallPak.Add_Click({
    try {
        $ui = Get-UiSettings
        Save-AppSettings $ui
        $copied = @(Install-SelectedPak $ui.SelectedPakPath $ui.PaksModsPath)
        Refresh-PakList
        Write-Status "Installed Pak files: $((($copied | ForEach-Object { Split-Path -Leaf $_ }) -join ', '))"
    } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Install Pak failed: $($_.Exception.Message)" }
})

$btnUninstallPak.Add_Click({
    try {
        $ui = Get-UiSettings
        $baseName = Get-PakBaseName $ui.SelectedPakPath
        if ($lstPaks.SelectedItem) { $baseName = [System.IO.Path]::GetFileNameWithoutExtension([string]$lstPaks.SelectedItem) }
        if ([string]::IsNullOrWhiteSpace($baseName)) { throw "Select a Pak first." }
        $answer = [System.Windows.Forms.MessageBox]::Show("Uninstall '$baseName' from ~mods?", $AppName, "YesNo", "Warning")
        if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
        $removed = @(Uninstall-PakFamily $baseName $ui.PaksModsPath)
        Refresh-PakList
        Write-Status "Uninstalled $baseName. Removed $($removed.Count) file(s)."
    } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Uninstall Pak failed: $($_.Exception.Message)" }
})

$btnListPaks.Add_Click({ try { Refresh-PakList; Write-Status "Refreshed installed Pak list." } catch { Show-ErrorMessage $_.Exception.Message } })
$btnPreGameCheck.Add_Click({ try { $txtPakSummary.Text = Get-PreGamePakCheck (Get-UiSettings).PaksModsPath; Write-Status "Ran pre-game Pak check." } catch { Show-ErrorMessage $_.Exception.Message } })

$btnCopyLog.Add_Click({
    try {
        $ui = Get-UiSettings
        Save-AppSettings $ui
        $result = Copy-LatestGameLogToProject $ui.UE4SSPath $ui.LastLogCopyPath
        Load-CopiedLog
        Write-Status "Copied latest game output log to project: $($result.Path) ($($result.Bytes) bytes; source updated $($result.SourceLastWriteTime))."
        Show-Info $result.Message
    } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Copy latest game log failed: $($_.Exception.Message)" }
})
$btnLoadLog.Add_Click({ try { Load-CopiedLog; Write-Status "Loaded copied UE4SS log." } catch { Show-ErrorMessage $_.Exception.Message } })
$txtLogSearch.Add_TextChanged({ Update-LogSearch })

$btnCaptureQuick.Add_Click({ try { Capture-Companion 1 } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Companion capture failed: $($_.Exception.Message)" } })
$btnCapture5.Add_Click({ try { Capture-Companion 5 } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Companion capture failed: $($_.Exception.Message)" } })
$btnCapture10.Add_Click({ try { Capture-Companion 10 } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Companion capture failed: $($_.Exception.Message)" } })
$btnCapture20.Add_Click({ try { Capture-Companion 20 } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Companion capture failed: $($_.Exception.Message)" } })

$btnNewSession.Add_Click({
    try {
        $path = New-TestSession $txtSessionLabel.Text
        $txtSessionSummary.Text = "Session created:`r`n$path"
    } catch { Show-ErrorMessage $_.Exception.Message }
})
$btnMarkStart.Add_Click({ try { Add-SessionEvent "test.marker" "Test start" } catch { Show-ErrorMessage $_.Exception.Message } })
$btnMarkNote.Add_Click({
    try {
        $note = [Microsoft.VisualBasic.Interaction]::InputBox("Session note", $AppName, "")
        if (-not [string]::IsNullOrWhiteSpace($note)) { Add-SessionEvent "note" $note }
    } catch { Show-ErrorMessage $_.Exception.Message }
})
$btnExportEvidence.Add_Click({
    try {
        $zipPath = Export-SessionEvidence
        Show-Info "Evidence exported:`n$zipPath"
    } catch { Show-ErrorMessage $_.Exception.Message; Write-Status "Export evidence failed: $($_.Exception.Message)" }
})
$btnOpenSession.Add_Click({ try { Open-Path $txtCurrentSession.Text } catch { Show-ErrorMessage $_.Exception.Message } })

try { Refresh-PakList } catch {}
try { Refresh-RuntimeModList } catch {}
try { Update-ModPackageDetails } catch {}
try { Load-CopiedLog } catch {}
Write-Status "Ready. Windrose Mod Workbench first milestone loaded."
if ($SmokeTest) {
    Write-Output "Smoke test initialized $AppName."
    return
}
[void]$form.ShowDialog()
