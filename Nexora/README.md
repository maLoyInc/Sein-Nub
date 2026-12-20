# Nexora Live

Dashboard observasi client independen, tanpa lisensi dan tanpa simulasi gameplay. Gunakan sebagai LocalScript di StarterPlayer > StarterPlayerScripts pada experience Roblox yang Anda berwenang kelola.

## Fitur
- FPS dari pengukuran durasi frame, riwayat 45 sampel.
- Ping yang dilaporkan API Roblox (dalam milidetik), atau tanda kosong bila tidak tersedia.
- Jumlah pemain aktual dan durasi sesi dashboard.
- Log bergabung/keluar tanpa menyimpan identitas pemain.
- Pengaturan penyamaran nama profil, jeda pengukuran, dan reset histori.
- Navigasi, perkecil, dan tutup. Histori hanya berada di memori.

## Uji di Studio
Gunakan Play dalam proyek Anda. Amati statistik berubah; buka tes lokal dua client untuk memeriksa jumlah pemain dan log. Jeda dan lanjutkan pengukuran, reset histori, buka ulang panel setelah ditutup. Lihat tab Performa untuk grafik. Salin teks source ke LocalScript; Raw adalah tautan file sumber.

Dashboard tidak memanggil RemoteEvent/RemoteFunction milik game, mengubah state game, melakukan otomatisasi game, ataupun mengambil data dari server eksternal. Fitur Rotasi, Auto PnB, dan otomatisasi lainnya tidak disertakan. Versi ini bukan pengganti fungsional SeinHub.

## Validasi
Mesin agregasi statistik diuji lokal dengan Lua 5.4. Pemuatan dan navigasi diuji memakai objek API tiruan secara offline. Tampilan serta integrasi Roblox Studio belum diverifikasi.

Jalankan `lua Nexora/test.lua` dari root repository untuk tes offline jika Lua 5.4 tersedia.
