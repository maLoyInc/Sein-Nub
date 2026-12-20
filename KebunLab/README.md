# Nexora

Nama folder dan file lama dipertahankan agar tautan Raw tetap berlaku. Untuk reset, pilih Misc atau mode Lanjutan.

Prototipe Luau independen untuk membandingkan alur pasang dan pecah blok dengan tiga world simulasi. Semua angka adalah pilihan desain prototipe. World, blok, dan stok hanya ada di panel lokal. Tidak ada akses jaringan, kunci lisensi, integrasi game, atau penyimpanan permanen.

## Uji di Roblox Studio

1. Buat proyek Baseplate milik sendiri. Di Explorer, buka StarterPlayer lalu StarterPlayerScripts.
2. Tambahkan LocalScript, beri nama Nexora, lalu ganti seluruh isinya dengan isi KebunLab.client.lua.
3. Tekan Play. Pilih Satu langkah untuk memeriksa satu tindakan. Gunakan Reset simulasi sebelum setiap skenario berikut.

| Skenario | Hasil yang diharapkan |
|---|---|
| Klik Satu langkah sekali | Stok 39, satu kotak kuning, selesai 0 |
| Klik dua kali dari awal | Stok 39, satu kotak hijau, selesai 1 |
| Mulai dan biarkan sampai stok habis | Kemangi 24, Pandan 16, Serai 0, proses berhenti |
| Dari kondisi habis, tambah 20 dua kali lalu lanjut | Tiga world penuh, total 72, sisa 8 |
| Matikan rotasi lalu mulai dari awal | Berhenti di Kemangi setelah 24 blok. Pilih World berikutnya untuk pindah |
| Klik Jeda | Progres berhenti sampai dilanjutkan |

## GitHub

Upload file Lua dan README.md ke repositori sendiri. Tautan Raw menampilkan teks sumber. Untuk uji manual, salin teks tersebut ke LocalScript. Tidak ada pemuat kode jarak jauh.

## Batas perbandingan

Catat stok awal, aksi, hasil, dan kondisi berhenti dari setiap pengujian. Bandingkan dengan pengamatan versi asli yang berlisensi. Prototipe tidak melakukan tindakan di Growblox. Fitur lain seperti navigasi, penyimpanan antar-sesi, notifikasi Discord, dan operasi tidak disimulasikan.
