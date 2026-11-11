import 'package:flutter/material.dart';

import '../../stock/data/sparepart_api.dart';
import '../../stock/data/stock_api.dart';
import '../../stock/data/toko_api.dart';
import '../../stock/models/sparepart_model.dart';
import '../../stock/models/stock_model.dart';
import '../../stock/models/toko_model.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  static const Color orange = Color(0xFFFF6B2C);
  static const Color dark = Color(0xFF252525);
  static const Color grey = Color(0xFF888888);
  static const Color background = Color(0xFFF7F8FC);

  List<SparepartModel> spareparts = [];
  List<StockModel> stocks = [];
  List<TokoModel> stores = [];

  bool isLoading = true;
  String? errorMessage;

  int get totalStock {
    return stocks.fold(0, (total, stock) => total + stock.jumlahSisa);
  }

  Map<int, List<StockModel>> get stocksByStore {
    final Map<int, List<StockModel>> grouped = {};

    for (final stock in stocks) {
      grouped.putIfAbsent(stock.idToko, () => []).add(stock);
    }

    return grouped;
  }

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final results = await Future.wait([
        SparepartApi.getSpareparts(),
        StockApi.getStocks(),
        TokoApi.getTokos(),
      ]);

      if (!mounted) return;

      setState(() {
        spareparts = results[0] as List<SparepartModel>;
        stocks = results[1] as List<StockModel>;
        stores = results[2] as List<TokoModel>;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Gagal mengambil data laporan dari server.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedStores = [...stores]
      ..sort((a, b) => a.alamat.compareTo(b.alamat));

    return Container(
      color: background,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: RefreshIndicator(
                color: orange,
                onRefresh: _loadReport,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    const Text(
                      'Pantau ringkasan inventaris dan '
                      'stok seluruh toko Anda.',
                      style: TextStyle(color: grey, fontSize: 12, height: 1.5),
                    ),

                    const SizedBox(height: 22),

                    if (isLoading)
                      _buildLoading()
                    else if (errorMessage != null)
                      _buildError()
                    else ...[
                      _buildSummaryTitle(),

                      const SizedBox(height: 14),

                      _buildSummaryCards(),

                      const SizedBox(height: 28),

                      _buildSectionTitle(
                        'Laporan Stok per Toko',
                        'Informasi jumlah stok di setiap lokasi',
                      ),

                      const SizedBox(height: 14),

                      if (sortedStores.isEmpty)
                        _buildEmptyState(
                          'Belum ada data toko.',
                          Icons.store_outlined,
                        )
                      else
                        ...sortedStores.map(_buildStoreCard),

                      const SizedBox(height: 28),

                      _buildTransactionReport(),

                      const SizedBox(height: 18),

                      _buildFooter(),
                    ],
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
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
              Icons.bar_chart_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Text(
              'Laporan',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
          ),

          IconButton(
            onPressed: _loadReport,
            icon: const Icon(Icons.refresh_rounded),
            color: dark,
            tooltip: 'Muat ulang laporan',
          ),
        ],
      ),
    );
  }

  // LOADING

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 70),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: orange),
            SizedBox(height: 14),
            Text(
              'Memuat data laporan...',
              style: TextStyle(color: grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: Colors.red, size: 38),

          const SizedBox(height: 12),

          const Text(
            'Gagal Memuat Laporan',
            style: TextStyle(
              color: dark,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            errorMessage ?? 'Terjadi kesalahan.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: grey, fontSize: 12),
          ),

          const SizedBox(height: 14),

          ElevatedButton.icon(
            onPressed: _loadReport,
            icon: const Icon(Icons.refresh, size: 17),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SUMMARY TITLE

  Widget _buildSummaryTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Ringkasan Inventori',
          style: TextStyle(
            color: dark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1EA),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.circle, color: orange, size: 7),
              SizedBox(width: 5),
              Text(
                'Data Aktual',
                style: TextStyle(
                  color: orange,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // SUMMARY CARDS

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            title: 'Total Jenis Sparepart',
            value: spareparts.length.toString(),
            subtitle: 'Jenis terdaftar',
            icon: Icons.category_outlined,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _summaryCard(
            title: 'Total Stok',
            value: totalStock.toString(),
            subtitle: 'Unit seluruh toko',
            icon: Icons.inventory_2_outlined,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 155),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1EA),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: orange, size: 21),
          ),

          const SizedBox(height: 13),

          Text(
            value,
            style: const TextStyle(
              color: dark,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: dark,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 3),

          Text(subtitle, style: const TextStyle(color: grey, fontSize: 10)),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: dark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(subtitle, style: const TextStyle(color: grey, fontSize: 11)),
      ],
    );
  }

  // STORE REPORT

  Widget _buildStoreCard(TokoModel store) {
    final storeStocks = stocksByStore[store.id] ?? [];

    final units = storeStocks.fold<int>(
      0,
      (total, stock) => total + stock.jumlahSisa,
    );

    final storeName = store.alamat.trim().isEmpty
        ? 'Toko #${store.id}'
        : store.alamat;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1EA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.store_outlined, color: orange, size: 21),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  storeName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${storeStocks.length} jenis stok',
                  style: const TextStyle(color: grey, fontSize: 10),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                units.toString(),
                style: const TextStyle(
                  color: orange,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Text('Unit', style: TextStyle(color: grey, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  // TRANSACTION REPORT

  Widget _buildTransactionReport() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1EA),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: orange,
                  size: 21,
                ),
              ),

              const SizedBox(width: 11),

              const Expanded(
                child: Text(
                  'Laporan Transaksi',
                  style: TextStyle(
                    color: dark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          _pendingItem('Jumlah Pembelian', Icons.shopping_cart_outlined),

          _pendingItem('Jumlah Penjualan', Icons.shopping_bag_outlined),

          _pendingItem('Jumlah Transfer', Icons.swap_horiz_rounded),

          _pendingItem('Grafik Transaksi', Icons.bar_chart_rounded),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8F4),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: orange, size: 17),

                SizedBox(width: 8),

                Expanded(
                  child: Text(
                    'Laporan transaksi akan tersedia setelah '
                    'integrasi API riwayat transaksi Laravel.',
                    style: TextStyle(
                      color: Color(0xFF777777),
                      fontSize: 10,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pendingItem(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: grey, size: 18),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: dark, fontSize: 12),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1EA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Menunggu API',
              style: TextStyle(
                color: orange,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          Icon(icon, color: grey, size: 35),

          const SizedBox(height: 10),

          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // FOOTER

  Widget _buildFooter() {
    return const Center(
      child: Text(
        'SPART-TRACK • INVENTORY MANAGEMENT',
        style: TextStyle(
          color: Color(0xFFAAAAAA),
          fontSize: 9,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
