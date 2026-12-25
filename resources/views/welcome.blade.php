<!DOCTYPE html>
<html lang="id" class="scroll-smooth">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edunova Academy — Portal Akademik Terintegrasi</title>
    <meta name="description" content="Portal E-Learning Kampus Edunova Academy: Aplikasi Dosen, Aplikasi Mahasiswa, Web Admin MySQL, Firebase Auth & FCM, serta Pembayaran UKT Midtrans.">
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cinzel:wght@600;700&family=JetBrains+Mono:wght@500;600&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: #F4F7FD;
            color: #112255;
        }
        .font-crest {
            font-family: 'Cinzel', Georgia, serif;
        }
        .font-mono-code {
            font-family: 'JetBrains Mono', monospace;
        }
        .academic-grid {
            background-image:
                linear-gradient(to right, rgba(32, 58, 130, 0.045) 1px, transparent 1px),
                linear-gradient(to bottom, rgba(32, 58, 130, 0.045) 1px, transparent 1px);
            background-size: 40px 40px;
        }
        .device-shadow {
            box-shadow:
                0 30px 60px -15px rgba(17, 34, 85, 0.22),
                0 0 0 1px rgba(17, 34, 85, 0.08);
        }
    </style>
</head>
<body class="antialiased selection:bg-blue-600 selection:text-white">

<!-- Top Navigation -->
<header class="sticky top-0 z-40 bg-[#F4F7FD]/90 backdrop-blur-md border-b border-[#DCE6F7]">
    <div class="max-w-7xl mx-auto px-5 sm:px-8 h-18 py-3.5 flex items-center justify-between gap-4">
        <a href="{{ route('landing') }}" class="flex items-center gap-3 group">
            <img src="{{ asset('images/logo.png') }}" alt="Logo Edunova Academy" class="w-10 h-10 object-contain rounded-xl bg-white p-1 border border-[#DCE6F7] shadow-xs">
            <div>
                <span class="font-crest text-sm sm:text-base font-bold tracking-[0.12em] text-[#112255] block leading-tight">EDUNOVA ACADEMY</span>
                <span class="text-[11px] font-semibold text-[#5A70A6] tracking-wide">Portal Akademik Terintegrasi</span>
            </div>
        </a>

        <nav class="hidden md:flex items-center gap-7 text-sm font-semibold text-[#3C5085]">
            <a href="#ekosistem" class="hover:text-[#112255] transition">Ekosistem</a>
            <a href="#katalog" class="hover:text-[#112255] transition">Mata Kuliah</a>
            <a href="#uji-coba" class="hover:text-[#112255] transition">Akses Demo</a>
        </nav>

        <div class="flex items-center gap-2.5">
            <a href="#uji-coba" class="hidden sm:inline-flex items-center px-4 py-2 rounded-xl text-xs font-bold text-[#203A82] bg-white border border-[#C9D8F2] hover:border-[#4F8CFF] transition">
                Panduan Demo
            </a>
            <a href="{{ route('admin.login') }}" class="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl text-xs sm:text-sm font-bold text-white bg-[#1D4ED8] hover:bg-[#1E40AF] transition shadow-sm">
                <span>Admin Dashboard</span>
                <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M13.5 4.5L21 12m0 0l-7.5 7.5M21 12H3"/></svg>
            </a>
        </div>
    </div>
</header>

