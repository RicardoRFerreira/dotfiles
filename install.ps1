<#
.SYNOPSIS
Links dotfiles packages into place on Windows, similar to `stow <package>`.

.EXAMPLE
./install.ps1 rex
./install.ps1 rex starship
./install.ps1 rex -WhatIf
./install.ps1 kitty -To appdata   # link kitty\.config\kitty to %AppData%\kitty
./install.ps1            # lists the available packages
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments)]
    [string[]]$Package,

    # Where to link: config (~\.config), appdata or localappdata.
    # Overrides the default, and is required for packages not listed below.
    [ValidateSet('config', 'appdata', 'localappdata')]
    [string]$To
)

$ErrorActionPreference = 'Stop'

$roots = @{
    config       = "$HOME\.config"
    appdata      = $env:APPDATA
    localappdata = $env:LOCALAPPDATA
}

# Default destination of each package. Item is the file or folder inside
# <package>\.config, when it isn't a folder named after the package.
$packages = [ordered]@{
    nvim     = @{ To = 'localappdata' }
    rex      = @{ To = 'appdata' }
    starship = @{ To = 'config'; Item = 'starship.toml' }
}

if (-not $Package) {
    "Usage: ./install.ps1 <package> [<package>...] [-To config|appdata|localappdata] [-WhatIf]"
    "Packages with a default destination: $($packages.Keys -join ', ')"
    return
}

# Check every name first, so a typo doesn't leave the job half done.
$unknown = $Package | Where-Object { -not $To -and -not $packages.Contains($_) }
if ($unknown) {
    throw "No default destination for: $($unknown -join ', '). Pass -To, or use one of: $($packages.Keys -join ', ')"
}

$failed = $false

foreach ($name in $Package) {
    $item = if ($packages[$name] -and $packages[$name]['Item']) { $packages[$name]['Item'] } else { $name }
    $root = if ($To) { $To } else { $packages[$name].To }
    $source = Join-Path $PSScriptRoot "$name\.config\$item"
    $target = Join-Path $roots[$root] $item

    if (-not (Test-Path $source)) {
        Write-Warning "${name}: $source does not exist."
        $failed = $true
        continue
    }

    $existing = Get-Item $target -Force -ErrorAction SilentlyContinue
    if ($existing) {
        if ($existing.LinkType -and $existing.Target -eq $source) {
            "${name}: already linked."
        } else {
            Write-Warning "${name}: $target already exists. Move or remove it, then run this again."
            $failed = $true
        }
        continue
    }

    # Junctions work without admin rights, but only for folders.
    $type = if (Test-Path $source -PathType Container) { 'Junction' } else { 'SymbolicLink' }

    if ($PSCmdlet.ShouldProcess($target, "Create $type to $source")) {
        try {
            New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
            New-Item -ItemType $type -Path $target -Target $source | Out-Null
            "${name}: linked $target -> $source"
        } catch {
            Write-Warning "${name}: $($_.Exception.Message)"
            if ($type -eq 'SymbolicLink') {
                Write-Warning "Turn on Windows Developer Mode or run as administrator."
            }
            $failed = $true
        }
    }
}

if ($failed) { exit 1 }
