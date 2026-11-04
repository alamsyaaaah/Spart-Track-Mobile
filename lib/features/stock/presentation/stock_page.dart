import 'package:flutter/material.dart';

import '../data/stock_api.dart';
import '../data/toko_api.dart';
import '../models/stock_model.dart';
import '../models/toko_model.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  static const orange = Color(0xFFFF6B2C);
  static const background = Color(0xFFF7F8FC);

  String searchText = '';
  String sortBy = 'Nama A-Z';

  // ID 0 berarti semua toko.
  int selectedStoreId = 0;

  List<StockModel> stocks = [];
  List<TokoModel> stores = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStocks();
  }

  Future<void> _loadStocks() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final stockResult = await StockApi.getStocks();
      final storeResult = await TokoApi.getTokos();

      if (!mounted) return;

      setState(() {
        stocks = stockResult;
        stores = storeResult;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal mengambil data stok dari server.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = stocks.where((item) {
      final query = searchText.toLowerCase();

      final matchesSearch =
          item.nama.toLowerCase().contains(query) ||
          (item.barcode ?? '').toLowerCase().contains(query) ||
          (item.merk ?? '').toLowerCase().contains(query) ||
          item.alamat.toLowerCase().contains(query);

      final matchesStore =
          selectedStoreId == 0 || item.idToko == selectedStoreId;

      return matchesSearch && matchesStore;
    }).toList();

    if (sortBy == 'Nama A-Z') {
      filteredItems.sort((a, b) => a.nama.compareTo(b.nama));
    } else if (sortBy == 'Harga tertinggi') {
      filteredItems.sort((a, b) => b.harga.compareTo(a.harga));
    } else {
      filteredItems.sort((a, b) => a.harga.compareTo(b.harga));
    }

    // Menghitung jenis sparepart tanpa menghitung produk yang sama dua kali.
    final totalTypes =
        filteredItems.map((item) => item.idSparepart).toSet().length;

    // Menghitung jumlah seluruh unit stok sesuai filter toko.
    final totalUnits = filteredItems.fold<int>(
      0,
      (total, item) => total + item.jumlahSisa,
    );

    return Container(
      color: background,
      child: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: RefreshIndicator(
                color: orange,
                onRefresh: _loadStocks,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 5, 18, 20),
                  children: [
                    _searchField(),
                    const SizedBox(height: 23),

                    const Text(
                      'Ringkasan Stok',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _summary(totalTypes, totalUnits),
                    const SizedBox(height: 20),

                    _storeFilter(),
                    const SizedBox(height: 20),

                    _listHeader(),
                    const SizedBox(height: 10),

                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.all(35),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: orange,
                          ),
                        ),
                      )
                    else if (errorMessage != null)
                      _errorView()
                    else if (filteredItems.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(30),
                        child: Text(
                          'Data stok tidak ditemukan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      ...filteredItems.map(_stockCard),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: orange,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Stok',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF252525),
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            color: const Color(0xFF252525),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.account_circle_outlined),
            color: const Color(0xFF252525),
          ),
        ],
      ),
    );
  }

  // PENCARIAN
  Widget _searchField() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFE8E9EE)),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() => searchText = value);
        },
        decoration: const InputDecoration(
          hintText: 'Cari nama, barcode, atau merk sparepart...',
          hintStyle: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: Colors.grey,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  // RINGKASAN STOK
  Widget _summary(int totalTypes, int totalUnits) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 15,
      ),
      decoration: _decoration(),
      child: Row(
        children: [
          Expanded(
            child: _summaryItem(
              'JENIS SPAREPART',
              '$totalTypes Jenis',
              Icons.inventory_2_outlined,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: const Color(0xFFEDEEF2),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: _summaryItem(
              'TOTAL UNIT STOK',
              '$totalUnits Unit',
              Icons.warehouse_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(
    String title,
    String value,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 9,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Icon(icon, size: 15, color: orange),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // FILTER TOKO
  Widget _storeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter Toko',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE8E9EE),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: selectedStoreId,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: orange,
              ),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black87,
              ),
              items: [
                const DropdownMenuItem<int>(
                  value: 0,
                  child: Text('Semua Toko'),
                ),
                ...stores.map(
                  (store) => DropdownMenuItem<int>(
                    value: store.id,
                    child: Text(
                      store.alamat,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedStoreId = value;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // JUDUL DAFTAR DAN PENGURUTAN
  Widget _listHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Daftar Sparepart',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Icon(
          Icons.sort,
          size: 16,
          color: Colors.grey,
        ),
        const SizedBox(width: 5),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: sortBy,
            isDense: true,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black87,
            ),
            items: const [
              DropdownMenuItem(
                value: 'Nama A-Z',
                child: Text('Nama A-Z'),
              ),
              DropdownMenuItem(
                value: 'Harga tertinggi',
                child: Text('Harga tertinggi'),
              ),
              DropdownMenuItem(
                value: 'Harga terendah',
                child: Text('Harga terendah'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => sortBy = value);
              }
            },
          ),
        ),
      ],
    );
  }

  // KARTU STOK
  Widget _stockCard(StockModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 15,
      ),
      decoration: _decoration(),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEEE8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.settings_outlined,
              color: orange,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Barcode: ${item.barcode ?? '-'}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Merk: ${item.merk ?? '-'} | Warna: ${item.warna ?? '-'}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Toko: ${item.alamat}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Harga: ${_formatRupiah(item.harga)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      'Stok: ${item.jumlahSisa} Unit',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: item.jumlahSisa <= 5
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FORMAT RUPIAH
  String _formatRupiah(double value) {
    final formatted = value.toStringAsFixed(0);
    final reversed = formatted.split('').reversed.toList();
    final result = <String>[];

    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) {
        result.add('.');
      }
      result.add(reversed[i]);
    }

    return 'Rp ${result.reversed.join()}';
  }

  // ERROR DAN TOMBOL COBA LAGI
  Widget _errorView() {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: Colors.grey,
          ),
          const SizedBox(height: 10),
          Text(
            errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _loadStocks,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // DEKORASI KARTU
  BoxDecoration _decoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(
        color: const Color(0xFFE9EAF0),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.025),
          blurRadius: 9,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}