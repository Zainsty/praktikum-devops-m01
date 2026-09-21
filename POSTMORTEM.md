# Blameless Postmortem - Insiden Kegagalan Deployment Manual

## 1. Ringkasan Insiden
Pada simulasi alur kerja tradisional (JOB 2), tim Operations mengalami kegagalan total saat mencoba menjalankan aplikasi Flask yang diserahkan oleh Developer. Proses deployment manual terhenti dan memicu kegagalan sistem dengan indikasi galat berupa pesan error: `ModuleNotFoundError: No module named 'flask'`.

## 2. Kronologi (Timeline)
- **19:00 WIB** - Developer selesai menulis kode aplikasi Flask di lingkungan lokal mesin pengembang.
- **19:05 WIB** - Developer menyusun dokumen `HANDOVER.md` secara manual dengan instruksi singkat.
- **19:10 WIB** - Proses serah-terima artefak dilakukan. Developer hanya mengirimkan folder `src/` dan berkas `HANDOVER.md` tanpa menyertakan dokumen dependensi eksternal.
- **19:12 WIB** - Tim Operations menerima paket kode dan mengeksekusi aplikasi secara manual pada lingkungan operasional yang bersih.
- **19:13 WIB** - Terjadi insiden error fatal `ModuleNotFoundError` karena modul `flask` belum terpasang di sistem operasional.
- **19:25 WIB** - Proses deployment dinyatakan gagal setelah melewati batas waktu investigasi manual selama 15 menit.

## 3. Dampak (Impact)
- **Waktu Terbuang (Lead Time):** Proses manual tertahan selama 15 menit dengan status gagal total tanpa nilai tambah.
- **Jumlah Kegagalan:** 1 kali kegagalan rilis fatal di lingkungan operasional awal (Akurasi %C/A = 0%).

## 4. Akar Masalah pada SISTEM (bukan pada orang)
Masalah utama terjadi karena cacat pada desain alur kerja konvensional yang terlalu mengandalkan dokumentasi manual teks (`HANDOVER.md`) yang rentan terhadap kehilangan informasi penting. Tidak adanya standardisasi lingkungan kerja (*environment baseline*) serta ketiadaan otomasi pelacakan dependensi membuat informasi paket pustaka (`requirements.txt`) gagal tersampaikan secara konsisten dari lingkungan Dev ke lingkungan Ops.

## 5. Tindakan Perbaikan (Action Items)
- **Otomasi Aliran Kerja:** Mengganti prosedur instruksi manual teks dengan deployment berbasis kode menggunakan skrip otomasi shell script (`setup.sh`). (Penanggung Jawab: Mahasiswa B / Ops)
- **Isolasi dan Sinkronisasi Lingkungan:** Mewajibkan penggunaan manajemen dependensi terkunci (`requirements.txt`) dan pemanfaatan `virtual environment` (`venv`) di seluruh workstation agar ekosistem kerja selalu identik. (Penanggung Jawab: Mahasiswa A / Dev)

## 6. Pelajaran yang Diambil
Mengandalkan ketelitian manusia dalam proses serah-terima manual terbukti tidak aman dan tidak efisien. Kecepatan dan stabilitas pengiriman perangkat lunak hanya dapat dicapai dengan meruntuhkan sekat organisasi (*silo*) melalui penerapan otomasi terintegrasi (*Deployment as Code*).
