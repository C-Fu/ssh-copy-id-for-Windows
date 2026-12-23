@echo off
rem ssh-copy-id for Windows cmd.exe
rem Installs your public key on a remote host's ~/.ssh/authorized_keys, like
rem the ssh-copy-id(1) script shipped with OpenSSH.
rem by Adri 'C-Fu' Idzwan Mansor
rem Usage: ssh-copy-id [-f] [-n] [-i identity_file] [-p port] [-o ssh_option] [user@]hostname

setlocal EnableExtensions

set "KEYFILE="
set "PORT="
set "PORTARG="
set "OPTS="
set "HOSTARGS="
set "FORCE="
set "DRYRUN="
set "TMPKEY="
set "RC=0"

rem ---------------------------------------------------------------- arguments
:parse
set "ARG=%~1"
if not defined ARG goto :noargs
if "%ARG:~0,1%"=="-" goto :option
goto :hostpart

:option
if /i "%ARG%"=="-h"     goto :usage
if /i "%ARG%"=="--help" goto :usage
if /i "%ARG%"=="-?"     goto :usage
if /i "%ARG%"=="-n"     goto :opt_n
if /i "%ARG%"=="-f"     goto :opt_f
if /i "%ARG%"=="-i"     goto :opt_i
if /i "%ARG%"=="-p"     goto :opt_p
if /i "%ARG%"=="-o"     goto :opt_o
if /i "%ARG%"=="--"     goto :opt_end
echo ssh-copy-id: unknown option: "%ARG%" 1>&2
goto :usage_fail

:opt_n
set "DRYRUN=1"
shift
goto :parse

:opt_f
set "FORCE=1"
shift
goto :parse

:opt_i
if "%~2"=="" goto :missing_value
set "KEYFILE=%~2"
shift
shift
goto :parse

:opt_p
if "%~2"=="" goto :missing_value
set "PORT=%~2"
shift
shift
goto :parse

rem cmd.exe splits arguments at '=', so "-o Port=22" arrives as "-o" "Port" "22".
rem Take the next token and, while it has no '=', glue the following token on
rem with '='. Values containing spaces must be quoted by the caller.
:opt_o
if "%~2"=="" goto :missing_value
set "OVAL=%~2"
:opt_o_join
set "OTEST="
for /f "tokens=1,2 delims==" %%a in ("%OVAL%") do if not "%%a"=="%OVAL%" set "OTEST=1"
if not defined OTEST if not "%~3"=="" goto :opt_o_append
set "OPTS=%OPTS% -o "%OVAL%""
shift
shift
goto :parse

:opt_o_append
set "OVAL=%OVAL%=%~3"
shift
goto :opt_o_join

:opt_end
shift
goto :hostpart

rem ------------------------------------------------- everything after options
:hostpart
:hostloop
if "%~1"=="" goto :hostdone
set "HOSTARGS=%HOSTARGS% %1"
shift
goto :hostloop

:hostdone
if defined HOSTARGS goto :main

:noargs
echo ssh-copy-id: no host specified 1>&2
goto :usage_fail

rem -------------------------------------------------------------------- main
:main
if defined KEYFILE goto :key_ready

rem default public keys, in the order OpenSSH prefers them
for %%K in (id_ed25519.pub id_ecdsa.pub id_rsa.pub id_dsa.pub) do (
    if not defined KEYFILE if exist "%USERPROFILE%\.ssh\%%K" set "KEYFILE=%USERPROFILE%\.ssh\%%K"
)
if defined KEYFILE goto :key_ready

rem any other id*.pub
for %%K in ("%USERPROFILE%\.ssh\id*.pub") do (
    if not defined KEYFILE if exist "%%~K" set "KEYFILE=%%~K"
)
if defined KEYFILE goto :key_ready

rem finally, keys loaded in the agent
set "TMPKEY=%TEMP%\ssh-copy-id-agent-%RANDOM%%RANDOM%.tmp"
ssh-add -L > "%TMPKEY%" 2>nul
if errorlevel 1 goto :no_key
for %%S in ("%TMPKEY%") do if %%~zS==0 goto :no_key
set "KEYFILE=%TMPKEY%"
goto :key_ready

