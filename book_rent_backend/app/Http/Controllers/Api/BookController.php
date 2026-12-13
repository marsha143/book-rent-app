<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Book;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class BookController extends Controller
{
    private function formatBook($book)
    {
        if ($book->gambar) {
            $book->gambar = asset('storage/' . $book->gambar);
        }

        return $book;
    }

    private function rules()
    {
        return [
            'category_id' => 'required|exists:categories,id',
            'judul' => 'required|string|max:200',
            'penulis' => 'required|string|max:150',
            'penerbit' => 'nullable|string|max:150',
            'tahun_terbit' => 'nullable|integer|min:1000|max:9999',
            'stok' => 'required|integer|min:0',
            'gambar' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ];
    }

    public function index(Request $request)
    {
        $query = Book::with('category');

        // Filter berdasarkan kategori
        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        // Pencarian berdasarkan judul atau penulis
        if ($request->filled('search')) {
            $search = $request->search;

            $query->where(function ($q) use ($search) {
                $q->where('judul', 'like', "%{$search}%")
                    ->orWhere('penulis', 'like', "%{$search}%");
            });
        }

        $books = $query->latest()->get();

        $books->transform(function ($book) {
            return $this->formatBook($book);
        });

        return response()->json([
            'success' => true,
            'message' => 'Data buku berhasil diambil',
            'data' => $books
        ], 200);
    }

    public function store(Request $request)
    {
        $validated = $request->validate($this->rules());
        unset($validated['gambar']);

        if ($request->hasFile('gambar')) {
            $validated['gambar'] = $request->file('gambar')->store('books', 'public');
        }

        $book = Book::create($validated);
        $book->load('category');

        return response()->json([
            'success' => true,
            'message' => 'Buku berhasil ditambahkan',
            'data' => $this->formatBook($book)
        ], 201);
    }

    public function show($id)
    {
        $book = Book::with('category')->findOrFail($id);

        return response()->json([
            'success' => true,
            'message' => 'Detail buku berhasil diambil',
            'data' => $this->formatBook($book)
        ], 200);
    }

    public function update(Request $request, $id)
    {
        $book = Book::findOrFail($id);

        $validated = $request->validate($this->rules());
        unset($validated['gambar']);

        $gambarLama = $book->gambar;

        if ($request->hasFile('gambar')) {
            $validated['gambar'] = $request->file('gambar')->store('books', 'public');
        }

        $book->update($validated);

        if ($request->hasFile('gambar') && $gambarLama) {
            Storage::disk('public')->delete($gambarLama);
        }

        $book->load('category');

        return response()->json([
            'success' => true,
            'message' => 'Buku berhasil diperbarui',
            'data' => $this->formatBook($book)
        ], 200);
    }

    public function destroy($id)
    {
        $book = Book::findOrFail($id);

        // Cek riwayat peminjaman
        if ($book->peminjaman()->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'Buku tidak bisa dihapus karena memiliki riwayat peminjaman.'
            ], 422);
        }

        $gambar = $book->gambar;

        $book->delete();

        if ($gambar) {
            Storage::disk('public')->delete($gambar);
        }

        return response()->json([
            'success' => true,
            'message' => 'Buku berhasil dihapus'
        ], 200);
    }
}