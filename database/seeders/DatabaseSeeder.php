<?php

namespace Database\Seeders;

use App\Models\Absensi;
use App\Models\AbsensiDetail;
use App\Models\MataKuliah;
use App\Models\Materi;
use App\Models\Notifikasi;
use App\Models\Pengumpulan;
use App\Models\Pengumuman;
use App\Models\Tagihan;
use App\Models\Tugas;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::updateOrCreate(
            ['email' => 'admin@edunova.ac.id'],
            [
                'name' => 'Admin Edunova',
                'password' => Hash::make('password123'),
                'role' => 'admin',
                'auth_provider' => 'email',
                'nim_nidn' => 'ADM001',
                'prodi' => 'Administrasi Akademik',
            ]
        );

        $dosen = User::updateOrCreate(
            ['email' => 'andi.saputra@edunova.ac.id'],
            [
                'name' => 'Dr. Andi Saputra',
                'password' => Hash::make('password123'),
                'role' => 'dosen',
                'auth_provider' => 'email',
                'nim_nidn' => '0012088501',
                'prodi' => 'Sistem Informasi',
            ]
        );

        $mhs1 = User::updateOrCreate(
            ['email' => 'siti.amelia@edunova.ac.id'],
            [
                'name' => 'Siti Amelia',
                'password' => Hash::make('password123'),
                'role' => 'mahasiswa',
                'auth_provider' => 'email',
                'nim_nidn' => '2204100102',
                'prodi' => 'Sistem Informasi - A1',
            ]
        );

        $mhs2 = User::updateOrCreate(
            ['email' => 'budi.santoso@edunova.ac.id'],
            [
                'name' => 'Budi Santoso',
                'password' => Hash::make('password123'),
                'role' => 'mahasiswa',
                'auth_provider' => 'email',
                'nim_nidn' => '2204100103',
                'prodi' => 'Sistem Informasi - A1',
            ]
        );

        $courses = [
            [
                'kode_mata_kuliah' => 'SI501',
                'kode_gabung' => 'SI501A',
                'nama_mata_kuliah' => 'Sistem Informasi',
                'deskripsi' => 'Konsep sistem informasi manajemen, proses bisnis, dan arsitektur informasi.',
                'sks' => 3,
                'hari' => 'Senin',
                'jam' => '08.00 - 10.00',
                'ruangan' => 'Ruang A1',
                'semester' => 5,
            ],
            [
                'kode_mata_kuliah' => 'SI502',
                'kode_gabung' => 'SI502A',
                'nama_mata_kuliah' => 'Basis Data',
                'deskripsi' => 'Perancangan ERD, normalisasi, query SQL, dan manajemen transaksi.',
                'sks' => 3,
                'hari' => 'Senin',
                'jam' => '10.00 - 12.00',
                'ruangan' => 'Ruang A1',
                'semester' => 5,
            ],
            [
                'kode_mata_kuliah' => 'SI503',
                'kode_gabung' => 'SI503A',
                'nama_mata_kuliah' => 'Pemrograman Web',
                'deskripsi' => 'Pengembangan aplikasi web modern dengan REST API dan framework.',
                'sks' => 4,
                'hari' => 'Selasa',
                'jam' => '13.00 - 15.30',
                'ruangan' => 'Ruang Lab 1',
                'semester' => 5,
            ],
            [
                'kode_mata_kuliah' => 'SI504',
                'kode_gabung' => 'SI504A',
                'nama_mata_kuliah' => 'Jaringan Komputer',
                'deskripsi' => 'Konsep TCP/IP, routing, switching, dan keamanan jaringan.',
                'sks' => 3,
                'hari' => 'Rabu',
                'jam' => '09.00 - 11.30',
                'ruangan' => 'Ruang Lab 2',
                'semester' => 5,
            ],
        ];

        $mkModels = [];
        foreach ($courses as $course) {
            $mkModels[$course['kode_mata_kuliah']] = MataKuliah::updateOrCreate(
                ['kode_mata_kuliah' => $course['kode_mata_kuliah']],
                [...$course, 'dosen_id' => $dosen->id]
            );
        }

        $courseIds = collect($mkModels)->pluck('id')->all();
        $mhs1->kelasDiikuti()->syncWithoutDetaching($courseIds);
        $mhs2->kelasDiikuti()->syncWithoutDetaching($courseIds);

        // Tambahan kelas pada semester lain sebagai pilihan enroll/KRS di mobile
        $extraCourses = [
            [
                'kode_mata_kuliah' => 'SI101',
                'kode_gabung' => 'SI101A',
                'nama_mata_kuliah' => 'Pengantar Teknologi Informasi',
                'deskripsi' => 'Dasar-dasar komputer, perangkat lunak, internet, dan etika digital.',
                'sks' => 2,
                'hari' => 'Kamis',
                'jam' => '08.00 - 09.40',
                'ruangan' => 'Ruang B1',
                'semester' => 1,
            ],
            [
                'kode_mata_kuliah' => 'SI301',
                'kode_gabung' => 'SI301A',
                'nama_mata_kuliah' => 'Struktur Data & Algoritma',
                'deskripsi' => 'Array, linked list, stack, queue, tree, graf, dan analisis kompleksitas.',
                'sks' => 3,
                'hari' => 'Jumat',
                'jam' => '09.00 - 11.30',
                'ruangan' => 'Ruang Lab 3',
                'semester' => 3,
            ],
        ];
        foreach ($extraCourses as $course) {
            MataKuliah::updateOrCreate(
                ['kode_mata_kuliah' => $course['kode_mata_kuliah']],
                [...$course, 'dosen_id' => $dosen->id]
            );
        }

        $materis = [
            [
                'mata_kuliah_id' => $mkModels['SI501']->id,
                'pertemuan' => 4,
                'judul' => 'Pertemuan 4 - Pengenalan Basis Data & Sistem Informasi',
                'deskripsi' => 'Pembahasan integrasi basis data pada sistem informasi perusahaan serta studi kasus ERP.',
                'link_url' => null,
            ],
            [
                'mata_kuliah_id' => $mkModels['SI502']->id,
                'pertemuan' => 3,
                'judul' => 'Pertemuan 3 - Normalisasi Tabel 1NF sampai BCNF',
                'deskripsi' => 'Langkah-langkah normalisasi database relasional untuk menghindari anomali data.',
                'link_url' => null,
            ],
            [
                'mata_kuliah_id' => $mkModels['SI503']->id,
                'pertemuan' => 5,
                'judul' => 'Pertemuan 5 - REST API Laravel & Sanctum',
                'deskripsi' => 'Membangun endpoint REST API aman menggunakan Laravel Sanctum dan MySQL.',
                'link_url' => null,
            ],
        ];

        foreach ($materis as $m) {
            Materi::firstOrCreate(
                ['mata_kuliah_id' => $m['mata_kuliah_id'], 'pertemuan' => $m['pertemuan']],
                [...$m, 'dosen_id' => $dosen->id]
            );
        }

        $tugas1 = Tugas::firstOrCreate(
            ['judul' => 'Tugas 1 - Analisis Sistem'],
            [
                'deskripsi' => 'Buat analisis sistem untuk studi kasus "Warung Bambu" dengan minimal 3 kebutuhan fungsional.',
                'deadline' => now()->addDays(7)->toDateString(),
                'mata_kuliah_id' => $mkModels['SI501']->id,
                'dosen_id' => $dosen->id,
                'status' => 'aktif',
            ]
        );

        $tugas2 = Tugas::firstOrCreate(
            ['judul' => 'Tugas 2 - Desain Database'],
            [
                'deskripsi' => 'Rancang ERD dan skema SQL untuk portal akademik kampus.',
                'deadline' => now()->addDays(12)->toDateString(),
                'mata_kuliah_id' => $mkModels['SI502']->id,
                'dosen_id' => $dosen->id,
                'status' => 'aktif',
            ]
        );

        $tugas3 = Tugas::firstOrCreate(
            ['judul' => 'Tugas 3 - Integrasi REST API'],
            [
                'deskripsi' => 'Implementasikan endpoint CRUD dengan Laravel dan koneksikan ke Flutter.',
                'deadline' => now()->subDays(2)->toDateString(),
                'mata_kuliah_id' => $mkModels['SI503']->id,
                'dosen_id' => $dosen->id,
                'status' => 'aktif',
            ]
        );

        Pengumpulan::updateOrCreate(
            ['tugas_id' => $tugas3->id, 'mahasiswa_id' => $mhs1->id],
            [
                'jawaban' => 'Implementasi REST API sudah selesai dan terhubung ke database MySQL.',
                'status' => 'dinilai',
                'nilai' => 90,
                'feedback' => 'Struktur API rapi dan dokumentasi jelas.',
            ]
        );

        Pengumpulan::updateOrCreate(
            ['tugas_id' => $tugas3->id, 'mahasiswa_id' => $mhs2->id],
            [
                'jawaban' => 'Sudah dikerjakan menggunakan Laravel Sanctum.',
                'status' => 'dinilai',
                'nilai' => 85,
                'feedback' => 'Bagus, tambahkan validasi input pada update.',
            ]
        );

        $absensi = Absensi::firstOrCreate(
            ['mata_kuliah_id' => $mkModels['SI501']->id, 'pertemuan' => 4],
            [
                'dosen_id' => $dosen->id,
                'judul_sesi' => 'Pertemuan 4 - Sistem Informasi',
                'tanggal' => now()->toDateString(),
                'status_sesi' => 'buka',
            ]
        );

        AbsensiDetail::firstOrCreate(
            ['absensi_id' => $absensi->id, 'mahasiswa_id' => $mhs1->id],
            ['status' => 'hadir', 'waktu_absen' => now()]
        );

        Pengumuman::whereNull('mata_kuliah_id')
            ->where('judul', 'Pembayaran UKT Semester Ganjil Dibuka')
            ->delete();

        Notifikasi::firstOrCreate(
            ['judul' => 'Pembayaran UKT Semester Ganjil Dibuka'],
            [
                'user_id' => null,
                'target_role' => 'mahasiswa',
                'pesan' => 'Mahasiswa dapat melakukan pembayaran UKT Semester 5 dan biaya praktikum secara otomatis melalui menu Pembayaran UKT (Midtrans) di aplikasi.',
                'tipe' => 'pembayaran',
                'is_read' => false,
                'fcm_sent' => false,
            ]
        );

        Pengumuman::updateOrCreate(
            ['judul' => 'Pengumpulan Tugas Analisis Sistem'],
            [
                'user_id' => $dosen->id,
                'mata_kuliah_id' => $mkModels['SI501']->id,
                'isi' => 'Harap mengumpulkan Tugas 1 Analisis Sistem sebelum tenggat waktu dalam format PDF atau DOCX.',
                'kategori' => 'akademik',
                'target_role' => 'mahasiswa',
            ]
        );

        foreach ([$mhs1, $mhs2] as $idx => $mhs) {
            Tagihan::firstOrCreate(
                ['kode_tagihan' => 'UKT-2026-' . ($idx + 1) . '01'],
                [
                    'mahasiswa_id' => $mhs->id,
                    'judul' => 'UKT Semester 5 (2026/2027)',
                    'deskripsi' => 'Uang Kuliah Tunggal Semester Ganjil Tahun Akademik 2026/2027.',
                    'kategori' => 'ukt',
                    'nominal' => 3500000,
                    'jatuh_tempo' => now()->addDays(20)->toDateString(),
                    'status' => 'belum_bayar',
                ]
            );

            Tagihan::firstOrCreate(
                ['kode_tagihan' => 'LAB-2026-' . ($idx + 1) . '02'],
                [
                    'mahasiswa_id' => $mhs->id,
                    'judul' => 'Biaya Praktikum & Laboratorium',
                    'deskripsi' => 'Biaya praktikum Basis Data, Pemrograman Web, dan Jaringan Komputer.',
                    'kategori' => 'praktikum',
                    'nominal' => 450000,
                    'jatuh_tempo' => now()->addDays(14)->toDateString(),
                    'status' => 'belum_bayar',
                ]
            );

            Tagihan::firstOrCreate(
                ['kode_tagihan' => 'CERT-2026-' . ($idx + 1) . '03'],
                [
                    'mahasiswa_id' => $mhs->id,
                    'judul' => 'Sertifikasi Cloud & Database',
                    'deskripsi' => 'Pelatihan dan ujian sertifikasi kompetensi mahasiswa.',
                    'kategori' => 'sertifikasi',
                    'nominal' => 250000,
                    'jatuh_tempo' => now()->addDays(30)->toDateString(),
                    'status' => 'belum_bayar',
                ]
            );
        }

        Notifikasi::firstOrCreate(
            ['judul' => 'Selamat Datang di Edunova Academy'],
            [
                'user_id' => null,
                'target_role' => 'semua',
                'pesan' => 'Sistem Portal Kuliah Edunova Academy kini terhubung dengan MySQL, Firebase, dan Midtrans.',
                'tipe' => 'umum',
                'is_read' => false,
                'fcm_sent' => false,
            ]
        );
    }
}
