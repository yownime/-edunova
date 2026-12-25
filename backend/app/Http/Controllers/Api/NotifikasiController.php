<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notifikasi;
use Illuminate\Http\Request;

class NotifikasiController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        $items = Notifikasi::where(function ($q) use ($user) {
            $q->where('user_id', $user->id)
                ->orWhere(function ($q2) use ($user) {
                    $q2->whereNull('user_id')
                        ->whereIn('target_role', ['semua', $user->role]);
                });
        })
            ->latest()
            ->limit(50)
            ->get();

        return response()->json([
            'message' => 'Daftar notifikasi',
            'unread_count' => $items->where('is_read', false)->count(),
            'data' => $items,
        ]);
    }

    public function markRead(Request $request, $id)
    {
        $notif = Notifikasi::findOrFail($id);
        $notif->update(['is_read' => true]);

        return response()->json([
            'message' => 'Notifikasi ditandai sudah dibaca',
            'data' => $notif,
        ]);
    }

    public function markAllRead(Request $request)
    {
        $user = $request->user();

        Notifikasi::where('user_id', $user->id)->update(['is_read' => true]);

        return response()->json([
            'message' => 'Semua notifikasi pribadi ditandai sudah dibaca',
        ]);
    }
}
