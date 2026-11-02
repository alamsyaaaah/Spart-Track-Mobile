
import 'package:flutter/material.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  static const orange = Color(0xFFFF6B2C);
  static const background = Color(0xFFF7F8FC);

  String selectedStore = 'Semua toko';
  String searchText = '';
  String sortBy = 'Nama A-Z';

  final stores = ['Semua toko', 'Puspowarno', 'Kalibanteng'];

  final List<Map<String, dynamic>> stockItems = [
    {
      'name': 'Oli Mesin',
      'code': 'SP001',
      'store': 'Puspowarno',
      'qty': 20,
    },
    {
      'name': 'Kampas Rem Depan',
      'code': 'SP002',
      'store': 'Puspowarno',
      'qty': 20,
    },
    {
      'name': 'Busi NGK',
      'code': 'SP003',
      'store': 'Kalibanteng',
      'qty': 20,
    },
    {
      'name': 'Filter Oli',
      'code': 'SP004',
      'store': 'Puspowarno',
      'qty': 20,
    },
    {
      'name': 'Kapan Rem Depan',
      'code': 'SP005',
      'store': 'Puspowarno',
      'qty': 16,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredItems = stockItems.where((item) {
      final matchesStore = selectedStore == 'Semua toko' ||
          item['store'] == selectedStore;

      final query = searchText.toLowerCase();
      final matchesSearch = item['name'].toString().toLowerCase().contains(query) ||
          item['code'].toString().toLowerCase().contains(query);

      return matchesStore && matchesSearch;
    }).toList();

    if (sortBy == 'Nama A-Z') {
      filteredItems.sort((a, b) => a['name'].compareTo(b['name']));
    } else if (sortBy == 'Stok terbanyak') {
      filteredItems.sort((a, b) => b['qty'].compareTo(a['qty']));
    } else {
      filteredItems.sort((a, b) => a['qty'].compareTo(b['qty']));
    }

    final totalStock = filteredItems.fold<int>(
      0,
      (sum, item) => sum + (item['qty'] as int),
    );

    return Container(
      color: background,
      child: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 5, 18, 20),
                children: [
                  _searchField(),
                  const SizedBox(height: 18),
                  _storeFilter(),
                  const SizedBox(height: 23),
                  const Text(
                    'Ringkasan Stok',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _summary(totalStock, filteredItems.length),
                  const SizedBox(height: 23),
                  _listHeader(),
                  const SizedBox(height: 10),
                  if (filteredItems.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        'Sparepart tidak ditemukan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    ...filteredItems.map(_stockCard),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Icon(Icons.inventory_2, color: orange, size: 28),
          SizedBox(width: 10),
          Text(
            'Stok',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          Spacer(),
          Icon(Icons.notifications_none, size: 25),
          SizedBox(width: 15),
          CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFFB94B19),
            child: Icon(Icons.person_outline, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFE8E9EE)),
      ),
      child: TextField(
        onChanged: (value) => setState(() => searchText = value),
        decoration: const InputDecoration(
          hintText: 'Cari Part No, SKU Onderdil, atau Rak...',
          hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
          prefixIcon: Icon(Icons.search, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _storeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lokasi toko',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: stores.map((store) {
              final selected = selectedStore == store;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(store),
                  selected: selected,
                  onSelected: (_) => setState(() => selectedStore = store),
                  selectedColor: const Color(0xFFFFEEE8),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    color: selected ? orange : Colors.black87,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: selected ? orange : const Color(0xFFE8E9EE),
                  ),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _summary(int totalStock, int totalTypes) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 15),
      decoration: _decoration(),
      child: Row(
        children: [
          Expanded(
            child: _summaryItem(
              'JENIS SPAREPART',
              '$totalTypes Jenis',
              Icons.location_on_outlined,
            ),
          ),
          Container(width: 1, height: 40, color: const Color(0xFFEDEEF2)),
          const SizedBox(width: 15),
          Expanded(
            child: _summaryItem(
              'TOTAL UNIT STOK',
              '$totalStock Unit',
              Icons.warehouse_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, String value, IconData icon) {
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

  Widget _listHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Daftar Sparepart',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
        const Icon(Icons.sort, size: 16, color: Colors.grey),
        const SizedBox(width: 5),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: sortBy,
            isDense: true,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
            items: const [
              DropdownMenuItem(value: 'Nama A-Z', child: Text('Nama A-Z')),
              DropdownMenuItem(
                value: 'Stok terbanyak',
                child: Text('Stok terbanyak'),
              ),
              DropdownMenuItem(
                value: 'Stok terendah',
                child: Text('Stok terendah'),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => sortBy = value);
            },
          ),
        ),
      ],
    );
  }

  Widget _stockCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
      decoration: _decoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Barcode: ${item['code']}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  'Toko: ${item['store']}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            '${item['qty']}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 4),
          const Text('unit', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: const Color(0xFFE9EAF0)),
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
