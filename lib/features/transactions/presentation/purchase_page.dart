import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

import '../../stock/data/sparepart_api.dart';
import '../../stock/data/toko_api.dart';
import '../../stock/models/sparepart_model.dart';
import '../../stock/models/toko_model.dart';
import '../../stock/presentation/qr_scanner_page.dart';
import '../data/purchase_api.dart';

class PurchasePage extends StatefulWidget {
  const PurchasePage({super.key});

  @override
  State<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends State<PurchasePage> {
  final Color orange = const Color(0xFFFF6B2C);
  final Color dark = const Color(0xFF252525);
  final Color grey = const Color(0xFF888888);

  final TextEditingController referenceController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  List<TokoModel> stores = [];
  int? selectedStoreId;
  bool isLoadingStores = true;
  String? storeError;

  List<SparepartModel> spareparts = [];
  int? selectedSparepartId;
  bool isLoadingSpareparts = true;
  String? sparepartError;
  final Map<int, TextEditingController> quantityControllers = {};
  bool isSaving = false;
  DateTime purchaseDate = DateTime.now();

  List<SparepartModel> get selectedSpareparts => spareparts
      .where((sparepart) => quantityControllers.containsKey(sparepart.id))
      .toList();

  int get totalQuantity => quantityControllers.values.fold(
    0,
    (total, controller) => total + (int.tryParse(controller.text) ?? 0),
  );

  double get subtotal => selectedSpareparts.fold(
    0,
    (total, sparepart) =>
        total +
        sparepart.harga *
            (int.tryParse(quantityControllers[sparepart.id]!.text) ?? 0),
  );

  String get formattedDate {
    return '${purchaseDate.day.toString().padLeft(2, '0')}/'
        '${purchaseDate.month.toString().padLeft(2, '0')}/'
        '${purchaseDate.year} ${purchaseDate.hour.toString().padLeft(2, '0')}:'
        '${purchaseDate.minute.toString().padLeft(2, '0')}';
  }

  String formatRupiah(double value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')}';
  }

  @override
  void initState() {
    super.initState();
    _loadTokos();
    _loadSpareparts();
  }

  Future<void> _loadTokos() async {
    setState(() {
      isLoadingStores = true;
      storeError = null;
    });

    try {
      final result = await TokoApi.getTokos();

      if (!mounted) return;

      setState(() {
        stores = result;
        selectedStoreId = stores.isNotEmpty ? stores.first.id : null;
        isLoadingStores = false;

        if (stores.isEmpty) {
          storeError = 'Belum ada data toko.';
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingStores = false;
        storeError = _readableError(error);
      });
    }
  }

  Future<void> _loadSpareparts() async {
    setState(() {
      isLoadingSpareparts = true;
      sparepartError = null;
    });

    try {
      final result = await SparepartApi.getSpareparts();
      if (!mounted) return;

      setState(() {
        spareparts = result;
        final availableSpareparts = spareparts
            .where(
              (sparepart) => !quantityControllers.containsKey(sparepart.id),
            )
            .toList();
        selectedSparepartId = availableSpareparts.isNotEmpty
            ? availableSpareparts.first.id
            : null;
        isLoadingSpareparts = false;
        if (spareparts.isEmpty) {
          sparepartError = 'Belum ada data sparepart.';
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingSpareparts = false;
        sparepartError = _readableError(error);
      });
    }
  }

  @override
  void dispose() {
    referenceController.dispose();
    notesController.dispose();
    for (final controller in quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: dark,
        ),
        title: Text(
          'Pembelian',
          style: TextStyle(
            color: dark,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInformationCard(),
            const SizedBox(height: 22),
            _buildProductSection(),
            const SizedBox(height: 22),
            _buildAttachmentSection(),
            const SizedBox(height: 22),
            _buildSummaryCard(),
            const SizedBox(height: 20),
            _buildSaveButton(),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Stok akan bertambah setelah pembelian disimpan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: grey, fontSize: 11),
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  // INFORMASI TRANSAKSI
  Widget _buildInformationCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Informasi Transaksi', style: _sectionTitle()),
              ),
              _statusBadge('Masuk Gudang', Colors.green),
            ],
          ),
          const SizedBox(height: 22),

          _fieldLabel('Toko / Lokasi Penerima'),
          const SizedBox(height: 8),

          DropdownButtonFormField<int>(
            initialValue: selectedStoreId,
            isExpanded: true,
            decoration: _inputDecoration(
              hint: isLoadingStores
                  ? 'Memuat data toko...'
                  : 'Pilih toko penerima',
              icon: Icons.store_outlined,
            ),
            items: stores.map((store) {
              return DropdownMenuItem<int>(
                value: store.id,
                child: Text(
                  store.alamat,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              );
            }).toList(),
            onChanged: isLoadingStores || storeError != null
                ? null
                : (value) {
                    setState(() {
                      selectedStoreId = value;
                    });
                  },
          ),

          if (storeError != null) ...[
            const SizedBox(height: 8),
            Text(
              storeError!,
              style: const TextStyle(color: Colors.red, fontSize: 11),
            ),
            TextButton(onPressed: _loadTokos, child: const Text('Coba lagi')),
          ],

          const SizedBox(height: 17),
          _fieldLabel('Tanggal dan Waktu Pembelian'),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
            decoration: _inputBoxDecoration(),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, color: grey, size: 17),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formattedDate,
                    style: TextStyle(color: dark, fontSize: 12),
                  ),
                ),
                Icon(Icons.schedule, color: grey, size: 17),
              ],
            ),
          ),

          const SizedBox(height: 17),
          _fieldLabel('No. Referensi / PO'),
          const SizedBox(height: 8),

          TextField(
            controller: referenceController,
            decoration: _inputDecoration(
              hint: 'Masukkan nomor referensi',
              icon: Icons.receipt_long_outlined,
            ),
          ),

          const SizedBox(height: 17),
          _fieldLabel('Catatan Transaksi'),
          const SizedBox(height: 8),

          TextField(
            controller: notesController,
            maxLines: 3,
            decoration: _inputDecoration(
              hint: 'Tambahkan catatan jika diperlukan',
            ),
          ),
        ],
      ),
    );
  }

  // DAFTAR BARANG
  Widget _buildProductSection() {
    final availableSpareparts = spareparts
        .where((sparepart) => !quantityControllers.containsKey(sparepart.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Daftar Barang Masuk', style: _sectionTitle()),
            ),
            Text(
              '${selectedSpareparts.length} Part Dipilih',
              style: TextStyle(
                color: orange,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),

        if (isLoadingSpareparts)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          )
        else if (sparepartError != null)
          _sectionCard(
            child: Column(
              children: [
                Text(
                  sparepartError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
                TextButton(
                  onPressed: _loadSpareparts,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          )
        else ...[
          _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Pilih Sparepart'),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: selectedSparepartId,
                  isExpanded: true,
                  decoration: _inputDecoration(
                    hint: availableSpareparts.isEmpty
                        ? 'Semua sparepart sudah dipilih'
                        : 'Pilih sparepart',
                    icon: Icons.inventory_2_outlined,
                  ),
                  items: availableSpareparts
                      .map(
                        (sparepart) => DropdownMenuItem<int>(
                          value: sparepart.id,
                          child: Text(
                            '${sparepart.nama} • ${formatRupiah(sparepart.harga)}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: availableSpareparts.isEmpty
                      ? null
                      : (value) => setState(() => selectedSparepartId = value),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: selectedSparepartId == null
                      ? null
                      : _addSelectedSparepart,
                  icon: Icon(Icons.add_circle_outline, color: orange),
                  label: Text(
                    'Tambah Barang',
                    style: TextStyle(color: orange, fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 43),
                    side: BorderSide(color: orange.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (selectedSpareparts.isEmpty)
            _sectionCard(
              child: Center(
                child: Text(
                  'Belum ada barang dipilih.',
                  style: TextStyle(color: grey, fontSize: 12),
                ),
              ),
            )
          else
            ...selectedSpareparts.map(_buildSelectedSparepartCard),
        ],

        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: isLoadingSpareparts ? null : _scanSparepart,
          icon: Icon(Icons.qr_code_scanner, color: dark),
          label: Text(
            'Scan Barang',
            style: TextStyle(color: dark, fontSize: 12),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 45),
            side: const BorderSide(color: Color(0xFFDDDDDD)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedSparepartCard(SparepartModel sparepart) {
    final quantityController = quantityControllers[sparepart.id]!;
    final quantity = int.tryParse(quantityController.text) ?? 0;
    final subtotalItem = sparepart.harga * quantity;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _sectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1EA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.inventory_2_outlined, color: orange),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sparepart.nama,
                        style: TextStyle(
                          color: dark,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${sparepart.barcode ?? '-'} • ${sparepart.merk ?? '-'}',
                        style: TextStyle(color: grey, fontSize: 10),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: () => _removeSparepart(sparepart.id),
                  icon: Icon(Icons.delete_outline, color: grey, size: 20),
                ),
              ],
            ),

            const Divider(height: 25),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Jumlah Barang'),
                      const SizedBox(height: 9),

                      Row(
                        children: [
                          SizedBox(
                            width: 75,
                            child: TextField(
                              controller: quantityController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textAlign: TextAlign.center,
                              decoration: _inputDecoration(hint: 'Jumlah'),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _fieldLabel('Harga / Unit'),
                      const SizedBox(height: 10),
                      Text(
                        formatRupiah(sparepart.harga),
                        style: TextStyle(
                          color: dark,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7F2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Subtotal Barang',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                  Text(
                    formatRupiah(subtotalItem),
                    style: TextStyle(
                      color: orange,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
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

  // LAMPIRAN
  Widget _buildAttachmentSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Lampiran Surat Jalan / DO', style: _sectionTitle()),
          const SizedBox(height: 14),

          InkWell(
            onTap: _showAttachmentInfo,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFDDDDDD),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(Icons.cloud_upload_outlined, color: orange, size: 30),
                  const SizedBox(height: 9),
                  Text(
                    'Unggah Dokumen',
                    style: TextStyle(
                      color: dark,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'PDF, JPG, atau PNG',
                    style: TextStyle(color: grey, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // RINGKASAN
  Widget _buildSummaryCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ringkasan Pembelian', style: _sectionTitle()),
          const SizedBox(height: 20),

          _summaryRow(
            'Total Varian / Jenis',
            '${selectedSpareparts.length} Jenis',
          ),
          _summaryRow('Total Kuantitas Fisik', '$totalQuantity Unit'),
          _summaryRow('PPN Masukan (0%)', formatRupiah(0)),

          const Divider(height: 25),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Nilai Pembelian',
                  style: TextStyle(
                    color: dark,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                formatRupiah(subtotal),
                style: TextStyle(
                  color: orange,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TOMBOL SIMPAN
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: isSaving ? null : _savePurchase,
        icon: isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.save_outlined, color: Colors.white),
        label: Text(
          isSaving ? 'Menyimpan...' : 'Simpan Pembelian',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: orange,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  // KOMPONEN BANTUAN
  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: child,
    );
  }

  TextStyle _sectionTitle() {
    return TextStyle(color: dark, fontSize: 15, fontWeight: FontWeight.bold);
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(color: dark, fontSize: 11, fontWeight: FontWeight.w600),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: grey, fontSize: 11),
      prefixIcon: icon == null ? null : Icon(icon, color: grey, size: 18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: orange),
      ),
    );
  }

  BoxDecoration _inputBoxDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: const Color(0xFFE5E5E5)),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: TextStyle(color: grey, fontSize: 11)),
          ),
          Text(
            value,
            style: TextStyle(
              color: dark,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // AKSI
  void _addSelectedSparepart() {
    final id = selectedSparepartId;
    if (id == null || quantityControllers.containsKey(id)) return;

    setState(() {
      quantityControllers[id] = TextEditingController(text: '1');
      final availableSpareparts = spareparts
          .where(
            (sparepart) =>
                sparepart.id != id &&
                !quantityControllers.containsKey(sparepart.id),
          )
          .map((sparepart) => sparepart.id)
          .toList();
      selectedSparepartId = availableSpareparts.isNotEmpty
          ? availableSpareparts.first
          : null;
    });
  }

  void _removeSparepart(int id) {
    setState(() {
      quantityControllers.remove(id)?.dispose();
      selectedSparepartId ??= id;
    });
  }

  Future<void> _scanSparepart() async {
    final scannedSparepart = await Navigator.of(context).push<SparepartModel>(
      MaterialPageRoute<SparepartModel>(builder: (_) => const QrScannerPage()),
    );

    if (!mounted || scannedSparepart == null) return;

    setState(() {
      final existingIndex = spareparts.indexWhere(
        (sparepart) => sparepart.id == scannedSparepart.id,
      );
      if (existingIndex == -1) {
        spareparts = [...spareparts, scannedSparepart];
      } else {
        spareparts[existingIndex] = scannedSparepart;
      }

      final quantityController = quantityControllers[scannedSparepart.id];
      if (quantityController == null) {
        quantityControllers[scannedSparepart.id] = TextEditingController(
          text: '1',
        );
      } else {
        final quantity = int.tryParse(quantityController.text) ?? 0;
        quantityController.text = '${quantity + 1}';
      }

      sparepartError = null;
      final availableSpareparts = spareparts
          .where((sparepart) => !quantityControllers.containsKey(sparepart.id))
          .toList();
      selectedSparepartId = availableSpareparts.isNotEmpty
          ? availableSpareparts.first.id
          : null;
    });
  }

  String _formatDateTime(DateTime dateTime) {
    final date =
        '${dateTime.year.toString().padLeft(4, '0')}-'
        '${dateTime.month.toString().padLeft(2, '0')}-'
        '${dateTime.day.toString().padLeft(2, '0')}';
    final time =
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  String _readableError(Object error) {
    if (error is DioException) {
      final responseData = error.response?.data;
      if (responseData is Map) {
        final errors = responseData['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
        }

        final message = responseData['message']?.toString();
        if (message != null && message.isNotEmpty) {
          return message;
        }
      }

      if (error.response?.statusCode == 401) {
        return 'Sesi login berakhir. Silakan login kembali.';
      }
      if (error.response == null) {
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet.';
      }
    }

    final message = error.toString();
    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : 'Gagal memproses permintaan. $message';
  }

  void _showAttachmentInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur unggah dokumen akan dibuat pada tahap berikutnya.',
        ),
      ),
    );
  }

  Future<void> _savePurchase() async {
    if (isSaving) return;

    if (selectedStoreId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih toko penerima.')),
      );
      return;
    }

    if (selectedSpareparts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan minimal satu barang.')),
      );
      return;
    }

    final items = <Map<String, dynamic>>[];
    for (final sparepart in selectedSpareparts) {
      final quantity = int.tryParse(quantityControllers[sparepart.id]!.text);
      if (quantity == null || quantity < 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Jumlah ${sparepart.nama} harus minimal 1.')),
        );
        return;
      }

      items.add({
        'id_sparepart': sparepart.id,
        'jumlah': quantity,
        'harga': sparepart.harga,
      });
    }

    final reference = referenceController.text.trim();
    final notes = notesController.text.trim();
    final description = [
      if (reference.isNotEmpty) 'No. Referensi: $reference',
      if (notes.isNotEmpty) notes,
    ].join('\n');

    setState(() {
      isSaving = true;
    });

    try {
      final purchaseId = await PurchaseApi.createPurchase(
        storeId: selectedStoreId!,
        dateTime: _formatDateTime(DateTime.now()),
        description: description,
        items: items,
      );

      if (!mounted) return;
      setState(() {
        isSaving = false;
        referenceController.clear();
        notesController.clear();
        for (final controller in quantityControllers.values) {
          controller.dispose();
        }
        quantityControllers.clear();
        purchaseDate = DateTime.now();
        selectedSparepartId = spareparts.isNotEmpty
            ? spareparts.first.id
            : null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pembelian berhasil disimpan. ID transaksi: $purchaseId',
          ),
        ),
      );
      _loadSpareparts();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isSaving = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_readableError(error))));
    }
  }
}
