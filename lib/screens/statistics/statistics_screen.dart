import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common_widgets.dart';
import 'member_detail_screen.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalCompleted =
        AppData.members.fold<int>(0, (s, m) => s + m.tasksCompleted);
    final totalMissed =
        AppData.members.fold<int>(0, (s, m) => s + m.tasksMissed);
    final totalTasks = AppData.members.fold<int>(0, (s, m) => s + m.tasksTotal);
    final rate = totalTasks == 0 ? 0.0 : (totalCompleted / totalTasks * 100);

    final sortedMembers = [...AppData.members]
      ..sort((a, b) => b.completionRate.compareTo(a.completionRate));

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).padding.top + 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statistika',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Faoliyat tahlili',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Overall stats
                  _buildOverallCard(totalCompleted, totalMissed, rate),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Umumiy'),
                  Tab(text: 'A\'zolar'),
                  Tab(text: 'Kategoriya'),
                ],
                labelColor: AppTheme.accentBlueLight,
                unselectedLabelColor: AppTheme.textMuted,
                labelStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                indicator: BoxDecoration(
                  border: Border(
                    bottom:
                        BorderSide(color: AppTheme.accentBlueLight, width: 2),
                  ),
                ),
                dividerColor: AppTheme.glassWhiteMid,
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _OverallTab(
                totalCompleted: totalCompleted,
                totalMissed: totalMissed,
                rate: rate,
                sortedMembers: sortedMembers),
            _MembersTab(members: sortedMembers),
            _CategoriesTab(categories: AppData.categories),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallCard(int completed, int missed, double rate) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F2040), Color(0xFF0A1830)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentBlue.withOpacity(0.15),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular indicator
          _CircleProgress(
            percentage: rate / 100,
            color: AppTheme.accentBlueLight,
            size: 80,
            label: '${rate.toStringAsFixed(0)}%',
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Umumiy bajarilish',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _StatDot(
                        color: AppTheme.success,
                        label: 'Bajarildi',
                        value: completed),
                    const SizedBox(width: 16),
                    _StatDot(
                        color: AppTheme.danger,
                        label: 'O\'tkazildi',
                        value: missed),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: rate / 100,
                    backgroundColor: AppTheme.glassWhiteMid,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppTheme.accentBlueLight),
                    minHeight: 6,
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

// ─── Overall Tab ──────────────────────────────────────────
class _OverallTab extends StatelessWidget {
  final int totalCompleted;
  final int totalMissed;
  final double rate;
  final List<Member> sortedMembers;

  const _OverallTab({
    required this.totalCompleted,
    required this.totalMissed,
    required this.rate,
    required this.sortedMembers,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(title: 'Eng faol a\'zolar'),
        const SizedBox(height: 12),
        ...sortedMembers
            .asMap()
            .entries
            .map((e) => _LeaderboardCard(rank: e.key + 1, member: e.value)),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Kategoriya holati'),
        const SizedBox(height: 12),
        ...AppData.categories.map((c) => _CategoryStatRow(category: c)),
      ],
    );
  }
}

// ─── Members Tab ──────────────────────────────────────────
class _MembersTab extends StatelessWidget {
  final List<Member> members;

  const _MembersTab({required this.members});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: members.length,
      itemBuilder: (context, i) => _MemberStatCard(member: members[i]),
    );
  }
}

// ─── Categories Tab ───────────────────────────────────────
class _CategoriesTab extends StatelessWidget {
  final List<ChoreCategory> categories;

  const _CategoriesTab({required this.categories});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: categories.length,
      itemBuilder: (context, i) => _CategoryDetailCard(category: categories[i]),
    );
  }
}

// ─── Widgets ──────────────────────────────────────────────
class _CircleProgress extends StatelessWidget {
  final double percentage;
  final Color color;
  final double size;
  final String label;

  const _CircleProgress({
    required this.percentage,
    required this.color,
    required this.size,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _CirclePainter(
                percentage: percentage, color: color, strokeWidth: 6),
          ),
          Center(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: size * 0.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  final double percentage;
  final Color color;
  final double strokeWidth;

  _CirclePainter(
      {required this.percentage,
      required this.color,
      required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.glassWhiteMid
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5707963267948966, // -π/2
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

class _StatDot extends StatelessWidget {
  final Color color;
  final String label;
  final int value;

  const _StatDot(
      {required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$value $label',
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}

class _LeaderboardCard extends StatelessWidget {
  final int rank;
  final Member member;

  const _LeaderboardCard({required this.rank, required this.member});

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFFD700),
      const Color(0xFFC0C0C0),
      const Color(0xFFCD7F32),
    ];
    final rankColor = rank <= 3 ? colors[rank - 1] : AppTheme.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: rankColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          MemberAvatar(member: member, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${member.tasksCompleted} bajarildi',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _CircleProgress(
            percentage: member.completionRate / 100,
            color: member.avatarColor,
            size: 48,
            label: '${member.completionRate.toStringAsFixed(0)}%',
          ),
        ],
      ),
    );
  }
}

class _MemberStatCard extends StatelessWidget {
  final Member member;

  const _MemberStatCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MemberDetailScreen(member: member),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.cardDecoration(),
        child: Column(
          children: [
            Row(
              children: [
                MemberAvatar(member: member, size: 44, showBorder: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '@${member.username}',
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _CircleProgress(
                  percentage: member.completionRate / 100,
                  color: member.avatarColor,
                  size: 56,
                  label: '${member.completionRate.toStringAsFixed(0)}%',
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _MiniStat(
                    label: 'Bajarildi',
                    value: member.tasksCompleted,
                    color: AppTheme.success),
                _MiniStat(
                    label: 'Kech',
                    value: member.tasksLate,
                    color: AppTheme.warning),
                _MiniStat(
                    label: 'O\'tkazildi',
                    value: member.tasksMissed,
                    color: AppTheme.danger),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: member.completionRate / 100,
                backgroundColor: AppTheme.glassWhiteMid,
                valueColor: AlwaysStoppedAnimation<Color>(member.avatarColor),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _CategoryStatRow extends StatelessWidget {
  final ChoreCategory category;

  const _CategoryStatRow({required this.category});

  @override
  Widget build(BuildContext context) {
    final total = category.totalCompleted + category.totalMissed;
    final rate = total == 0 ? 0.0 : category.totalCompleted / total;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          CategoryBadge(color: category.color, icon: category.icon, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.nameUz,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: rate,
                    backgroundColor: AppTheme.glassWhiteMid,
                    valueColor: AlwaysStoppedAnimation<Color>(category.color),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${(rate * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              color: category.color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDetailCard extends StatelessWidget {
  final ChoreCategory category;

  const _CategoryDetailCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final total = category.totalCompleted + category.totalMissed;
    final rate = total == 0 ? 0.0 : category.totalCompleted / total;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(
          borderColor: category.color.withOpacity(0.25)),
      child: Column(
        children: [
          Row(
            children: [
              CategoryBadge(color: category.color, icon: category.icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.nameUz,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$total marta tayinlangan',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _CircleProgress(
                percentage: rate,
                color: category.color,
                size: 52,
                label: '${(rate * 100).toStringAsFixed(0)}%',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniStat(
                  label: 'Bajarildi',
                  value: category.totalCompleted,
                  color: AppTheme.success),
              _MiniStat(
                  label: 'O\'tkazildi',
                  value: category.totalMissed,
                  color: AppTheme.danger),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: AppTheme.bgDark, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate old) => false;
}
