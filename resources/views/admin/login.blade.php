<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login Admin - Edunova Academy</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>body { font-family: 'Plus Jakarta Sans', sans-serif; }</style>
</head>
<body class="min-h-screen bg-gradient-to-br from-slate-900 via-blue-950 to-slate-900 flex items-center justify-center p-6">
<div class="w-full max-w-md bg-white rounded-3xl shadow-2xl p-8">
    <div class="flex items-center gap-3 mb-6">
        <div class="w-12 h-12 rounded-2xl bg-blue-600 text-white flex items-center justify-center font-extrabold text-xl">E</div>
        <div>
            <h1 class="text-xl font-extrabold text-slate-900">Edunova Admin</h1>
            <p class="text-xs text-slate-500">Web Dashboard Database MySQL, Firebase & Midtrans</p>
        </div>
    </div>

    @if($errors->any())
        <div class="mb-4 p-3 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-sm">
            {{ $errors->first() }}
        </div>
    @endif

    <form method="POST" action="{{ route('admin.login.post') }}" class="space-y-4">
        @csrf
        <div>
            <label class="block text-xs font-bold text-slate-600 uppercase mb-1.5">Email Admin</label>
            <input type="email" name="email" value="{{ old('email', 'admin@edunova.ac.id') }}" required
                   class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none text-sm">
        </div>
        <div>
            <label class="block text-xs font-bold text-slate-600 uppercase mb-1.5">Password</label>
            <input type="password" name="password" value="password123" required
                   class="w-full px-4 py-3 rounded-xl border border-slate-200 focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none text-sm">
        </div>
        <button type="submit" class="w-full py-3.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white font-bold text-sm transition shadow-lg shadow-blue-600/25">
            Masuk Dashboard Admin
        </button>
    </form>

    <div class="mt-6 p-3.5 rounded-xl bg-slate-50 border border-slate-200 text-xs text-slate-600">
        <span class="font-bold text-slate-800">Akun Default Seeder:</span><br>
        Email: <code>admin@edunova.ac.id</code> • Password: <code>password123</code>
    </div>
</div>
</body>
</html>
