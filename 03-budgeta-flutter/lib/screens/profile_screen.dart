import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../state/finance_provider.dart';
import '../state/profile_provider.dart';
import '../state/settings_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _bioController = TextEditingController();
  bool _hasInitialized = false;
  bool _isLoginMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      final profile = context.read<ProfileProvider>();
      if (profile.isLoggedIn) {
        _nameController.text = profile.name;
        _emailController.text = profile.email;
        _addressController.text = profile.address;
        _bioController.text = profile.bio;
      }
      _isLoginMode = profile.hasAccount;
      _hasInitialized = true;
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;

    final profile = context.read<ProfileProvider>();
    await profile.updateProfile(
      name: profile.name.isEmpty ? _nameController.text : profile.name,
      email: profile.email.isEmpty ? _emailController.text : profile.email,
      address: profile.address.isEmpty ? _addressController.text : profile.address,
      bio: profile.bio.isEmpty ? _bioController.text : profile.bio,
      photoPath: picked.path,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto profil berhasil diperbarui')));
      setState(() {});
    }
  }

  Future<void> _submit(BuildContext context, ProfileProvider profile) async {
    if (!_formKey.currentState!.validate()) return;

    if (profile.isLoggedIn) {
      await profile.updateProfile(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text.isNotEmpty ? _passwordController.text : null,
        address: _addressController.text,
        bio: _bioController.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil diperbarui')));
      }
      return;
    }

    if (_isLoginMode) {
      final success = await profile.login(email: _emailController.text, password: _passwordController.text);
      if (success) {
        await context.read<FinanceProvider>().load();
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Berhasil masuk' : 'Email atau password salah')));
      }
      return;
    }

    final success = await profile.register(name: _nameController.text, email: _emailController.text, password: _passwordController.text);
    if (success) {
      await context.read<FinanceProvider>().load();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Akun berhasil dibuat dan masuk' : 'Pendaftaran gagal')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final profile = context.watch<ProfileProvider>();
    final isLoginMode = !profile.isLoggedIn && _isLoginMode;
    final formTitle = profile.isLoggedIn ? 'Edit Profil' : isLoginMode ? 'Masuk ke Budgeta' : 'Daftar Budgeta';
    final buttonLabel = profile.isLoggedIn ? 'Simpan Perubahan' : isLoginMode ? 'Masuk' : 'Daftar';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      backgroundImage: profile.photoPath.isNotEmpty ? FileImage(File(profile.photoPath)) : null,
                      child: profile.photoPath.isEmpty ? const Icon(Icons.person_rounded, size: 32, color: Colors.white) : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickPhoto,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: Icon(Icons.camera_alt_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.isLoggedIn ? profile.name : 'Belum masuk', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(profile.isLoggedIn ? profile.email : 'Silakan masuk atau daftar untuk menyimpan data.', style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                    if (profile.isLoggedIn && profile.bio.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(profile.bio, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(formTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (!isLoginMode && !profile.isLoggedIn) ...[
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Nama', prefixIcon: Icon(Icons.person_outline_rounded)),
                        validator: (value) => (value == null || value.trim().isEmpty) ? 'Nama tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Email tidak boleh kosong';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) return 'Format email tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(labelText: 'Alamat', prefixIcon: Icon(Icons.home_outlined)),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _bioController,
                      decoration: const InputDecoration(labelText: 'Bio / Catatan', prefixIcon: Icon(Icons.edit_note_outlined)),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(labelText: profile.isLoggedIn ? 'Password baru (opsional)' : 'Password', prefixIcon: const Icon(Icons.lock_outline_rounded)),
                      obscureText: true,
                      validator: (value) {
                        if (!profile.isLoggedIn && (value == null || value.isEmpty)) return 'Password tidak boleh kosong';
                        if (value != null && value.isNotEmpty && value.length < 6) return 'Password minimal 6 karakter';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => _submit(context, profile), child: Text(buttonLabel))),
                    if (!profile.isLoggedIn) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final success = await context.read<ProfileProvider>().loginWithGoogle(name: 'Pengguna Google', email: 'user@gmail.com');
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Berhasil masuk dengan Google' : 'Login gagal')));
                            }
                          },
                          icon: const Icon(Icons.g_mobiledata_rounded),
                          label: const Text('Masuk dengan Google'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final success = await context.read<ProfileProvider>().loginWithGoogle(name: 'Tamu', email: 'guest@budgeta.app');
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil masuk sebagai tamu')));
                            }
                          },
                          icon: const Icon(Icons.person_outline_rounded),
                          label: const Text('Masuk sebagai tamu'),
                        ),
                      ),
                    ],
                    if (!profile.isLoggedIn) ...[
                      const SizedBox(height: 8),
                      TextButton(onPressed: () => setState(() => _isLoginMode = !_isLoginMode), child: Text(_isLoginMode ? 'Belum punya akun? Daftar sekarang' : 'Sudah punya akun? Masuk')),
                    ],
                    if (profile.isLoggedIn) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.logout_rounded),
                        onPressed: () async {
                          await context.read<ProfileProvider>().logout();
                          await context.read<FinanceProvider>().load();
                          setState(() => _isLoginMode = true);
                        },
                        label: const Text('Logout'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Mode Gelap'),
                  subtitle: Text(settings.isDark ? 'Aktifkan mode terang' : 'Aktifkan mode gelap'),
                  value: settings.isDark,
                  secondary: const Icon(Icons.dark_mode_rounded),
                  onChanged: (_) => context.read<SettingsProvider>().toggle(),
                ),
                const Divider(height: 1),
                const ListTile(leading: Icon(Icons.info_outline_rounded), title: Text('Versi Aplikasi'), subtitle: Text('1.0.0')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
