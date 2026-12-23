#Requires -Version 5.1
<#
.SYNOPSIS
    Install your public key on a remote host, like OpenSSH's ssh-copy-id.
    by Adri 'C-Fu' Idzwan Mansor
    c-fu@homelab.my

.DESCRIPTION
    Windows PowerShell implementation of ssh-copy-id(1). It copies a public key
    into ~/.ssh/authorized_keys on a remote machine over ssh so you can log in
    without typing a password.

    The familiar short options (-i, -p, -o, -f, -n, -h) are accepted as aliases
    of the PowerShell parameters.

.PARAMETER IdentityFile
    Public key file to install. If the file does not exist but "<file>.pub"
    does, that one is used instead.

.PARAMETER Port
    Port to connect to on the remote host.

.PARAMETER SshOption
    Extra option passed to ssh, for example StrictHostKeyChecking=accept-new.
    Can be repeated.

.PARAMETER Force
    Install the key even if it is already present.

.PARAMETER DryRun
    Print the ssh command that would run and do nothing.

.PARAMETER Help
    Show help.

.PARAMETER Target
    [user@]hostname, optionally followed by extra ssh arguments.

.EXAMPLE
    .\ssh-copy-id.ps1 user@server.example.com

.EXAMPLE
    .\ssh-copy-id.ps1 -i $env:USERPROFILE\.ssh\id_ed25519.pub -p 2222 admin@192.168.1.20

.EXAMPLE
    .\ssh-copy-id.ps1 -o StrictHostKeyChecking=accept-new pi@raspberrypi.local
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [Alias('i')] [string]   $IdentityFile,
    [Alias('p')] [string]   $Port,
    [Alias('o')] [string[]] $SshOption,
    [Alias('f')] [switch]   $Force,
    [Alias('n')] [switch]   $DryRun,
    [Alias('h')] [switch]   $Help,
    [Parameter(ValueFromRemainingArguments = $true)] [string[]] $Target
)

$ErrorActionPreference = 'Stop'

function Write-Err([string] $Message) {
    [Console]::Error.WriteLine($Message)
}

function Show-Usage {
    Write-Host 'Usage: ssh-copy-id.ps1 [-i identity_file] [-p port] [-o ssh_option] [-f] [-n] [-h] [user@]hostname'
    Write-Host ''
    Write-Host 'Copies your public key to a remote host so you can log in without a password.'
    Write-Host ''
    Write-Host '  -i file   public key file to install (default: id_ed25519.pub, id_ecdsa.pub,'
    Write-Host '            id_rsa.pub, id_dsa.pub or keys loaded in ssh-agent)'
    Write-Host '  -p port   port to connect to on the remote host'
    Write-Host '  -o opt    option passed to ssh (several options: -o opt1,opt2)'
    Write-Host '  -f        force: install the key even if it is already present'
    Write-Host '  -n        dry run: print what would be done, do nothing'
    Write-Host '  -h        show this help'
}

if ($Help) {
    Show-Usage
    exit 0
}

if (-not $Target -or $Target.Count -eq 0) {
    Write-Err 'ssh-copy-id: no host specified'
    Show-Usage
    exit 1
}

$homeDir = if ($HOME) { $HOME } else { $env:USERPROFILE }
$tmpKey = $null

