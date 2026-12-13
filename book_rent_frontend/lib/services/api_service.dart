import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/book.dart';
import '../models/peminjaman.dart';

class ApiService {
  // 10.0.2.2 menunjuk ke komputer host dari Android Emulator.
static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<dynamic> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Accept': 'application/json'},
    );

    return _handleResponse(response);
  }

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Accept': 'application/json'},
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await get('current-user');

    return Map<String, dynamic>.from(response['data']);
  }

  static Future<int> getCurrentUserId() async {
    final user = await getCurrentUser();

    final userId = int.tryParse(user['id'].toString());

    if (userId == null) {
      throw Exception('ID pengguna tidak ditemukan.');
    }

    return userId;
  }

  static Future<List<Category>> getCategories() async {
    final response = await get('categories');

    final List data = response['data'];

    return data.map((item) {
      return Category.fromJson(item);
    }).toList();
  }

  static Future<List<Book>> getBooks({int? categoryId, String? search}) async {
    final queryParameters = <String, String>{};

    if (categoryId != null) {
      queryParameters['category_id'] = categoryId.toString();
    }

    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    final uri = Uri.parse('$baseUrl/books').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    final result = _handleResponse(response);
    final List data = result['data'];

    return data.map((item) {
      return Book.fromJson(item);
    }).toList();
  }

  static Future<Book> getBook(int id) async {
    final response = await get('books/$id');

    return Book.fromJson(response['data']);
  }

  static Future<List<Peminjaman>> getBorrowings({required int userId}) async {
    final uri = Uri.parse('$baseUrl/peminjaman')
        .replace(queryParameters: {'user_id': userId.toString()});

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    final result = _handleResponse(response);
    final List data = result['data'];

    return data.map((item) {
      return Peminjaman.fromJson(item);
    }).toList();
  }

  static Future<Peminjaman> createBorrowing({
    required int userId,
    required int bookId,
    required String tanggalPinjam,
    required String tanggalJatuhTempo,
  }) async {
    final response = await post('peminjaman', {
      'user_id': userId,
      'book_id': bookId,
      'tanggal_pinjam': tanggalPinjam,
      'tanggal_jatuh_tempo': tanggalJatuhTempo,
    });

    return Peminjaman.fromJson(response['data']);
  }

  static Future<Peminjaman> returnBook({
    required int borrowingId,
    required int userId,
  }) async {
    final response = await put('peminjaman/$borrowingId/pengembalian', {
      'user_id': userId,
    });

    return Peminjaman.fromJson(response['data']);
  }

  static dynamic _handleResponse(http.Response response) {
    dynamic data;

    try {
      data = response.body.isNotEmpty ? jsonDecode(response.body) : {};
    } catch (_) {
      throw Exception('Respons server tidak valid.');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data is Map
          ? data['message'] ?? 'Terjadi kesalahan pada server'
          : 'Terjadi kesalahan pada server',
    );
  }
}
