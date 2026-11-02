import 'package:flutter/material.dart';
import 'purchase_page.dart';
import 'sales_page.dart';
import 'transfer_form_page.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final TextEditingController _searchController = TextEditingController();

  String selectedFilter = 'Semua';

  final Color orange = const Color(0xFFFF6B2C);
  final Color dark = const Color(0xFF252525);
  final Color grey = const Color(0xFF888888);

  final List<Map<String, dynamic>> transactions = [
    {
      'code': 'TRF-001',
      'name': 'Oli Mesin',
      'type': 'Transfer',
      'store': 'Puspowarno Tengah',
      'reference': 'REF-001',
      'quantity': '10 Unit',
      'time': '09:30 WIB',
    },
    {
      'code': 'TRF-002',
      'name': 'Filter Udara',
      'type': 'Masuk',
      'store': 'Kalibanteng Kulon',
      'reference': 'REF-002',
      'quantity': '5 Unit',
      'time': '10:15 WIB',
    },
    {
      'code': 'TRF-003',
      'name': 'Oli Mesin',
      'type': 'Keluar',
      'store': 'Puspowarno Tengah',
      'reference': 'REF-003',
      'quantity': '3 Unit',
      'time': '11:00 WIB',
    },
    {
      'code': 'TRF-004',
      'name': 'Filter Udara',
      'type': 'Masuk',
      'store': 'Kalibanteng Kulon',
      'reference': 'REF-004',
      'quantity': '8 Unit',
      'time': '13:20 WIB',
    },
  ];

  List<Map<String, dynamic>> get filteredTransactions {
    return transactions.where((item) {
      final keyword = _searchController.text.toLowerCase();

      final matchesSearch =
          item['name'].toString().toLowerCase().contains(keyword) ||
          item['code'].toString().toLowerCase().contains(keyword) ||
          item['store'].toString().toLowerCase().contains(keyword);

      final matchesFilter =
          selectedFilter == 'Semua' || item['type'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildSearch(),
                  const SizedBox(height: 26),
                  _buildQuickActionTitle(),
                  const SizedBox(height: 14),
                  _buildQuickActions(),
                  const SizedBox(height: 28),
                  _buildFilter(),
                  const SizedBox(height: 24),
                  _buildTransactionTitle(),
                  const SizedBox(height: 14),
                  _buildTransactionList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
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
        Expanded(
          child: Text(
            'Transfer',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_rounded),
          color: dark,
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.account_circle_outlined),
          color: dark,
        ),
      ],
    );
  }

  // SEARCH
  Widget _buildSearch() {
    return Container(
      height: 49,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Cari transaksi atau nama sparepart...',
          hintStyle: TextStyle(color: grey, fontSize: 12),
          prefixIcon: Icon(Icons.search, color: grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  // QUICK ACTION TITLE
  Widget _buildQuickActionTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Pilih Transaksi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        Text(
          'AKSI CEPAT',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: orange,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  // QUICK ACTION CARDS
  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _actionCard(
            title: 'Pembelian',
            subtitle: 'Scan Inbound',
            icon: Icons.inventory_2_outlined,
            iconColor: orange,
            onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PurchasePage(),
              ),
            );
          },
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _actionCard(
            title: 'Penjualan',
            subtitle: 'Audit Outbound',
            icon: Icons.shopping_bag_outlined,
            iconColor: const Color(0xFF777777),
            onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SalesPage(),
              ),
            );
          },
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _actionCard(
            title: 'Transfer',
            subtitle: 'Pindah Stok',
            icon: Icons.swap_horiz_rounded,
            iconColor: orange,
            onTap: _showTransferDialog,
          ),
        ),
      ],
    );
  }

  Widget _actionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 18,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: grey,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: dark,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: grey,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FILTER
  Widget _buildFilter() {
    final filters = ['Semua', 'Masuk', 'Keluar', 'Transfer'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 19,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? orange : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isSelected
                        ? orange
                        : const Color(0xFFE8E8E8),
                  ),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : dark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // TRANSACTION TITLE
  Widget _buildTransactionTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Transaksi Terakhir',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              selectedFilter = 'Semua';
              _searchController.clear();
            });
          },
          child: Text(
            'Lihat Semua',
            style: TextStyle(
              color: orange,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // TRANSACTION LIST
  Widget _buildTransactionList() {
    final data = filteredTransactions;

    if (data.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Icon(Icons.search_off, size: 40, color: grey),
            const SizedBox(height: 10),
            Text(
              'Transaksi tidak ditemukan',
              style: TextStyle(color: grey, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      children: data.map((item) {
        return _transactionCard(item);
      }).toList(),
    );
  }

  Widget _transactionCard(Map<String, dynamic> item) {
    final type = item['type'];

    Color typeColor = orange;

    if (type == 'Masuk') {
      typeColor = Colors.green;
    } else if (type == 'Keluar') {
      typeColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: orange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'],
                      style: TextStyle(
                        color: dark,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['code'],
                      style: TextStyle(color: grey, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    color: typeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.store_outlined, color: grey, size: 14),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  item['store'],
                  style: TextStyle(color: grey, fontSize: 10),
                ),
              ),
              Text(
                item['quantity'],
                style: TextStyle(
                  color: dark,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Text(
                'Ref: ${item['reference']}',
                style: TextStyle(color: grey, fontSize: 10),
              ),
              const Spacer(),
              Text(
                item['time'],
                style: TextStyle(color: grey, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: OutlinedButton(
              onPressed: () => _showTransactionDetail(item),
              style: OutlinedButton.styleFrom(
                foregroundColor: orange,
                side: BorderSide(color: orange.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Text(
                'Lihat Detail',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // POPUP TRANSFER SESUAI FIGMA
  void _showTransferDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1EA),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        color: orange,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Spart-Track',
                        style: TextStyle(
                          color: orange,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // ICON TRANSFER
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: const Color(0xFF292929),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.question_mark_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    Positioned(
                      right: -9,
                      bottom: -8,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: orange,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.swap_horiz_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),
                Text(
                  'Pilih Jenis Transfer',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dark,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Silakan pilih aktivitas transfer stok yang ingin Anda lakukan saat ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: grey,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 25),

                // BUTTON KIRIM & TERIMA
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 47,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TransferSendPage(),
                            ),
                          );
                          },
                          icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                          label: const Text('Kirim'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: orange,
                            side: BorderSide(color: orange),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 47,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TransferReceivePage(),
                            ),
                          );
                          },
                          icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                          label: const Text('Terima'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: dark,
                            side: const BorderSide(color: Color(0xFFDDDDDD)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ),
        );
      },
    );
  }

  // DETAIL TRANSAKSI SEMENTARA
  void _showTransactionDetail(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Detail Transaksi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Kode', item['code']),
              _detailRow('Sparepart', item['name']),
              _detailRow('Jenis', item['type']),
              _detailRow('Toko', item['store']),
              _detailRow('Referensi', item['reference']),
              _detailRow('Jumlah', item['quantity']),
              _detailRow('Waktu', item['time']),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Tutup', style: TextStyle(color: orange)),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 85,
            child: Text(
              title,
              style: TextStyle(color: grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: dark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
