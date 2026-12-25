<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Midtrans Snap Sandbox - {{ $pembayaran->order_id }}</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="min-h-screen bg-slate-100 flex items-center justify-center p-4">
<div class="w-full max-w-md bg-white rounded-3xl shadow-xl overflow-hidden border border-slate-200">
    <div class="bg-blue-900 text-white p-6">
        <div class="flex items-center justify-between">
            <span class="font-bold text-sm tracking-wide">MIDTRANS SNAP SANDBOX</span>
            <span class="text-xs bg-blue-700 px-2.5 py-1 rounded-full">Edunova Academy</span>
        </div>
        <p class="text-xs text-blue-200 mt-3">Total Tagihan</p>
        <p class="text-3xl font-extrabold mt-0.5">Rp {{ number_format($pembayaran->gross_amount, 0, ',', '.') }}</p>
        <p class="text-xs text-blue-200 mt-1">Order ID: {{ $pembayaran->order_id }}</p>
    </div>

    <div class="p-6">
        @if(session('success'))
            <div class="p-4 rounded-2xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-sm font-semibold mb-4">
                ✅ {{ session('success') }}
            </div>
        @endif
        @if(session('info'))
            <div class="p-4 rounded-2xl bg-amber-50 border border-amber-200 text-amber-800 text-sm font-semibold mb-4">
                ℹ️ {{ session('info') }}
            </div>
        @endif

        <div class="mb-5 text-sm space-y-1">
            <p class="text-slate-500">Mahasiswa: <span class="font-bold text-slate-900">{{ $pembayaran->mahasiswa->name ?? '-' }}</span></p>
            <p class="text-slate-500">Tagihan: <span class="font-bold text-slate-900">{{ $pembayaran->tagihan->judul ?? '-' }}</span></p>
            <p class="text-slate-500">Status saat ini:
                <span class="font-bold {{ in_array($pembayaran->transaction_status, ['settlement','capture']) ? 'text-emerald-600' : 'text-amber-600' }}">
                    {{ strtoupper($pembayaran->transaction_status) }}
                </span>
            </p>
        </div>

        @if(!in_array($pembayaran->transaction_status, ['settlement','capture']))
            <form method="POST" action="{{ route('midtrans.demo.complete', $pembayaran->order_id) }}" class="space-y-3">
                @csrf
                <label class="block text-xs font-bold text-slate-500 uppercase">Pilih Metode Pembayaran</label>
                <select name="payment_type" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
                    <option value="qris">QRIS</option>
                    <option value="bank_transfer_bca">Virtual Account BCA</option>
                    <option value="bank_transfer_bni">Virtual Account BNI</option>
                    <option value="gopay">GoPay</option>
                </select>
                <button type="submit" name="action" value="pay" class="w-full py-3.5 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-sm shadow-lg shadow-emerald-600/20">
                    Bayar Sekarang (Simulasi Sukses)
                </button>
                <button type="submit" name="action" value="cancel" class="w-full py-2.5 rounded-xl bg-slate-100 hover:bg-slate-200 text-slate-700 font-semibold text-xs">
                    Batalkan Pembayaran
                </button>
            </form>
        @else
            <div class="text-center py-4">
                <p class="text-emerald-600 font-bold text-base">Pembayaran Sudah Lunas!</p>
                <p class="text-xs text-slate-500 mt-1">Tutup halaman ini dan tekan "Cek Status" di Aplikasi Mahasiswa.</p>
            </div>
        @endif
    </div>
</div>
</body>
</html>
