# ssh-copy-id untuk Windows (cmd.exe dan PowerShell)

Dua pelaksanaan asli Windows bagi skrip shell
[`ssh-copy-id(1)`](https://man.openbsd.org/ssh-copy-id) OpenSSH:

- [`ssh-copy-id.cmd`](ssh-copy-id.cmd) - fail batch untuk `cmd.exe`
- [`ssh-copy-id.ps1`](ssh-copy-id.ps1) - skrip PowerShell

Kedua-duanya memasang kunci awam anda dalam fail `~/.ssh/authorized_keys` pada
mesin jauh supaya anda boleh log masuk dengan `ssh` tanpa menaip kata laluan -
tanpa WSL, Git Bash atau Cygwin.

**Bahasa:** [English](README.md) | Bahasa Melayu

**Repositori:** [C-Fu/ssh-copy-id-for-Windows](https://github.com/C-Fu/ssh-copy-id-for-Windows)

```
ssh-copy-id [-f] [-n] [-i identity_file] [-p port] [-o ssh_option] [user@]hostname
```

## Mula Pantas

Larikan direk daripada GitHub:

**PowerShell**
```powershell
$url = "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd"; $file = Join-Path $env:TEMP "ssh-copy-id-$PID.cmd"; try { Invoke-WebRequest $url -OutFile $file; if ($?) { & $file user@hostname } } finally { Remove-Item $file -ErrorAction SilentlyContinue }
```

**cmd.exe**
```bat
curl -fsSL https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd -o "%TEMP%\ssh-copy-id.cmd" && call "%TEMP%\ssh-copy-id.cmd" user@192.168.1.100 && del "%TEMP%\ssh-copy-id.cmd"
```
Ganti user@hostname dengan username dan ip atau hostname mesen. Tak perlu muat turun.

ATAU

Muat turun dan jalankan sama ada versi cmd atau versi PowerShell.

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

`curl.exe` ditulis penuh kerana dalam PowerShell, `curl` ialah alias kepada
`Invoke-WebRequest`. Pilihan `-ExecutionPolicy Bypass` membolehkan skrip yang
baru dimuat turun dijalankan; lihat
[Menjalankan skrip PowerShell](#menjalankan-skrip-powershell).

## Kandungan

- [Mula Pantas](#mula-pantas)
- [Apa yang dilakukannya](#apa-yang-dilakukannya)
- [Keperluan](#keperluan)
- [Pemasangan](#pemasangan)
  - [Memuat turun dengan curl dari cmd](#memuat-turun-dengan-curl-dari-cmd)
  - [Memuat turun dengan PowerShell](#memuat-turun-dengan-powershell)
  - [Menjalankan skrip PowerShell](#menjalankan-skrip-powershell)
  - [Meletakkan dalam PATH](#meletakkan-dalam-path)
- [Penggunaan](#penggunaan)
- [Pilihan](#pilihan)
- [Contoh](#contoh)
- [Cara ia berfungsi](#cara-ia-berfungsi)
- [Kod keluar](#kod-keluar)
- [Perbezaan daripada ssh-copy-id Linux](#perbezaan-daripada-ssh-copy-id-linux)
- [Penyelesaian masalah](#penyelesaian-masalah)
- [Nota keselamatan](#nota-keselamatan)
- [Nyahpasang](#nyahpasang)

## Apa yang dilakukannya

Selepas diberi hos yang sudah boleh dicapai dengan `ssh` (contohnya dengan kata
laluan), ia:

1. Memilih kunci awam (kunci anda, atau kunci yang dinamakan dengan `-i`).
2. Membuka satu sambungan SSH ke hos tersebut.
3. Di sebelah jauh, mencipta `~/.ssh` (mod `700`) dan `~/.ssh/authorized_keys`
   jika belum wujud, menyemak sama ada kunci sudah dipasang, dan menambahnya
   jika belum.
4. Mencetak `Number of key(s) added: N`, atau amaran biasa
   `All keys were skipped because they already exist on the remote system`.

Selepas itu, `ssh user@host` sepatutnya log masuk dengan kunci tersebut.
Kedua-dua versi `.cmd` dan `.ps1` melakukan kerja jauh yang sama dan mencetak
mesej yang sama.

## Keperluan

| Komponen | Keperluan |
| --- | --- |
| OS | Windows 10 (1809+) atau Windows 11 |
| Shell | `cmd.exe` untuk versi `.cmd`; Windows PowerShell 5.1+ (terbina dalam) atau PowerShell 7+ untuk versi `.ps1` |
| Klien SSH | OpenSSH untuk Windows (`ssh.exe`, `ssh-add.exe`, `ssh-keygen.exe`). Dipasang secara lalai pada Windows moden; jika tidak, *Settings -> Apps -> Optional features -> OpenSSH Client*. |
| Hos jauh | Shell bergaya POSIX (Linux, BSD, macOS, ...). Bahagian jauh menggunakan `sh`, `mkdir`, `touch`, `cat`, `tr`, `mv`, `grep` dan `rm`. |
| Pilihan | Perkhidmatan `ssh-agent` Windows, hanya jika anda mahu kunci yang dimuatkan dalam agen diambil secara automatik. |

Semak apa yang anda ada:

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

## Pemasangan

Kedua-dua fail ialah skrip tunggal tanpa kebergantungan. Simpan di mana-mana dan
panggil melalui laluan penuh atau letakkan foldernya dalam `PATH`.

### Memuat turun dengan curl dari cmd

Windows 10 (1803+) dan Windows 11 disertakan dengan `curl.exe` dalam
`C:\Windows\System32`, jadi ini berfungsi dalam tetingkap cmd biasa. Buka cmd
(`Win+R`, taip `cmd`, tekan Enter) dan muat turun fail ke folder rumah anda:

```bat
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd" -o "%USERPROFILE%\ssh-copy-id.cmd"
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.ps1" -o "%USERPROFILE%\ssh-copy-id.ps1"
```

URL tersebut menunjuk ke repositori projek ini (cabang `main`); gantikannya
dengan lokasi anda sendiri jika anda menghoskan fail di tempat lain. Untuk fail
yang dihoskan pada mesin dalam rangkaian tempatan (LAN):

```bat
curl -fsSL "http://192.168.1.10/tools/ssh-copy-id.cmd" -o "%USERPROFILE%\ssh-copy-id.cmd"
```

Maksud pilihan tersebut:

| Pilihan | Maksud |
| --- | --- |
| `-f` | Gagal apabila berlaku ralat HTTP (404 tidak menulis apa-apa daripada menyimpan halaman ralat). |
| `-s` | Senyap: tiada meter kemajuan. |
| `-S` | Tetap tunjukkan ralat apabila digabungkan dengan `-s`. |
| `-L` | Ikut ubah hala (URL mentah GitHub dan kebanyakan pautan muat turun mengubah hala). |
| `-o file` | Tulis kandungan ke `file` dan bukan ke konsol. |

Variasi yang berguna:

```bat
:: cetak fail ke konsol dan bukan menyimpannya
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd"

:: tunjukkan pengepala respons sahaja, untuk menyemak URL wujud
curl -fsSI "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd"

:: simpan dalam folder semasa
curl -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd" -o ssh-copy-id.cmd

:: sahkan muat turun
findstr /C:"@echo off" "%USERPROFILE%\ssh-copy-id.cmd"
```

#### Peraturan petikan cmd.exe untuk curl

Di sinilah cmd berbeza daripada shell Linux, dan ia sering mengelirukan:

- **cmd tidak menyokong petikan tunggal.** `'https://...'` dihantar kepada curl
  secara literal, termasuk tanda petiknya, dan curl akan gagal. Sentiasa guna
  petikan berganda: `curl "https://..."`.
- **Petik mana-mana URL yang mengandungi `&`.** cmd menganggap `&` sebagai
  pemisah arahan, jadi `https://x/?a=1&b=2` tanpa petikan akan menjalankan
  `b=2` sebagai arahan kedua. `"https://x/?a=1&b=2"` adalah selamat. `^&` juga
  berfungsi tetapi petikan lebih jelas.
- **`%` dikembangkan oleh cmd.** Dalam tetingkap cmd interaktif,
  `%USERPROFILE%` menjadi laluan rumah anda - itu berguna. Di dalam fail
  `.bat`/`.cmd`, peratus literal (contohnya `%20` dalam URL) mesti digandakan:
  `%%20`.
- **Sambungan baris ialah `^`** di hujung baris (cmd tiada sambungan `\`):

  ```bat
  curl -fsSL ^
       "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.cmd" ^
       -o "%USERPROFILE%\ssh-copy-id.cmd"
  ```
- **Guna `-o` dan bukan `>`** bila boleh: `curl ... > file` juga berfungsi,
  tetapi `-o` memberi ralat yang lebih baik dan mengelakkan keanehan
  ubah hala cmd.
- **Proksi** diambil daripada pemboleh ubah persekitaran
  `HTTPS_PROXY` / `HTTP_PROXY` (`set HTTPS_PROXY=http://proxy:8080`), atau guna
  `--proxy`.

### Memuat turun dengan PowerShell

Dalam tetingkap PowerShell, `curl` ialah alias kepada `Invoke-WebRequest`
dengan sintaks yang jauh berbeza - guna `curl.exe` untuk curl sebenar, atau guna
cmdlet PowerShell terus:

```powershell
curl.exe -fsSL "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.ps1" -o "$env:USERPROFILE\ssh-copy-id.ps1"

# atau, tanpa curl:
Invoke-WebRequest -UseBasicParsing "https://raw.githubusercontent.com/C-Fu/ssh-copy-id-for-Windows/main/ssh-copy-id.ps1" -OutFile "$env:USERPROFILE\ssh-copy-id.ps1"
```

Ambil perhatian bahawa PowerShell menggunakan `$env:USERPROFILE`, bukan
`%USERPROFILE%`, dan ungkapan `$` (`%h`, `%p`, ...) *tidak* dikembangkan oleh
PowerShell, jadi `-o "ProxyCommand=ssh jump nc %h %p"` sampai ke ssh tepat
seperti yang ditaip.

### Menjalankan skrip PowerShell

```powershell
.\ssh-copy-id.ps1 user@server.example.com

# jika dasar eksekusi menyekat skrip:
powershell -ExecutionPolicy Bypass -File .\ssh-copy-id.ps1 user@server.example.com
```

Semak dasar dengan `Get-ExecutionPolicy`. Jika skrip dilumpuhkan (`Restricted`
atau `AllSigned`), sama ada guna bentuk sekali guna
`-ExecutionPolicy Bypass` di atas, atau benarkan skrip tempatan secara kekal
untuk akaun anda:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Fail yang dimuat turun dari internet juga membawa *Mark of the Web*, yang
ditolak oleh `RemoteSigned`. Nyahsekat sekali:

```powershell
Unblock-File .\ssh-copy-id.ps1
# atau: Get-Item .\ssh-copy-id.ps1 | Unblock-File
```

### Meletakkan dalam PATH

Setelah skrip berada dalam sesuatu folder, sama ada panggil dengan laluan penuh,
atau tambah folder itu ke `PATH`. Untuk menambah folder rumah anda secara kekal
(buka tetingkap **baru** selepas itu):

```bat
setx PATH "%PATH%;%USERPROFILE%"
```

`setx` menulis nilai yang *dikembangkan*, jadi jalankan sekali sahaja -
mengulanginya menambah laluan berulang kali - dan ia memotong nilai yang lebih
daripada 1024 aksara. Jika anda tidak pasti tentang `PATH` anda, lebih baik
sunting melalui *System Properties -> Environment Variables*. Anda juga boleh
salin fail ke folder yang sudah ada dalam `PATH`.

Kemudian sahkan:

```bat
where ssh-copy-id.cmd
where ssh-copy-id.ps1
ssh-copy-id -h
```

```powershell
ssh-copy-id.ps1 -h
```

## Penggunaan

```bat
:: cmd.exe
ssh-copy-id [options] [user@]hostname
```

```powershell
# PowerShell
.\ssh-copy-id.ps1 [-i identity_file] [-p port] [-o ssh_option[,ssh_option]] [-f] [-n] [-h] [user@]hostname
```

Pilihan mesti datang **sebelum** nama hos (sama seperti skrip Linux yang
menggunakan `getopts`). Segala-galanya selepas hos dihantar kepada `ssh`.

Sambungan pertama akan meminta anda menerima kunci hos (jika baharu) dan kata
laluan jauh - sama seperti log masuk `ssh` biasa. Setelah kunci dipasang, log
masuk seterusnya akan menggunakannya.

## Pilihan

| Pilihan | cmd.exe | PowerShell | Keterangan |
| --- | --- | --- | --- |
| `-i file` | ya | `-IdentityFile` (alias `-i`) | Fail kunci awam untuk dipasang. Jika `file` tidak wujud tetapi `file.pub` ada, `file.pub` digunakan. Lalai: lihat [Cara ia berfungsi](#cara-ia-berfungsi). |
| `-p port` | ya | `-Port` (alias `-p`) | Port untuk disambung pada hos jauh (dihantar kepada `ssh` sebagai `-p port`). |
| `-o opt` | boleh diulang | `-SshOption` (alias `-o`) | Pilihan tambahan untuk `ssh`, contohnya `StrictHostKeyChecking=accept-new`. Versi cmd mengulang `-o opt`; versi PowerShell mengambil senarai dipisahkan koma: `-o opt1,opt2`. |
| `-f` | ya | `-Force` (alias `-f`) | Paksa: pasang kunci walaupun sudah wujud. |
| `-n` | ya | `-DryRun` (alias `-n`) | Cubaan kering: cetak arahan `ssh` yang akan dijalankan dan tidak buat apa-apa. |
| `-h` | ya | `-Help` (alias `-h`; `-?` juga berfungsi) | Tunjukkan bantuan. |
| `--` | ya | hanya dalam sesi PowerShell | Tamat pilihan: argumen seterusnya ialah hos, walaupun bermula dengan `-`. |
| `-Target` | - | ya | Hos dan argumen ssh tambahan; gunakan untuk hos yang bermula dengan `-` apabila `--` tidak tersedia (contohnya dengan `powershell -File`). |

## Contoh

cmd.exe:

```bat
:: pasang kunci lalai anda pada hos, log masuk sebagai nama pengguna semasa
ssh-copy-id server.example.com

:: sebagai pengguna lain, pada port bukan standard
ssh-copy-id -p 2222 admin@192.168.1.20

:: pasang kunci tertentu
ssh-copy-id -i "%USERPROFILE%\.ssh\id_ed25519.pub" deploy@web01

:: langkau gesaan known_hosts untuk mesin baharu (sambungan pertama sahaja)
ssh-copy-id -o StrictHostKeyChecking=accept-new pi@raspberrypi.local

:: lihat apa yang akan berlaku tanpa menyambung
ssh-copy-id -n -p 2222 admin@192.168.1.20

:: pasang semula walaupun kunci sudah ada (contohnya untuk membetulkan kebenaran)
ssh-copy-id -f admin@192.168.1.20

:: hantar beberapa pilihan ssh; nilai yang mengandungi ruang mesti dipetik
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

# beberapa pilihan -o: senarai dipisahkan koma, setiap nilai dipetik jika ada ruang
.\ssh-copy-id.ps1 -o ConnectTimeout=5,"ProxyCommand=ssh jump nc %h %p" target.internal
```

## Cara ia berfungsi

1. **Penghuraian argumen.**
   - *cmd.exe* memisahkan argumen bukan sahaja pada ruang tetapi juga pada
     `,`, `;` dan `=`, jadi `-o Port=22` tiba sebagai tiga token. Fail batch
     mencantumkannya semula (`Port` + `=` + `22`). Nilai yang mengandungi ruang
     mesti dipetik.
   - *PowerShell* mengikat parameter bernama secara langsung dan tidak
     memisahkan pada `=`, jadi `-o Port=22` terus berfungsi. Parameter bernama
     hanya boleh diberi sekali dalam satu panggilan, sebab itulah beberapa nilai
     `-o` dihantar sebagai senarai dipisahkan koma dan dipecahkan oleh skrip.
2. **Pemilihan kunci** (apabila `-i` tidak diberi):
   1. `%USERPROFILE%\.ssh\id_ed25519.pub` (`$env:USERPROFILE` dalam PowerShell)
   2. `id_ecdsa.pub`, `id_rsa.pub`, `id_dsa.pub`
   3. mana-mana `id*.pub` lain
   4. kunci yang dimuatkan dalam `ssh-agent` (`ssh-add -L`), ditulis ke fail
      sementara yang dipadam selepas itu.
3. **Pemasangan.** Satu panggilan `ssh` menjalankan skrip shell kecil di
   sebelah jauh, dengan kunci awam dihantar kepadanya melalui stdin:

   ```sh
   umask 077
   mkdir -p ~/.ssh; touch ~/.ssh/authorized_keys
   t=~/.ssh/.scid.$$
   cat > $t                       # terima kunci
   tr -d '\r' < $t > $t.n; mv $t.n $t   # buang pengakhiran baris CRLF
   if grep -qxF -f $t ~/.ssh/authorized_keys; then
       rm -f $t; exit 3            # sudah dipasang
   fi
   cat $t >> ~/.ssh/authorized_keys
   rm -f $t
   ```

   `umask 077` menjadikan fail baharu peribadi (`700`/`600`), dan kod keluar `3`
   menandakan "sudah wujud" kepada skrip. Pembersihan CRLF penting di Windows:
   fail kunci awam yang disimpan dengan pengakhiran baris gaya Notepad akan
   berakhir dengan `\r` tambahan, yang boleh menyebabkan kunci tidak berfungsi.
4. **Pelaporan.** Kod keluar `3` mencetak amaran "sudah wujud", `0` mencetak
   bilangan kunci yang ditambah, selain itu dilaporkan sebagai kegagalan SSH.

Hanya satu sambungan dibuat, jadi anda diminta kata laluan paling banyak sekali.

## Kod keluar

| Kod | Maksud |
| --- | --- |
| `0` | Kunci dipasang, atau kunci sudah wujud (amaran dicetak). |
| `1` | Kegagalan: tiada kunci ditemui, fail kunci tiada, `ssh.exe` tidak ditemui, atau arahan SSH gagal (kod keluar SSH, contohnya `255` untuk ralat sambungan/pengesahan, ditunjukkan dalam mesej). |

## Perbezaan daripada ssh-copy-id Linux

- **Satu sambungan.** Skrip Linux sering menggunakan `ControlMaster` untuk
  menggunakan semula satu sambungan antara langkah pemasangan dan pengesahannya.
  OpenSSH Windows tiada pemultipleksan sambungan, jadi kedua-dua skrip Windows
  melakukan semuanya dalam satu arahan jauh untuk mengekalkan satu gesaan kata
  laluan.
- **Pembersihan CRLF.** Fail kunci yang mempunyai pengakhiran baris Windows
  dinormalkan di sebelah jauh. Skrip Linux menyalin bait sebagaimana asalnya.
- **Turutan pemilihan kunci** adalah tetap (`id_ed25519` dahulu, kemudian kunci
  agen) dan bukan "id*.pub terbaharu", iaitu pilihan OpenSSH terkini.
- **Tiada `restorecon`.** Langkah pelabelan semula SELinux daripada skrip Linux
  dilangkau (tidak bermakna untuk klien Windows; bahagian jauh tidak terjejas).
- **Tiada ujian log masuk selepas pemasangan.** Oleh sebab sambungan SSH kedua
  akan meminta kata laluan sekali lagi di Windows, skrip hanya menyemak hasil
  pemasangan (kod keluar / pengesanan pendua), bukan log masuk kunci susulan.

### Antara versi cmd dan PowerShell

- `-o` boleh diulang dalam fail batch; PowerShell menerima senarai dipisahkan
  koma (parameter bernama tidak boleh diulang).
- `--` berfungsi dalam fail batch dalam semua konteks; dalam PowerShell ia
  berfungsi dalam sesi PowerShell tetapi tidak apabila argumen dihantar melalui
  `powershell -File` - gunakan `-Target` di situ.
- PowerShell menambah nama parameter panjang (`-IdentityFile`, `-Port`, ...) dan
  `-?` untuk bantuan; bentuk pendek dikekalkan sebagai alias.
- Skrip PowerShell tertakluk kepada dasar eksekusi; fail batch tidak.

## Penyelesaian masalah

**`ssh-copy-id: ssh.exe was not found in PATH`**
Pasang ciri pilihan OpenSSH Client, atau tambah
`C:\Windows\System32\OpenSSH` ke `PATH`.

**`ssh-copy-id: no identities found`**
Cipta kunci dengan `ssh-keygen -t ed25519`, atau tunjuk satu dengan `-i`.
Jika anda menyimpan kunci dalam agen, mulakan perkhidmatan (ini arahan
PowerShell):
`Get-Service ssh-agent`, `Set-Service ssh-agent -StartupType Automatic`,
`Start-Service ssh-agent`, `ssh-add`.

**Ia terus meminta kata laluan / `Permission denied (publickey)` selepas itu**
- `~/.ssh` jauh mesti `700` dan `authorized_keys` `600`, dimiliki oleh pengguna
  log masuk. Skrip menciptanya dengan `umask 077`, tetapi fail sedia ada dengan
  kebenaran buruk tidak dibetulkan:
  `ssh user@host "chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"`.
- Pelayan mungkin menyekat pengesahan kunci (`PubkeyAuthentication no`) atau
  hanya membenarkan jenis kunci tertentu.
- Kunci salah dipasang? Semak dengan `ssh -i path\to\key user@host`.

**`WARNING: All keys were skipped because they already exist`**
Itu bukan ralat; kunci sudah dipasang. Guna `-f` jika anda benar-benar mahu
menambahnya sekali lagi.

**Kunci dengan ruang dalam komen tidak sepadan di sebelah jauh**
Pengesanan pendua membandingkan keseluruhan baris secara tepat. Salinan kunci
yang sama dengan format berbeza (komen berbeza) dianggap kunci berlainan dan
akan ditambah.

**Kunci hos berubah / `REMOTE HOST IDENTIFICATION HAS CHANGED`**
Buang entri lama: `ssh-keygen -R hostname`.

**Nilai `-o` rosak dalam cmd**
cmd memisahkan pada `=`: fail batch mencantum nilai ringkas semula
(`-o Port=22`), tetapi nilai dengan ruang mesti dipetik
(`-o "ProxyCommand=ssh jump nc %h %p"`), dan `&` dalam nilai sebaiknya
dielakkan (cmd menganggapnya pemisah arahan dalam sesetengah situasi petikan).

**`ParameterAlreadyBound` / "parameter 'SshOption' is specified more than once"**
PowerShell tidak boleh mengulang parameter bernama. Gabungkan nilai dalam satu
senarai dipisahkan koma: `-o opt1,opt2`.

**"running scripts is disabled on this system"**
Dasar eksekusi menyekat fail `.ps1`. Guna
`powershell -ExecutionPolicy Bypass -File .\ssh-copy-id.ps1 ...`, atau
`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`. Jika fail dimuat turun,
jalankan juga `Unblock-File .\ssh-copy-id.ps1`.

**Dalam PowerShell, `curl` melakukan perkara lain**
`curl` ialah alias untuk `Invoke-WebRequest` di situ. Guna `curl.exe` untuk
curl sebenar.

**Gesaan kata laluan tidak muncul**
Gesaan datang daripada `ssh.exe` sendiri, bukan daripada skrip ini. Uji log
masuk biasa dahulu: `ssh user@host`. Jika ia tergantung atau gagal, betulkan
perkara itu sebelum menggunakan `ssh-copy-id`.

**`'echo.' is not recognized`**
Hanya relevan jika anda mengubah fail batch: guna `echo(` dan bukan `echo.`
untuk baris kosong pada binaan cmd semasa.

## Nota keselamatan

- Skrip tidak pernah menyimpan kata laluan anda; pengesahan dikendalikan oleh
  `ssh.exe`.
- Hanya kunci **awam** dihantar. Kunci peribadi kekal setempat.
- Bahagian jauh menggunakan `umask 077`, jadi `~/.ssh` dan `authorized_keys`
  yang baru dicipta adalah peribadi kepada akaun anda.
- Seperti mana-mana arahan shell, rentetan arahan jauh dilaksanakan oleh shell
  log masuk anda - gunakan skrip hanya terhadap hos yang anda percayai.
- `-o StrictHostKeyChecking=no` mematikan pengesahan kunci hos; utamakan
  `accept-new`, yang mempercayai hos pada penggunaan pertama tetapi masih
  mengesan perubahan.

## Nyahpasang

Buang kunci daripada mesin jauh:

```bat
ssh user@host "sed -i '/<the key comment>/d' ~/.ssh/authorized_keys"
```

dan padam skrip:

```bat
del "%USERPROFILE%\ssh-copy-id.cmd"
```

```powershell
Remove-Item "$env:USERPROFILE\ssh-copy-id.ps1"
```
