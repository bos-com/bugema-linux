<#
.SYNOPSIS
    Creates and configures a Hyper-V Generation 2 virtual machine for Ubuntu 26.04 LTS
    as the foundation for a Bugema Linux workstation.

.DESCRIPTION
    Automates Activity 1 of Assignment 2 (Linux Installation and System Administration)
    for the Bugema Linux project (BOSC). Configures UEFI firmware, Secure Boot for
    Linux (MicrosoftUEFICertificateAuthority), virtual disk, memory, CPU, and networking.

.PARAMETER VMName
    Name of the Hyper-V virtual machine. Defaults to "bugema-linux-base".

.PARAMETER IsoPath
    Full path to the Ubuntu 26.04 LTS desktop or server ISO image.

.PARAMETER VhdPath
    Full path for the virtual hard disk (.vhdx). Defaults to the Hyper-V default
    virtual hard disk folder under <VMName>.vhdx.

.PARAMETER SwitchName
    Name of the Hyper-V virtual switch. Defaults to "Default Switch".

.PARAMETER MemoryStartupGB
    Startup memory in GB. Defaults to 4.

.PARAMETER DiskSizeGB
    Maximum dynamic VHDX size in GB. Defaults to 40.

.PARAMETER ProcessorCount
    Number of virtual CPUs. Defaults to 2.

.EXAMPLE
    .\create-bugema-vm.ps1 -IsoPath "C:\ISOs\ubuntu-26.04-desktop-amd64.iso"
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter()]
    [string]$VMName = "bugema-linux-base",

    [Parameter(Mandatory = $true)]
    [string]$IsoPath,

    [Parameter()]
    [string]$VhdPath,

    [Parameter()]
    [string]$SwitchName = "Default Switch",

    [Parameter()]
    [ValidateRange(2, 64)]
    [int]$MemoryStartupGB = 4,

    [Parameter()]
    [ValidateRange(20, 500)]
    [int]$DiskSizeGB = 40,

    [Parameter()]
    [ValidateRange(1, 16)]
    [int]$ProcessorCount = 2
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Assert-Prerequisites {
    $principal = New-Object Security.Principal.WindowsPrincipal(
        [Security.Principal.WindowsIdentity]::GetCurrent()
    )
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw "Run this script from an elevated (Administrator) PowerShell session."
    }

    if (-not (Get-Command -Name New-VM -ErrorAction SilentlyContinue)) {
        throw "Hyper-V PowerShell module is not available. Enable Hyper-V first."
    }

    if (-not (Test-Path -LiteralPath $IsoPath -PathType Leaf)) {
        throw "Ubuntu ISO not found at: $IsoPath"
    }

    if (Get-VM -Name $VMName -ErrorAction SilentlyContinue) {
        throw "A Hyper-V VM named '$VMName' already exists."
    }

    $vmSwitch = Get-VMSwitch -Name $SwitchName -ErrorAction SilentlyContinue
    if (-not $vmSwitch) {
        throw "Hyper-V virtual switch '$SwitchName' was not found. Create or specify a valid switch."
    }
}

Assert-Prerequisites

if (-not $VhdPath) {
    $defaultVhdRoot = (Get-VMHost).VirtualHardDiskPath
    $VhdPath = Join-Path -Path $defaultVhdRoot -ChildPath "$VMName.vhdx"
}

$memoryBytes = [int64]$MemoryStartupGB * 1GB
$diskBytes = [int64]$DiskSizeGB * 1GB

if ($PSCmdlet.ShouldProcess($VMName, "Create Hyper-V Gen 2 VM and attach Ubuntu ISO")) {
    New-VM -Name $VMName `
        -Generation 2 `
        -MemoryStartupBytes $memoryBytes `
        -NewVHDPath $VhdPath `
        -NewVHDSizeBytes $diskBytes `
        -SwitchName $SwitchName | Out-Null

    Set-VMProcessor -VMName $VMName -Count $ProcessorCount

    Set-VMMemory -VMName $VMName `
        -DynamicMemoryEnabled $true `
        -MinimumBytes 2GB `
        -StartupBytes $memoryBytes `
        -MaximumBytes $memoryBytes

    # Align with ADR-005: UEFI + Secure Boot using Microsoft UEFI CA for Ubuntu signed shim
    Set-VMFirmware -VMName $VMName `
        -EnableSecureBoot On `
        -SecureBootTemplate "MicrosoftUEFICertificateAuthority"

    $dvdDrive = Add-VMDvdDrive -VMName $VMName -Path $IsoPath -Passthru
    $hardDrive = Get-VMHardDiskDrive -VMName $VMName
    $networkAdapter = Get-VMNetworkAdapter -VMName $VMName

    Set-VMFirmware -VMName $VMName -BootOrder $dvdDrive, $hardDrive, $networkAdapter

    Enable-VMIntegrationService -VMName $VMName -Name "Guest Service Interface" -ErrorAction SilentlyContinue

    Write-Host "Created Hyper-V VM '$VMName' successfully." -ForegroundColor Green
    Get-VM -Name $VMName | Format-Table Name, Generation, State, ProcessorCount, MemoryAssigned -AutoSize
    Write-Host "Next step: Connect via vmconnect.exe localhost `"$VMName`" and start the VM to install Ubuntu 26.04 LTS."
}
