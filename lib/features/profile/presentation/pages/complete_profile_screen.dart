import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:sikarir/core/constants/app_theme.dart';
import 'package:sikarir/features/auth/presentation/providers/auth_provider.dart';
import 'package:sikarir/features/profile/presentation/providers/peserta_provider.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_data_pribadi_section.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_disabilitas_section.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_intro_banner.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_pas_foto_section.dart';
import 'package:sikarir/features/profile/presentation/widgets/complete_profile/profile_pendidikan_section.dart';

class CompleteProfileScreen extends StatefulWidget {
  final VoidCallback? onCompleted;

  const CompleteProfileScreen({super.key, this.onCompleted});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _namaController;
  late TextEditingController _nomorWaController;
  late TextEditingController _nomorKkController;
  late TextEditingController _tempatLahirController;
  late TextEditingController _alamatController;
  late TextEditingController _jurusanController;
  late TextEditingController _jenisDisabilitasController;

  String _jenisKelamin = 'Laki-laki';
  String _pendidikanTerakhir = 'SMA / SMK / MA';
  String? _statusPendidikan; // 'sudah_lulus' | 'masih_menempuh'
  bool _isDisabilitas = false;
  DateTime? _tanggalLahir;
  File? _pasFotoFile;
  String? _pasFotoUrl; // URL foto yang sudah ada di server
  bool _initialized = false;

