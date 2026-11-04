import 'package:flutter/material.dart';

import '../../auth/data/auth_api.dart';
import '../../auth/models/user_model.dart';
import '../../auth/presentation/login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color orange = Color(0xFFFF6B2C);
  static const Color dark = Color(0xFF252525);

  UserModel? user;
  bool isLoading = true;
  bool isLoggingOut = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await AuthApi.getUser();

      if (response['success'] != true) {
        throw Exception('Gagal mengambil data profil.');
      }

      final data = Map<String, dynamic>.from(response['data']);
      final loadedUser = UserModel.fromJson(data);

      if (!mounted) return;

      setState(() {
        user = loadedUser;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari Spart-Track?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => isLoggingOut = true);

    try {
      await AuthApi.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoggingOut = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: _buildContent(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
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
              Icons.person_outline,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Profil',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
          ),
          IconButton(
            onPressed: _loadProfile,
            icon: const Icon(Icons.refresh_rounded),
            color: dark,
            tooltip: 'Muat ulang profil',
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: orange),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 42,
              ),
              const SizedBox(height: 12),
              const Text(
                'Profil gagal dimuat',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });
                  _loadProfile();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (user == null) {
      return const Center(child: Text('Data profil tidak tersedia.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileCard(),
          const SizedBox(height: 24),
          _buildSectionTitle('Akun Saya'),
          const SizedBox(height: 10),
          _buildMenuCard([
            _buildMenuItem(
              icon: Icons.person_outline,
              title: 'Informasi Pribadi',
              subtitle: 'Lihat informasi akun',
              onTap: () => _showInfo(
                'Informasi Pribadi',
                'Nama: ${user!.name}\nEmail: ${user!.email}\nID Pegawai: ${user!.idPegawai ?? "-"}',
              ),
            ),
            _buildMenuDivider(),
            _buildMenuItem(
              icon: Icons.security_outlined,
              title: 'Keamanan Akun',
              subtitle: 'Pengaturan keamanan akun',
              onTap: () => _showInfo(
                'Keamanan Akun',
                'Pengaturan keamanan akan tersedia pada pengembangan berikutnya.',
              ),
            ),
            if (user!.isAdmin) ...[
              _buildMenuDivider(),
              _buildMenuItem(
                icon: Icons.manage_accounts_outlined,
                title: 'Kelola Akun Pegawai',
                subtitle: 'Pengelolaan akun pengguna',
                onTap: () => _showInfo(
                  'Kelola Akun Pegawai',
                  'Fitur pengelolaan akun pegawai akan kita buat berikutnya.',
                ),
              ),
            ],
          ]),
          const SizedBox(height: 24),
          _buildSectionTitle('Lainnya'),
          const SizedBox(height: 10),
          _buildMenuCard([
            _buildMenuItem(
              icon: Icons.notifications_none_rounded,
              title: 'Notifikasi',
              subtitle: 'Pengaturan pemberitahuan',
              onTap: () => _showInfo(
                'Notifikasi',
                'Pengaturan notifikasi akan tersedia berikutnya.',
              ),
            ),
            _buildMenuDivider(),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: 'Tentang Spart-Track',
              subtitle: 'Informasi aplikasi',
              onTap: () => _showInfo(
                'Tentang Spart-Track',
                'Aplikasi manajemen inventaris sparepart.',
              ),
            ),
            _buildMenuDivider(),
            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'Bantuan',
              subtitle: 'Informasi bantuan aplikasi',
              onTap: () => _showInfo(
                'Bantuan',
                'Hubungi administrator jika membutuhkan bantuan.',
              ),
            ),
          ]),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: isLoggingOut ? null : _logout,
              icon: isLoggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout_rounded),
              label: Text(isLoggingOut ? 'Sedang Keluar...' : 'Keluar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Color(0xFFFFD5D5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Spart-Track • Inventory Management',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EAF0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: const Color(0xFFFFEEE8),
            child: Text(
              user!.name.isNotEmpty
                  ? user!.name[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: orange,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Text(
            user!.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            user!.email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEEE8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user!.primaryRole ?? 'Pengguna',
              style: const TextStyle(
                color: orange,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: dark,
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9EAF0)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFFFEEE8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: orange, size: 21),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 10, color: Colors.grey),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Widget _buildMenuDivider() {
    return const Divider(
      height: 1,
      indent: 50,
      color: Color(0xFFEDEFF3),
    );
  }

  void _showInfo(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
