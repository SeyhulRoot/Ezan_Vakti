import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _cityController.text = settings.city;
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _saveCity() {
    final newCity = _cityController.text.trim();
    if (newCity.isNotEmpty) {
      ref.read(settingsProvider.notifier).updateCity(newCity, 'Turkey');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Şehir $newCity olarak güncellendi")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ayarlar"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Görünüm",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            context,
            icon: Icons.dark_mode_outlined,
            title: "Karanlık Mod",
            trailing: Switch(
              value: settings.theme == 'dark',
              onChanged: (val) {
                ref.read(settingsProvider.notifier).updateSettings(
                  settings.copyWith(theme: val ? 'dark' : 'light'),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          const Text(
             "Bildirimler",
             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            context,
            icon: Icons.notifications_none_rounded,
            title: "Bildirimleri Aç",
            trailing: Switch(
              value: settings.notificationsEnabled,
              onChanged: (val) {
                 ref.read(settingsProvider.notifier).updateSettings(
                  settings.copyWith(notificationsEnabled: val),
                );
              },
            ),
          ),
          if (settings.notificationsEnabled)
           Padding(
             padding: const EdgeInsets.only(top: 10),
             child: _buildSettingsTile(
              context,
              icon: Icons.timer_outlined,
              title: "Vaktinden Önce",
              subtitle: "${settings.notificationAdvanceMinutes} dakika önce",
              onTap: () {
                // TODO: Add dialog
              },
                       ),
           ),

          const SizedBox(height: 24),
          const Text(
             "Konum",
             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.dividerColor.withOpacity(0.5)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cityController,
                        decoration: const InputDecoration(
                          hintText: "Şehir Ara...",
                          prefixIcon: Icon(Icons.search),
                          filled: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _saveCity,
                      icon: const Icon(Icons.check),
                    ),
                  ],
                ),
                const Divider(height: 24),
                InkWell(
                  onTap: () async {
                    final city = await ref.read(locationServiceProvider).getCurrentCity();
                    if (!mounted) return;
                    
                    if (city != null) {
                      _cityController.text = city;
                      _saveCity();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Konum bulunamadı.")),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8),
                    child: Row(
                      children: [
                        Icon(Icons.my_location, color: theme.colorScheme.primary),
                        const SizedBox(width: 12),
                        const Text("Mevcut Konumu Kullan", style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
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

  Widget _buildSettingsTile(BuildContext context, {required IconData icon, required String title, String? subtitle, Widget? trailing, VoidCallback? onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.5)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}
