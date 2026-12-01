class TrainingClassModel {
  final String id;
  final String pelatihanId;
  final String jadwalId;
  final String title;
  final String code;
  final String category;
  final String instructor;
  final String room;
  final String startDate;
  final String endDate;
  final int totalSessions;
  final int completedSessions;
  final double progress; // 0.0 to 1.0
  final String status; // 'berlangsung', 'akan_datang', 'selesai'
  final String description;
  final List<ClassMaterial> materials;

  /// Titik presensi lokasi pelatihan (opsional; null → pakai default BLK).
  final double? latitude;
  final double? longitude;
  final int? radiusMeter;

  /// Jam pelatihan dari jadwal (HH:mm); kosong bila tidak tersedia.
  final String scheduleStart;
  final String scheduleEnd;

  TrainingClassModel({
    required this.id,
    required this.pelatihanId,
    this.jadwalId = '',
    required this.title,
    required this.code,
    required this.category,
    required this.instructor,
    required this.room,
    required this.startDate,
    required this.endDate,
    required this.totalSessions,
    required this.completedSessions,
    required this.progress,
    required this.status,
    required this.description,
    this.materials = const [],
    this.latitude,
    this.longitude,
    this.radiusMeter,
    this.scheduleStart = '',
    this.scheduleEnd = '',
  });

  static String _hm(dynamic v) {
    final s = v?.toString() ?? '';
    return s.length >= 5 ? s.substring(0, 5) : '';
  }

  /// Tanggal ISO dari API (`2026-09-30T00:00:00.000000Z`) dipotong menjadi `2026-09-30`.
  static String _tanggal(dynamic v) {
    final text = v.toString();
    return RegExp(r'^\d{4}-\d{2}-\d{2}T').hasMatch(text) ? text.substring(0, 10) : text;
  }

  static double? _num(dynamic v) =>
      v == null ? null : (v is num ? v.toDouble() : double.tryParse(v.toString()));

  /// Status kelas untuk tampilan mobile: `berlangsung`, `akan_datang`, atau `selesai`.
  ///
  /// Backend menyimpan status pendaftaran (`terdaftar`, `aktif`, `lulus`, `tidak lulus`),
  /// sedangkan jalannya kelas ada di status jadwal (`tersedia`, `berlangsung`, `selesai`).
  /// Kelulusan didahulukan, lalu status jadwal, lalu status pendaftaran.
  static String statusTampilan(dynamic statusKelas, dynamic statusJadwal) {
    final kelas = (statusKelas ?? '').toString().trim().toLowerCase();
    final jadwal = (statusJadwal ?? '').toString().trim().toLowerCase();

    if (const {'lulus', 'tidak lulus', 'tidak_lulus', 'selesai'}.contains(kelas)) {
      return 'selesai';
    }
    switch (jadwal) {
      case 'selesai':
        return 'selesai';
      case 'berlangsung':
        return 'berlangsung';
      case 'tersedia':
        return 'akan_datang';
    }
    switch (kelas) {
      case 'berlangsung':
      case 'akan_datang':
        return kelas;
      case 'terdaftar':
        return 'akan_datang';
      default:
        return 'berlangsung';
    }
  }

  factory TrainingClassModel.fromMap(Map<String, dynamic> map) {
    final rawMaterials = map['materi'] ?? map['materials'] ?? [];
    final List<ClassMaterial> materialList = (rawMaterials is List)
        ? rawMaterials.map((m) => ClassMaterial.fromMap(m as Map<String, dynamic>)).toList()
        : [];

    final completed = (map['sesi_selesai'] ?? map['completed_sessions'] ?? 0) as num;
    final total = (map['total_sesi'] ?? map['total_sessions'] ?? 16) as num;
    final calcProgress = total > 0 ? (completed / total).toDouble().clamp(0.0, 1.0) : 0.0;

    final jadwal = map['jadwal'] as Map<String, dynamic>?;
    final pelatihan = jadwal?['pelatihan'] as Map<String, dynamic>?;
    final instruktur = jadwal?['instruktur'] as Map<String, dynamic>?;
    final instrukturUser = instruktur?['user'] as Map<String, dynamic>?;
    final ruangan = (jadwal?['ruangan_workshop'] ?? jadwal?['ruanganWorkshop'] ?? jadwal?['ruangan']) as Map<String, dynamic>?;

    return TrainingClassModel(
      id: (map['id_kelas'] ?? map['id'] ?? map['_id'] ?? '').toString(),
      pelatihanId: (map['pelatihan_id'] ?? jadwal?['id_pelatihan'] ?? '').toString(),
      jadwalId: (map['id_jadwal'] ?? jadwal?['id_jadwal'] ?? '').toString(),
      title: (pelatihan?['nama_pelatihan'] ?? map['nama_kelas'] ?? map['nama'] ?? map['title'] ?? 'Kelas Pelatihan').toString(),
      code: (map['kode_kelas'] ?? 'BLK-${jadwal?['id_jadwal'] ?? '2026'}').toString(),
      category: (pelatihan?['kategori'] ?? map['kategori'] ?? map['kejuruan'] ?? 'Pelatihan Kejuruan').toString(),
      instructor: (instrukturUser?['name'] ?? instruktur?['nama'] ?? map['instruktur'] ?? map['pengajar'] ?? 'Instruktur BLK').toString(),
      room: (ruangan?['nama_ruangan'] ?? map['ruangan'] ?? map['room'] ?? 'Workshop BLK').toString(),
      startDate: _tanggal(jadwal?['tanggal_mulai'] ?? map['tanggal_mulai'] ?? map['start_date'] ?? '01 September 2026'),
      endDate: _tanggal(jadwal?['tanggal_selesai'] ?? map['tanggal_selesai'] ?? map['end_date'] ?? '30 Oktober 2026'),
      totalSessions: total.toInt(),
      completedSessions: completed.toInt(),
      progress: (map['progress'] != null) ? (map['progress'] as num).toDouble() : calcProgress,
      status: statusTampilan(map['status'], jadwal?['status']),
      description: (pelatihan?['deskripsi_pelatihan'] ?? map['deskripsi'] ?? map['description'] ?? 'Pelatihan berbasis kompetensi industri berstandar SKKNI & BNSP.').toString(),
      materials: materialList,
      // Titik presensi BLK dari config backend, dikirim API jadwal sebagai lokasi_latitude, lokasi_longitude, radius_meter
      latitude: _num(jadwal?['lokasi_latitude'] ?? map['lokasi_latitude']),
      longitude: _num(jadwal?['lokasi_longitude'] ?? map['lokasi_longitude']),
      radiusMeter: _num(jadwal?['radius_meter'] ?? map['radius_meter'])?.round(),
      scheduleStart: _hm(jadwal?['jam_mulai'] ?? map['jam_mulai']),
      scheduleEnd: _hm(jadwal?['jam_selesai'] ?? map['jam_selesai']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pelatihan_id': pelatihanId,
      'id_jadwal': jadwalId,
      'nama_kelas': title,
      'kode_kelas': code,
      'kategori': category,
      'instruktur': instructor,
      'ruangan': room,
      'tanggal_mulai': startDate,
      'tanggal_selesai': endDate,
      'total_sesi': totalSessions,
      'sesi_selesai': completedSessions,
      'progress': progress,
      'status': status,
      'deskripsi': description,
    };
  }
}

class ClassMaterial {
  final String id;
  final String title;
  final String type; // 'pdf', 'video', 'slide', 'assignment'
  final String duration;
  final String fileUrl;
  final bool isCompleted;

  ClassMaterial({
    required this.id,
    required this.title,
    required this.type,
    required this.duration,
    required this.fileUrl,
    required this.isCompleted,
  });

  factory ClassMaterial.fromMap(Map<String, dynamic> map) {
    return ClassMaterial(
      id: (map['id'] ?? map['_id'] ?? '').toString(),
      title: (map['judul'] ?? map['title'] ?? 'Materi Pembelajaran').toString(),
      type: (map['tipe'] ?? map['type'] ?? 'pdf').toString(),
      duration: (map['durasi'] ?? map['duration'] ?? '45 Menit').toString(),
      fileUrl: (map['file_url'] ?? map['url'] ?? '').toString(),
      isCompleted: map['is_completed'] ?? false,
    );
  }
}
