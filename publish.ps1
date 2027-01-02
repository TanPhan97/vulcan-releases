# Publish one Vulcan app: build -> installer -> GitHub release asset -> latest.json -> source tag.
#   powershell -ExecutionPolicy Bypass -File publish.ps1 -App studio -Notes "What changed" [-SkipBuild] [-AllowDirty]
#
# Before: bump the version in the app (pyproject.toml + __init__.py; Cad: Cargo.toml + Cargo.lock), commit and push it.
# Installed copies read latest.json at start, download the new installer (sha256 checked)
# and offer to install it when the app closes (<package>/updater.py in each app, Cad: crates/ui-egui/src/vulcan_update.rs; PDM and Vision have none yet).
# Needs: gh (logged in), git, the app's build tools (uv / .venv; Cad: Rust), Inno Setup 6.
param(
    [Parameter(Mandatory = $true)][ValidateSet("fea", "instruct", "plastic", "studio", "diagram", "promap", "cad", "gear", "cam", "pdm", "vision", "launcher")][string]$App,
    [string]$Notes = "",
    [switch]$SkipBuild,
    [switch]$AllowDirty
)
$ErrorActionPreference = "Stop"
$here = $PSScriptRoot
$ws = Split-Path -Parent $here
$releasesRepo = "TanPhan97/vulcan-releases"

