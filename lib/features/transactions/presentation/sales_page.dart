import 'package:flutter/material.dart';

import '../../stock/data/toko_api.dart';
import '../../stock/models/toko_model.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final Color orange = const Color(0xFFFF6B2C);
  final Color dark = const Color(0xFF252525);
  final Color grey = const Color(0xFF888888);

  final TextEditingController referenceController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Data toko diambil langsung dari API Laravel.
  List<TokoModel> stores = [];
  int? selectedStoreId;
  bool isLoadingStores = true;
  String? storeError;

  DateTime salesDate = DateTime.now();

  // Data contoh stok dan barang. Akan dihubungkan ke API pada tahap berikutnya.
  final int availableStock = 20;
  int quantity = 1;
  final double price = 85000;
  final String productName = 'Oli Mesin';
  final String productCode = 'SP001';
  final String brand = 'Contoh Merk';

  double get subtotal => quantity * price;
  double get totalSales => subtotal;

  String get formattedDate {
    return '${salesDate.day.toString().padLeft(2, '0')}/'
        '${salesDate.month.toString().padLeft(2, '0')}/'
        '${salesDate.year}';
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
        if (stores.isNotEmpty) {
          selectedStoreId = stores.first.id;
        } else {
          selectedStoreId = null;
          storeError = 'Belum ada data toko.';
        }
        isLoadingStores = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingStores = false;
        storeError = 'Gagal mengambil data toko. Periksa koneksi.';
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: dark,
        ),
        title: Text(
          'Penjualan',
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
            _buildSummaryCard(),
            const SizedBox(height: 20),
            _buildSaveButton(),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Stok akan berkurang setelah penjualan disimpan.',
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
                child: Text(
                  'Informasi Transaksi',
                  style: _sectionTitle(),
                ),
              ),
              _statusBadge('Keluar Gudang', Colors.red),
            ],
          ),
          const SizedBox(height: 22),
          _fieldLabel('Toko / Lokasi Pengeluaran'),
          const SizedBox(height: 8),
          _buildStoreDropdown(),
          const SizedBox(height: 17),
          _fieldLabel('Tanggal Penjualan'),
          const SizedBox(height: 8),
          InkWell(
            onTap: _selectDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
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
                      style: TextStyle(color: dark, fontSize: 12),
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down_rounded, color: grey),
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

  Widget _buildStoreDropdown() {
    if (isLoadingStores) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (storeError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            storeError!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _loadTokos,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ],
      );
    }

    return DropdownButtonFormField<int>(
      initialValue: selectedStoreId,
      isExpanded: true,
      decoration: _inputDecoration(
        hint: 'Pilih toko pengeluaran',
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
      onChanged: (value) {
        setState(() {
          selectedStoreId = value;
        });
      },
    );
  }

  // DAFTAR BARANG DIJUAL
  Widget _buildProductSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Daftar Yang Dijual',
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
                    child: Icon(Icons.inventory_2_outlined, color: orange),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                          style: TextStyle(color: grey, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _showDeleteInfo,
                    icon: Icon(
                      Icons.delete_outline,
                      color: grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // INFORMASI STOK (masih data contoh)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F8F3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Stok tersedia: $availableStock unit',
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 25),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Jumlah Dijual'),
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
                              padding: const EdgeInsets.symmetric(horizontal: 13),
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
                              onTap: _increaseQuantity,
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
                        _fieldLabel('Harga Jual / Unit'),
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
          icon: Icon(Icons.add_circle_outline, color: orange),
          label: Text(
            'Tambah Barang Lain',
            style: TextStyle(color: orange, fontSize: 12),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 45),
            side: BorderSide(color: orange.withValues(alpha: 0.5)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _showScanInfo,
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

  // RINGKASAN PENJUALAN
  Widget _buildSummaryCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ringkasan Penjualan', style: _sectionTitle()),
          const SizedBox(height: 20),
          _summaryRow('Total Unit Keluar', '$quantity Unit'),
          _summaryRow('PPN Masukan (0%)', formatRupiah(0)),
          const Divider(height: 25),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Nilai Penjualan',
                  style: TextStyle(
                    color: dark,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                formatRupiah(totalSales),
                style: TextStyle(
                  color: orange,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: grey, size: 17),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Bebas PPN Bengkel',
                    style: TextStyle(color: grey, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BUTTON SIMPAN
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _saveSales,
        icon: const Icon(Icons.save_outlined, color: Colors.white),
        label: const Text(
          'Simpan Penjualan',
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
        border: Border.all(color: const Color(0xFFEEEEEE)),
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

  InputDecoration _inputDecoration({
    required String hint,
    IconData? icon,
  }) {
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
        child: Icon(icon, color: orange, size: 17),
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
              style: TextStyle(color: grey, fontSize: 11),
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
      initialDate: salesDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        salesDate = selected;
      });
    }
  }

  void _increaseQuantity() {
    if (quantity >= availableStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jumlah penjualan melebihi stok tersedia.'),
        ),
      );
      return;
    }

    setState(() {
      quantity++;
    });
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
        content: Text('Fitur scan barang akan dibuat pada tahap berikutnya.'),
      ),
    );
  }

  void _showDeleteInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pengelolaan daftar barang akan dibuat pada tahap berikutnya.',
        ),
      ),
    );
  }

  void _saveSales() {
    if (selectedStoreId == null) {
      _showMessage('Silakan pilih toko pengeluaran.');
      return;
    }

    if (quantity <= 0 || quantity > availableStock) {
      _showMessage('Jumlah penjualan tidak valid.');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Penjualan Siap Disimpan'),
          content: Text(
            'Jumlah: $quantity unit\n'
            'Stok tersedia: $availableStock unit\n'
            'Total: ${formatRupiah(totalSales)}\n\n'
            'Penyimpanan ke database Laravel akan dibuat pada tahap integrasi API.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Mengerti', style: TextStyle(color: orange)),
            ),
          ],
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
