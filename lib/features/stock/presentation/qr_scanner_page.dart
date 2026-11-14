import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/storage/token_storage.dart';
import '../../auth/presentation/login_page.dart';
import '../data/sparepart_api.dart';
import '../models/sparepart_model.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  static const Color orange = Color(0xFFFF6B2C);
  static const Color dark = Color(0xFF252525);

  PermissionStatus? _cameraPermission;
  bool _isRequestingPermission = true;
  bool _isLookingUp = false;
  bool _resultReturned = false;
  int _scannerKey = 0;
  bool _notFound = false;
  bool _unauthorized = false;
  String? _scannedBarcode;
  String? _errorMessage;
  SparepartModel? _sparepart;

  @override
  void initState() {
    super.initState();
    _requestCameraPermission();
  }

  Future<void> _requestCameraPermission() async {
    setState(() {
      _isRequestingPermission = true;
      _errorMessage = null;
    });

    try {
      final status = await Permission.camera.request();
      if (!mounted) return;

      setState(() {
        _cameraPermission = status;
        _isRequestingPermission = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isRequestingPermission = false;
        _errorMessage = 'Izin kamera tidak dapat diperiksa. Coba lagi.';
      });
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isLookingUp ||
        _sparepart != null ||
        _notFound ||
        _errorMessage != null) {
      return;
    }

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();
      if (barcode.format == BarcodeFormat.qrCode &&
          value != null &&
          value.isNotEmpty) {
        _lookupSparepart(value);
        return;
      }
    }
  }

  Future<void> _lookupSparepart(String barcode) async {
    setState(() {
      _isLookingUp = true;
      _scannedBarcode = barcode;
      _errorMessage = null;
      _notFound = false;
      _unauthorized = false;
      _sparepart = null;
    });

    try {
      final sparepart = await SparepartApi.getSparepartByBarcode(barcode);
      if (!mounted) return;

      setState(() {
        _sparepart = sparepart;
        _isLookingUp = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;

      final statusCode = error.response?.statusCode;
      setState(() {
        _isLookingUp = false;
        _notFound = statusCode == 404;
        _unauthorized = statusCode == 401;
        _errorMessage = switch (statusCode) {
          404 => null,
          401 => 'Sesi login berakhir. Silakan masuk kembali.',
          _ when error.response == null =>
            'Tidak dapat terhubung ke server. Periksa jaringan dan coba lagi.',
          _ =>
            _responseMessage(error.response?.data) ??
                'Gagal mengambil data sparepart. Coba lagi.',
        };
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLookingUp = false;
        _errorMessage = 'Data sparepart tidak dapat diproses. Coba lagi.';
      });
    }
  }

  String? _responseMessage(Object? data) {
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return null;
  }

  void _scanAgain() {
    setState(() {
      _isLookingUp = false;
      _notFound = false;
      _unauthorized = false;
      _scannedBarcode = null;
      _errorMessage = null;
      _sparepart = null;
      _scannerKey++;
    });
  }

  void _returnSparepart(SparepartModel sparepart) {
    if (_resultReturned) return;

    _resultReturned = true;
    Navigator.pop(context, sparepart);
  }

  Future<void> _returnToLogin() async {
    await TokenStorage.deleteToken();
    if (!mounted) return;

    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasCameraPermission = _cameraPermission?.isGranted ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
        title: const Text(
          'Scan QR Sparepart',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            const Text(
              'Arahkan kamera ke QR Code pada sparepart.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
            const SizedBox(height: 16),
            _cameraPanel(hasCameraPermission),
            const SizedBox(height: 18),
            if (_isLookingUp) _loadingCard(),
            if (_sparepart case final sparepart?) _sparepartCard(sparepart),
            if (_notFound) _notFoundCard(),
            if (_errorMessage != null) _errorCard(),
          ],
        ),
      ),
    );
  }

  Widget _cameraPanel(bool hasCameraPermission) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 350,
        child: _isRequestingPermission
            ? _cameraMessage(
                const CircularProgressIndicator(color: orange),
                'Meminta izin kamera...',
              )
            : !hasCameraPermission
            ? _permissionMessage()
            : _isLookingUp ||
                  _sparepart != null ||
                  _notFound ||
                  _errorMessage != null
            ? _cameraMessage(
                const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white,
                  size: 44,
                ),
                'Hasil pemindaian ditampilkan di bawah.',
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    key: ValueKey(_scannerKey),
                    onDetect: _onDetect,
                    errorBuilder: (context, error) => _cameraMessage(
                      const Icon(
                        Icons.videocam_off_outlined,
                        color: Colors.white,
                        size: 44,
                      ),
                      'Kamera tidak dapat dibuka. Periksa izin kamera.',
                      action: TextButton(
                        onPressed: () {
                          setState(() => _scannerKey++);
                        },
                        child: const Text(
                          'Coba Buka Kamera Lagi',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Column(
                      children: [
                        const Spacer(),
                        Container(
                          width: 230,
                          height: 230,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 3),
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          color: Colors.black54,
                          child: const Text(
                            'Posisikan QR Code di dalam kotak',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _permissionMessage() {
    final permanentlyDenied = _cameraPermission?.isPermanentlyDenied ?? false;

    return _cameraMessage(
      const Icon(Icons.no_photography_outlined, color: orange, size: 46),
      'Izin kamera diperlukan untuk memindai QR Code.',
      action: FilledButton(
        onPressed: permanentlyDenied
            ? openAppSettings
            : _requestCameraPermission,
        style: FilledButton.styleFrom(
          backgroundColor: orange,
          foregroundColor: Colors.white,
        ),
        child: Text(permanentlyDenied ? 'Buka Pengaturan' : 'Izinkan Kamera'),
      ),
    );
  }

  Widget _cameraMessage(Widget icon, String message, {Widget? action}) {
    return Container(
      color: dark,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          if (action != null) ...[const SizedBox(height: 16), action],
        ],
      ),
    );
  }

  Widget _loadingCard() {
    return _resultCard(
      icon: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: orange),
      ),
      title: 'Mencari sparepart',
      message: 'Barcode $_scannedBarcode sedang diperiksa.',
    );
  }

  Widget _sparepartCard(SparepartModel sparepart) {
    return _resultCard(
      icon: const Icon(Icons.check_circle, color: Colors.green, size: 28),
      title: 'Sparepart ditemukan',
      message: sparepart.nama,
      details: [
        _detailRow('Barcode', sparepart.barcode ?? '-'),
        _detailRow('Merk', sparepart.merk ?? '-'),
        _detailRow('Warna', sparepart.warna ?? '-'),
        if (sparepart.deskripsi?.isNotEmpty ?? false)
          _detailRow('Deskripsi', sparepart.deskripsi!),
        _detailRow('Harga', 'Rp ${sparepart.harga.toStringAsFixed(0)}'),
      ],
      actions: [
        OutlinedButton.icon(
          onPressed: _scanAgain,
          icon: const Icon(Icons.refresh),
          label: const Text('Scan Lagi'),
        ),
        FilledButton(
          onPressed: () => _returnSparepart(sparepart),
          style: FilledButton.styleFrom(backgroundColor: orange),
          child: const Text('Selesai'),
        ),
      ],
    );
  }

  Widget _notFoundCard() {
    return _resultCard(
      icon: const Icon(Icons.search_off_rounded, color: orange, size: 28),
      title: 'Sparepart belum terdaftar',
      message:
          'Barcode $_scannedBarcode tidak ditemukan. Tidak ada data yang dibuat.',
      actions: [
        OutlinedButton.icon(
          onPressed: _scanAgain,
          icon: const Icon(Icons.refresh),
          label: const Text('Coba Scan Lagi'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Kembali'),
        ),
      ],
    );
  }

  Widget _errorCard() {
    return _resultCard(
      icon: Icon(
        _unauthorized ? Icons.lock_outline : Icons.error_outline,
        color: Colors.red,
        size: 28,
      ),
      title: _unauthorized ? 'Sesi perlu diperbarui' : 'Pencarian gagal',
      message: _errorMessage!,
      actions: [
        if (_unauthorized)
          FilledButton(
            onPressed: _returnToLogin,
            style: FilledButton.styleFrom(backgroundColor: orange),
            child: const Text('Kembali ke Login'),
          )
        else
          OutlinedButton.icon(
            onPressed: _scanAgain,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Kembali'),
        ),
      ],
    );
  }

  Widget _resultCard({
    required Widget icon,
    required String title,
    required String message,
    List<Widget> details = const [],
    List<Widget> actions = const [],
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              icon,
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(color: Color(0xFF60646C))),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            ...details,
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 4, children: actions),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF858A93), fontSize: 13),
            ),
          ),
          const Text(':  '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: dark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
