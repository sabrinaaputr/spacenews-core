import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  // Catatan: ini contoh data statis. Untuk produksi sebaiknya
  // simpan notifikasi di collection Firestore "notifications"
  // dan tampilkan dengan StreamBuilder seperti FavoriteScreen.
  final List<Map<String, String>> _notifications = const [
    {
      'title': 'Berita Baru Tersedia',
      'subtitle': 'Lihat headline antariksa terbaru hari ini',
      'time': '2 menit lalu',
    },
    {
      'title': 'Update Aplikasi',
      'subtitle': 'SpaceNews Core mendapatkan tampilan baru',
      'time': '1 jam lalu',
    },
    {
      'title': 'Misi Luar Angkasa',
      'subtitle': 'Peluncuran roket terbaru akan segera dimulai',
      'time': 'Kemarin',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _notifications.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF0B1B3A),
              child: Icon(Icons.notifications, color: Colors.white),
            ),
            title: Text(item['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item['subtitle']!),
            trailing: Text(item['time']!,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          );
        },
      ),
    );
  }
}