try {
    # ---- pick the key ---------------------------------------------------
    $keyFile = $IdentityFile
    if (-not $keyFile) {
        $sshDir = Join-Path $homeDir '.ssh'
        foreach ($name in 'id_ed25519.pub', 'id_ecdsa.pub', 'id_rsa.pub', 'id_dsa.pub') {
            $candidate = Join-Path $sshDir $name
            if (Test-Path -LiteralPath $candidate -PathType Leaf) {
                $keyFile = $candidate
                break
            }
        }
    }
    if (-not $keyFile) {
        $sshDir = Join-Path $homeDir '.ssh'
        $other = Get-ChildItem -LiteralPath $sshDir -Filter 'id*.pub' -File -ErrorAction SilentlyContinue |
                 Select-Object -First 1
        if ($other) { $keyFile = $other.FullName }
    }
    if (-not $keyFile) {
        $agentKeys = & ssh-add -L 2>$null
        if ($LASTEXITCODE -eq 0 -and $agentKeys) {
            $tmpKey = Join-Path ([IO.Path]::GetTempPath()) ('ssh-copy-id-agent-{0}.tmp' -f [guid]::NewGuid())
            Set-Content -LiteralPath $tmpKey -Value $agentKeys -Encoding Ascii
            $keyFile = $tmpKey
        }
    }
    if (-not $keyFile) {
        Write-Err 'ssh-copy-id: no identities found'
        Write-Host '  Create one with: ssh-keygen -t ed25519'
        Write-Host '  or pass one with: -i path\to\key.pub'
        exit 1
    }
    if (-not (Test-Path -LiteralPath $keyFile -PathType Leaf)) {
        if (Test-Path -LiteralPath ($keyFile + '.pub') -PathType Leaf) {
            $keyFile += '.pub'
        } else {
            Write-Err "ssh-copy-id: key file not found: `"$keyFile`""
            exit 1
        }
    }

    # ---- remote command -------------------------------------------------
    # umask 077 keeps ~/.ssh and authorized_keys private. The key arrives on
    # stdin, CR characters are stripped, and exit code 3 means "already there".
    $remoteCommand = @'
umask 077; mkdir -p ~/.ssh; touch ~/.ssh/authorized_keys; t=~/.ssh/.scid.$$; cat > $t; tr -d '\r' < $t > $t.n; mv $t.n $t; if grep -qxF -f $t ~/.ssh/authorized_keys; then rm -f $t; exit 3; fi; cat $t >> ~/.ssh/authorized_keys; rm -f $t
'@
    if ($Force) {
        $remoteCommand = @'
umask 077; mkdir -p ~/.ssh; t=~/.ssh/.scid.$$; cat > $t; tr -d '\r' < $t > $t.n; mv $t.n $t; cat $t >> ~/.ssh/authorized_keys; rm -f $t
'@
    }
    $remoteCommand = $remoteCommand.TrimEnd("`r", "`n")

    # ---- ssh arguments --------------------------------------------------
    # Each -o value may be a comma-separated list: -o opt1,opt2
    $sshArgs = @()
    $displayArgs = @()
    foreach ($opt in @($SshOption)) {
        if (-not $opt) { continue }
        foreach ($piece in ($opt -split ',')) {
            if (-not $piece) { continue }
            $sshArgs += @('-o', $piece)
            $displayArgs += ('-o "{0}"' -f $piece)
        }
    }
    if ($Port) {
        $sshArgs += @('-p', $Port)
        $displayArgs += "-p $Port"
    }
    $sshArgs += $Target
    $displayArgs += $Target

    # ---- dry run --------------------------------------------------------
    if ($DryRun) {
        Write-Host 'Would run:'
        Write-Host ('  ssh {0} "{1}" < "{2}"' -f ($displayArgs -join ' '), $remoteCommand, $keyFile)
        exit 0
    }

    # ---- real run -------------------------------------------------------
    if (-not (Get-Command ssh -ErrorAction SilentlyContinue)) {
        Write-Err 'ssh-copy-id: ssh.exe was not found in PATH'
        exit 1
    }

    Get-Content -LiteralPath $keyFile -Raw | & ssh @sshArgs $remoteCommand
    $rc = $LASTEXITCODE

    if ($rc -eq 3) {
        Write-Err 'WARNING: All keys were skipped because they already exist on the remote system.'
        Write-Err '         (if you think this is a mistake, you may want to use the -f option)'
        exit 0
    }
    if ($rc -ne 0) {
        Write-Err "ssh-copy-id: failed to install the key (ssh exited with $rc)"
        exit 1
    }

    $nKeys = @(Get-Content -LiteralPath $keyFile).Count
    Write-Output "Number of key(s) added: $nKeys"
}
finally {
    if ($tmpKey) {
        Remove-Item -LiteralPath $tmpKey -Force -ErrorAction SilentlyContinue
    }
}
exit 0
