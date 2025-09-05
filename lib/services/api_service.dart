import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2/api";

  /// Kullanıcı Girişi
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse("$baseUrl/login.php");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "eposta": email,
          "sifre": password,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Bağlantı hatası: $e"};
    }
  }

  /// Kullanıcı Kaydı (yaş ve cinsiyet ile)
  static Future<Map<String, dynamic>> registerWithAgeGender(
    String name,
    String email,
    String password,
    int age,
    String gender,
  ) async {
    final url = Uri.parse("$baseUrl/members/register.php");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
          "age": age,
          "gender": gender,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Bağlantı hatası: $e"};
    }
  }

  /// Kullanıcı bilgilerini getirme
  static Future<Map<String, dynamic>> getUser(int userId) async {
    final url = Uri.parse("$baseUrl/members/detail.php?id=$userId");
    try {
      final response = await http.get(url);
      final jsonResponse = jsonDecode(response.body);

      if (jsonResponse['success'] == true) {
        return jsonResponse['data'] ?? {};
      } else {
        return {};
      }
    } catch (e) {
      return {};
    }
  }

  /// Kullanıcı bilgilerini güncelleme
  static Future<Map<String, dynamic>> updateUser(
      int userId, String ad, String eposta, String kullaniciAdi, int yas) async {
    final url = Uri.parse("$baseUrl/members/update.php");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": userId,
          "ad": ad,
          "eposta": eposta,
          "kullanici_adi": kullaniciAdi,
          "yas": yas,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Bağlantı hatası: $e"};
    }
  }

  /// Kitapları Listeleme
  static Future<List<dynamic>> getBooks() async {
    final url = Uri.parse("$baseUrl/books/read.php");
    try {
      final response = await http.get(url);
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'] == true) {
        return jsonResponse['data'] ?? [];
      } else {
        return [];
      }
    } catch (_) {
      return [];
    }
  }

  /// Kitap detaylarını alma
  static Future<Map<String, dynamic>> getBookDetail(int bookId) async {
    final url = Uri.parse("$baseUrl/books/detail.php?id=$bookId");
    try {
      final response = await http.get(url);
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'] == true) {
        return jsonResponse['data'];
      } else {
        return {};
      }
    } catch (e) {
      return {};
    }
  }

  /// Son okunan sayfayı kaydetme
  static Future<void> saveLastPage(int userId, int bookId, int page) async {
    final url = Uri.parse("$baseUrl/okuma_izleme/save.php");
    try {
      await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "uye_id": userId,
          "eser_id": bookId,
          "bitis_sayfasi": page,
        }),
      );
    } catch (e) {
      print("Sayfa kaydedilemedi: $e");
    }
  }

  /// Son okunan sayfayı getirme
  static Future<int> getLastPage(int userId, int bookId) async {
    final url =
        Uri.parse("$baseUrl/okuma_izleme/get.php?uye_id=$userId&eser_id=$bookId");
    try {
      final response = await http.get(url);
      final data = jsonDecode(response.body);
      return data['bitis_sayfasi'] ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Not ekleme
  static Future<void> addNote(
      int userId, int bookId, int page, String content) async {
    final url = Uri.parse("$baseUrl/notes/add.php");
    try {
      await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "uye_id": userId,
          "eser_id": bookId,
          "sayfa": page,
          "icerik": content,
        }),
      );
    } catch (e) {
      print("Not eklenemedi: $e");
    }
  }

  /// Notları çekme
  static Future<List<Map<String, dynamic>>> getNotes(
      int userId, int bookId, int page) async {
    final url = Uri.parse(
        "$baseUrl/notes/get.php?uye_id=$userId&eser_id=$bookId&sayfa=$page");
    try {
      final response = await http.get(url);
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'] == true) {
        return List<Map<String, dynamic>>.from(jsonResponse['data']);
      } else {
        return [];
      }
    } catch (_) {
      return [];
    }
  }
}
