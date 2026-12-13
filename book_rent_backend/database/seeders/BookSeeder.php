<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class BookSeeder extends Seeder
{
    public function run(): void
    {
        $nonfiksi = DB::table('categories')
            ->where('nama_kategori', 'Nonfiksi')
            ->first();

        if (!$nonfiksi) {
            DB::table('categories')->insert([
                'nama_kategori' => 'Nonfiksi',
                'deskripsi' => 'Buku nonfiksi, pengembangan diri, dan pengetahuan.',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }

        $books = [
            [
                'judul' => 'Laut Bercerita',
                'penulis' => 'Leila S. Chudori',
                'penerbit' => 'Kepustakaan Populer Gramedia',
                'tahun_terbit' => 2017,
                'stok' => 10,
                'category' => 'Drama',
                'gambar' => 'laut-bercerita.jpeg',
            ],
            [
                'judul' => 'Harry Potter dan Batu Bertuah',
                'penulis' => 'J.K. Rowling',
                'penerbit' => 'Gramedia Pustaka Utama',
                'tahun_terbit' => null,
                'stok' => 5,
                'category' => 'Fantasi',
                'gambar' => 'harry-potter-dan-batu-bertuah.jpeg',
            ],
            [
                'judul' => 'Holy Mother',
                'penulis' => 'Akiyoshi Rikako',
                'penerbit' => 'Penerbit Haru',
                'tahun_terbit' => 2019,
                'stok' => 5,
                'category' => 'Misteri',
                'gambar' => 'holy-mother.jpeg',
            ],
            [
                'judul' => 'Atomic Habits',
                'penulis' => 'James Clear',
                'penerbit' => 'Gramedia Pustaka Utama',
                'tahun_terbit' => 2018,
                'stok' => 5,
                'category' => 'Nonfiksi',
                'gambar' => 'atomic-habits.jpeg',
            ],
        ];

        foreach ($books as $book) {
            $category = DB::table('categories')
                ->where('nama_kategori', $book['category'])
                ->first();

            if (!$category) {
                throw new \Exception(
                    "Kategori {$book['category']} tidak ditemukan."
                );
            }

            $imagePath = 'books/' . $book['gambar'];

            if (!Storage::disk('public')->exists($imagePath)) {
                $this->command?->warn(
                    "Cover tidak ditemukan: {$imagePath}"
                );

                $imagePath = null;
            } else {
                $this->command?->info(
                    "Cover ditemukan: {$imagePath}"
                );
            }

            $data = [
                'category_id' => $category->id,
                'judul' => $book['judul'],
                'penulis' => $book['penulis'],
                'penerbit' => $book['penerbit'],
                'tahun_terbit' => $book['tahun_terbit'],
                'stok' => $book['stok'],
                'gambar' => $imagePath,
                'updated_at' => now(),
            ];

            $existingBook = DB::table('books')
                ->where('judul', $book['judul'])
                ->first();

            if ($existingBook) {
                DB::table('books')
                    ->where('id', $existingBook->id)
                    ->update($data);
            } else {
                $data['created_at'] = now();

                DB::table('books')->insert($data);
            }

            $this->command?->info(
                "Data buku berhasil diproses: {$book['judul']}"
            );
        }
    }
}
