import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).padding.top + 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Qoidalar',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Vazifalarni to\'g\'ri bajaring',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              _RuleCard(
                number: '01',
                title: 'Vazifani o\'z vaqtida bajaring',
                description:
                    'Belgilangan vaqt ichida vazifani bajaring. Kechikish uchun jarima qo\'llaniladi.',
                icon: Icons.schedule_rounded,
                color: AppTheme.accentBlue,
              ),
              _RuleCard(
                number: '02',
                title: 'Vazifani to\'liq bajaring',
                description:
                    'Barcha kerakli amallarni bajaring va ishni tugating.',
                icon: Icons.check_circle_rounded,
                color: AppTheme.success,
              ),
              _RuleCard(
                number: '03',
                title: 'Rasmga oling',
                description:
                    'Vazifa bajarilgandan so\'ng rasmga oling va tizimga yuklang.',
                icon: Icons.camera_alt_rounded,
                color: AppTheme.accentCyan,
              ),
              _RuleCard(
                number: '04',
                title: 'Birinchi bo\'lib bajaring',
                description:
                    'Kim birinchi bo\'lib topshiriqni topshirsa, ko\'proq ball oladi.',
                icon: Icons.emoji_events_rounded,
                color: AppTheme.warning,
              ),
              _RuleCard(
                number: '05',
                title: 'Qarzdorlik qilmang',
                description:
                    'O\'tkazib yuborilgan vazifalar hisobga olib boriladi. Ko\'p qarzdorlik yomon natija.',
                icon: Icons.warning_rounded,
                color: AppTheme.danger,
              ),
              _RuleCard(
                number: '06',
                title: 'Uy egasining qarorlari',
                description:
                    'Uy egasi vazifalarni taqsimlash va jarimalar belgilash huquqiga ega.',
                icon: Icons.admin_panel_settings_rounded,
                color: AppTheme.bathColor,
              ),
              const SizedBox(height: 100),
            ]),
          ),
        ],
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const _RuleCard({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.glassWhiteMid),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