  final List<String> _listPendidikan = [
    'SD / Sederajat',
    'SMP / MTs',
    'SMA / SMK / MA',
    'Diploma (D1 - D3)',
    'Sarjana (S1 / D4)',
    'Magister (S2)',
  ];

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _nomorWaController = TextEditingController();
    _nomorKkController = TextEditingController();
    _tempatLahirController = TextEditingController();
    _alamatController = TextEditingController();
    _jurusanController = TextEditingController();
    _jenisDisabilitasController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingData();
    });
  }

  void _loadExistingData() {
    final authUser = context.read<AuthProvider>().user;
    final profile = context.read<PesertaProvider>().profile;

    if (_namaController.text.trim().isEmpty) {
      final existingName = (profile?.nama != null && profile!.nama!.isNotEmpty)
          ? profile.nama!
          : (authUser?.name ?? '');
      if (existingName.isNotEmpty) {
        _namaController.text = existingName;
      }
    }

    if (profile != null && !_initialized) {
      setState(() {
        if (_namaController.text.trim().isEmpty) {
          _namaController.text =
              (profile.nama != null && profile.nama!.isNotEmpty)
              ? profile.nama!
              : (authUser?.name ?? '');
        }
        _nomorWaController.text = profile.nomorWa ?? '';
        _nomorKkController.text = profile.nomorKk ?? '';
        _tempatLahirController.text = profile.tempatLahir ?? '';
        _alamatController.text = profile.alamatLengkap ?? '';
        _jurusanController.text = profile.jurusan ?? '';
        _jenisDisabilitasController.text = profile.jenisDisabilitas ?? '';
        _jenisKelamin = (profile.jenisKelamin.isNotEmpty)
            ? profile.jenisKelamin
            : 'Laki-laki';
        if (profile.pendidikanTerakhir != null &&
            profile.pendidikanTerakhir!.isNotEmpty) {
          if (_listPendidikan.contains(profile.pendidikanTerakhir)) {
            _pendidikanTerakhir = profile.pendidikanTerakhir!;
          }
        }
        if (profile.tanggalLahir != null) {
          _tanggalLahir = DateTime.tryParse(profile.tanggalLahir!);
        }
        _isDisabilitas = profile.isDisabilitas;
        _statusPendidikan = profile.statusPendidikan;
        _pasFotoUrl = profile.pasFotoUrl;
        _initialized = true;
      });
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nomorWaController.dispose();
    _nomorKkController.dispose();
    _tempatLahirController.dispose();
    _alamatController.dispose();
    _jurusanController.dispose();
    _jenisDisabilitasController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final initialDate = _tanggalLahir ?? DateTime(now.year - 20, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 14),
      helpText: 'PILIH TANGGAL LAHIR',
      confirmText: 'PILIH',
      cancelText: 'BATAL',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _tanggalLahir = picked;
      });
    }
  }

  Future<void> _pickPasFoto(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (status.isPermanentlyDenied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'Izin kamera dinonaktifkan. Silakan aktifkan di Pengaturan.',
                ),
                action: SnackBarAction(
                  label: 'Pengaturan',
                  textColor: Colors.white,
                  onPressed: () => openAppSettings(),
                ),
                backgroundColor: AppColors.orange,
              ),
            );
          }
          return;
        } else if (!status.isGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Izin kamera diperlukan untuk mengambil foto.'),
                backgroundColor: AppColors.orange,
              ),
            );
          }
          return;
        }
      }

      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _pasFotoFile = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint('Error pick image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih foto: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _showFotoOptions() {
    showPasFotoSourceSheet(context, onPick: _pickPasFoto);
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_tanggalLahir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih tanggal lahir Anda.'),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    if (_statusPendidikan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih status pendidikan Anda saat ini.'),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    if (_pasFotoFile == null && (_pasFotoUrl == null || _pasFotoUrl!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan unggah pas foto resmi Anda.'),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    final token = context.read<AuthProvider>().user?.token;
    final pesertaProvider = context.read<PesertaProvider>();
    final authProvider = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final String tglFormatted =
        '${_tanggalLahir!.year}-${_tanggalLahir!.month.toString().padLeft(2, '0')}-${_tanggalLahir!.day.toString().padLeft(2, '0')}';

    final updatedName = _namaController.text.trim();

    final data = <String, dynamic>{
      'nama': updatedName,
      'name': updatedName,
      'jenis_kelamin': _jenisKelamin,
      'nomor_wa': _nomorWaController.text.trim(),
      'nomor_kk': _nomorKkController.text.trim(),
      'tempat_lahir': _tempatLahirController.text.trim(),
      'tanggal_lahir': tglFormatted,
      'pendidikan_terakhir': _pendidikanTerakhir,
      'status_pendidikan': _statusPendidikan!,
      'alamat_lengkap': _alamatController.text.trim(),
      'is_disabilitas': _isDisabilitas ? '1' : '0',
      if (_isDisabilitas && _jenisDisabilitasController.text.trim().isNotEmpty)
        'jenis_disabilitas': _jenisDisabilitasController.text.trim(),
      if (_jurusanController.text.trim().isNotEmpty)
        'jurusan': _jurusanController.text.trim(),
    };

    try {
      await pesertaProvider.updateProfile(data, token, _pasFotoFile);
      if (updatedName.isNotEmpty) {
        await authProvider.updateUserName(updatedName);
      }

      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Data diri berhasil disimpan dan diverifikasi!'),
                ),
              ],
            ),
            backgroundColor: AppColors.primaryDark,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        navigator.pop(true);
        if (widget.onCompleted != null) {
          widget.onCompleted!();
        }
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<PesertaProvider>().profile;
    final userName = context.watch<AuthProvider>().user?.name ?? 'Peserta';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Lengkapi Data Diri',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Consumer<PesertaProvider>(
        builder: (context, provider, _) {
          if (!_initialized && provider.profile != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadExistingData();
            });
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileIntroBanner(userName: userName),

                  const SizedBox(height: 16),

                  if (profile?.nomorPeserta != null &&
                      profile!.nomorPeserta.isNotEmpty)
                    ProfileNomorPesertaCard(nomorPeserta: profile.nomorPeserta),

                  ProfileDataPribadiSection(
                    namaController: _namaController,
                    nomorWaController: _nomorWaController,
                    nomorKkController: _nomorKkController,
                    tempatLahirController: _tempatLahirController,
                    alamatController: _alamatController,
                    jenisKelamin: _jenisKelamin,
                    onJenisKelaminChanged: (v) =>
                        setState(() => _jenisKelamin = v),
                    tanggalLahir: _tanggalLahir,
                    onSelectDate: _selectDate,
                  ),

                  const SizedBox(height: 16),

                  ProfilePendidikanSection(
                    listPendidikan: _listPendidikan,
                    pendidikanTerakhir: _pendidikanTerakhir,
                    onPendidikanChanged: (v) =>
                        setState(() => _pendidikanTerakhir = v),
                    statusPendidikan: _statusPendidikan,
                    onStatusChanged: (v) =>
                        setState(() => _statusPendidikan = v),
                    jurusanController: _jurusanController,
                  ),

                  const SizedBox(height: 16),

                  ProfileDisabilitasSection(
                    isDisabilitas: _isDisabilitas,
                    onChanged: (v) => setState(() => _isDisabilitas = v),
                    jenisDisabilitasController: _jenisDisabilitasController,
                  ),

                  const SizedBox(height: 16),

                  ProfilePasFotoSection(
                    pasFotoFile: _pasFotoFile,
                    pasFotoUrl: _pasFotoUrl,
                    onPickFoto: _showFotoOptions,
                  ),

                  const SizedBox(height: 24),

                  // Tombol Simpan
                  ElevatedButton(
                    onPressed: provider.isLoading ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: provider.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Simpan Data Diri',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
