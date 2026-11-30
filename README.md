# PRAKTIKUM JARKOM MODUL 5 KELOMPOK K-49 - 2026

## Anggota Kelompok

| Nama | NRP | Dikerjakan |
| ---- | --- | ---------- |
| Khalifa Suryadinarta | 5027251104 | Soal 1 sampai 10 |
| Aura Syahzanani Al Mustofa | 5027251123 | Soal 11 sampai 20  |

> Laporan sementara, baru sampai soal 10. Soal 11 dan seterusnya belum dikerjakan.

## Topologi

![Topologi GNS3](topology/topologi-gns3.png)

Topologi dijalankan di GNS3. Seluruh node adalah container Linux. `Gendou` adalah satu-satunya router yang terhubung ke `NAT1` (NERV), jadi semua lalu lintas ke internet lewat `Gendou`. Isinya 17 router, 17 LAN (lewat switch), 16 link antar router, dan sekitar 25 host. `Seele` adalah tujuan uji di internet (`8.8.8.8`, DNS Google). Gambar di atas menandai jalur `Dummy-Plug` ke `Armisael` (lewat `Switch-Lab`, `Ritsuko`, `Asuka`, `Gendou`, `Shigeru`, `Switch-Monolith`).

- Akses node lewat `telnet 10.4.89.250 <port>` (server GNS3, jaringan atau VPN ITS). **Port console berubah setiap project dibuka ulang**, jadi tidak dicantumkan di sini.
- Semua pekerjaan di lab dilakukan lewat telnet ke console node. GUI dan API GNS3 tidak dipakai.
- Setiap perintah yang dikirim ke lab dicatat di `command-log.md`.

### Metode dan alamat

Metode pembagian IP adalah VLSM. Ruang alamat `10.88.0.0/16` dibagi menurut jumlah host tiap LAN, dari yang terbesar. Link antar router memakai `/30`. IP usable pertama sebuah LAN dipakai router sebagai gateway, dan host memakai IP berikutnya dari kiri ke kanan pada switch. Blok yang terpakai hanya `10.88.0.0/21`, sisanya (`10.88.8.0/21` dan seterusnya) tidak dipakai.

![Pohon IP VLSM](topology/ip-tree.png)

## Status pengerjaan

