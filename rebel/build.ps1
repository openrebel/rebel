$name = "rebel"
$version = "0.0"
$isPublish = $args.Contains("-p") -OR $args.Contains("--publish")

$releaseFile = "..\RELEASE"
if (Test-Path $releaseFile) {
    $version = (Get-Content $releaseFile -Raw).Trim()
} else {
    Write-Host "RELEASE file not found. Using default version 0.0.0.0"
    $version = "0.0"
}

$pairs = if ($isPublish) {
    @( # os, arch, suffix
        @("windows", "386",   "win-x86.exe"),
        @("windows", "amd64", "win-x64.exe"),
        @("windows", "arm64", "win-arm64.exe"),

        @("linux",   "386",   "linux-x86"),
        @("linux",   "amd64", "linux-x64"),
        @("linux",   "arm",   "linux-arm"),
        @("linux",   "arm64", "linux-arm64"),

        @("darwin",  "amd64", "macos-x64"),
        @("darwin",  "arm64", "macos-arm64")
    )
}
else {
    @(
        [string]@("windows", "amd64", "win-x64")
    )
}

if (!(Test-Path "..\build")) {
    New-Item -ItemType Directory -Path "..\build" | Out-Null
}

if ($isPublish) {

    # windres --target=pe-x86-64 resource.rc -O coff -o resource_windows_amd64.syso
    # windres --target=pe-i386 resource.rc -O coff -o resource_windows_386.syso

    for ($i=0; $i -lt $pairs.Count; $i++) {
        $os     = $pairs[$i][0]
        $arch   = $pairs[$i][1]
        $suffix = $pairs[$i][2]

        $Env:GOOS   = $os
        $Env:GOARCH = $arch
        $filename   = "$($name)-$($suffix)"

        $outPath = "..\build\$($filename)" 
        if (Test-Path $outPath) { Remove-Item $outPath -Force }

        go build `
            -o $outPath `
            -ldflags "-X main.versionString=$($version) -s -w" `
            .
    }
}
else {
    $exePath = "..\build\$($name)-win-amd64.exe"
    $Env:GOOS   = "windows"
    $Env:GOARCH = "amd64"

    go build `
        -o $exePath `
        -ldflags "-X main.versionString=$($version)" `
        .
}

if ($args.Contains("-r") -OR $args.Contains("--run")) {
    $exePath = Join-Path "..\build" "$($name)-win-x64.exe"
    & $exePath
}
