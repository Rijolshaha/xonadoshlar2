import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common_widgets.dart';
import '../auth/login_screen.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = AppData.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildProfileHeader(context, me),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: StatMiniCard(
                          label: 'Bajarildi',
                          value: '${me.tasksCompleted}',
                          color: AppTheme.success,
                          icon: Icons.check_circle_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatMiniCard(
                          label: 'O\'tkazildi',
                          value: '${me.tasksMissed}',
                          color: AppTheme.danger,
                          icon: Icons.cancel_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatMiniCard(
                          label: 'Kech',
                          value: '${me.tasksLate}',
                          color: AppTheme.warning,
                          icon: Icons.warning_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Settings sections
                  _buildSection('Sozlamalar', [
                    _SettingsItem(
                      icon: Icons.notifications_outlined,
                      label: 'Bildirishnomalar',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.palette_outlined,
                      label: 'Mavzu',
                      trailing:
                          _TrailingChip(label: 'Qorong\'u'),
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.language_outlined,
                      label: 'Til',
                      trailing: _TrailingChip(label: "O'zbek"),
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildSection('Uy', [
                    _SettingsItem(
                      icon: Icons.home_outlined,
                      label: AppData.house.name,
                      subtitle: '${AppData.house.members.length} a\'zo',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.vpn_key_outlined,
                      label: 'Taklif kodi',
                      trailing: GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(
                              text: AppData.house.inviteCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Kod nusxalandi!'),
                              backgroundColor: AppTheme.bgCard,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12)),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.accentBlue.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color:
                                    AppTheme.accentBlue.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppData.house.inviteCode,
                                style: const TextStyle(
                                  color: AppTheme.accentBlueLight,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.copy_rounded,
                                  color: AppTheme.accentBlueLight,
                                  size: 14),
                            ],
                          ),
                        ),
                      ),
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.person_add_outlined,
                      label: 'A\'zo qo\'shish',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildSection('Ilova', [
                    _SettingsItem(
                      icon: Icons.info_outline_rounded,
                      label: 'Ilova haqida',
                      onTap: () {},
                    ),
                    _SettingsItem(
                      icon: Icons.star_outline_rounded,
                      label: 'Baholash',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 16),
                  // Logout
                  GestureDetector(
                    onTap: () async {
                      await AuthService.logout();
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.danger.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppTheme.danger.withOpacity(0.3)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout_rounded,
                              color: AppTheme.danger, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Chiqish',
                            style: TextStyle(
                              color: AppTheme.danger,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, Member me) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D1A2E), AppTheme.bgDark],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: AppTheme.cardDecoration(borderRadius: 10),
                child: const Icon(Icons.edit_outlined,
                    color: AppTheme.textSecondary, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              MemberAvatar(member: me, size: 68, showBorder: true),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      me.name,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${me.username}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            AppTheme.accentBlue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppTheme.accentBlue
                                .withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.home_rounded,
                              color: AppTheme.accentBlueLight,
                              size: 12),
                          const SizedBox(width: 4),
                          Text(
                            AppData.house.name,
                            style: const TextStyle(
                              color: AppTheme.accentBlueLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _CircleProgressSmall(
                  percentage: me.completionRate / 100,
                  color: me.avatarColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: AppTheme.cardDecoration(),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast)
                    const Divider(
                        height: 1,
                        color: AppTheme.glassWhiteMid,
                        indent: 52),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsItem({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.glassWhite,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon,
                  color: AppTheme.textSecondary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right_rounded,
                    color: AppTheme.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

class _TrailingChip extends StatelessWidget {
  final String label;

  const _TrailingChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.glassWhiteMid,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: AppTheme.textSecondary, fontSize: 12),
      ),
    );
  }
}

class _CircleProgressSmall extends StatelessWidget {
  final double percentage;
  final Color color;

  const _CircleProgressSmall(
      {required this.percentage, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            children: [
              CustomPaint(
                size: const Size(56, 56),
                painter: _ArcPainter(
                    percentage: percentage,
                    color: color,
                    strokeWidth: 5),
              ),
              Center(
                child: Text(
                  '${(percentage * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Natija',
          style: TextStyle(
              color: AppTheme.textMuted, fontSize: 10),
        ),
      ],
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double percentage;
  final Color color;
  final double strokeWidth;

  _ArcPainter(
      {required this.percentage,
      required this.color,
      required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.glassWhiteMid
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5707963267948966,
      percentage * 2 * 3.14159,
      false,
      Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_) => true;
}
