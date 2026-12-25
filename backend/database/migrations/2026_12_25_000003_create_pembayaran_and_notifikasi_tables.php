<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('tagihans', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mahasiswa_id')->constrained('users')->cascadeOnDelete();
            $table->string('kode_tagihan')->unique();
            $table->string('judul');
            $table->text('deskripsi')->nullable();
            $table->string('kategori')->default('ukt');
            $table->unsignedBigInteger('nominal');
            $table->date('jatuh_tempo');
            $table->string('status')->default('belum_bayar');
            $table->timestamps();
        });

        Schema::create('pembayarans', function (Blueprint $table) {
            $table->id();
            $table->foreignId('tagihan_id')->constrained('tagihans')->cascadeOnDelete();
            $table->foreignId('mahasiswa_id')->constrained('users')->cascadeOnDelete();
            $table->string('order_id')->unique();
            $table->unsignedBigInteger('gross_amount');
            $table->string('payment_type')->nullable();
            $table->string('snap_token')->nullable();
            $table->string('redirect_url')->nullable();
            $table->string('transaction_status')->default('pending');
            $table->json('midtrans_response')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->timestamps();
        });

        Schema::create('notifikasis', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained('users')->cascadeOnDelete();
            $table->string('target_role')->default('semua');
            $table->string('judul');
            $table->text('pesan');
            $table->string('tipe')->default('umum');
            $table->string('data_id')->nullable();
            $table->boolean('is_read')->default(false);
            $table->boolean('fcm_sent')->default(false);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notifikasis');
        Schema::dropIfExists('pembayarans');
        Schema::dropIfExists('tagihans');
    }
};
