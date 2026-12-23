# ssh-copy-id for Windows (cmd.exe and PowerShell)
**Languages:** English | [Bahasa Melayu](README.ms-MY.md)

Two native Windows implementations of OpenSSH's
[`ssh-copy-id(1)`](https://man.openbsd.org/ssh-copy-id) shell script:

- [`ssh-copy-id.cmd`](ssh-copy-id.cmd) - batch file for `cmd.exe`
- [`ssh-copy-id.ps1`](ssh-copy-id.ps1) - PowerShell script

Both install your public key in the `~/.ssh/authorized_keys` file of a remote
machine so you can log in with `ssh` without typing a password - no WSL, no Git
Bash, no Cygwin.

```
ssh-copy-id [-f] [-n] [-i identity_file] [-p port] [-o ssh_option] [user@]hostname
```

## Quickstart

Run direct from GitHub:

**PowerShell**
```powershell
$url = "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd"; $file = Join-Path $env:TEMP "ssh-copy-id-$PID.cmd"; try { Invoke-WebRequest $url -OutFile $file; if ($?) { & $file user@hostname } } finally { Remove-Item $file -ErrorAction SilentlyContinue }
```

**cmd.exe**
```bat
curl -fsSL https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd -o "%TEMP%\ssh-copy-id.cmd" && call "%TEMP%\ssh-copy-id.cmd" user@192.168.1.100 && del "%TEMP%\ssh-copy-id.cmd"
```

replace user@hostname with the username and ip or hostname of the target machine.

OR

Download and run either version.

**cmd.exe**
```bat
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd" -o "%USERPROFILE%\ssh-copy-id.cmd"
"%USERPROFILE%\ssh-copy-id.cmd" user@server.example.com
```

**PowerShell**
```powershell
curl.exe -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.ps1" -o "$env:USERPROFILE\ssh-copy-id.ps1"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\ssh-copy-id.ps1" user@server.example.com
```

`curl.exe` is spelled out because in PowerShell `curl` is an alias for
`Invoke-WebRequest`. `-ExecutionPolicy Bypass` keeps a freshly downloaded
script runnable; see [Running the PowerShell script](#running-the-powershell-script).

## Contents

- [Quickstart](#quickstart)
- [What it does](#what-it-does)
- [Requirements](#requirements)
- [Installation](#installation)
  - [Downloading with curl from cmd](#downloading-with-curl-from-cmd)
  - [Downloading with PowerShell](#downloading-with-powershell)
  - [Running the PowerShell script](#running-the-powershell-script)
  - [Putting them on PATH](#putting-them-on-path)
- [Usage](#usage)
- [Options](#options)
- [Examples](#examples)
- [How it works](#how-it-works)
- [Exit codes](#exit-codes)
- [Differences from the Linux ssh-copy-id](#differences-from-the-linux-ssh-copy-id)
- [Troubleshooting](#troubleshooting)
- [Security notes](#security-notes)
- [Uninstall](#uninstall)

## What it does

Given a host you can already reach with `ssh` (for example with a password), it:

1. Picks a public key (yours, or one you name with `-i`).
2. Opens a single SSH connection to the host.
3. On the remote side, creates `~/.ssh` (mode `700`) and `~/.ssh/authorized_keys`
   if they do not exist, checks whether the key is already installed, and appends
   it if it is not.
4. Prints `Number of key(s) added: N`, or the familiar warning
   `All keys were skipped because they already exist on the remote system`.

After that, `ssh user@host` should log in with the key. Both the `.cmd` and the
`.ps1` version do exactly the same remote work and print the same messages.

## Requirements

| Component | Requirement |
| --- | --- |
| OS | Windows 10 (1809+) or Windows 11 |
| Shell | `cmd.exe` for the `.cmd` version; Windows PowerShell 5.1+ (built in) or PowerShell 7+ for the `.ps1` version |
| SSH client | OpenSSH for Windows (`ssh.exe`, `ssh-add.exe`, `ssh-keygen.exe`). Installed by default on modern Windows; otherwise *Settings -> Apps -> Optional features -> OpenSSH Client*. |
| Remote host | A POSIX-ish shell (Linux, BSD, macOS, ...). The remote side uses `sh`, `mkdir`, `touch`, `cat`, `tr`, `mv`, `grep` and `rm`. |
| Optional | The Windows `ssh-agent` service, only if you want keys loaded in an agent to be picked up automatically. |

Check what you have:

```bat
where ssh
ssh -V
where curl
curl --version
```

```powershell
Get-Command ssh
ssh -V
$PSVersionTable.PSVersion
```

## Installation

Both files are single, dependency-free scripts. Save them anywhere and either
call them by path or put their folder on `PATH`.

### Downloading with curl from cmd

Windows 10 (1803+) and Windows 11 ship with `curl.exe` in
`C:\Windows\System32`, so this works in a plain cmd window. Open cmd
(`Win+R`, type `cmd`, press Enter) and download the files to your home directory:

```bat
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd" -o "%USERPROFILE%\ssh-copy-id.cmd"
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.ps1" -o "%USERPROFILE%\ssh-copy-id.ps1"
```

Those URLs point at this project's repository (branch `main`); substitute your
own location if you host the files elsewhere. For a file served from a machine
on your LAN:

```bat
curl -fsSL "http://192.168.1.10/tools/ssh-copy-id.cmd" -o "%USERPROFILE%\ssh-copy-id.cmd"
```

What the flags mean:

| Flag | Meaning |
| --- | --- |
| `-f` | Fail on HTTP errors (a 404 writes nothing instead of saving an error page). |
| `-s` | Silent: no progress meter. |
| `-S` | Still show errors when combined with `-s`. |
| `-L` | Follow redirects (GitHub raw URLs and most download links redirect). |
| `-o file` | Write the body to `file` instead of the console. |

Useful variants:

```bat
:: print the file to the console instead of saving it
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd"

:: show response headers only, to check the URL exists
curl -fsSI "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd"

:: save into the current directory
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd" -o ssh-copy-id.cmd

:: verify the download
findstr /C:"@echo off" "%USERPROFILE%\ssh-copy-id.cmd"
```

#### cmd.exe quoting rules for curl

This is where cmd differs from a Linux shell, and it trips people up:

- **There is no single-quote quoting in cmd.** `'https://...'` is passed to curl
  literally, quotes included, and curl fails. Always use double quotes:
  `curl "https://..."`.
- **Quote any URL containing `&`.** cmd treats `&` as a command separator, so
  `https://x/?a=1&b=2` unquoted runs `b=2` as a second command. `"https://x/?a=1&b=2"`
  is safe. `^&` also works but quoting is clearer.
- **`%` is expanded by cmd.** In an interactive cmd window `%USERPROFILE%` becomes
  your home path, which is handy. Inside a `.bat`/`.cmd` file, a literal percent
  (for example in `%20` inside a URL) must be doubled: `%%20`.
- **Line continuation is `^`** at the end of a line (there is no `\` continuation):

  ```bat
  curl -fsSL ^
       "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd" ^
       -o "%USERPROFILE%\ssh-copy-id.cmd"
  ```
- **Use `-o` rather than `>`** when possible: `curl ... > file` also works, but
  `-o` gives better errors and avoids cmd's redirection quirks.
- **Proxies** are taken from the `HTTPS_PROXY` / `HTTP_PROXY` environment
  variables (`set HTTPS_PROXY=http://proxy:8080`), or pass `--proxy`.

### Downloading with PowerShell

In a PowerShell window, `curl` is an alias for `Invoke-WebRequest` with
completely different syntax - use `curl.exe` for the real curl, or use the
PowerShell cmdlet directly:

```powershell
curl.exe -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.ps1" -o "$env:USERPROFILE\ssh-copy-id.ps1"

# or, without curl:
Invoke-WebRequest -UseBasicParsing "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.ps1" -OutFile "$env:USERPROFILE\ssh-copy-id.ps1"
```

Note that PowerShell uses `$env:USERPROFILE`, not `%USERPROFILE%`, and that
`$`-expressions (`%h`, `%p`, ...) are *not* expanded by PowerShell, so
`-o "ProxyCommand=ssh jump nc %h %p"` arrives at ssh exactly as typed.

### Running the PowerShell script

```powershell
.\ssh-copy-id.ps1 user@server.example.com

# if your execution policy blocks scripts:
powershell -ExecutionPolicy Bypass -File .\ssh-copy-id.ps1 user@server.example.com
```

Check the policy with `Get-ExecutionPolicy`. If scripts are disabled
(`Restricted` or `AllSigned`), either use the one-off `-ExecutionPolicy Bypass`
form above, or allow local scripts permanently for your account:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Files downloaded from the internet also carry the *Mark of the Web*, which
`RemoteSigned` refuses to run. Unblock them once:

```powershell
Unblock-File .\ssh-copy-id.ps1
# or: Get-Item .\ssh-copy-id.ps1 | Unblock-File
```

### Putting them on PATH

Once the scripts are in a folder, either call them with their full path, or add
the folder to `PATH`. To add your user folder permanently (open a **new**
window afterwards):

```bat
setx PATH "%PATH%;%USERPROFILE%"
```

`setx` writes the *expanded* value, so run it once - repeating it appends the
path again and again - and it truncates values longer than 1024 characters. If
you are unsure about your `PATH`, prefer editing it from *System Properties ->
Environment Variables*. You can also just copy the files into a folder that is
already on `PATH`.

Then verify:

```bat
where ssh-copy-id.cmd
where ssh-copy-id.ps1
ssh-copy-id -h
```

```powershell
ssh-copy-id.ps1 -h
```

## Usage

```bat
:: cmd.exe
ssh-copy-id [options] [user@]hostname
```

```powershell
# PowerShell
.\ssh-copy-id.ps1 [-i identity_file] [-p port] [-o ssh_option[,ssh_option]] [-f] [-n] [-h] [user@]hostname
```

Options must come **before** the host name (same as the Linux script, which uses
`getopts`). Everything after the host is passed through to `ssh`.

The first connection will ask you to accept the host key (if it is new) and for
the remote password - exactly as a normal `ssh` login would. Once the key is
installed, subsequent logins use it.

## Options

| Option | cmd.exe | PowerShell | Description |
| --- | --- | --- | --- |
| `-i file` | yes | `-IdentityFile` (alias `-i`) | Public key file to install. If `file` does not exist but `file.pub` does, `file.pub` is used. Default: see [How it works](#how-it-works). |
| `-p port` | yes | `-Port` (alias `-p`) | Port to connect to on the remote host (passed to `ssh` as `-p port`). |
| `-o opt` | repeatable | `-SshOption` (alias `-o`) | Extra option passed to `ssh`, e.g. `StrictHostKeyChecking=accept-new`. The cmd version repeats `-o opt`; the PowerShell version takes a comma-separated list: `-o opt1,opt2`. |
| `-f` | yes | `-Force` (alias `-f`) | Force: install the key even if it is already present. |
| `-n` | yes | `-DryRun` (alias `-n`) | Dry run: print the `ssh` command that would be executed and do nothing. |
| `-h` | yes | `-Help` (alias `-h`; `-?` also works) | Show help. |
| `--` | yes | only in a PowerShell session | End of options: the next argument is the host, even if it starts with `-`. |
| `-Target` | - | yes | Host and extra ssh arguments; use it for hosts that start with `-` when `--` is not available (e.g. with `powershell -File`). |

## Examples

cmd.exe:

```bat
:: install your default key on the host, logging in as your current user name
ssh-copy-id server.example.com

:: as another user, on a non-standard port
ssh-copy-id -p 2222 admin@192.168.1.20

:: install a specific key
ssh-copy-id -i "%USERPROFILE%\.ssh\id_ed25519.pub" deploy@web01

:: skip the known_hosts prompt for a fresh machine (first connect only)
ssh-copy-id -o StrictHostKeyChecking=accept-new pi@raspberrypi.local

:: see what would happen without connecting
ssh-copy-id -n -p 2222 admin@192.168.1.20

:: re-install even though the key is already there (for example to fix perms)
ssh-copy-id -f admin@192.168.1.20

:: pass several ssh options; values with spaces must be quoted
ssh-copy-id -o ConnectTimeout=5 -o "ProxyCommand=ssh jump nc %h %p" target.internal
```

PowerShell:

```powershell
.\ssh-copy-id.ps1 server.example.com
.\ssh-copy-id.ps1 -p 2222 admin@192.168.1.20
.\ssh-copy-id.ps1 -i "$env:USERPROFILE\.ssh\id_ed25519.pub" deploy@web01
.\ssh-copy-id.ps1 -o StrictHostKeyChecking=accept-new pi@raspberrypi.local
.\ssh-copy-id.ps1 -n -p 2222 admin@192.168.1.20
.\ssh-copy-id.ps1 -f admin@192.168.1.20

# several -o options: comma-separated list, each value quoted if it has spaces
.\ssh-copy-id.ps1 -o ConnectTimeout=5,"ProxyCommand=ssh jump nc %h %p" target.internal
```

## How it works

1. **Argument parsing.**
   - *cmd.exe* splits arguments not only at spaces but also at `,`, `;` and `=`,
     so `-o Port=22` arrives as three tokens. The batch file glues them back
     together (`Port` + `=` + `22`). Values containing spaces must be quoted.
   - *PowerShell* binds named parameters directly and does not split at `=`,
     so `-o Port=22` just works. A named parameter can only be given once per
     call, which is why several `-o` values are passed as a comma-separated
     list and split by the script.
2. **Key selection** (when `-i` is not given):
   1. `%USERPROFILE%\.ssh\id_ed25519.pub` (`$env:USERPROFILE` in PowerShell)
   2. `id_ecdsa.pub`, `id_rsa.pub`, `id_dsa.pub`
   3. any other `id*.pub`
   4. keys loaded in `ssh-agent` (`ssh-add -L`), written to a temporary file that
      is deleted afterwards.
3. **Installation.** A single `ssh` call runs a small shell script on the remote
   side, with the public key fed to it on stdin:

   ```sh
   umask 077
   mkdir -p ~/.ssh; touch ~/.ssh/authorized_keys
   t=~/.ssh/.scid.$$
   cat > $t                       # receive the key
   tr -d '\r' < $t > $t.n; mv $t.n $t   # drop CRLF line endings
   if grep -qxF -f $t ~/.ssh/authorized_keys; then
       rm -f $t; exit 3            # already installed
   fi
   cat $t >> ~/.ssh/authorized_keys
   rm -f $t
   ```

   `umask 077` makes the new files private (`700`/`600`), and the exit code `3`
   signals "already present" back to the script. The CRLF cleanup matters on
   Windows: a public key file saved with Notepad-style line endings would
   otherwise end in a stray `\r`, which can make the key unusable.
4. **Reporting.** Exit code `3` prints the "already exists" warning, `0` prints
   the number of keys added, anything else is reported as an SSH failure.

Only one connection is made, so you are prompted for the password at most once.

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Key installed, or key already present (warning printed). |
| `1` | Failure: no key found, key file missing, `ssh.exe` not found, or the SSH command failed (the SSH exit code, e.g. `255` for connection/auth errors, is shown in the message). |

## Differences from the Linux ssh-copy-id

- **Single connection.** The Linux script often uses `ControlMaster` to reuse
  one connection between its install and verification steps. Windows OpenSSH
  has no connection multiplexing, so both Windows scripts do everything in one
  remote command to keep it to one password prompt.
- **CRLF stripping.** Key files with Windows line endings are normalized
  remotely. The Linux script copies bytes as-is.
- **Key selection order** is fixed (`id_ed25519` first, then agent keys) rather
  than "newest `id*.pub`", which is what recent OpenSSH versions pick.
- **No `restorecon`.** The SELinux relabeling step from the Linux script is
  skipped (not meaningful for a Windows client; the remote is untouched by it).
- **No post-install login test.** Since a second SSH connection would prompt for
  the password again on Windows, the scripts only check the installation result
  (exit code / duplicate detection), not a follow-up key login.

### Between the cmd and PowerShell versions

- `-o` is repeatable in the batch file; PowerShell accepts a comma-separated
  list instead (a named parameter cannot be repeated).
- `--` works in the batch file in every context; in PowerShell it works in a
  PowerShell session but not when arguments are passed through
  `powershell -File` - use `-Target` there.
- PowerShell adds long parameter names (`-IdentityFile`, `-Port`, ...) and `-?`
  for help; the short forms are kept as aliases.
- The PowerShell script is subject to the execution policy; the batch file is
  not.

## Troubleshooting

**`ssh-copy-id: ssh.exe was not found in PATH`**
Install the OpenSSH Client optional feature, or add
`C:\Windows\System32\OpenSSH` to `PATH`.

**`ssh-copy-id: no identities found`**
Create a key with `ssh-keygen -t ed25519`, or point at one with `-i`.
If you keep your keys in an agent, start the service (these are PowerShell
commands):
`Get-Service ssh-agent`, `Set-Service ssh-agent -StartupType Automatic`,
`Start-Service ssh-agent`, `ssh-add`.

**It keeps asking for the password / `Permission denied (publickey)` afterwards**
- The remote `~/.ssh` must be `700` and `authorized_keys` `600`, owned by the
  login user. The scripts create them with `umask 077`, but pre-existing files
  with bad permissions are not fixed:
  `ssh user@host "chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"`.
- The server may disallow key auth (`PubkeyAuthentication no`) or only allow
  certain key types.
- Wrong key installed? Check with `ssh -i path\to\key user@host`.

**`WARNING: All keys were skipped because they already exist`**
That is not an error; the key is installed. Use `-f` if you really want to
append it again.

**A key with spaces in its comment does not match on the remote**
Duplicate detection compares the whole line exactly. A differently formatted
copy of the same key (different comment) is treated as a different key and gets
appended.

**Host key changed / `REMOTE HOST IDENTIFICATION HAS CHANGED`**
Remove the stale entry: `ssh-keygen -R hostname`.

**`-o` values break in cmd**
cmd splits at `=`: the batch file rejoins simple values (`-o Port=22`), but
values with spaces must be quoted (`-o "ProxyCommand=ssh jump nc %h %p"`), and a
`&` inside a value is best avoided (cmd treats it as a command separator in some
quoting situations).

**`ParameterAlreadyBound` / "parameter 'SshOption' is specified more than once"**
PowerShell cannot repeat a named parameter. Combine values into one
comma-separated list: `-o opt1,opt2`.

**"running scripts is disabled on this system" / "cannot be loaded because running scripts is disabled"**
The execution policy blocks `.ps1` files. Use
`powershell -ExecutionPolicy Bypass -File .\ssh-copy-id.ps1 ...`, or
`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`. If the file was
downloaded, also run `Unblock-File .\ssh-copy-id.ps1`.

**In PowerShell, `curl` does something else**
`curl` is an alias for `Invoke-WebRequest` there. Use `curl.exe` for the real
curl.

**The password prompt does not appear**
The prompt comes from `ssh.exe` itself, not from these scripts. Test the plain
login first: `ssh user@host`. If that hangs or fails, fix that before using
`ssh-copy-id`.

**`'echo.' is not recognized`**
Only relevant if you modify the batch file: use `echo(` instead of `echo.` for a
blank line on current cmd builds.

## Security notes

- The scripts never store your password; authentication is handled by `ssh.exe`.
- Only **public** keys are transmitted. The private key stays local.
- The remote side uses `umask 077`, so newly created `~/.ssh` and
  `authorized_keys` are private to your account.
- Like any shell command, the remote command string is executed by your login
  shell - use the scripts only against hosts you trust.
- `-o StrictHostKeyChecking=no` disables host key verification; prefer
  `accept-new`, which trusts a host on first use but still notices changes.

## Uninstall

Remove the key from the remote machine:

```bat
ssh user@host "sed -i '/<the key comment>/d' ~/.ssh/authorized_keys"
```

and delete the scripts:

```bat
del "%USERPROFILE%\ssh-copy-id.cmd"
```

```powershell
Remove-Item "$env:USERPROFILE\ssh-copy-id.ps1"
```
