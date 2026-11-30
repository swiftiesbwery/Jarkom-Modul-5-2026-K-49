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

# Laporan Resmi Jarkom: Soal 11-20

Firewall (iptables), DNAT, isolasi host, dan backup/restore konfigurasi pada topologi jaringan Magi / NERV.

## Daftar Isi

- [Node dan IP yang Dipakai](#node-dan-ip-yang-dipakai)
- [Soal 11: Blok Ping ke Casper](#soal-11-blok-ping-ke-casper)
- [Soal 12: Perbaikan Firewall Rusak](#soal-12-perbaikan-firewall-rusak)
- [Soal 13: Whitelist Port di Balthasar](#soal-13-whitelist-port-di-balthasar)
- [Soal 14: Akses Pen-Pen Berdasarkan Waktu](#soal-14-akses-pen-pen-berdasarkan-waktu)
- [Soal 15: Rate Limit Ping di Tokyo3-Core](#soal-15-rate-limit-ping-di-tokyo3-core)
- [Soal 16: Deteksi Port Scan](#soal-16-deteksi-port-scan)
- [Soal 17: DNAT di Fuyutsuki](#soal-17-dnat-di-fuyutsuki)
- [Soal 18: Firewall FORWARD di Shigeru](#soal-18-firewall-forward-di-shigeru)
- [Soal 19: Isolasi Armisael](#soal-19-isolasi-armisael)
- [Soal 20: Backup dan Restore](#soal-20-backup-dan-restore)
- [Kesimpulan](#kesimpulan)

---

## Node dan IP yang Dipakai

| Node | IP | Subnet / Switch |
|---|---|---|
| Magi-Casper | 10.88.4.58 | Terminal (10.88.4.56/29) |
| Magi-Balthasar | 10.88.4.59 | Terminal |
| Magi-Melchior | 10.88.4.60 | Terminal |
| Unit-01 / Unit-02 / Unit-00 | 10.88.4.66 / .67 / .68 | Cage (10.88.4.64/29) |
| Lilith | 10.88.4.74 | Dogma (10.88.4.72/29) |
| Zeruel / Armisael | 10.88.4.82 / 10.88.4.83 | Monolith (10.88.4.80/29) |
| Dummy-Plug | 10.88.4.51 | Lab (10.88.4.48/29) |
| Spy | 10.88.4.102 | Intel (10.88.4.100/30) |
| Tokyo3-Core | 10.88.4.106 | Cmd (10.88.4.104/30) |
| Pen-Pen | 10.88.3.194 | Medic (10.88.3.192/27) |
| Router: Fuyutsuki, Shigeru | 10.88.4.57 / 10.88.4.81 | Gateway subnet masing-masing |

Pola pengerjaan tiap soal: **kondisi awal → buat script → jalankan → buktikan dengan tes**. Semua script ditulis idempotent (`-C ... || -A ...`) supaya aman dijalankan berulang kali.

---

## Soal 11: Blok Ping ke Casper

**Tujuan:** Casper tidak bisa di-ping dari node lain, tetapi Casper tetap bisa ping keluar dan TCP 5000 tetap terbuka.


**Langkah:**

1. Cek kondisi awal Casper (`iptables -S`: semua policy ACCEPT, tanpa rule).
2. Buktikan dulu Balthasar bisa ping Casper (pembanding "sebelum").
3. Buat dan jalankan script di Casper:

```bash
cat > /root/casper.sh << 'EOF'
#!/bin/bash
iptables -C INPUT -p icmp --icmp-type echo-request -j DROP 2>/dev/null || \
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
EOF
bash /root/casper.sh
iptables -S
```

<img width="408" height="187" alt="image" src="https://github.com/user-attachments/assets/eb2f23b3-a5cb-4298-b841-9003ff18f7de" />


4. Buktikan dari Balthasar dan Lilith: `ping -c 3 -W 2 10.88.4.58`<img width="432" height="179" alt="image" src="https://github.com/user-attachments/assets/3852330d-2688-45f1-be20-e47cd9c8f885" />

5. Buktikan Casper masih bisa ping keluar: `ping -c 3 10.88.4.59` dan `ping -c 3 10.88.4.74`<img width="416" height="193" alt="image" src="https://github.com/user-attachments/assets/48c7b5ed-f2e8-45c1-bf7d-967208b1897f" />

6. Buktikan TCP 5000 masih hidup: listener `nc -l -p 5000` di Casper, tes `nc -zv -w 3 10.88.4.58 5000` dari Unit-01.

<img width="425" height="131" alt="image" src="https://github.com/user-attachments/assets/47872e5f-6a51-41d4-b323-b63f9bbed129" />

**Hasil:** ping dari Balthasar dan Lilith 100% packet loss. Ping keluar dari Casper berhasil (0% loss) dan TCP 5000 `succeeded`.

**Penjelasan:**

- Yang di-DROP hanya `echo-request` (permintaan ping masuk). `echo-reply` tidak terkena, jadi balasan ping saat Casper ping keluar tetap masuk.
- Rule harus dipasang di Casper sendiri, bukan di router, karena node satu switch berkomunikasi langsung lewat switch tanpa melewati router.
- Rule belum menyentuh TCP, jadi port 5000 tetap bisa diakses.

---

## Soal 12: Perbaikan Firewall Rusak

**Tujuan:** Memperbaiki firewall Casper yang rusak sehingga apt bisa jalan lagi, tanpa membuka ping dan tanpa menutup TCP 5000.

**Kondisi rusak** (`iptables -S` setelah script rusak dijalankan):

```
-P INPUT DROP
-A INPUT -i lo -j ACCEPT
-A INPUT -p icmp -j DROP
-A OUTPUT -p udp -m udp --dport 53 -j DROP
```

Akibatnya `ping 8.8.8.8` gagal (balasan ikut terblok karena policy INPUT DROP tanpa rule established) dan `apt-get update` gagal dengan `Temporary failure resolving 'deb.debian.org'` (DNS keluar di port 53 di-DROP).

**Perbaikan:**

```bash
cat > /root/casper_fix.sh << 'EOF'
#!/bin/bash
iptables -F INPUT
iptables -F OUTPUT
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p tcp --dport 5000 -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
iptables -P INPUT DROP
iptables -P OUTPUT ACCEPT
EOF
bash /root/casper_fix.sh
iptables -S
```

**Hasil:**

- `apt-get update` berhasil (`Hit:1 ... trixie InRelease`).
- Unit-00: `nc -zv -w 3 10.88.4.58 5000` → `succeeded`, exit 0.
- Balthasar: `ping -c2 -W2 10.88.4.58` → 100% loss (masih diblok sesuai soal 11).

  <img width="424" height="169" alt="image" src="https://github.com/user-attachments/assets/125cf88b-db7e-4e20-bef6-75c01558b393" />


<img width="413" height="64" alt="image" src="https://github.com/user-attachments/assets/ea09df97-841c-4b41-b396-93d5cca7c7a1" />


**Penjelasan:** rule `ESTABLISHED,RELATED` mengizinkan balasan dari koneksi yang dimulai Casper sendiri (DNS, apt, ping keluar). Rule OUTPUT yang memblok UDP 53 dihapus lewat `iptables -F OUTPUT`. Policy INPUT tetap DROP sebagai prinsip *default deny*, dengan pengecualian eksplisit untuk loopback, koneksi established, dan TCP 5000.

---

## Soal 13: Whitelist Port di Balthasar

**Tujuan:** Port TCP 5000 dan 5001 di Balthasar hanya bisa diakses dari IP yang di-whitelist. IP lain ditolak seketika.

**Whitelist:** `10.88.4.58` (Casper), `10.88.4.66` (Unit-01), `10.88.4.67` (Unit-02), `10.88.4.68` (Unit-00), `10.88.3.130` (Sachiel).

```bash
cat > /root/balthasar.sh << 'EOF'
#!/bin/bash
OK="10.88.4.58,10.88.4.66,10.88.4.67,10.88.4.68,10.88.3.130"
iptables -C INPUT -p tcp -m multiport --dports 5000,5001 -s $OK -j ACCEPT 2>/dev/null || \
iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -s $OK -j ACCEPT
iptables -C INPUT -p tcp -m multiport --dports 5000,5001 -j REJECT --reject-with tcp-reset 2>/dev/null || \
iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -j REJECT --reject-with tcp-reset
EOF
bash /root/balthasar.sh
iptables -S
while true; do nc -l -p 5000; done &
while true; do nc -l -p 5001; done &
```

**Hasil:**

| Dari | Port 5000 / 5001 | Keterangan |
|---|---|---|
| Unit-01 | `succeeded`, exit 0 | Termasuk whitelist |
| Lilith | `Connection refused`, exit 1, ±0,005 s | Ditolak seketika |
| Melchior | `Connection refused`, exit 1, ±0,004 s | Satu switch dengan Balthasar, tetap ditolak |
| Balthasar → 8.8.8.8 | 0% loss | Ping keluar tidak terganggu |

<img width="367" height="82" alt="image" src="https://github.com/user-attachments/assets/1cbae589-8cc7-4572-be1c-c31d6575031c" />

<img width="420" height="405" alt="image" src="https://github.com/user-attachments/assets/1748683f-b10b-4634-a8e7-d4eb920f0a4e" />



**Penjelasan:** `REJECT --reject-with tcp-reset` membuat klien langsung mendapat RST (hitungan milidetik), berbeda dengan `DROP` yang membuat klien menunggu sampai timeout. Rule whitelist harus berada **sebelum** rule REJECT karena iptables dievaluasi berurutan. Melchior tetap ditolak karena rule berada di host Balthasar sendiri.

---

## Soal 14: Akses Pen-Pen Berdasarkan Waktu

**Tujuan:** Pen-Pen hanya bisa diakses dari IP tertentu (pilot) pada jam dan hari yang ditentukan.

Konfigurasi ada di variabel pada `/root/penpen.sh`:

```
PILOT_START, PILOT_STOP, PILOT_DAYS, STAF_START, STAF_STOP, PILOT_IPS
PILOT_IPS="10.88.4.66,10.88.4.67,10.88.4.68,10.88.3.130"
```

**Skenario 1: waktu COCOK.** Jendela waktu digeser ke sekitar waktu sekarang (UTC) dan hari Senin-Jumat:

```bash
date -u
S=$(date -u -d '1 hour ago' +%H:%M); E=$(date -u -d '1 hour' +%H:%M)
sed -i "s/^PILOT_START=.*/PILOT_START=\"$S\"/; s/^PILOT_STOP=.*/PILOT_STOP=\"$E\"/; s/^STAF_START=.*/STAF_START=\"$S\"/; s/^STAF_STOP=.*/STAF_STOP=\"$E\"/" /root/penpen.sh
sed -i 's/^PILOT_DAYS=.*/PILOT_DAYS="Mon,Tue,Wed,Thu,Fri"/' /root/penpen.sh
head -8 /root/penpen.sh
bash /root/penpen.sh
```

<img width="424" height="180" alt="image" src="https://github.com/user-attachments/assets/8944de98-ccdc-4370-b96f-292cd9b3aee3" />


Hasil `ping -c3 -W2 10.88.3.194`: Unit-01 **berhasil**, Lilith **berhasil**, Spy **gagal** (100% loss).

<img width="418" height="311" alt="image" src="https://github.com/user-attachments/assets/32810167-e587-4136-9524-c455db5f9938" />


**Skenario 2: waktu TIDAK COCOK.** Jendela digeser ke 00:00-00:30 dan hari Sabtu-Minggu:

```bash
sed -i 's/^PILOT_START=.*/PILOT_START="00:00"/; s/^PILOT_STOP=.*/PILOT_STOP="00:30"/; s/^STAF_START=.*/STAF_START="00:00"/; s/^STAF_STOP=.*/STAF_STOP="00:30"/; s/^PILOT_DAYS=.*/PILOT_DAYS="Sat,Sun"/' /root/penpen.sh
head -8 /root/penpen.sh
bash /root/penpen.sh
```

Hasil: Unit-01, Lilith, dan Spy semuanya **gagal** (ping 100% loss, `nc` port 80 exit=1).

<img width="413" height="329" alt="image" src="https://github.com/user-attachments/assets/838f5aa2-9b7b-4ffe-90d2-ee0d72ca8c35" />


**Penjelasan:** perbedaan hasil antara dua skenario membuktikan rule berbasis waktu (modul `time` iptables) benar-benar bekerja. Spy tidak ada di daftar IP sehingga selalu ditolak.

---

## Soal 15: Rate Limit Ping di Tokyo3-Core

**Tujuan:** Membatasi ICMP echo-request ke Tokyo3-Core maksimal 5 per detik dengan burst 5.

```bash
iptables -C INPUT -p icmp --icmp-type echo-request -m limit --limit 5/second --limit-burst 5 -j ACCEPT 2>/dev/null || \
iptables -A INPUT -p icmp --icmp-type echo-request -m limit --limit 5/second --limit-burst 5 -j ACCEPT
iptables -C INPUT -p icmp --icmp-type echo-request -j DROP 2>/dev/null || \
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
```

**Pengujian:** dari Lilith, `ping -c 50 -i 0.1 10.88.4.106`.

**Hasil:**

- 50 paket dikirim, 30 diterima, **40% packet loss**.

<img width="421" height="214" alt="image" src="https://github.com/user-attachments/assets/adb00156-4697-49aa-9380-ab7d87f0edc4" />


- Ping tunggal (satu paket sekali kirim) tetap berhasil.
- Counter `iptables -L INPUT -v -n`: ACCEPT 34 paket (2856 byte), DROP 21 paket (1764 byte).

<img width="423" height="77" alt="image" src="https://github.com/user-attachments/assets/bdea4c89-13c2-472f-b3fb-3bfa3c8babea" />


**Penjelasan:** modul `limit` bekerja seperti token bucket. Lima paket pertama lolos lewat burst, lalu hanya 5 paket per detik yang diterima. Paket berlebih jatuh ke rule DROP. Dengan `-i 0.1` (10 paket/detik), kira-kira setengah paket ditolak.

---

## Soal 16: Deteksi Port Scan

**Tujuan:** Percobaan koneksi dari Dummy-Plug (10.88.4.51) ke port 22, 23, dan 3306 di Tokyo3-Core dicatat (LOG) lalu langsung ditolak. Port lain (80, 8080) tidak boleh terpengaruh.

```bash
for p in 22 23 3306; do
 iptables -C INPUT -s 10.88.4.51 -p tcp --dport $p -j LOG --log-prefix "SCANNERV: " 2>/dev/null || \
 iptables -I INPUT 1 -s 10.88.4.51 -p tcp --dport $p -j LOG --log-prefix "SCANNERV: "
 iptables -C INPUT -s 10.88.4.51 -p tcp --dport $p -j REJECT --reject-with tcp-reset 2>/dev/null || \
 iptables -I INPUT 2 -s 10.88.4.51 -p tcp --dport $p -j REJECT --reject-with tcp-reset
done
iptables -L INPUT -v -n --line-numbers
```

<img width="424" height="286" alt="image" src="https://github.com/user-attachments/assets/18ca8859-b0c9-4f5a-82d1-507d633f1419" />


**Pengujian dari Dummy-Plug:**

```bash
for p in 22 23 3306 80 8080; do nc -zv -w 2 10.88.4.106 $p; echo "port $p exit=$?"; done
```

<img width="418" height="128" alt="image" src="https://github.com/user-attachments/assets/f47f43bf-abf2-4172-a525-9a0a06b54db4" />


**Hasil:**

| Port | Hasil |
|---|---|
| 22, 23, 3306 | `Connection refused`, exit=1, cepat |
| 80, 8080 | `succeeded`, exit=0 |

Counter sebelum tes bernilai 0, sesudah tes rule LOG dan REJECT untuk tiap port masing-masing naik menjadi 2 paket (120 byte).

<img width="428" height="182" alt="image" src="https://github.com/user-attachments/assets/61fa89a3-c5be-4162-9d43-2752c8dd2e9c" />


**Penjelasan:** urutan rule penting. LOG harus berada **sebelum** REJECT, karena REJECT adalah target terminating dan paket tidak akan mencapai rule setelahnya. Karena memakai `-I` dengan posisi 1 dan 2, pasangan LOG-REJECT tetap berurutan dan berada di atas rule rate-limit soal 15. Port 80 dan 8080 perlu listener aktif di Tokyo3-Core (`while true; do nc -l -p 80; done &`), jika tidak hasilnya `refused` karena port kosong, bukan karena firewall.

---

## Soal 17: DNAT di Fuyutsuki

**Tujuan:** Paket TCP dari Casper (10.88.4.58) yang ditujukan ke Zeruel (10.88.4.82) dibelokkan ke Pen-Pen (10.88.3.194).

```bash
iptables -t nat -A PREROUTING -s 10.88.4.58 -d 10.88.4.82 -p tcp -j DNAT --to-destination 10.88.3.194
iptables -t nat -S PREROUTING
```

**Pengujian:**

1. Pen-Pen dan Zeruel menjalankan `nc -l -p 9000`.
2. Casper: `echo "halo dari Casper" | nc -w 3 10.88.4.82 9000; echo "exit=$?"`

<img width="419" height="254" alt="image" src="https://github.com/user-attachments/assets/ca03b522-822a-4b93-bdb2-47a21979456f" />


**Hasil:**

- Casper: `exit=0`.
- Pesan "halo dari Casper" muncul di **Pen-Pen**. Terminal **Zeruel** tetap kosong.
- Counter DNAT di PREROUTING naik (6 pkts pada pengujian awal).
- Conntrack: `src=10.88.4.58 dst=10.88.4.82` (arah pergi) dan `src=10.88.3.194 dst=10.88.4.58` (balasan).

<img width="423" height="111" alt="image" src="https://github.com/user-attachments/assets/431a34a1-6e38-4d40-bcbf-6229dbae9078" />


**Penjelasan:**

- DNAT ditaruh di chain **PREROUTING** karena perubahan tujuan harus terjadi **sebelum keputusan routing**, agar router memilih rute ke Pen-Pen (`10.88.3.192/27 via 10.88.4.126 dev eth2`), bukan ke Zeruel. INPUT hanya untuk paket yang ditujukan ke router sendiri, sedangkan FORWARD dan POSTROUTING sudah setelah routing.
- Conntrack mengingat translasi ini dan otomatis membalikkannya pada paket balasan, sehingga Casper mengira Zeruel yang menjawab.
- Rule memakai `-s 10.88.4.58`, jadi hanya Casper yang dibelokkan. Node lain tetap sampai ke Zeruel asli.

---

## Soal 18: Firewall FORWARD di Shigeru

**Tujuan:** Dari arah uplink (eth0), hanya ICMP echo-request dari subnet Terminal (10.88.4.56/29) yang boleh diteruskan, ditambah koneksi established. Selebihnya di-DROP.

```bash
cat > /root/shigeru.sh << 'EOF'
#!/bin/bash
UP_IF=$(ip -o -4 addr show | awk '/10\.88\.4\.158\//{print $2}')
TERMINAL=10.88.4.56/29
ipt() { iptables -C "$@" 2>/dev/null || iptables -A "$@"; }
ipt FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
ipt FORWARD -i $UP_IF -s $TERMINAL -p icmp --icmp-type echo-request -j ACCEPT
ipt FORWARD -i $UP_IF -j DROP
EOF
bash /root/shigeru.sh
iptables -S FORWARD
```

<img width="409" height="149" alt="image" src="https://github.com/user-attachments/assets/060a555d-1407-4530-acc0-ddf5bbc9d061" />


Nama interface uplink (`eth0`) dicari otomatis dari IP 10.88.4.158, jadi script tidak bergantung pada nama interface yang di-hardcode.

**Hasil** (`ping -c3 -W2 10.88.4.82`):

- Casper (subnet Terminal): **berhasil**, 0% loss.

<img width="421" height="123" alt="image" src="https://github.com/user-attachments/assets/12ecd583-2409-4673-b708-8d53fc07aabc" />


- Lilith: **gagal**, 100% loss.

<img width="422" height="62" alt="image" src="https://github.com/user-attachments/assets/01f602fb-13e9-40d8-bafd-cbe7618e0dee" />


Counter FORWARD: rule ESTABLISHED 5 pkts, rule ICMP Terminal 1 pkt, DROP 3 pkts.

---

## Soal 19: Isolasi Armisael

**Tujuan:** Armisael (10.88.4.83) tidak bisa mengakses apa pun (internet maupun tetangga), sedangkan Zeruel (satu subnet) tetap normal.

**Di Shigeru** (ditambahkan ke `shigeru.sh`):

```bash
ARM=10.88.4.83
iptables -C FORWARD -s $ARM -j DROP 2>/dev/null || iptables -I FORWARD 1 -s $ARM -j DROP
iptables -C FORWARD -d $ARM -j DROP 2>/dev/null || iptables -I FORWARD 1 -d $ARM -j DROP
iptables -C INPUT   -s $ARM -j DROP 2>/dev/null || iptables -I INPUT 1 -s $ARM -j DROP
iptables -C OUTPUT  -d $ARM -j DROP 2>/dev/null || iptables -I OUTPUT 1 -d $ARM -j DROP
```

**Di Zeruel** (`zeruel.sh`), memblok tetangga satu switch yang tidak lewat router:

```bash
iptables -C INPUT  -s 10.88.4.83 -j DROP 2>/dev/null || iptables -I INPUT 1  -s 10.88.4.83 -j DROP
iptables -C OUTPUT -d 10.88.4.83 -j DROP 2>/dev/null || iptables -I OUTPUT 1 -d 10.88.4.83 -j DROP
```

<img width="419" height="146" alt="image" src="https://github.com/user-attachments/assets/86000cf5-a15d-4729-887c-7154db47114e" />


**Hasil:**

- Armisael: ping 8.8.8.8, 10.88.4.82, 10.88.4.74 semua 100% loss. `nc` ke 8.8.8.8:53, 10.88.4.82:9000, dan 10.88.4.74:9000 semua timeout. Semua **gagal**.

<img width="415" height="284" alt="image" src="https://github.com/user-attachments/assets/c85a0aaa-87b0-4de9-b96e-9a9a3f1426be" />


- Zeruel: ping dan `nc` ke 8.8.8.8 dan Lilith (10.88.4.74) semua **berhasil**.

<img width="422" height="200" alt="image" src="https://github.com/user-attachments/assets/044fb9a2-8074-45d5-b460-b8986c5ca1ab" />


**Penjelasan:** Armisael dan Zeruel berada di switch yang sama (Monolith), sehingga lalu lintas antar keduanya tidak melewati Shigeru. Karena itu blok harus dipasang juga di Zeruel. Rule dipasang dengan `-I ... 1` agar berada paling atas, sebelum rule ACCEPT yang bisa meloloskannya.

---

## Soal 20: Backup dan Restore

**Tujuan:** Menyimpan konfigurasi (iptables dan route) router/host, lalu membuktikan konfigurasi bisa dipulihkan dari backup, dan proses pemulihan aman diulang (idempotent, dijalankan 2x dengan hasil sama).

**Konsep:**

- `iptables-save > /root/fire_<node>.rules` menyimpan semua rule.
- `/root/fire_<node>.sh` adalah script pemulihan route (iptables-restore tidak mengembalikan route).
- Konfigurasi sengaja dihancurkan: policy dikembalikan ke ACCEPT, `iptables -F; -X`, `iptables -t nat -F; -X`, dan route dihapus.
- Pemulihan dijalankan dua kali:

```bash
for i in 1 2; do
  iptables-restore < /root/fire_<node>.rules
  bash /root/fire_<node>.sh
  echo "== pemulihan ke-$i =="
  echo -n "filter: "; iptables -S | wc -l
  echo -n "nat: ";    iptables -t nat -S | wc -l
  echo -n "route: ";  ip route | wc -l
done
```

> Isi `fire_<node>.sh` berupa perintah `ip route add ...` sesuai route node tersebut. Sesuaikan dengan script yang dibuat.

### Fuyutsuki

- Dihancurkan: route default, `10.88.3.192/27`, `10.88.4.72/29` dihapus, semua rule iptables dan NAT di-flush.
- Pemulihan ke-1 dan ke-2: `filter: 3`, `nat: 5`, `route: 7` (identik).

<img width="320" height="187" alt="image" src="https://github.com/user-attachments/assets/90e62916-9cd6-48a7-a34e-3f88aa24f8f7" />

- Bukti berfungsi: ping ke Lilith (10.88.4.74), Pen-Pen (10.88.3.194), dan 8.8.8.8 berhasil. DNAT soal 17 aktif lagi, Casper kirim "halo setelah restore" ke 10.88.4.82:9000 dan pesan muncul di Pen-Pen (counter DNAT 1 pkt, conntrack mencatat arah ke 10.88.3.194).

<img width="400" height="249" alt="image" src="https://github.com/user-attachments/assets/6cfe18e3-615e-453b-b9db-91d8c4b68bb7" />

<img width="418" height="382" alt="image" src="https://github.com/user-attachments/assets/87f71391-4f4f-4563-82b8-5f9c9528025e" />



### Magi-Casper

- Dihancurkan: semua rule dan default route.
- Pemulihan ke-1 dan ke-2: `filter: 7`, `nat: 4`, `route: 2` (identik).

<img width="331" height="205" alt="image" src="https://github.com/user-attachments/assets/3712c126-0a75-4097-9135-b5c9d5d5f91d" />

- Bukti berfungsi: `ping 8.8.8.8` berhasil, `apt-get update` berhasil. Dari Balthasar dan Lilith ping ke Casper tetap gagal, dan Unit-00 tetap bisa `nc` ke 10.88.4.58:5000 (exit 0). Jadi rule soal 11-12 ikut pulih.

<img width="419" height="223" alt="image" src="https://github.com/user-attachments/assets/cacb1031-62f4-499d-be26-551c9214e505" />

<img width="406" height="269" alt="image" src="https://github.com/user-attachments/assets/7c724683-8a6b-4b15-b586-c0cb99c63fec" />



### Shigeru

- Dihancurkan: semua rule, default route, dan route `10.88.4.88/29`.
- Pemulihan ke-1 dan ke-2: `filter: 10`, `nat: 4`, `route: 5` (identik).

<img width="416" height="245" alt="image" src="https://github.com/user-attachments/assets/88fe3494-ca7b-4476-8af5-ace47872df00" />

  
- Bukti berfungsi: ping ke Radar-Array (10.88.4.90) dan 8.8.8.8 berhasil. Dari Casper ping ke Zeruel berhasil, dari Lilith gagal (rule soal 18 pulih). Armisael tetap tidak bisa ping 8.8.8.8 dan counter DROP naik lagi (isolasi soal 19 pulih).

<img width="422" height="329" alt="image" src="https://github.com/user-attachments/assets/3a2b3311-6144-446e-9e4f-f3ce750b505d" />

<img width="419" height="219" alt="image" src="https://github.com/user-attachments/assets/4d2b0b70-e44f-4e93-a674-b06557740ab1" />


**Penjelasan:** hitungan baris `filter`, `nat`, dan `route` yang sama pada pemulihan ke-1 dan ke-2 membuktikan tidak ada rule ganda. Ini berkat `iptables-restore` yang menimpa seluruh tabel dan script route yang idempotent.

---
