import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common_widgets.dart';

class MemberDetailScreen extends StatelessWidget {
  final Member member;

  const MemberDetailScreen({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    // Generate mock task history for demonstration
    final taskHistory = _generateMockTaskHistory();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(context),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats summary
                  _buildStatsSummary(),
                  const SizedBox(height: 24),
                  // Task history section
                  const Text(
                    'Vazifa tarixi',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          // Task history list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _TaskHistoryCard(task: taskHistory[index]),
              childCount: taskHistory.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 24),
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
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: AppTheme.textPrimary, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Foydalanuvchi statistikasi',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          MemberAvatar(member: member, size: 72, showBorder: true),
          const SizedBox(height: 12),
          Text(
            member.name,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '@${member.username}',
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              label: 'Bajarildi',
              value: '${member.tasksCompleted}',
              color: AppTheme.success,
              icon: Icons.check_circle_rounded,
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: AppTheme.glassWhiteMid,
          ),
          Expanded(
            child: _StatItem(
              label: 'O\'tkazildi',
              value: '${member.tasksMissed}',
              color: AppTheme.danger,
              icon: Icons.cancel_rounded,
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: AppTheme.glassWhiteMid,
          ),
          Expanded(
            child: _StatItem(
              label: 'Kech',
              value: '${member.tasksLate}',
              color: AppTheme.warning,
              icon: Icons.warning_rounded,
            ),
          ),
        ],
      ),
    );
  }

  List<_MockTaskHistory> _generateMockTaskHistory() {
    return [
      _MockTaskHistory(
        categoryName: 'Idish yuvish',
        categoryColor: AppTheme.dishColor,
        categoryIcon: Icons.soup_kitchen_rounded,
        status: TaskStatus.completed,
        date: DateTime.now().subtract(const Duration(hours: 2)),
        dueDate: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      _MockTaskHistory(
        categoryName: 'Xona tozalash',
        categoryColor: AppTheme.cleanColor,
        categoryIcon: Icons.cleaning_services_rounded,
        status: TaskStatus.missed,
        date: null,
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      _MockTaskHistory(
        categoryName: 'Non keltirish',
        categoryColor: AppTheme.breadColor,
        categoryIcon: Icons.bakery_dining_rounded,
        status: TaskStatus.completed,
        date: DateTime.now().subtract(const Duration(days: 1)),
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      _MockTaskHistory(
        categoryName: 'Suv keltirish',
        categoryColor: AppTheme.waterColor,
        categoryIcon: Icons.water_drop_rounded,
        status: TaskStatus.late,
        date: DateTime.now().subtract(const Duration(days: 2)),
        dueDate: DateTime.now().subtract(const Duration(days: 2, hours: -2)),
      ),
      _MockTaskHistory(
        categoryName: 'Axlat chiqarish',
        categoryColor: AppTheme.trashColor,
        categoryIcon: Icons.delete_rounded,
        status: TaskStatus.completed,
        date: DateTime.now().subtract(const Duration(days: 2)),
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
      _MockTaskHistory(
        categoryName: 'Hammom tozalash',
        categoryColor: AppTheme.bathColor,
        categoryIcon: Icons.bathroom_rounded,
        status: TaskStatus.missed,
        date: null,
        dueDate: DateTime.now().subtract(const Duration(days: 3)),
      ),
      _MockTaskHistory(
        categoryName: 'Oshxona tozalash',
        categoryColor: AppTheme.kitchenColor,
        categoryIcon: Icons.kitchen_rounded,
        status: TaskStatus.completed,
        date: DateTime.now().subtract(const Duration(days: 4)),
        dueDate: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ];
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _TaskHistoryCard extends StatelessWidget {
  final _MockTaskHistory task;

  const _TaskHistoryCard({required this.task});

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} daqika oldin';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} soat oldin';
    } else if (diff.inDays == 1) {
      return 'Kecha';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} kun oldin';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _getStatusText() {
    switch (task.status) {
      case TaskStatus.completed:
        return 'Bajarildi';
      case TaskStatus.missed:
        return 'O\'tkazib yuborildi';
      case TaskStatus.late:
        return 'Kech bajarildi';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: task.categoryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              task.categoryIcon,
              color: task.categoryColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.categoryName,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  task.date != null
                      ? _formatDate(task.date)
                      : _formatDate(task.dueDate),
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: task.status.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  task.status.icon,
                  color: task.status.color,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  _getStatusText(),
                  style: TextStyle(
                    color: task.status.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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

class _MockTaskHistory {
  final String categoryName;
  final Color categoryColor;
  final IconData categoryIcon;
  final TaskStatus status;
  final DateTime? date;
  final DateTime dueDate;

  _MockTaskHistory({
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.status,
    required this.date,
    required this.dueDate,
  });
}