<!-- Hero Section -->
<section class="relative academic-grid border-b border-[#DCE6F7] overflow-hidden">
    <div class="max-w-7xl mx-auto px-5 sm:px-8 pt-12 pb-16 lg:py-20">
        <div class="grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
            <!-- Left Copy -->
            <div class="lg:col-span-7">
                <div class="inline-flex flex-wrap items-center gap-2 px-3 py-1.5 rounded-full bg-white border border-[#D4E1F7] text-xs font-semibold text-[#203A82] mb-6">
                    <span class="inline-flex items-center gap-1.5">
                        <span class="w-2 h-2 rounded-full bg-emerald-500"></span>
                        MySQL Aktif
                    </span>
                    <span class="text-[#C3D3EE]">•</span>
                    <span class="{{ $fcmReady ? 'text-emerald-700' : 'text-amber-700' }}">
                        Firebase Auth &amp; FCM {{ $fcmReady ? 'Siap' : 'Terpasang' }}
                    </span>
                    <span class="text-[#C3D3EE]">•</span>
                    <span class="{{ $midtransReady ? 'text-blue-700' : 'text-slate-600' }}">
                        Midtrans {{ $midtransReady ? 'Sandbox Aktif' : 'Simulasi' }}
                    </span>
                </div>

                <h1 class="text-3xl sm:text-5xl font-extrabold text-[#0F1F4B] tracking-tight leading-[1.12] mb-5">
                    Satu Portal Akademik.
                    <span class="text-[#2563EB]">Dari Ruang Kelas hingga Pembayaran UKT.</span>
                </h1>

                <p class="text-base sm:text-lg text-[#4B6196] leading-relaxed max-w-2xl mb-8">
                    Edunova Academy menyatukan <strong class="text-[#112255] font-semibold">Aplikasi Dosen</strong>, <strong class="text-[#112255] font-semibold">Aplikasi Mahasiswa</strong>, dan <strong class="text-[#112255] font-semibold">Web Admin Dashboard</strong> di atas satu database MySQL—lengkap dengan login Email &amp; Google, notifikasi push real-time, serta checkout UKT otomatis via Midtrans.
                </p>

                <div class="flex flex-wrap items-center gap-3.5 mb-10">
                    <a href="{{ route('admin.login') }}" class="inline-flex items-center gap-2.5 px-6 py-3.5 rounded-xl bg-[#112255] hover:bg-[#1D357A] text-white font-bold text-sm transition shadow-md">
                        <span>Masuk Web Admin</span>
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M13.5 4.5L21 12m0 0l-7.5 7.5M21 12H3"/></svg>
                    </a>
                    <a href="#katalog" class="inline-flex items-center gap-2 px-5 py-3.5 rounded-xl bg-white hover:bg-[#EDF3FD] text-[#112255] border border-[#C9D8F2] font-bold text-sm transition">
                        <span>Lihat Data Live MySQL</span>
                    </a>
                </div>

                <!-- Live DB Metrics Strip -->
                <div class="grid grid-cols-2 sm:grid-cols-4 gap-3 pt-6 border-t border-[#DCE6F7]">
                    <div class="bg-white/80 rounded-2xl p-3.5 border border-[#DCE6F7]">
                        <p class="text-2xl font-extrabold text-[#112255]">{{ $stats['matkul'] }}</p>
                        <p class="text-xs font-semibold text-[#5A70A6] mt-0.5">Mata Kuliah</p>
                    </div>
                    <div class="bg-white/80 rounded-2xl p-3.5 border border-[#DCE6F7]">
                        <p class="text-2xl font-extrabold text-[#2563EB]">{{ $stats['materi'] }}</p>
                        <p class="text-xs font-semibold text-[#5A70A6] mt-0.5">Materi Kuliah</p>
                    </div>
                    <div class="bg-white/80 rounded-2xl p-3.5 border border-[#DCE6F7]">
                        <p class="text-2xl font-extrabold text-[#112255]">{{ $stats['tugas'] }}</p>
                        <p class="text-xs font-semibold text-[#5A70A6] mt-0.5">Tugas Aktif</p>
                    </div>
                    <div class="bg-white/80 rounded-2xl p-3.5 border border-[#DCE6F7]">
                        <p class="text-2xl font-extrabold text-emerald-700">{{ $stats['mahasiswa'] + $stats['dosen'] }}</p>
                        <p class="text-xs font-semibold text-[#5A70A6] mt-0.5">Dosen &amp; Mhs</p>
                    </div>
                </div>
            </div>

            <!-- Right Interactive Mobile Showcase -->
            <div class="lg:col-span-5">
                <div class="bg-white rounded-3xl p-4 sm:p-5 border border-[#D4E1F7] shadow-sm">
                    <!-- Switcher Tabs -->
                    <div class="grid grid-cols-3 gap-1.5 bg-[#EFF4FD] p-1.5 rounded-2xl mb-4 text-xs font-bold">
                        <button type="button" onclick="switchDevice('mhs')" id="tab-mhs" class="py-2 px-2 rounded-xl bg-[#112255] text-white transition">
                            App Mahasiswa
                        </button>
                        <button type="button" onclick="switchDevice('dosen')" id="tab-dosen" class="py-2 px-2 rounded-xl text-[#4B6196] hover:text-[#112255] transition">
                            App Dosen
                        </button>
                        <button type="button" onclick="switchDevice('midtrans')" id="tab-midtrans" class="py-2 px-2 rounded-xl text-[#4B6196] hover:text-[#112255] transition">
                            Midtrans UKT
                        </button>
                    </div>

                    <!-- Phone Frame -->
                    <div class="bg-[#EDF4FE] rounded-[28px] p-4 border-4 border-[#112255] device-shadow min-h-[410px] flex flex-col justify-between">
                        <!-- Status bar -->
                        <div class="flex items-center justify-between text-[11px] font-bold text-[#203A82] mb-3 px-1">
                            <span>09:41</span>
                            <span class="px-2 py-0.5 rounded-full bg-white text-[10px] border border-[#CFE0FA]" id="device-badge">Android • Flutter</span>
                        </div>

                        <!-- View: Mahasiswa -->
                        <div id="view-mhs" class="flex-1 flex flex-col justify-between space-y-3">
                            <div>
                                <div class="flex items-center justify-between mb-3">
                                    <div>
                                        <p class="text-sm font-extrabold text-[#203A82]">Halo, Siti Amelia</p>
                                        <p class="text-[11px] text-[#5A70A6]">NIM 2204100102 • Sistem Informasi</p>
                                    </div>
                                    <div class="w-8 h-8 rounded-full bg-white flex items-center justify-center border border-[#CFE0FA] text-xs">🔔</div>
                                </div>

                                <div class="grid grid-cols-4 gap-1.5 mb-3 text-center">
                                    <div class="bg-white rounded-xl py-2 px-1 border border-[#DCE6F7]">
                                        <p class="text-sm">📘</p>
                                        <p class="text-[10px] font-bold text-[#203A82] mt-0.5">Materi</p>
                                    </div>
                                    <div class="bg-white rounded-xl py-2 px-1 border border-[#DCE6F7]">
                                        <p class="text-sm">📝</p>
                                        <p class="text-[10px] font-bold text-[#203A82] mt-0.5">Tugas ({{ $stats['tugas'] }})</p>
                                    </div>
                                    <div class="bg-white rounded-xl py-2 px-1 border border-[#DCE6F7]">
                                        <p class="text-sm">✅</p>
                                        <p class="text-[10px] font-bold text-[#203A82] mt-0.5">Absensi</p>
                                    </div>
                                    <div class="bg-[#FFF4E5] rounded-xl py-2 px-1 border border-orange-200">
                                        <p class="text-sm">💳</p>
                                        <p class="text-[10px] font-bold text-orange-800 mt-0.5">Bayar UKT</p>
                                    </div>
                                </div>

                                <div class="bg-[#4F8CFF] text-white rounded-2xl p-3.5 mb-3">
                                    <p class="text-xs font-bold">Pembayaran UKT &amp; Tagihan (Midtrans)</p>
                                    <p class="text-[11px] text-blue-100 mt-0.5">QRIS, Virtual Account Bank &amp; E-Wallet otomatis lunas</p>
                                </div>

                                <div class="space-y-2">
                                    @forelse($mataKuliahs->take(2) as $mk)
                                        <div class="bg-white/90 rounded-xl p-2.5 border border-[#DCE6F7] flex items-center gap-2.5">
                                            <div class="w-8 h-8 rounded-lg bg-[#4F8CFF] text-white flex items-center justify-center text-xs font-bold shrink-0">{{ $mk->sks }}</div>
                                            <div class="min-w-0">
                                                <p class="text-xs font-bold text-[#203A82] truncate">{{ $mk->nama_mata_kuliah }}</p>
                                                <p class="text-[10.5px] text-[#5A70A6] truncate">{{ $mk->hari }}, {{ $mk->jam }} • {{ $mk->ruangan }}</p>
                                            </div>
                                        </div>
                                    @empty
                                        <div class="bg-white/90 rounded-xl p-3 text-xs text-[#5A70A6]">Jadwal perkuliahan tersinkron dari MySQL.</div>
                                    @endforelse
                                </div>
                            </div>

                            <div class="bg-white rounded-2xl px-3 py-2 flex justify-around text-[10px] font-bold text-[#5A70A6] border border-[#DCE6F7]">
                                <span class="text-[#2563EB]">Beranda</span>
                                <span>Jadwal</span>
                                <span>Tugas</span>
                                <span>Nilai</span>
                                <span>Profil</span>
                            </div>
                        </div>

                        <!-- View: Dosen -->
                        <div id="view-dosen" class="hidden flex-1 flex flex-col justify-between space-y-3">
                            <div>
                                <div class="flex items-center justify-between mb-3">
                                    <div>
                                        <p class="text-sm font-extrabold text-[#203A82]">Halo, Dr. Andi Saputra</p>
                                        <p class="text-[11px] text-[#5A70A6]">Portal Dosen • MySQL &amp; FCM Aktif</p>
                                    </div>
                                    <div class="w-8 h-8 rounded-full bg-white flex items-center justify-center border border-[#CFE0FA] text-xs">🔔</div>
                                </div>

                                <div class="grid grid-cols-2 gap-2 mb-3">
                                    <div class="bg-[#4F8CFF] text-white rounded-2xl p-3 text-center">
                                        <p class="text-xl font-extrabold">{{ $stats['matkul'] }}</p>
                                        <p class="text-[11px] text-blue-100">Kelas Saya</p>
                                    </div>
                                    <div class="bg-[#4F8CFF] text-white rounded-2xl p-3 text-center">
                                        <p class="text-xl font-extrabold">{{ $stats['mahasiswa'] }}</p>
                                        <p class="text-[11px] text-blue-100">Mahasiswa</p>
                                    </div>
                                    <div class="bg-[#4F8CFF] text-white rounded-2xl p-3 text-center">
                                        <p class="text-xl font-extrabold">{{ $stats['tugas'] }}</p>
                                        <p class="text-[11px] text-blue-100">Tugas Aktif</p>
                                    </div>
                                    <div class="bg-[#4F8CFF] text-white rounded-2xl p-3 text-center">
                                        <p class="text-xl font-extrabold">{{ $pengumumans->count() }}</p>
                                        <p class="text-[11px] text-blue-100">Pengumuman</p>
                                    </div>
                                </div>

                                <div class="bg-white rounded-xl p-3 border border-[#DCE6F7]">
                                    <p class="text-xs font-bold text-[#203A82]">Aksi Cepat Dosen</p>
                                    <p class="text-[11px] text-[#5A70A6] mt-1">Tambah materi, buka sesi absensi, beri nilai tugas → otomatis kirim push notification ke HP mahasiswa.</p>
                                </div>
                            </div>

                            <div class="bg-white rounded-2xl px-3 py-2 flex justify-around text-[10px] font-bold text-[#5A70A6] border border-[#DCE6F7]">
                                <span class="text-[#2563EB]">Beranda</span>
                                <span>Kelas</span>
                                <span>Tugas</span>
                                <span>Nilai</span>
                                <span>Profil</span>
                            </div>
                        </div>

                        <!-- View: Midtrans -->
                        <div id="view-midtrans" class="hidden flex-1 flex flex-col justify-between space-y-3">
                            <div>
                                <div class="bg-[#112255] text-white rounded-2xl p-4 mb-3">
                                    <div class="flex items-center justify-between text-[10px] text-blue-200 mb-2">
                                        <span>MIDTRANS SNAP SANDBOX</span>
                                        <span class="px-2 py-0.5 rounded-full bg-emerald-500/20 text-emerald-300 font-bold">Auto Webhook</span>
                                    </div>
                                    <p class="text-xs text-blue-200">UKT Semester 5 (2026/2027)</p>
                                    <p class="text-2xl font-extrabold mt-0.5">Rp 3.500.000</p>
                                </div>

                                <div class="space-y-2 text-xs">
                                    <div class="bg-white rounded-xl p-3 border border-[#DCE6F7] flex items-center justify-between">
                                        <span class="font-bold text-[#203A82]">QRIS / GoPay / ShopeePay</span>
                                        <span class="text-[11px] text-emerald-600 font-bold">Instan</span>
                                    </div>
                                    <div class="bg-white rounded-xl p-3 border border-[#DCE6F7] flex items-center justify-between">
                                        <span class="font-bold text-[#203A82]">Virtual Account BCA / BNI / BRI</span>
                                        <span class="text-[11px] text-blue-600 font-bold">Otomatis</span>
                                    </div>
                                    <div class="bg-emerald-50 rounded-xl p-3 border border-emerald-200 text-[11px] text-emerald-800 font-medium">
                                        Setelah bayar, webhook <span class="font-mono-code font-bold">/api/midtrans/webhook</span> otomatis menandai tagihan <strong>LUNAS</strong> &amp; mengirim notifikasi FCM.
                                    </div>
                                </div>
                            </div>

                            <div class="text-center text-[11px] font-bold text-[#2563EB] bg-white rounded-xl py-2.5 border border-[#DCE6F7]">
                                Sinkron ke Admin Dashboard (/admin/pembayaran)
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Bento Grid: 3 Sistem Terintegrasi -->
<section id="ekosistem" class="max-w-7xl mx-auto px-5 sm:px-8 py-16 lg:py-20">
    <div class="max-w-2xl mb-10">
        <p class="text-xs font-extrabold uppercase tracking-[0.16em] text-[#2563EB] mb-2">Arsitektur Sistem</p>
        <h2 class="text-2xl sm:text-3xl font-extrabold text-[#0F1F4B] tracking-tight">Tiga sistem saling terhubung dalam satu alur kerja nyata.</h2>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-5">
        <!-- Card 1 -->
        <div class="lg:col-span-7 bg-white rounded-3xl p-7 border border-[#DCE6F7] flex flex-col justify-between">
            <div>
                <div class="flex items-center justify-between mb-4">
                    <span class="px-3 py-1 rounded-full bg-[#EDF4FE] text-[#203A82] text-xs font-bold">01 • Mobile Apps (Flutter)</span>
                    <span class="font-mono-code text-[11px] text-[#5A70A6]">Firebase Auth + FCM</span>
                </div>
                <h3 class="text-xl font-extrabold text-[#0F1F4B] mb-2.5">Aplikasi Dosen &amp; Mahasiswa</h3>
                <p class="text-sm text-[#4B6196] leading-relaxed mb-5">
                    Registrasi dan login mendukung <strong>Email/Password</strong> maupun <strong>Google Sign-In</strong>, lalu akun langsung disinkronkan ke MySQL agar role Dosen dan Mahasiswa tetap terpisah aman.
                </p>
            </div>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs">
                <div class="p-3.5 rounded-2xl bg-[#F4F7FD] border border-[#DCE6F7]">
                    <p class="font-bold text-[#112255] mb-1">Portal Dosen</p>
                    <p class="text-[#5A70A6]">Kelola kelas, buka sesi absensi, unggah materi, buat tugas, nilai pengumpulan &amp; kirim pengumuman.</p>
                </div>
                <div class="p-3.5 rounded-2xl bg-[#F4F7FD] border border-[#DCE6F7]">
                    <p class="font-bold text-[#112255] mb-1">Portal Mahasiswa</p>
                    <p class="text-[#5A70A6]">Jadwal kuliah harian, unduh materi, upload tugas (PDF/DOCX), absen hadir, pantau IPK &amp; bayar UKT.</p>
                </div>
            </div>
        </div>

        <!-- Card 2 -->
        <div class="lg:col-span-5 bg-[#112255] text-white rounded-3xl p-7 flex flex-col justify-between">
            <div>
                <div class="flex items-center justify-between mb-4">
                    <span class="px-3 py-1 rounded-full bg-white/10 text-blue-200 text-xs font-bold">02 • Payment Gateway</span>
                    <span class="font-mono-code text-[11px] text-emerald-300">Midtrans Snap</span>
                </div>
                <h3 class="text-xl font-extrabold mb-2.5">Pembayaran UKT &amp; Tagihan Otomatis</h3>
                <p class="text-sm text-blue-100/90 leading-relaxed mb-5">
                    Mahasiswa dapat membayar tagihan UKT, praktikum, maupun sertifikasi langsung dari aplikasi menggunakan QRIS, Virtual Account, atau e-wallet melalui Midtrans Snap.
                </p>
            </div>
            <div class="bg-white/10 border border-white/15 rounded-2xl p-4 text-xs space-y-1.5">
                <div class="flex justify-between">
                    <span class="text-blue-200">Endpoint Checkout</span>
                    <span class="font-mono-code text-white">/api/pembayaran/checkout</span>
                </div>
                <div class="flex justify-between">
                    <span class="text-blue-200">Webhook Verifikasi</span>
                    <span class="font-mono-code text-emerald-300">/api/midtrans/webhook</span>
                </div>
            </div>
        </div>

        <!-- Card 3 -->
        <div class="lg:col-span-5 bg-white rounded-3xl p-7 border border-[#DCE6F7]">
            <div class="flex items-center justify-between mb-4">
                <span class="px-3 py-1 rounded-full bg-[#EDF4FE] text-[#203A82] text-xs font-bold">03 • Database &amp; API</span>
                <span class="font-mono-code text-[11px] text-[#5A70A6]">Laravel 12 + MySQL</span>
            </div>
            <h3 class="text-xl font-extrabold text-[#0F1F4B] mb-2.5">Satu Basis Data Terpusat</h3>
            <p class="text-sm text-[#4B6196] leading-relaxed">
                Seluruh entitas akademik—users, mata kuliah, materi, tugas, pengumpulan, absensi, tagihan, pembayaran, dan notifikasi—tersimpan relasional di MySQL dan diamankan token Laravel Sanctum.
            </p>
        </div>

        <!-- Card 4 -->
        <div class="lg:col-span-7 bg-white rounded-3xl p-7 border border-[#DCE6F7] flex flex-col sm:flex-row items-start sm:items-center justify-between gap-6">
            <div>
                <div class="flex items-center gap-2 mb-3">
                    <span class="px-3 py-1 rounded-full bg-emerald-50 text-emerald-700 text-xs font-bold border border-emerald-200">Web Admin Dashboard</span>
                </div>
                <h3 class="text-xl font-extrabold text-[#0F1F4B] mb-2">Kontrol Penuh dari Browser</h3>
                <p class="text-sm text-[#4B6196] leading-relaxed max-w-xl">
                    Pantau statistik pengguna, kelola mata kuliah &amp; nilai, terbitkan tagihan UKT massal, verifikasi transaksi Midtrans, hingga kirim broadcast push notification FCM ke semua perangkat.
                </p>
            </div>
            <a href="{{ route('admin.login') }}" class="shrink-0 px-5 py-3 rounded-xl bg-[#2563EB] hover:bg-[#1D4ED8] text-white font-bold text-sm transition">
                Buka /admin →
            </a>
        </div>
    </div>
