<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;

use App\Models\User;
use App\Models\Book;

use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\BookController;
use App\Http\Controllers\Api\PeminjamanController;

// Mengambil pengguna yang tersedia
Route::get('/current-user', function () {
    $user = User::first();

    if (!$user) {
        return response()->json([
            'success' => false,
            'message' => 'Data pengguna belum tersedia',
        ], 404);
    }

    return response()->json([
        'success' => true,
        'message' => 'Data pengguna berhasil diambil',
        'data' => $user,
    ], 200);
});

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');


Route::get('/categories', [CategoryController::class, 'index']);
Route::post('/categories', [CategoryController::class, 'store']);
Route::get('/categories/{id}', [CategoryController::class, 'show']);
Route::put('/categories/{id}', [CategoryController::class, 'update']);
Route::delete('/categories/{id}', [CategoryController::class, 'destroy']);


Route::get('/books/{id}/cover', function ($id) {
    $book = Book::findOrFail($id);

    if (!$book->gambar) {
        return response('Cover buku belum tersedia.', 404)
            ->header('Access-Control-Allow-Origin', '*');
    }

    $path = $book->gambar;

    if (!Storage::disk('public')->exists($path)) {
        return response('File cover tidak ditemukan.', 404)
            ->header('Access-Control-Allow-Origin', '*');
    }

    $fullPath = Storage::disk('public')->path($path);

    $extension = strtolower(pathinfo($path, PATHINFO_EXTENSION));

    $mimeTypes = [
        'jpg' => 'image/jpeg',
        'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
        'avif' => 'image/avif',
        'gif' => 'image/gif',
    ];

    $mimeType = $mimeTypes[$extension] ?? 'application/octet-stream';

    return response()->file($fullPath, [
        'Content-Type' => $mimeType,
        'Access-Control-Allow-Origin' => '*',
        'Access-Control-Allow-Methods' => 'GET, OPTIONS',
        'Access-Control-Allow-Headers' => '*',
        'Cache-Control' => 'public, max-age=86400',
    ]);
});


Route::get('/books', [BookController::class, 'index']);
Route::post('/books', [BookController::class, 'store']);
Route::get('/books/{id}', [BookController::class, 'show']);
Route::put('/books/{id}', [BookController::class, 'update']);
Route::delete('/books/{id}', [BookController::class, 'destroy']);


Route::get('/peminjaman', [PeminjamanController::class, 'index']);
Route::post('/peminjaman', [PeminjamanController::class, 'store']);
Route::get('/peminjaman/{id}', [PeminjamanController::class, 'show']);

Route::put('/peminjaman/{id}/pengembalian', [
    PeminjamanController::class,
    'returnBook'
]);
