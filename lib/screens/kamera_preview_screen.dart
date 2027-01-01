import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';

/// Halaman pratinjau kamera langsung (Latihan 4).
class KameraPreviewScreen extends StatefulWidget {
  const KameraPreviewScreen({super.key});

  @override
  State<KameraPreviewScreen> createState() => _KameraPreviewScreenState();
}

class _KameraPreviewScreenState extends State<KameraPreviewScreen> {
  CameraController? _controller;
  bool _sedangInisialisasi = true;
  bool _sedangMengambil = false;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _inisialisasiKamera();
  }

  Future<void> _inisialisasiKamera() async {
    final status = await mintaIzinKamera();
    if (!mounted) return;

    if (status == StatusIzin.ditolak) {
      setState(() {
        _sedangInisialisasi = false;
        _pesanError = 'Izin kamera ditolak. Aktifkan izin untuk menggunakan pratinjau kamera.';
      });
      return;
    }
    if (status == StatusIzin.ditolakPermanen) {
      setState(() {
        _sedangInisialisasi = false;
        _pesanError = 'Izin kamera ditolak permanen. Silakan aktifkan melalui Pengaturan aplikasi.';
      });
      return;
    }

    try {
      final daftarKamera = await availableCameras();
      if (daftarKamera.isEmpty) {
        setState(() {
          _sedangInisialisasi = false;
          _pesanError = 'Tidak ada kamera yang tersedia pada perangkat ini.';
        });
        return;
      }
      final kameraBelakang = daftarKamera.firstWhere(
        (k) => k.lensDirection == CameraLensDirection.back,
        orElse: () => daftarKamera.first,
      );
      final controller = CameraController(
        kameraBelakang,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _sedangInisialisasi = false;
      });
    } catch (e) {
      setState(() {
        _sedangInisialisasi = false;
        _pesanError = 'Gagal memuat kamera: $e';
      });
    }
  }

  Future<void> _ambilFoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _sedangMengambil) {
      return;
    }
    setState(() => _sedangMengambil = true);
    try {
      final XFile hasil = await controller.takePicture();
      if (!mounted) return;
      context.read<DokumentasiProvider>().tambahFotoDariCache(
            FotoDokumentasi.dariPath(hasil.path),
          );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: $e')),
      );
    } finally {
      if (mounted) setState(() => _sedangMengambil = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pratinjau Kamera'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _bangunIsi(),
      floatingActionButton: _controller != null && _controller!.value.isInitialized
          ? FloatingActionButton(
              onPressed: _sedangMengambil ? null : _ambilFoto,
              child: _sedangMengambil
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.camera),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _bangunIsi() {
    if (_sedangInisialisasi) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_pesanError!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: bukaPengaturanAplikasi,
                child: const Text('Buka Pengaturan'),
              ),
            ],
          ),
        ),
      );
    }
    return Center(child: CameraPreview(_controller!));
  }
}

