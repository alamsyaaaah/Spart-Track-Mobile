import 'package:flutter/material.dart';
import '../../stock/data/toko_api.dart';
import '../../stock/models/toko_model.dart';

enum TransferMode { send, receive }

class TransferSendPage extends StatelessWidget {
  const TransferSendPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TransferFormPage(mode: TransferMode.send);
  }
}

class TransferReceivePage extends StatelessWidget {
  const TransferReceivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TransferFormPage(mode: TransferMode.receive);
  }
}

class TransferFormPage extends StatefulWidget {
  final TransferMode mode;

  const TransferFormPage({
    super.key,
    required this.mode,
  });

  @override
  State<TransferFormPage> createState() => _TransferFormPageState();
}

class _TransferFormPageState extends State<TransferFormPage> {
  final Color orange = const Color(0xFFFF6B2C);
  final Color dark = const Color(0xFF252525);
  final Color grey = const Color(0xFF888888);

  final TextEditingController notesController = TextEditingController();

  List<TokoModel> stores = [];
  int? sourceStoreId;
  int? destinationStoreId;

  bool isLoadingStores = true;
  String? storeError;

  DateTime transferDate = DateTime.now();

  // Data barang masih berupa data simulasi.
  final int availableStock = 20;
  int quantity = 1;

  final String productName = 'Oli Mesin';
  final String productCode = 'SP001';
  final String brand = 'Contoh Merk';

  bool get isSend => widget.mode == TransferMode.send;

  String get pageTitle => isSend ? 'Transfer Kirim' : 'Transfer Terima';

  String get transactionTitle =>
      isSend ? 'Keluar Gudang' : 'Masuk Gudang';

  String? get sourceStoreName {
    for (final store in stores) {
      if (store.id == sourceStoreId) return store.alamat;
    }
    return null;
  }

  String? get destinationStoreName {
    for (final store in stores) {
      if (store.id == destinationStoreId) return store.alamat;
    }
    return null;
  }

  String get formattedDate {
    return '${transferDate.day.toString().padLeft(2, '0')}/'
        '${transferDate.month.toString().padLeft(2, '0')}/'
        '${transferDate.year}';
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
          sourceStoreId = stores.first.id;
        } else {
          sourceStoreId = null;
        }

        if (stores.length > 1) {
          destinationStoreId = stores[1].id;
        } else {
          destinationStoreId = null;
        }

