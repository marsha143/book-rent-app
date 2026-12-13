<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Peminjaman;
use App\Models\Book;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Carbon;

class PeminjamanController extends Controller
{
    public function index(Request $request)
    {
        $validated = $request->validate([
            'user_id' => 'required|exists:users,id',
        ]);

        $peminjaman = Peminjaman::with(['user', 'book.category'])
            ->where('user_id', $validated['user_id'])
            ->latest()
            ->get();

        $peminjaman->each(function ($item) {
            if (
                $item->status !== 'dikembalikan' &&
                Carbon::parse($item->tanggal_jatuh_tempo)
                    ->lt(Carbon::today())
            ) {
                $item->status = 'terlambat';
            }
        });

        return response()->json([
            'success' => true,
            'message' => 'Data peminjaman berhasil diambil',
            'data' => $peminjaman
        ], 200);
    }

    public function show($id)
    {
        $peminjaman = Peminjaman::with(['user', 'book.category'])
            ->findOrFail($id);

        if (
            $peminjaman->status !== 'dikembalikan' &&
            Carbon::parse($peminjaman->tanggal_jatuh_tempo)
                ->lt(Carbon::today())
        ) {
            $peminjaman->status = 'terlambat';
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail peminjaman berhasil diambil',
            'data' => $peminjaman
        ], 200);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'user_id' => 'required|exists:users,id',
            'book_id' => 'required|exists:books,id',
            'tanggal_pinjam' => 'required|date',
            'tanggal_jatuh_tempo' =>
                'required|date|after_or_equal:tanggal_pinjam',
        ]);

        $peminjaman = DB::transaction(function () use ($validated) {

            $book = Book::where('id', $validated['book_id'])
                ->lockForUpdate()
                ->firstOrFail();

            if ($book->stok < 1) {
                return null;
            }

            $book->decrement('stok');

            return Peminjaman::create([
                'user_id' => $validated['user_id'],
                'book_id' => $validated['book_id'],
                'tanggal_pinjam' => $validated['tanggal_pinjam'],
                'tanggal_jatuh_tempo' =>
                    $validated['tanggal_jatuh_tempo'],
                'status' => 'dipinjam',
            ]);
        });

        if (!$peminjaman) {
            return response()->json([
                'success' => false,
                'message' => 'Stok buku sedang habis'
            ], 422);
        }

        return response()->json([
            'success' => true,
            'message' => 'Peminjaman berhasil dibuat',
            'data' => $peminjaman->load(['user', 'book.category'])
        ], 201);
    }

    public function returnBook(Request $request, $id)
    {
        $validated = $request->validate([
            'user_id' => 'required|exists:users,id',
        ]);

        $peminjaman = DB::transaction(function () use (
            $id,
            $validated
        ) {
            $peminjaman = Peminjaman::where('id', $id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($peminjaman->user_id != $validated['user_id']) {
                return 'unauthorized';
            }

            if ($peminjaman->status === 'dikembalikan') {
                return null;
            }

            $book = Book::where('id', $peminjaman->book_id)
                ->lockForUpdate()
                ->firstOrFail();

            $peminjaman->update([
                'tanggal_pengembalian' => Carbon::today(),
                'status' => 'dikembalikan',
            ]);

            $book->increment('stok');

            return $peminjaman;
        });

        if ($peminjaman === 'unauthorized') {
            return response()->json([
                'success' => false,
                'message' => 'Kamu tidak memiliki akses ke transaksi ini.'
            ], 403);
        }

        if (!$peminjaman) {
            return response()->json([
                'success' => false,
                'message' => 'Buku sudah dikembalikan sebelumnya',
            ], 422);
        }

        return response()->json([
            'success' => true,
            'message' => 'Buku berhasil dikembalikan',
            'data' => $peminjaman->load(['user', 'book.category']),
        ], 200);
    }
}