| Soal | Isi | Node utama | Status |
| ---- | --- | ---------- | ------ |
| [1](#soal-1-pembagian-ip-vlsm) | Pembagian IP (VLSM) | semua | Selesai |
| [2](#soal-2-alamat-router-dan-dhcp-di-gendou) | Alamat semua router, DHCP di `Gendou` | 17 router | Selesai |
| [3](#soal-3-static-routing-dan-route-summarization) | Static routing dan penggabungan rute | 17 router | Selesai |
| [4](#soal-4-nat-masquerade-dan-dns) | NAT dan DNS | `Gendou` | Selesai |
| [5](#soal-5-firewall-default-deny) | Firewall default deny | `Gendou` | Selesai. Aturan deny eksplisit tidak ditambahkan, hanya kebijakan DROP |
| [6](#soal-6-alamat-host-gateway-dan-dns) | Alamat host, gateway, DNS | 25 host | Selesai kecuali `Unit-00` dan `Radar-Array` (masalah link) |
| [7](#soal-7-listener-magi) | Listener dan pesan MAGI | `Magi-*`, `Lilith` | Selesai |
| [8](#soal-8-kondisi-normal-baseline) | Kondisi normal | `Pen-Pen`, `Tokyo-3-Core` | Selesai |
| [9](#soal-9-sabotase-di-shigeru) | Sabotase di `Shigeru` | `Shigeru` | Selesai untuk percobaan `Shigeru`. Teks soal belum dibaca penuh |
| [10](#soal-10-cage-tidak-bisa-ke-internet) | `Cage` tidak bisa ping `8.8.8.8` | `Misato`, `Gendou` | Selesai |
| 11 dst. |  |  | Belum dikerjakan |

## Soal 1. Pembagian IP (VLSM)

### Maksud

Setiap LAN diberi subnet yang cukup untuk jumlah hostnya, dari yang terbesar ke yang terkecil, supaya tidak ada alamat yang terbuang.

### Cara mengerjakan

Ruang `10.88.0.0/16` dibagi dua berulang sampai ukuran yang pas. Hasilnya ada di gambar pohon IP di atas.

| LAN | Network | Prefix | Gateway |
| --- | ------- | ------ | ------- |
| Switch-Quarters | `10.88.0.0` | `/23` | `10.88.0.1` (Rei) |
| Switch-Comm | `10.88.2.0` | `/24` | `10.88.2.1` (Hikari) |
| Switch-Hangar | `10.88.3.0` | `/25` | `10.88.3.1` (Yui) |
| Switch-Bunker | `10.88.3.128` | `/26` | `10.88.3.129` (Kensuke) |
| Switch-Medic | `10.88.3.192` | `/27` | `10.88.3.193` (Maya) |
| Switch-Relay | `10.88.3.224` | `/27` | `10.88.3.225` (Kaworu) |
| Switch-Garden | `10.88.4.0` | `/27` | `10.88.4.1` (Shinji) |
| Switch-Dock | `10.88.4.32` | `/28` | `10.88.4.33` (Mari) |
| Switch-Lab | `10.88.4.48` | `/29` | `10.88.4.49` (Ritsuko) |
| Switch-Terminal | `10.88.4.56` | `/29` | `10.88.4.57` (Fuyutsuki) |
| Switch-Cage | `10.88.4.64` | `/29` | `10.88.4.65` (Misato) |
| Switch-Dogma | `10.88.4.72` | `/29` | `10.88.4.73` (Toji) |
| Switch-Monolith | `10.88.4.80` | `/29` | `10.88.4.81` (Shigeru) |
| Switch-Radar | `10.88.4.88` | `/29` | `10.88.4.89` (Makoto) |
| Switch-Archive | `10.88.4.96` | `/30` | `10.88.4.97` (Asuka) |
| Switch-Intel | `10.88.4.100` | `/30` | `10.88.4.101` (Kaji) |
| Switch-CMD | `10.88.4.104` | `/30` | `10.88.4.105` (Gendou) |

Link antar router (`/30`), router yang lebih dekat ke `Gendou` mendapat IP bawah:

| Link | Network |
| ---- | ------- |
| Rei-Yui | `10.88.4.108/30` |
| Hikari-Gendou | `10.88.4.112/30` |
| Yui-Gendou | `10.88.4.116/30` |
| Kensuke-Asuka | `10.88.4.120/30` |
| Maya-Fuyutsuki | `10.88.4.124/30` |
| Kaworu-Hikari | `10.88.4.128/30` |
| Shinji-Yui | `10.88.4.132/30` |
| Mari-Yui | `10.88.4.136/30` |
| Ritsuko-Asuka | `10.88.4.140/30` |
| Fuyutsuki-Gendou | `10.88.4.144/30` |
| Misato-Gendou | `10.88.4.148/30` |
| Toji-Fuyutsuki | `10.88.4.152/30` |
| Shigeru-Gendou | `10.88.4.156/30` |
| Makoto-Shigeru | `10.88.4.160/30` |
| Asuka-Gendou | `10.88.4.164/30` |
| Kaji-Gendou | `10.88.4.168/30` |

### Cara melakukan validasi

Tidak ada perintah. Hasilnya dicek lewat soal 2 (`ip -br addr` tiap router) dan soal 3 (ping lintas router). Data lengkap ada di `router-interfaces.csv`.

## Soal 2. Alamat router dan DHCP di Gendou

### Maksud

Setiap interface router diberi IP sesuai rencana soal 1. `Gendou` mengambil alamat `eth0` dari `NAT1` lewat DHCP, karena server DHCP sudah ada di `NAT1`.

### Cara mengerjakan

Alamat ditulis di `/etc/network/interfaces` supaya tetap ada setelah node restart (GNS3 menjalankan `ifup -a` saat boot). Router lain memakai alamat statis. Forwarding dinyalakan dengan `up sysctl -w net.ipv4.ip_forward=1`. Contoh `Gendou`:

```text
auto eth0
iface eth0 inet dhcp

auto eth1
iface eth1 inet static
    address 10.88.4.105
    netmask 255.255.255.252
    up sysctl -w net.ipv4.ip_forward=1
```

`eth0` `Gendou` mendapat `192.168.122.70` (dari server DHCP `NAT1`). File lengkap tiap router ada di `configs-q2/`.

### Tabel alamat

| Router | Interface | Terhubung ke | IP | Keterangan |
| ------ | --------- | ------------ | -- | ---------- |
| Asuka | `eth0` | Gendou | `10.88.4.166/30` | link Asuka-Gendou |
| Asuka | `eth1` | Kensuke | `10.88.4.121/30` | link Kensuke-Asuka |
| Asuka | `eth2` | Ritsuko | `10.88.4.141/30` | link Ritsuko-Asuka |
| Asuka | `eth3` | Switch-Archive | `10.88.4.97/30` | LAN gateway |
| Fuyutsuki | `eth0` | Gendou | `10.88.4.146/30` | link Fuyutsuki-Gendou |
| Fuyutsuki | `eth1` | Switch-Terminal | `10.88.4.57/29` | LAN gateway |
| Fuyutsuki | `eth2` | Maya | `10.88.4.125/30` | link Maya-Fuyutsuki |
| Fuyutsuki | `eth3` | Toji | `10.88.4.153/30` | link Toji-Fuyutsuki |
| Gendou | `eth0` | NAT1(NERV) | `DHCP` | only router on NAT |
| Gendou | `eth1` | Switch-CMD | `10.88.4.105/30` | LAN gateway |
| Gendou | `eth2` | Fuyutsuki | `10.88.4.145/30` | link Fuyutsuki-Gendou |
| Gendou | `eth3` | Shigeru | `10.88.4.157/30` | link Shigeru-Gendou |
| Gendou | `eth4` | Misato | `10.88.4.149/30` | link Misato-Gendou |
| Gendou | `eth5` | Kaji | `10.88.4.169/30` | link Kaji-Gendou |
| Gendou | `eth6` | Asuka | `10.88.4.165/30` | link Asuka-Gendou |
| Gendou | `eth7` | Hikari | `10.88.4.113/30` | link Hikari-Gendou |
| Gendou | `eth8` | Yui | `10.88.4.117/30` | link Yui-Gendou |
| Hikari | `eth0` | Gendou | `10.88.4.114/30` | link Hikari-Gendou |
| Hikari | `eth1` | Kaworu | `10.88.4.129/30` | link Kaworu-Hikari |
| Hikari | `eth2` | Switch-Comm | `10.88.2.1/24` | LAN gateway |
| Kaji | `eth0` | Gendou | `10.88.4.170/30` | link Kaji-Gendou |
| Kaji | `eth1` | Switch-Intel | `10.88.4.101/30` | LAN gateway |
| Kaworu | `eth0` | Hikari | `10.88.4.130/30` | link Kaworu-Hikari |
| Kaworu | `eth1` | Switch-Relay | `10.88.3.225/27` | LAN gateway |
| Kensuke | `eth0` | Asuka | `10.88.4.122/30` | link Kensuke-Asuka |
| Kensuke | `eth1` | Switch1 | `10.88.3.129/26` | LAN gateway |
| Makoto | `eth0` | Shigeru | `10.88.4.162/30` | link Makoto-Shigeru |
| Makoto | `eth1` | Switch-Radar | `10.88.4.89/29` | LAN gateway |
| Mari | `eth0` | Yui | `10.88.4.138/30` | link Mari-Yui |
| Mari | `eth1` | Switch-Dock | `10.88.4.33/28` | LAN gateway |
| Maya | `eth0` | Fuyutsuki | `10.88.4.126/30` | link Maya-Fuyutsuki |
| Maya | `eth1` | Switch-Medic | `10.88.3.193/27` | LAN gateway |
| Misato | `eth0` | Gendou | `10.88.4.150/30` | link Misato-Gendou |
| Misato | `eth1` | Switch-Cage | `10.88.4.65/29` | LAN gateway |
| Rei | `eth0` | Yui | `10.88.4.110/30` | link Rei-Yui |
| Rei | `eth1` | Switch-Quarters | `10.88.0.1/23` | LAN gateway |
| Ritsuko | `eth0` | Asuka | `10.88.4.142/30` | link Ritsuko-Asuka |
| Ritsuko | `eth1` | Switch2 | `10.88.4.49/29` | LAN gateway |
| Shigeru | `eth0` | Gendou | `10.88.4.158/30` | link Shigeru-Gendou |
| Shigeru | `eth1` | Makoto | `10.88.4.161/30` | link Makoto-Shigeru |
| Shigeru | `eth2` | Switch-Monolith | `10.88.4.81/29` | LAN gateway |
| Shinji | `eth0` | Yui | `10.88.4.134/30` | link Shinji-Yui |
| Shinji | `eth1` | Switch-Garden | `10.88.4.1/27` | LAN gateway |
| Toji | `eth0` | Fuyutsuki | `10.88.4.154/30` | link Toji-Fuyutsuki |
| Toji | `eth1` | Switch-Dogma | `10.88.4.73/29` | LAN gateway |
| Yui | `eth0` | Gendou | `10.88.4.118/30` | link Yui-Gendou |
| Yui | `eth1` | Rei | `10.88.4.109/30` | link Rei-Yui |
| Yui | `eth2` | Shinji | `10.88.4.133/30` | link Shinji-Yui |
| Yui | `eth3` | Mari | `10.88.4.137/30` | link Mari-Yui |
| Yui | `eth4` | Switch-Hangar | `10.88.3.1/25` | LAN gateway |

### Cara melakukan validasi

Di setiap router:

```text
ip -br addr
cat /proc/sys/net/ipv4/ip_forward
```

Setiap interface harus `UP` dengan alamat dari tabel, dan `ip_forward` bernilai `1`.

### Gendou

![Gendou konfigurasi](proof/q2-05-gendou-config.png)

![Gendou perbaikan DHCP](proof/q2-06-gendou-dhcp-fix.png)

![Gendou akhir](proof/q2-23-gendou-final.png)

### Router lain

| | | |
| --- | --- | --- |
| ![Yui](proof/q2-07-Yui.png) | ![Hikari](proof/q2-08-Hikari.png) | ![Asuka](proof/q2-09-Asuka.png) |
| ![Fuyutsuki](proof/q2-10-Fuyutsuki.png) | ![Misato](proof/q2-11-Misato.png) | ![Shigeru](proof/q2-12-Shigeru.png) |
| ![Kaji setelah restart](proof/q2-13-Kaji-after-restart.png) | ![Rei](proof/q2-14-Rei.png) | ![Mari](proof/q2-15-Mari.png) |
| ![Shinji](proof/q2-16-Shinji.png) | ![Kaworu](proof/q2-17-Kaworu.png) | ![Kensuke](proof/q2-18-Kensuke.png) |
| ![Ritsuko](proof/q2-19-Ritsuko.png) | ![Maya](proof/q2-20-Maya.png) | ![Toji](proof/q2-21-Toji.png) |
| ![Makoto](proof/q2-22-Makoto.png) | | |

## Soal 3. Static routing dan route summarization

### Maksud

Router hanya tahu jaringan yang terhubung langsung. Supaya semua subnet saling menjangkau, tiap router diberi rute ke jaringan di belakang tetangganya. Subnet yang bersebelahan di belakang router yang sama digabung menjadi satu rute.

### Cara mengerjakan

Format di `/etc/network/interfaces`, di bawah interface yang menuju next hop:

```text
up ip route add <network>/<prefix> via <next-hop>
```

Aturannya:

1. Router ujung memakai default route ke router di atasnya (arah `Gendou`).
2. `Gendou` punya satu rute per jaringan di belakang tetangganya. Blok yang bersebelahan digabung, misalnya `10.88.0.0/23` dan `10.88.4.80/28` (Monolith dan Radar di belakang `Shigeru`).
3. Satu-satunya rute ke internet ada di `Gendou`, lewat `eth0` ke `NAT1`.

Rute `Gendou` ke tiap tetangga:

| Interface | Next hop | Rute |
| --------- | -------- | ---- |
| `eth2` | `10.88.4.146` (Fuyutsuki) | `10.88.3.192/27`, `10.88.4.56/29`, `10.88.4.72/29`, `10.88.4.124/30`, `10.88.4.152/30` |
| `eth3` | `10.88.4.158` (Shigeru) | `10.88.4.80/28`, `10.88.4.160/30` |
| `eth4` | `10.88.4.150` (Misato) | `10.88.4.64/29` |
| `eth5` | `10.88.4.170` (Kaji) | `10.88.4.100/30` |
| `eth6` | `10.88.4.166` (Asuka) | `10.88.3.128/26`, `10.88.4.48/29`, `10.88.4.96/30`, `10.88.4.120/30`, `10.88.4.140/30` |
| `eth7` | `10.88.4.114` (Hikari) | `10.88.2.0/24`, `10.88.3.224/27`, `10.88.4.128/30` |
| `eth8` | `10.88.4.118` (Yui) | `10.88.0.0/23`, `10.88.3.0/25`, `10.88.4.0/27`, `10.88.4.32/28`, `10.88.4.108/30`, `10.88.4.132/30`, `10.88.4.136/30` |

File lengkap tiap router ada di `configs/`.

### Cara melakukan validasi

```text
ip route
```

Lalu ping lintas banyak router, misalnya dari `Armisael` (`10.88.4.83`) ke `Lilith` (`10.88.4.74`), `Sachiel` dan `Comm-Net`.

### Bukti rute tiap router

| | | |
| --- | --- | --- |
| ![Gendou](proof/q3-01-Gendou.png) | ![Yui](proof/q3-02-Yui.png) | ![Hikari](proof/q3-03-Hikari.png) |
| ![Asuka](proof/q3-04-Asuka.png) | ![Fuyutsuki](proof/q3-05-Fuyutsuki.png) | ![Misato](proof/q3-06-Misato.png) |
| ![Shigeru](proof/q3-07-Shigeru.png) | ![Kaji](proof/q3-08-Kaji.png) | ![Rei](proof/q3-09-Rei.png) |
| ![Mari](proof/q3-10-Mari.png) | ![Shinji](proof/q3-11-Shinji.png) | ![Kaworu](proof/q3-12-Kaworu.png) |
| ![Kensuke](proof/q3-13-Kensuke.png) | ![Ritsuko](proof/q3-14-Ritsuko.png) | ![Maya](proof/q3-15-Maya.png) |
| ![Toji](proof/q3-16-Toji.png) | ![Makoto](proof/q3-17-Makoto.png) | ![Sachiel](proof/q3-18-Sachiel.png) |
| ![Lilith](proof/q3-19-Lilith.png) | ![Comm-Net](proof/q3-20-Comm-Net.png) | |

### Masalah `Armisael`

Gateway `Armisael` (`10.88.4.81`, Shigeru) awalnya tidak terjangkau. Penyebabnya MAC address ganda: `Armisael` `eth0` dan `Shigeru` memakai MAC yang sama. MAC `Armisael` diganti, lalu gateway membalas.

![Armisael gateway gagal](proof/q3-22-armisael-gateway-fail.png)

![MAC ganda](proof/q3-24-armisael-ip-br-link-dup-mac.png)

![Setelah MAC diganti](proof/q3-25-armisael-mac-fix-gateway-ok.png)

### Bukti ping lintas router

![Ping Armisael](proof/q3-26-PROOF-armisael-pings.png)

## Soal 4. NAT (MASQUERADE) dan DNS

### Maksud

Alamat privat `10.88.x.x` tidak bisa dirutekan di internet. `Gendou` mengganti alamat sumber dengan alamat `eth0`-nya (`192.168.122.70`) dan mengingat koneksinya (conntrack) supaya balasan kembali ke host asal. Host memakai DNS `8.8.8.8`.

### Cara mengerjakan

Di `Gendou`:

```text
iptables -t nat -A POSTROUTING -s 10.88.0.0/16 -o eth0 -j MASQUERADE
```

Aturan ini dipanggil dari `/etc/network/interfaces` lewat `up /root/gendo.sh`, jadi tetap ada setelah restart.

### Cara melakukan validasi

```text
iptables -t nat -L POSTROUTING -n -v      # di Gendou, catat angka pkts
cat /etc/resolv.conf                      # di Armisael: nameserver 8.8.8.8
ping -c 3 8.8.8.8                         # di Armisael
iptables -t nat -L POSTROUTING -n -v      # di Gendou, pkts naik
```

![Aturan NAT ditambahkan](proof/q4-01-gendou-nat-rule-added.png)

![Persisten di interfaces](proof/q4-02-gendou-interfaces-persistent.png)

![Armisael DNS dan ping](proof/q4-03-armisael-dns-and-pings.png)

![Lilith DNS dan ping](proof/q4-04-lilith-dns-and-pings.png)

![Counter NAT naik](proof/q4-05-gendou-nat-counter.png)

## Soal 5. Firewall default deny

### Maksud

Semua lalu lintas ditolak kecuali yang diizinkan. Jaringan sendiri boleh keluar, balasan koneksi yang kita mulai boleh masuk, dan sisanya dibuang.

### Cara mengerjakan

Di `Gendou`, `/root/gendo.sh` menyusun aturan: `-P INPUT DROP`, `-P FORWARD DROP`, lalu `ACCEPT` untuk `ESTABLISHED,RELATED`, untuk sumber `10.88.0.0/16` yang keluar lewat `eth0`, dan untuk lalu lintas internal ke internal. Skrip dipanggil dari `/etc/network/interfaces` saat boot.

### Cara melakukan validasi

```text
iptables -S                               # di Gendou
grep gendo /etc/network/interfaces
ping -c 3 8.8.8.8                         # di Armisael, tetap berhasil
```

![iptables -S](proof/q5-01-gendou-iptables-S.png)

![Ping setelah firewall](proof/q5-02-armisael-pings-after-firewall.png)

![Aturan setelah restart](proof/q5-03-gendou-iptables-S-after-restart.png)

Catatan: aturan `DROP` eksplisit tidak ditambahkan. Penolakan hanya dari kebijakan default.

## Soal 6. Alamat host, gateway, dan DNS

### Maksud

Setiap host diberi IP statis, gateway ke router LAN-nya, dan DNS `8.8.8.8`, tersimpan permanen.

### Cara mengerjakan

Di `/etc/network/interfaces` host, contoh `Unit-01`:

```text
auto eth0
iface eth0 inet static
    address 10.88.4.66
    netmask 255.255.255.248
    gateway 10.88.4.65
    up echo "nameserver 8.8.8.8" > /etc/resolv.conf
```

Baris `up echo ...` menulis ulang `resolv.conf` setiap boot, karena file itu dibuat ulang oleh sistem. File 25 host ada di `configs-q6/`. Alamat `10.88.4.66` milik `Unit-01`, gateway `10.88.4.65` milik `Misato`.

### Cara melakukan validasi

```text
ip -br addr
ip route
cat /etc/resolv.conf
ping -c 3 <gateway>
ping -c 3 8.8.8.8
```

![Unit-01 file ditulis](proof/q6-01-unit01-file-written.png)

![Unit-01 ip dan ping gateway](proof/q6-02-unit01-ip-br-and-gateway-ping.png)

![Unit-01 setelah restart](proof/q6-03-unit01-after-restart.png)

Catatan: `Unit-00` dan `Radar-Array` tidak bisa menjangkau gateway-nya (link satu arah `Switch-Cage`-`Unit-00` dan `Switch-Radar`-`Radar-Array`). Konfigurasi tersimpannya sudah benar, masalahnya ada di link GNS3.

## Soal 7. Listener MAGI

### Maksud

Tiga node MAGI menunggu pesan TCP di port tertentu dan mencatat isinya.

### Cara mengerjakan

Skrip di `scripts-q7/` memasang `netcat-traditional` lalu menjalankan loop yang menunggu di port dan menambahkan pesan ke `/root/received-<port>.log`:

```text
while :; do nc.traditional -l -p 5000 >> /root/received-5000.log; done
```

| Node | IP | Port |
| ---- | -- | ---- |
| Magi-Casper | `10.88.4.58` | 5000 |
| Magi-Balthasar | `10.88.4.59` | 5000 dan 5001 |
| Magi-Melchior | `10.88.4.60` | 5000 |

Semua IP di atas milik node pada kolom pertamanya. Pengirim adalah `Lilith` (`10.88.4.74`).

### Cara melakukan validasi

Di `Lilith`:

```text
echo "MAGI Casper: hello from Lilith (port 5000)" | nc -w 3 10.88.4.58 5000
```

Lalu di node tujuan `cat /root/received-5000.log`.

![Lilith mengirim](proof/q7-01-lilith-sends.png)

![Casper menerima](proof/q7-02-casper-received.png)

![Melchior menerima](proof/q7-03-melchior-received.png)

![Lilith ke Balthasar](proof/q7-04-lilith-sends-to-balthasar.png)

![Balthasar menerima](proof/q7-05-balthasar-received.png)

Catatan: listener hilang saat node restart. Jalankan lagi `sh /root/casper.sh` (atau `balthasar.sh`, `melchior.sh`).

## Soal 8. Kondisi normal (baseline)

### Maksud

Mencatat perilaku normal layanan sebelum ada sabotase, sebagai pembanding.

### Cara mengerjakan

Skrip di `scripts-q8/` menjalankan layanan sederhana: `Pen-Pen` (`10.88.3.194`) membalas di port 80, `Tokyo-3-Core` (`10.88.4.106`) membalas di port 80 dan 8080.

### Cara melakukan validasi

Dari `Lilith`:

| Perintah | Hasil |
| -------- | ----- |
| `sleep 1 \| nc -w 3 10.88.3.194 80` | `Welcome to Pen-Pen` |
| `sleep 1 \| nc -w 3 10.88.4.106 80` | `Welcome to Tokyo-3-Core` |
| `sleep 1 \| nc -w 3 10.88.4.106 8080` | `syifa imutz` |
| `nc -w 5 10.88.3.194 22 </dev/null` | gagal seketika (sekitar 0,004 detik, exit 1) |

Port 22 tidak punya listener, jadi node membalas "connection refused" (TCP reset) dengan cepat. Kalau firewall memakai `DROP`, koneksi akan menggantung sampai timeout. Perbedaan ini jadi pembanding untuk sabotase berikutnya.

![Lilith ke Pen-Pen](proof/q8-01-lilith-to-penpen.png)

![Listener Pen-Pen](proof/q8-02-penpen-listener.png)

![Skrip Tokyo-3-Core](proof/q8-03-tokyo3core-script-and-listeners.png)

![Lilith ke Tokyo-3-Core](proof/q8-04-lilith-to-tokyo3core-80-8080.png)

## Soal 9. Sabotase di Shigeru

### Maksud

Skrip `break_nat.sh` merusak routing di `Shigeru` dengan beberapa cara. Tugasnya menemukan semua penyebab dan memperbaikinya.

### Cara mengerjakan

Skrip dijalankan di `Shigeru` (`sh /root/break_nat.sh`). Di `Misato` dan `Gendou` skrip berhenti sendiri dengan pesan "Topologi Shigeru belum terdeteksi". Penyebab dan perbaikannya:

| Penyebab | Sebelum | Sesudah sabotase | Perbaikan |
| -------- | ------- | ---------------- | --------- |
| Forwarding mati | `ip_forward` = 1 | 0 | `echo 1 > /proc/sys/net/ipv4/ip_forward` |
| Default route salah arah | via `10.88.4.157` (Gendou) | via `10.88.4.162` (Makoto) | `ip route replace default via 10.88.4.157 dev eth0` |
| Blackhole ke subnet Lilith | tidak ada | `blackhole 10.88.4.72/29` | `ip route del blackhole 10.88.4.72/29` |
| Policy rule | tidak ada | `90: from all iif eth2 lookup 100`, tabel 100 berisi `unreachable default` | `ip rule del iif eth2 lookup 100 priority 90; ip route flush table 100` |

Aturan policy hanya berlaku untuk paket yang masuk lewat `eth2` (LAN `Shigeru`, `10.88.4.81`), jadi hanya host di belakang `Shigeru` seperti `Armisael` (`10.88.4.83`) yang terdampak.

### Cara melakukan validasi

```text
ip route; ip rule; ip route show table 100; cat /proc/sys/net/ipv4/ip_forward
ping -c 3 8.8.8.8
ping -c 3 10.88.4.74
```

Setelah perbaikan, `Shigeru` dan `Armisael` bisa ping `8.8.8.8`, dan `Shigeru` bisa ping `Lilith` (`10.88.4.74`), 3 dari 3.

![Skrip berhenti di Misato dan Gendou](proof/q9-01-break-nat-run-misato-gendou.png)

![Sabotase di Shigeru](proof/q9-02-break-nat-run-shigeru.png)

![Perbaikan](proof/q9-03-shigeru-fixed-by-user.png)

![Verifikasi ping](proof/q9-04-shigeru-verified-pings.png)

Catatan: teks soal 9 belum kami baca penuh. Bagian ini hanya mencatat percobaan dengan skrip `Shigeru`. Perbaikan hanya runtime.

## Soal 10. Cage tidak bisa ke internet

### Maksud

`Unit-01`, `Unit-02`, dan `Unit-00` di `Switch-Cage` tidak bisa ping `8.8.8.8`, sementara `Spy` di `Switch-Intel` normal dan `Cage` ke `Lilith` juga normal. Soal meminta: jalankan `break_nat.sh` di `Misato` dan `Gendou`, jelaskan kenapa hanya `Cage`, buktikan `Unit-01` bisa ping `8.8.8.8` setelah diperbaiki, dan sebutkan di router mana alamat sumber diterjemahkan.

### Cara mengerjakan

Skrip hanya menyentuh tabel `nat` untuk subnet `Cage` (`10.88.4.64/29`):

| Router | Aturan | Efek |
| ------ | ------ | ---- |
| Misato (`10.88.4.65`) | `-A POSTROUTING -s 10.88.4.64/29 ! -d 10.88.0.0/16 -o eth0 -j SNAT --to-source 172.31.99.1` | sumber paket keluar lab ditulis `172.31.99.1`, alamat yang tidak ada di lab |
| Gendou | `-I POSTROUTING 1 -s 10.88.4.64/29 -o eth0 -j RETURN` | `MASQUERADE` di bawahnya dilewati untuk `Cage` |

Penyebabnya ada tiga. Dua aturan di atas harus dihapus keduanya, karena menghapus salah satu saja tidak cukup:

1. SNAT di `Misato` mengganti sumber menjadi `172.31.99.1` (alamat milik skrip sabotase, bukan milik node mana pun).
2. RETURN di `Gendou` membuat `Cage` tidak dimasquerade.
3. Firewall `Gendou` (soal 5) hanya menerima sumber `10.88.0.0/16` untuk keluar, jadi paket bersumber `172.31.99.1` dibuang. (Poin ini dari membaca aturan, belum diuji satu per satu.)

Kenapa hanya `Cage`: semua aturan hanya cocok dengan sumber `10.88.4.64/29`. `Spy` ada di subnet lain (`10.88.4.100/30`) dan tidak pernah cocok. `Cage` ke `Lilith` normal karena tujuan `10.88.x.x` dikecualikan oleh `! -d 10.88.0.0/16` dan jalur internal tidak melewati NAT di `Gendou`.

Perbaikan:

```text
# Misato
iptables -t nat -D POSTROUTING -s 10.88.4.64/29 ! -d 10.88.0.0/16 -o eth0 -j SNAT --to-source 172.31.99.1
# Gendou
iptables -t nat -D POSTROUTING -s 10.88.4.64/29 -o eth0 -j RETURN
```

Alamat sumber diterjemahkan di `Gendou`, lewat `MASQUERADE` ke `192.168.122.70` (`eth0` Gendou). `Misato` hanya meneruskan paket dengan alamat privat.

### Cara melakukan validasi

Dari `Unit-01` (`10.88.4.66`):

```text
ping -c 3 8.8.8.8
```

Sebelum sabotase 3 dari 3 (sekitar 20 ms), setelah sabotase 100% loss, setelah perbaikan 3 dari 3 (ttl=110, sekitar 19,7 ms). Di `Gendou`, `iptables -t nat -S` kembali hanya berisi aturan `MASQUERADE`.

![Sabotase dijalankan](proof/q10-01-sabotage-run-live.png)

![Perbaikan di Misato dan Gendou](proof/q10-02-fix-typed-by-user-misato-gendou.png)

## Catatan

- Port console GNS3 berubah setiap project dibuka ulang. Minta daftar terbaru sebelum menyambung.
- Yang bertahan setelah restart: alamat router, rute statis, NAT dan firewall `Gendou`, alamat host. Yang hilang: listener soal 7 dan 8, serta sabotase dan perbaikan soal 9 dan 10 (runtime saja).
- MAC ganda: `Armisael` `eth0` (sudah diganti saat soal 3) dan `Shigeru` `eth1`/`eth2` (`...c9:cb`, belum diperbaiki permanen).
- Link `Gendou`-`Kaji` belum diuji langsung. `Spy` yang bisa ke internet menunjukkan link itu berfungsi.
- Modul acuan: <https://github.com/lab-kcks/modul-komdat-jarkom-2026> (`Modul 5`).

## Struktur repository

```text
.
├── README.md             laporan ini
├── topology/             gambar topologi dan pohon IP
├── proof/                gambar bukti tiap soal (qN-*.png)
├── router-interfaces.csv rencana alamat semua router
├── configs/              /etc/network/interfaces router (soal 3)
├── configs-q2/           interfaces router (soal 2)
├── configs-q6/           interfaces host (soal 6)
├── scripts-q7/           skrip listener MAGI
├── scripts-q8/           skrip layanan Pen-Pen dan Tokyo-3-Core
├── scripts-q9/           break_nat.sh untuk soal 9
├── scripts-q10/          break_nat.sh untuk soal 10
├── answers/              jawaban tertulis soal 9 dan 10
└── command-log.md        catatan semua perintah yang dikirim ke lab
```