        isLoadingStores = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingStores = false;
        storeError = 'Gagal mengambil data toko. Periksa koneksi API.';
      });
    }
  }

  @override
  void dispose() {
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
          pageTitle,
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
                isSend
                    ? 'Stok toko asal akan berkurang setelah transfer disimpan.'
                    : 'Stok toko tujuan akan bertambah setelah transfer diterima.',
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

  // INFORMASI TRANSFER
  Widget _buildInformationCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lokasi Transfer',
                  style: _sectionTitle(),
                ),
              ),
              _statusBadge(
                transactionTitle,
                isSend ? Colors.red : Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 22),

          _fieldLabel('Toko Asal'),
          const SizedBox(height: 8),
          _buildStoreDropdown(
            selectedId: sourceStoreId,
            hint: 'Pilih toko asal',
            icon: Icons.store_outlined,
            onChanged: (value) {
            setState(() {
              sourceStoreId = value;
            });
          },
          ),

          const SizedBox(height: 17),
          _fieldLabel('Toko Tujuan'),
          const SizedBox(height: 8),
          _buildStoreDropdown(
            selectedId: destinationStoreId,
            hint: 'Pilih toko tujuan',
            icon: Icons.location_on_outlined,
            onChanged: (value) {
            setState(() {
              destinationStoreId = value;
            });
          },
          ),

          const SizedBox(height: 17),
          _fieldLabel('Waktu Pengiriman'),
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
                      style: TextStyle(color: dark, fontSize: 12),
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
          _fieldLabel('Catatan Pengiriman'),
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

  Widget _buildStoreDropdown({
    required int? selectedId,
    required String hint,
    required IconData icon,
    required ValueChanged<int?>? onChanged,
  }) {
    if (isLoadingStores) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Center(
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
            style: const TextStyle(
              color: Colors.red,
              fontSize: 11,
            ),
          ),
          TextButton.icon(
            onPressed: _loadTokos,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ],
      );
    }

    if (stores.isEmpty) {
      return const Text(
        'Belum ada data toko.',
        style: TextStyle(
          color: Colors.red,
          fontSize: 11,
        ),
      );
    }

    return DropdownButtonFormField<int>(
      initialValue: selectedId,
      isExpanded: true,
      decoration: _inputDecoration(
        hint: hint,
        icon: icon,
      ),
      items: stores.map((store) {
        return DropdownMenuItem<int>(
          value: store.id,
          child: Text(
            store.alamat,
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // DAFTAR BARANG
  Widget _buildProductSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isSend
              ? 'Daftar Barang Yang Dipindahkan'
              : 'Daftar Barang Yang Diterima',
          style: _sectionTitle(),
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
                ],
              ),

              const SizedBox(height: 14),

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
                        isSend
                            ? 'Stok tersedia: $availableStock unit'
                            : 'Barang diterima dari toko asal',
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
                        _fieldLabel(
                          isSend ? 'Jumlah Dikirim' : 'Jumlah Diterima',
                        ),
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
                              padding: const EdgeInsets.symmetric(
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
                        _fieldLabel('Satuan'),
                        const SizedBox(height: 10),
                        Text(
                          'Unit',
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

  // RINGKASAN TRANSFER
  Widget _buildSummaryCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Transfer',
            style: _sectionTitle(),
          ),
          const SizedBox(height: 20),
          _summaryRow('Total Jenis Barang', '1 Jenis'),
          _summaryRow('Total Unit Barang', '$quantity Unit'),
          _summaryRow('Petugas', 'Pengguna Login'),
          const Divider(height: 25),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Unit Fisik',
                  style: TextStyle(
                    color: dark,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '$quantity Unit',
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

  // BUTTON SIMPAN
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _saveTransfer,
        icon: const Icon(
          Icons.save_outlined,
          color: Colors.white,
        ),
        label: Text(
          isSend ? 'Simpan Transfer' : 'Simpan Penerimaan',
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
      hintStyle: TextStyle(color: grey, fontSize: 11),
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: grey, size: 18),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 14,
      ),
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
      initialDate: transferDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        transferDate = selected;
      });
    }
  }

  void _increaseQuantity() {
    if (isSend && quantity >= availableStock) {
      _showMessage('Jumlah transfer melebihi stok tersedia.');
      return;
    }

    setState(() {
      quantity++;
    });
  }

  void _showAddProductInfo() {
    _showMessage(
      'Pemilihan barang tambahan akan dihubungkan ke API Laravel.',
    );
  }

  void _showScanInfo() {
    _showMessage(
      'Fitur scan barang akan dibuat pada tahap berikutnya.',
    );
  }

  void _saveTransfer() {
    if (isLoadingStores || storeError != null || stores.isEmpty) {
      _showMessage('Data toko belum tersedia. Silakan muat ulang data toko.');
      return;
    }

    if (sourceStoreId == null || destinationStoreId == null) {
      _showMessage('Silakan pilih toko asal dan toko tujuan.');
      return;
    }

    if (sourceStoreId == destinationStoreId) {
      _showMessage('Toko asal dan tujuan tidak boleh sama.');
      return;
    }

    if (quantity <= 0 || (isSend && quantity > availableStock)) {
      _showMessage('Jumlah transfer tidak valid.');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isSend ? 'Transfer Siap Disimpan' : 'Penerimaan Siap Disimpan',
          ),
          content: Text(
            'Toko asal: $sourceStoreName\n'
            'Toko tujuan: $destinationStoreName\n'
            'ID toko asal: $sourceStoreId\n'
            'ID toko tujuan: $destinationStoreId\n'
            'Barang: $productName\n'
            'Jumlah: $quantity unit\n\n'
            'Penyimpanan ke database Laravel akan dibuat pada tahap integrasi API.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
