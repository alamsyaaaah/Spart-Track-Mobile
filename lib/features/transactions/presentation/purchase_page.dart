
import 'package:flutter/material.dart';

import '../../stock/data/toko_api.dart';
import '../../stock/models/toko_model.dart';

class PurchasePage extends StatefulWidget {
  const PurchasePage({super.key});

  @override
  State<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends State<PurchasePage> {
  final Color orange = const Color(0xFFFF6B2C);
  final Color dark = const Color(0xFF252525);
  final Color grey = const Color(0xFF888888);

  final TextEditingController referenceController =
      TextEditingController();

  final TextEditingController notesController =
      TextEditingController();

  // DATA TOKO DARI API LARAVEL
  List<TokoModel> stores = [];
  int? selectedStoreId;

  bool isLoadingStores = true;
  String? storeError;

  DateTime purchaseDate = DateTime.now();

  int quantity = 1;
  final double price = 75000;

  // DATA BARANG SEMENTARA (DUMMY)
  String productName = 'Oli Mesin';
  String productCode = 'SP001';
  String brand = 'Contoh Merk';

  double get subtotal => quantity * price;

  String get formattedDate {
    return '${purchaseDate.day.toString().padLeft(2, '0')}/'
        '${purchaseDate.month.toString().padLeft(2, '0')}/'
        '${purchaseDate.year}';
  }

  String formatRupiah(double value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        )}';
  }

  @override
  void initState() {
    super.initState();
    _loadTokos();
  }

  // MENGAMBIL DATA TOKO DARI LARAVEL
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
        selectedStoreId =
            stores.isNotEmpty ? stores.first.id : null;
        isLoadingStores = false;

        if (stores.isEmpty) {
          storeError = 'Belum ada data toko.';
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoadingStores = false;
        storeError =
            'Gagal mengambil data toko dari server.';
      });
    }
  }

  @override
  void dispose() {
    referenceController.dispose();
    notesController.dispose();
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
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
          ),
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
                style: TextStyle(
                  color: grey,
                  fontSize: 11,
                ),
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
                child: Text(
                  'Informasi Transaksi',
                  style: _sectionTitle(),
                ),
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
              style: const TextStyle(
                color: Colors.red,
                fontSize: 11,
              ),
            ),
            TextButton(
              onPressed: _loadTokos,
              child: const Text('Coba lagi'),
            ),
          ],

          const SizedBox(height: 17),
          _fieldLabel('Tanggal Pembelian'),
          const SizedBox(height: 8),

          InkWell(
            onTap: _selectDate,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 15,
              ),
              decoration: _inputBoxDecoration(),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: grey,
                    size: 17,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      formattedDate,
                      style: TextStyle(
                        color: dark,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: grey,
                  ),
                ],
              ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Daftar Barang Masuk',
                style: _sectionTitle(),
              ),
            ),
            Text(
              '1 Part Dipilih',
              style: TextStyle(
                color: orange,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),

        _sectionCard(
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
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: orange,
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          productName,
                          style: TextStyle(
                            color: dark,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$productCode • $brand',
                          style: TextStyle(
                            color: grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        quantity = 1;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Contoh barang tidak dapat dihapus.',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.delete_outline,
                      color: grey,
                      size: 20,
                    ),
                  ),
                ],
              ),

              const Divider(height: 25),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Jumlah Barang'),
                        const SizedBox(height: 9),

                        Row(
                          children: [
                            _quantityButton(
                              icon: Icons.remove,
                              onTap: () {
                                if (quantity > 1) {
                                  setState(() => quantity--);
                                }
                              },
                            ),

                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 13,
                              ),
                              child: Text(
                                '$quantity',
                                style: TextStyle(
                                  color: dark,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            _quantityButton(
                              icon: Icons.add,
                              onTap: () {
                                setState(() => quantity++);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,
                      children: [
                        _fieldLabel('Harga / Unit'),
                        const SizedBox(height: 10),
                        Text(
                          formatRupiah(price),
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
                      formatRupiah(subtotal),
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

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: _showAddProductInfo,
          icon: Icon(
            Icons.add_circle_outline,
            color: orange,
          ),
          label: Text(
            'Tambah Barang Lain',
            style: TextStyle(
              color: orange,
              fontSize: 12,
            ),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 45),
            side: BorderSide(
              color: orange.withValues(alpha: 0.5),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        const SizedBox(height: 10),

        OutlinedButton.icon(
          onPressed: _showScanInfo,
          icon: Icon(
            Icons.qr_code_scanner,
            color: dark,
          ),
          label: Text(
            'Scan Barang',
            style: TextStyle(
              color: dark,
              fontSize: 12,
            ),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 45),
            side: const BorderSide(
              color: Color(0xFFDDDDDD),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  // LAMPIRAN
  Widget _buildAttachmentSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lampiran Surat Jalan / DO',
            style: _sectionTitle(),
          ),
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
                  Icon(
                    Icons.cloud_upload_outlined,
                    color: orange,
                    size: 30,
                  ),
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
                    style: TextStyle(
                      color: grey,
                      fontSize: 10,
                    ),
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
          Text(
            'Ringkasan Pembelian',
            style: _sectionTitle(),
          ),
          const SizedBox(height: 20),

          _summaryRow('Total Varian / Jenis', '1 Jenis'),
          _summaryRow(
            'Total Kuantitas Fisik',
            '$quantity Unit',
          ),
          _summaryRow(
            'PPN Masukan (0%)',
            formatRupiah(0),
          ),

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
        onPressed: _savePurchase,
        icon: const Icon(
          Icons.save_outlined,
          color: Colors.white,
        ),
        label: const Text(
          'Simpan Pembelian',
          style: TextStyle(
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
        border: Border.all(
          color: const Color(0xFFEEEEEE),
        ),
      ),
      child: child,
    );
  }

  TextStyle _sectionTitle() {
    return TextStyle(
      color: dark,
      fontSize: 15,
      fontWeight: FontWeight.bold,
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: dark,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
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

  InputDecoration _inputDecoration({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: grey,
        fontSize: 11,
      ),
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              color: grey,
              size: 18,
            ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Color(0xFFE5E5E5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Color(0xFFE5E5E5),
        ),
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
      border: Border.all(
        color: const Color(0xFFE5E5E5),
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1EA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: orange,
          size: 17,
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: grey,
                fontSize: 11,
              ),
            ),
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
  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        purchaseDate = selected;
      });
    }
  }

  void _showAddProductInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pemilihan barang tambahan akan dihubungkan ke API Laravel.',
        ),
      ),
    );
  }

  void _showScanInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur scan barang akan dibuat pada tahap berikutnya.',
        ),
      ),
    );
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

  // SIMPAN SEMENTARA
  void _savePurchase() {
    if (selectedStoreId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih toko penerima.'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Form Pembelian Siap'),
          content: const Text(
            'Tampilan dan perhitungan pembelian sudah berjalan. '
            'Penyimpanan ke database Laravel akan dibuat pada '
            'tahap integrasi API.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(
                'Mengerti',
                style: TextStyle(color: orange),
              ),
            ),
          ],
        );
      },
    );
  }
}
