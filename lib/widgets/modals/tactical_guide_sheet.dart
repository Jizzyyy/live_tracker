import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/ui_helpers.dart';

class TacticalGuideSheet extends ConsumerWidget {
  const TacticalGuideSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    return EditorialSheetContainer(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialSheetHeader(
              title: s.tacticalGuideTitle,
              subtitle: s.tacticalGuideSubtitle,
              icon: Icons.menu_book_rounded,
              trailing: IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: colors.inkSecondary,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(height: 14),
            Divider(color: colors.hairlineBorder),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _GuideCard(
                    icon: Icons.radar_rounded,
                    iconColor: colors.inkPrimary,
                    title: '1. Radar Peta & Auto-Follow',
                    description:
                        'Kamera otomatis mengikuti posisi GPS Anda secara real-time. Jika Anda menggeser peta manual, ketuk pill "Ikuti Lokasi" atau tombol auto-center di pojok kanan bawah untuk mengunci kembali ke pusat.',
                  ),
                  _GuideCard(
                    icon: Icons.groups_rounded,
                    iconColor: colors.statusWarning,
                    title: '2. Identitas & Pelacakan Kelompok',
                    description:
                        'Atur Nama Panggilan / Callsign Anda di menu Pengaturan. Peta secara otomatis menampilkan posisi GPS real-time, heading arah, tingkat baterai, dan jarak relatif seluruh rekan konvoi secara presisi.',
                  ),
                  _GuideCard(
                    icon: Icons.campaign_rounded,
                    iconColor: colors.inkPrimary,
                    title: '3. Quick Pings & Obrolan Taktis',
                    description:
                        'Saat berkendara tanpa sempat mengetik, gunakan tombol Megafon untuk menyiarkan instruksi instan 1-ketuk (Regroup, Bahaya, Bensin, Belok, Istirahat) dengan nada akustik khusus. Gunakan Room Chat untuk koordinasi pesan teks antar anggota.',
                  ),
                  _GuideCard(
                    icon: Icons.sos_rounded,
                    iconColor: colors.statusDanger,
                    title: '4. Keselamatan SOS & Geofence Bahaya',
                    description:
                        '• Tombol SOS di menu Pengaturan menyiarkan sirene akustik dan banner darurat ke seluruh anggota room saat terjadi kendala.\n'
                        '• Watchdog Bahaya: Jika ada anggota yang menandai titik bahaya (lubang, longsor, licin), aplikasi akan membunyikan alarm otomatis saat Anda mendekati radius 150 meter.\n'
                        '• Watchdog Pemisahan: Memberi peringatan jika Anda terpisah > 500m dari rekan terdekat.',
                  ),
                  _GuideCard(
                    icon: Icons.undo_rounded,
                    iconColor: colors.statusWarning,
                    title: '5. Navigasi Pulang (Backtracking)',
                    description:
                        'Kehilangan arah di pedalaman atau jalan hutan? Aktifkan tombol Backtrack di header untuk membalikkan jejak rekam GPS Anda menjadi rute pulang menuju titik awal, lengkap dengan deteksi deviasi keluar jalur (Off-Trail > 80m).',
                  ),
                  _GuideCard(
                    icon: Icons.battery_charging_full_rounded,
                    iconColor: colors.statusOnline,
                    title: '6. Smart Auto-Pause & Battery Guard',
                    description:
                        '• Smart Auto-Pause: Otomatis membekukan penghitung durasi saat berhenti di lampu merah atau istirahat agar kecepatan rata-rata tidak terdistorsi.\n'
                        '• Smart Battery Guard: Otomatis beralih ke Mode Hemat Data (interval GPS 5s) saat baterai perangkat turun di bawah 20%.\n'
                        '• Offline Queue: Hingga 50 paket koordinat otomatis disimpan saat sinyal seluler putus dan dikirim seketika saat terhubung kembali.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            EditorialPillButton(
              label: s.iUnderstand,
              expand: true,
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  const _GuideCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: EditorialCard(
        elevated: true,
        borderRadius: AppTheme.borderRadiusInner,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.title(
                      fontSize: 14,
                      color: colors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTextStyles.body(
                      fontSize: 12.5,
                      color: colors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