$apps = @{
    fea      = @{ id = "vulcan-fea";      name = "Vulcan FEA";      dir = "VulcanFEA";       prefix = "VulcanFEA"
                  build = { cmd /c packaging\build_exe.bat }
                  ver = { & .\.venv\Scripts\python.exe -c "import vulcanfea; print(vulcanfea.__version__)" } }
    instruct = @{ id = "vulcan-instruct"; name = "Vulcan Instruct"; dir = "Vulcan-Instruct"; prefix = "VulcanInstruct"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_instruct; print(vulcan_instruct.__version__)" } }
    plastic  = @{ id = "vulcan-plastic";  name = "Vulcan Plastic";  dir = "VulcanPlastic";   prefix = "VulcanPlastic"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File build_exe.ps1 }
                  ver = { & .\.venv\Scripts\python.exe -c "import vulcan_plastic; print(vulcan_plastic.__version__)" } }
    studio   = @{ id = "vulcan-studio";   name = "Vulcan Studio";   dir = "Vulcan-Studio";   prefix = "VulcanStudio"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_studio; print(vulcan_studio.__version__)" } }
    diagram  = @{ id = "vulcan-diagram";  name = "Vulcan Diagram";  dir = "Vulcan-Diagram";  prefix = "VulcanDiagram"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_diagram; print(vulcan_diagram.__version__)" } }
    promap   = @{ id = "vulcan-promap";   name = "Vulcan Promap";   dir = "Vulcan-Promap";   prefix = "VulcanPromap"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_promap; print(vulcan_promap.__version__)" } }
    gear     = @{ id = "vulcan-gear";     name = "Vulcan Gear";     dir = "Vulcan-Gear";     prefix = "VulcanGear"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_gear; print(vulcan_gear.__version__)" } }
    cam      = @{ id = "vulcan-cam";       name = "Vulcan CAM";       dir = "Vulcan-CAM";      prefix = "VulcanCAM"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_cam; print(vulcan_cam.__version__)" } }
    pdm      = @{ id = "vulcan-pdm";       name = "Vulcan PDM";       dir = "Vulcan-PDM";      prefix = "VulcanPDM"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_pdm; print(vulcan_pdm.__version__)" } }
    launcher = @{ id = "vulcan-launcher";  name = "Vulcan Launcher";  dir = "Vulcan-Launcher"; prefix = "VulcanLauncher"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { uv run python -c "import vulcan_launcher; print(vulcan_launcher.__version__)" } }
    # GPL-3.0: the source of the released version is attached to the release
    vision   = @{ id = "vulcan-vision";    name = "Vulcan Vision";    dir = "Vulcan-Vision";   prefix = "VulcanVision"; source = $true
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\build_exe.ps1 }
                  ver = { [regex]::Match((Get-Content src\locations.py -Raw), '(?m)^VERSION\s*=\s*"([^"]+)"').Groups[1].Value } }
    # source tags of Cad start with "vulcan-": plain v* tags belong to its upstream (CADCraft)
    cad      = @{ id = "vulcan-cad";      name = "Vulcan Cad";      dir = "Vulcan-Cad";      prefix = "VulcanCad"; tag = "vulcan-v"
                  build = { powershell -NoProfile -ExecutionPolicy Bypass -File packaging\windows\vulcan-installer.ps1 }
                  ver = { [regex]::Match((Get-Content Cargo.toml -Raw), '(?ms)^\[workspace\.package\].*?^version\s*=\s*"([^"]+)"').Groups[1].Value } }
}
# gh's login for git (the Windows credential manager may hold another GitHub account)
$ghLogin = @("-c", "credential.https://github.com.helper=", "-c", "credential.https://github.com.helper=!gh auth git-credential")
function ConvertTo-Ver([string]$s) {
    $p = @($s -split '\.') + @("0", "0", "0")
    [version](($p[0..2] | ForEach-Object { [int]$_ }) -join '.')
}

$a = $apps[$App]
$src = Join-Path $ws $a.dir
$env:PYTHONIOENCODING = "utf-8"

Push-Location $src
try {
    if (-not $AllowDirty -and (git status --porcelain)) { throw "$($a.dir) has uncommitted changes (commit first or -AllowDirty)" }
    $version = ((& $a.ver) | Select-Object -Last 1).Trim()
    if ($version -notmatch '^\d+(\.\d+)*$') { throw "bad version: '$version'" }
    $tag = "$App-v$version"

    $manifestPath = Join-Path $here "latest.json"
    $manifest = Get-Content $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $current = $manifest.apps.($a.id)
    if ($current -and ((ConvertTo-Ver $current.version) -ge (ConvertTo-Ver $version))) {
        throw "$($a.name) $version is not newer than the published $($current.version): bump the version first"
    }

    if (-not $SkipBuild) {
        Write-Host "[publish] building $($a.name) $version ..." -ForegroundColor Cyan
        & $a.build
        if ($LASTEXITCODE -ne 0) { throw "build failed" }
    }
    $setup = Join-Path $src "dist\$($a.prefix)-Setup-$version.exe"
    if (-not (Test-Path $setup)) { throw "installer not found: $setup" }
    $item = Get-Item $setup
    $sha = (Get-FileHash $setup -Algorithm SHA256).Hash.ToLower()
    Write-Host ("[publish] {0} ({1:N0} MB) sha256 {2}" -f $item.Name, ($item.Length / 1MB), $sha)
    $assets = @($setup)
    if ($a.source) {
        $zip = Join-Path $src "dist\$($a.prefix)-Source-$version.zip"
        git archive --format=zip "--prefix=$($a.prefix)-$version/" -o $zip HEAD
        if ($LASTEXITCODE -ne 0) { throw "git archive failed" }
        $assets += $zip
    }
} finally {
    Pop-Location
}

# 1. GitHub release with the installer
$notesText = if ($Notes) { $Notes } else { "$($a.name) $version" }
gh release create $tag @assets --repo $releasesRepo --title "$($a.name) $version" --notes $notesText
if ($LASTEXITCODE -ne 0) { throw "gh release create failed" }
$url = "https://github.com/$releasesRepo/releases/download/$tag/$($item.Name)"

# 2. latest.json (read by the installed apps)
$entry = [ordered]@{
    version = $version; url = $url; sha256 = $sha; size = $item.Length
    notes = $Notes; date = (Get-Date -Format "yyyy-MM-dd")
}
$manifest.apps | Add-Member -Force -NotePropertyName $a.id -NotePropertyValue ([pscustomobject]$entry)
$json = $manifest | ConvertTo-Json -Depth 5
[IO.File]::WriteAllText($manifestPath, $json + "`n", (New-Object Text.UTF8Encoding($false)))

Push-Location $here
try {
    git add latest.json
    git commit -q -m "$($a.name) $version"
    git @ghLogin push -q
    if ($LASTEXITCODE -ne 0) { throw "push of latest.json failed (release $tag exists: fix, then push latest.json by hand)" }
} finally {
    Pop-Location
}

# 3. tag the source repo at the released commit
$srcTag = "$(if ($a.tag) { $a.tag } else { "v" })$version"
if (git -C $src tag -l $srcTag) {
    Write-Warning "tag $srcTag already exists in $($a.dir)"
} else {
    git -C $src tag -a $srcTag -m "$($a.name) $version"
    git @ghLogin -C $src push -q origin $srcTag
    if ($LASTEXITCODE -ne 0) { Write-Warning "push of tag $srcTag failed in $($a.dir)" }
}

Write-Host "[publish] done: $url" -ForegroundColor Green
