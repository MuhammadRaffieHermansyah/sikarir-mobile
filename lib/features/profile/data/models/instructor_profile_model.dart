import 'package:sikarir/core/storage/utils/file_url.dart';

/// Profil instruktur dari `GET/POST /instruktur/me`.
class InstructorProfile {
  final String id;
  final String name;
  final String email;
  final String phone;

  /// Bidang keahlian 1–3 yang diatur admin BLK di web, urut dari bidang utama.
  final List<String> expertiseFields;
  final String? photo;

  const InstructorProfile({
    this.id = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.expertiseFields = const [],
    this.photo,
  });

  String? get photoUrl => FileUrl.resolve(photo);

  factory InstructorProfile.fromMap(Map<String, dynamic> map) {
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    final user = data['user'] is Map ? data['user'] as Map : const {};
    String s(dynamic v) => v == null ? '' : v.toString();
    final bidang = data['bidang_keahlian'];

    return InstructorProfile(
      id: s(data['id_instruktur'] ?? data['id']),
      name: s(data['nama'] ?? data['name'] ?? user['name']),
      email: s(data['email'] ?? user['email']),
      phone: s(data['nomor_wa']),
      expertiseFields: bidang is List
          ? bidang
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
      photo: data['foto'] == null || data['foto'].toString().isEmpty
          ? null
          : data['foto'].toString(),
    );
  }
}
