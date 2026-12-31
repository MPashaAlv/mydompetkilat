import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';
import '../ui.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.transactions,
    required this.hidden,
    required this.toggleHidden,
    required this.dark,
    required this.setDark,
  });

  final Box<TransactionModel> transactions;
  final bool hidden;
  final VoidCallback toggleHidden;
  final bool dark;
  final Future<void> Function(bool dark) setDark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurfaceVariant;
    return ValueListenableBuilder(
      valueListenable: transactions.listenable(),
      builder: (context, box, _) {
        final categoryCount = box.values
            .map((tx) => tx.category)
            .toSet()
            .length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: [
            const SectionHeading(
              'Profil pengguna',
              subtitle: 'Kelola akun dan preferensi aplikasimu',
            ),
            const SizedBox(height: 14),
            Container(
              decoration: panel(context),
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      const AppMascot(size: 82),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sahabat DompetKilat',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: teal.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 13,
                                    color: teal,
                                  ),
                                  SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      'Smart Financial Companion',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: teal,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Catatan keuangan tersimpan aman di perangkatmu.',
                              style: TextStyle(fontSize: 11.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(
                        alpha: .6,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _Stat(
                            label: 'Transaksi',
                            value: '${box.length}',
                            icon: Icons.receipt_long_outlined,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: Theme.of(context).dividerColor,
                        ),
                        Expanded(
                          child: _Stat(
                            label: 'Kategori',
                            value: '$categoryCount',
                            icon: Icons.category_outlined,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: Theme.of(context).dividerColor,
                        ),
                        Expanded(
                          child: _Stat(
                            label: 'Privasi',
                            value: hidden ? 'Aktif' : 'Nonaktif',
                            icon: hidden
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: panel(context),
              clipBehavior: Clip.antiAlias,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: Row(
                        children: [
                          Text(
                            'Preferensi',
                            style: TextStyle(
                              color: muted,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SwitchListTile(
                      secondary: _SettingIcon(
                        icon: dark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                      ),
                      title: const Text(
                        'Mode gelap',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        dark ? 'Tema gelap aktif' : 'Tema terang aktif',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      value: dark,
                      onChanged: setDark,
                    ),
                    Divider(height: 1, color: Theme.of(context).dividerColor),
                    SwitchListTile(
                      secondary: _SettingIcon(
                        icon: hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      title: const Text(
                        'Mode privasi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Sembunyikan seluruh nominal keuangan',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      value: hidden,
                      onChanged: (_) => toggleHidden(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: panel(context),
              clipBehavior: Clip.antiAlias,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    ListTile(
                      leading: const _SettingIcon(
                        icon: Icons.info_outline_rounded,
                      ),
                      title: const Text(
                        'Tentang aplikasi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'DompetKilat • Smart Financial Companion',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: muted),
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'DompetKilat',
                        applicationVersion: '0.1.0',
                        applicationIcon: const AppMascot(size: 56),
                        children: const [
                          SizedBox(height: 8),
                          Text(
                            'Aplikasi pencatatan keuangan pribadi dengan penyimpanan lokal Hive. Kelola pemasukan, pengeluaran, dan anggaran bulananmu dengan cepat.',
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: Theme.of(context).dividerColor),
                    ListTile(
                      leading: const _SettingIcon(
                        icon: Icons.lock_outline_rounded,
                      ),
                      title: const Text(
                        'Data lokal & aman',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Semua data tersimpan di perangkat tanpa server.',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      trailing: Icon(
                        Icons.verified_user_outlined,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});
  final String label, value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: teal.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: teal, size: 20),
  );
}