</section>

<!-- Live Data Catalog from MySQL -->
<section id="katalog" class="bg-white border-y border-[#DCE6F7] py-16">
    <div class="max-w-7xl mx-auto px-5 sm:px-8">
        <div class="flex flex-wrap items-end justify-between gap-4 mb-8">
            <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.16em] text-[#2563EB] mb-2">Data Live dari MySQL</p>
                <h2 class="text-2xl sm:text-3xl font-extrabold text-[#0F1F4B] tracking-tight">Mata Kuliah &amp; Pengumuman Aktif</h2>
            </div>
            <input type="text" id="courseSearch" oninput="filterCourses()" placeholder="Cari kode atau mata kuliah..."
                   class="w-full sm:w-72 px-4 py-2.5 rounded-xl bg-[#F4F7FD] border border-[#C9D8F2] text-sm focus:outline-none focus:border-[#2563EB]">
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-12 gap-8">
            <!-- Courses List -->
            <div class="lg:col-span-8">
                <div id="courseGrid" class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                    @forelse($mataKuliahs as $mk)
                        <div class="course-card p-5 rounded-2xl bg-[#F4F7FD] border border-[#DCE6F7] hover:border-[#4F8CFF] transition"
                             data-search="{{ strtolower($mk->kode_mata_kuliah . ' ' . $mk->nama_mata_kuliah . ' ' . ($mk->dosen->name ?? '')) }}">
                            <div class="flex items-center justify-between gap-2 mb-2.5">
                                <span class="font-mono-code text-xs font-bold px-2.5 py-1 rounded-lg bg-white text-[#203A82] border border-[#DCE6F7]">
                                    {{ $mk->kode_mata_kuliah }}
                                </span>
                                <span class="text-xs font-bold text-[#2563EB]">{{ $mk->sks }} SKS • Sem {{ $mk->semester }}</span>
                            </div>
                            <h3 class="font-extrabold text-base text-[#0F1F4B] mb-1">{{ $mk->nama_mata_kuliah }}</h3>
                            <p class="text-xs text-[#4B6196] line-clamp-2 mb-3">{{ $mk->deskripsi ?: 'Mata kuliah program studi Sistem Informasi.' }}</p>
                            <div class="pt-3 border-t border-[#DCE6F7] flex items-center justify-between text-xs text-[#5A70A6]">
                                <span class="font-semibold text-[#203A82]">{{ $mk->dosen->name ?? 'Dosen Pengampu' }}</span>
                                <span>{{ $mk->hari }}, {{ $mk->jam }}</span>
                            </div>
                        </div>
                    @empty
                        <div class="sm:col-span-2 p-6 rounded-2xl bg-[#F4F7FD] border border-[#DCE6F7] text-sm text-[#5A70A6]">
                            Belum ada data mata kuliah di database.
                        </div>
                    @endforelse
                </div>
            </div>

            <!-- Announcements -->
            <div class="lg:col-span-4">
                <div class="p-6 rounded-2xl bg-[#F4F7FD] border border-[#DCE6F7] h-full">
                    <h3 class="font-extrabold text-base text-[#0F1F4B] mb-4">Pengumuman Terbaru</h3>
                    <div class="space-y-3.5">
                        @forelse($pengumumans as $p)
                            <div class="p-4 rounded-xl bg-white border border-[#DCE6F7]">
                                <div class="flex items-center justify-between gap-2 mb-1.5">
                                    <span class="text-[10.5px] font-bold uppercase px-2 py-0.5 rounded-md bg-[#EDF4FE] text-[#203A82]">
                                        {{ $p->kategori }}
                                    </span>
                                    <span class="text-[11px] text-[#7B8EC0]">{{ $p->created_at?->format('d M Y') }}</span>
                                </div>
                                <p class="font-bold text-sm text-[#0F1F4B] mb-1">{{ $p->judul }}</p>
                                <p class="text-xs text-[#4B6196] leading-relaxed">{{ \Illuminate\Support\Str::limit($p->isi, 110) }}</p>
                            </div>
                        @empty
                            <p class="text-xs text-[#5A70A6]">Belum ada pengumuman terbaru.</p>
                        @endforelse
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Demo Access & Testing Guide -->
<section id="uji-coba" class="max-w-7xl mx-auto px-5 sm:px-8 py-16">
    <div class="bg-[#0F1F4B] text-white rounded-3xl p-7 sm:p-10">
        <div class="flex flex-wrap items-center justify-between gap-4 mb-8">
            <div>
                <p class="text-xs font-bold uppercase tracking-[0.16em] text-blue-300 mb-2">Akses Uji Coba</p>
                <h2 class="text-2xl sm:text-3xl font-extrabold tracking-tight">Kredensial Demo untuk Pengujian 3 Sistem</h2>
            </div>
            <a href="{{ route('admin.login') }}" class="px-5 py-3 rounded-xl bg-[#4F8CFF] hover:bg-[#3B7DF8] text-white font-bold text-sm transition">
                Login Web Admin →
            </a>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-5">
            <div class="bg-white/8 border border-white/15 rounded-2xl p-5">
                <span class="text-xs font-bold text-purple-300 uppercase">Web Admin Dashboard</span>
                <p class="text-sm font-bold mt-1 mb-3">Administrator Akademik</p>
                <div class="space-y-2 text-xs font-mono-code bg-black/25 p-3 rounded-xl mb-3">
                    <p>Email: <span class="text-white">admin@edunova.ac.id</span></p>
                    <p>Pass : <span class="text-white">password123</span></p>
                </div>
                <button type="button" onclick="copyText('admin@edunova.ac.id', this)" class="text-xs font-bold text-blue-300 hover:text-white transition">Salin Email Admin</button>
            </div>

            <div class="bg-white/8 border border-white/15 rounded-2xl p-5">
                <span class="text-xs font-bold text-blue-300 uppercase">APK Aplikasi Dosen</span>
                <p class="text-sm font-bold mt-1 mb-3">Dr. Andi Saputra</p>
                <div class="space-y-2 text-xs font-mono-code bg-black/25 p-3 rounded-xl mb-3">
                    <p>Email: <span class="text-white">andi.saputra@edunova.ac.id</span></p>
                    <p>Pass : <span class="text-white">password123</span></p>
                </div>
                <button type="button" onclick="copyText('andi.saputra@edunova.ac.id', this)" class="text-xs font-bold text-blue-300 hover:text-white transition">Salin Email Dosen</button>
            </div>

            <div class="bg-white/8 border border-white/15 rounded-2xl p-5">
                <span class="text-xs font-bold text-emerald-300 uppercase">APK Aplikasi Mahasiswa</span>
                <p class="text-sm font-bold mt-1 mb-3">Siti Amelia</p>
                <div class="space-y-2 text-xs font-mono-code bg-black/25 p-3 rounded-xl mb-3">
                    <p>Email: <span class="text-white">siti.amelia@edunova.ac.id</span></p>
                    <p>Pass : <span class="text-white">password123</span></p>
                </div>
                <button type="button" onclick="copyText('siti.amelia@edunova.ac.id', this)" class="text-xs font-bold text-blue-300 hover:text-white transition">Salin Email Mahasiswa</button>
            </div>
        </div>
    </div>
</section>

<!-- Footer -->
<footer class="border-t border-[#DCE6F7] bg-white py-8">
    <div class="max-w-7xl mx-auto px-5 sm:px-8 flex flex-wrap items-center justify-between gap-4 text-xs text-[#5A70A6]">
        <div class="flex items-center gap-2.5">
            <img src="{{ asset('images/logo.png') }}" alt="Edunova" class="w-6 h-6 object-contain">
            <span class="font-crest font-bold text-[#112255] tracking-wider">EDUNOVA ACADEMY</span>
            <span>• Portal Kuliah Laravel, MySQL, Firebase &amp; Midtrans</span>
        </div>
        <div class="flex items-center gap-5 font-semibold">
            <a href="{{ route('admin.login') }}" class="hover:text-[#112255]">Admin Login</a>
            <a href="{{ url('/up') }}" class="hover:text-[#112255]">Health Check</a>
        </div>
    </div>
</footer>

<script>
function switchDevice(tab) {
    const tabs = ['mhs', 'dosen', 'midtrans'];
    tabs.forEach(t => {
        const btn = document.getElementById('tab-' + t);
        const view = document.getElementById('view-' + t);
        if (t === tab) {
            btn.className = 'py-2 px-2 rounded-xl bg-[#112255] text-white transition';
            view.classList.remove('hidden');
        } else {
            btn.className = 'py-2 px-2 rounded-xl text-[#4B6196] hover:text-[#112255] transition';
            view.classList.add('hidden');
        }
    });
    const badge = document.getElementById('device-badge');
    badge.textContent = tab === 'midtrans' ? 'Midtrans Snap' : 'Android • Flutter';
}

function filterCourses() {
    const q = (document.getElementById('courseSearch').value || '').toLowerCase().trim();
    document.querySelectorAll('.course-card').forEach(card => {
        const hay = card.getAttribute('data-search') || '';
        card.style.display = hay.includes(q) ? '' : 'none';
    });
}

function copyText(text, btn) {
    navigator.clipboard.writeText(text).then(() => {
        const original = btn.textContent;
        btn.textContent = '✓ Tersalin!';
        setTimeout(() => btn.textContent = original, 1600);
    });
}
</script>
</body>
</html>