:key_ready
if exist "%KEYFILE%" goto :key_ok
if exist "%KEYFILE%.pub" (
    set "KEYFILE=%KEYFILE%.pub"
    goto :key_ok
)
echo ssh-copy-id: key file not found: "%KEYFILE%" 1>&2
goto :fail

:key_ok
if defined PORT set "PORTARG=-p %PORT%"

if not defined DRYRUN goto :real
echo Would run:
echo   ssh %OPTS% %PORTARG% %HOSTARGS% "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys" ^< "%KEYFILE%"
goto :done

:real
where ssh >nul 2>&1
if errorlevel 1 goto :no_ssh

if defined FORCE goto :install_force

rem Check whether the key is already there and only append it if it is not.
rem Exit code 3 means "already installed".
ssh %OPTS% %PORTARG% %HOSTARGS% "umask 077; mkdir -p ~/.ssh; touch ~/.ssh/authorized_keys; t=~/.ssh/.scid.$$; cat > $t; tr -d '\r' < $t > $t.n; mv $t.n $t; if grep -qxF -f $t ~/.ssh/authorized_keys; then rm -f $t; exit 3; fi; cat $t >> ~/.ssh/authorized_keys; rm -f $t" < "%KEYFILE%"
set "RC=%ERRORLEVEL%"
if "%RC%"=="3" goto :key_exists
if not "%RC%"=="0" goto :ssh_failed
goto :installed

:install_force
ssh %OPTS% %PORTARG% %HOSTARGS% "umask 077; mkdir -p ~/.ssh; t=~/.ssh/.scid.$$; cat > $t; tr -d '\r' < $t > $t.n; mv $t.n $t; cat $t >> ~/.ssh/authorized_keys; rm -f $t" < "%KEYFILE%"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" goto :ssh_failed

:installed
set "NKEYS=0"
for /f %%C in ('type "%KEYFILE%" ^| find /c /v ""') do set "NKEYS=%%C"
echo Number of key(s) added: %NKEYS%
goto :done

:key_exists
echo WARNING: All keys were skipped because they already exist on the remote system. 1>&2
echo          (if you think this is a mistake, you may want to use the -f option) 1>&2
goto :done

:ssh_failed
echo ssh-copy-id: failed to install the key (ssh exited with %RC%) 1>&2
goto :fail

:no_ssh
echo ssh-copy-id: ssh.exe was not found in PATH 1>&2
goto :fail

:no_key
echo ssh-copy-id: no identities found 1>&2
echo   Create one with: ssh-keygen -t ed25519
echo   or pass one with: -i path\to\key.pub
goto :fail

:missing_value
echo ssh-copy-id: option %1 requires a value 1>&2
goto :usage_fail

rem ------------------------------------------------------------------- usage
:usage
echo Usage: ssh-copy-id [-f] [-n] [-i identity_file] [-p port] [-o ssh_option] [user@]hostname
echo(
echo Copies your public key to a remote host so you can log in without a password.
echo(
echo   -i file   public key file to install (default: id_ed25519.pub, id_ecdsa.pub,
echo             id_rsa.pub, id_dsa.pub or keys loaded in ssh-agent)
echo   -p port   port to connect to on the remote host
echo   -o opt    option passed to ssh (can be repeated)
echo   -f        force: install the key even if it is already present
echo   -n        dry run: print what would be done, do nothing
echo   -h        show this help
goto :done

:usage_fail
echo Usage: ssh-copy-id [-f] [-n] [-i identity_file] [-p port] [-o ssh_option] [user@]hostname
goto :fail

rem ------------------------------------------------------------------- exits
:done
if defined TMPKEY del /q "%TMPKEY%" >nul 2>&1
endlocal
exit /b 0

:fail
if defined TMPKEY del /q "%TMPKEY%" >nul 2>&1
endlocal
exit /b 1
