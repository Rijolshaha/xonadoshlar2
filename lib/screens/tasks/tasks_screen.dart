import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/task_service.dart';
import '../../services/token_storage.dart';
import '../../widgets/common_widgets.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // API dan kelgan tasklar
  List<Task> _allTasks = [];
  bool _loading = true;
  String? _error;
  String? _currentUserId;
  String? _houseId;

  final List<String> _tabs = ['Bugun', 'Kutilmoqda', 'O\'tkazildi', 'Bajarildi'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _loadTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    setState(() { _loading = true; _error = null; });

    // User va house ID ni olish
    _currentUserId = await TokenStorage.getUserId();
    _houseId = await TokenStorage.getHouseId();

    final result = await TaskService.getTasks(houseId: _houseId);

    if (!mounted) return;

    if (!result.success) {
      setState(() { _loading = false; _error = result.error; });
      return;
    }

    setState(() {
      _allTasks = result.tasks;
      _loading = false;
    });
  }

  // Task bajarildi tugmasi bosilganda
  Future<void> _completeTask(Task task) async {
    final result = await TaskService.completeTask(task.id);

    if (!mounted) return;

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Xato'),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    // Listni yangilash
    setState(() {
      final idx = _allTasks.indexWhere((t) => t.id == task.id);
      if (idx != -1 && result.task != null) {
        _allTasks[idx] = result.task!;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Vazifa bajarildi! ✓'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<Task> _getTasks(int tabIndex) {
    switch (tabIndex) {
      case 0: // Bugun
        return _allTasks.where((t) => t.isToday).toList();
      case 1: // Kutilmoqda
        return _allTasks
            .where((t) =>
                t.status == TaskStatus.pending ||
                t.status == TaskStatus.inProgress)
            .toList();
      case 2: // O'tkazildi
        return _allTasks
            .where((t) =>
                t.status == TaskStatus.missed ||
                t.status == TaskStatus.late)
            .toList();
      case 3: // Bajarildi
        return _allTasks
            .where((t) => t.status == TaskStatus.completed)
            .toList();
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).padding.top + 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Vazifalar',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      // Refresh button
                      GestureDetector(
                        onTap: _loadTasks,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: AppTheme.cardDecoration(borderRadius: 10),
                          child: const Icon(Icons.refresh_rounded,
                              color: AppTheme.textSecondary, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _loading
                        ? 'Yuklanmoqda...'
                        : '${_allTasks.length} ta vazifa',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  // Summary chips
                  if (!_loading)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SummaryChip(
                            label: 'Bajarildi',
                            count: _allTasks
                                .where((t) => t.status == TaskStatus.completed)
                                .length,
                            color: AppTheme.success,
                          ),
                          const SizedBox(width: 8),
                          _SummaryChip(
                            label: 'Jarayonda',
                            count: _allTasks
                                .where((t) => t.status == TaskStatus.inProgress)
                                .length,
                            color: AppTheme.accentCyan,
                          ),
                          const SizedBox(width: 8),
                          _SummaryChip(
                            label: 'Kutilmoqda',
                            count: _allTasks
                                .where((t) => t.status == TaskStatus.pending)
                                .length,
                            color: AppTheme.pending,
                          ),
                          const SizedBox(width: 8),
                          _SummaryChip(
                            label: 'O\'tkazildi',
                            count: _allTasks
                                .where((t) => t.status == TaskStatus.missed)
                                .length,
                            color: AppTheme.danger,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabController,
                tabs: _tabs.map((t) => Tab(text: t)).toList(),
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: AppTheme.accentBlueLight,
                unselectedLabelColor: AppTheme.textMuted,
                labelStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
                unselectedLabelStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w400),
                indicator: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppTheme.accentBlueLight, width: 2),
                  ),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                dividerColor: AppTheme.glassWhiteMid,
              ),
            ),
          ),
        ],
        body: _loading
            ? const _LoadingView()
            : _error != null
                ? _ErrorView(error: _error!, onRetry: _loadTasks)
                : TabBarView(
                    controller: _tabController,
                    children: List.generate(
                      _tabs.length,
                      (index) => _TaskList(
                        tasks: _getTasks(index),
                        currentUserId: _currentUserId,
                        onComplete: _completeTask,
                      ),
                    ),
                  ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentBlue.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            // TODO: Add task dialog
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white),
        ),
      ),
    );
  }
}

// ─── Task List ────────────────────────────────────────────
class _TaskList extends StatelessWidget {
  final List<Task> tasks;
  final String? currentUserId;
  final Future<void> Function(Task) onComplete;

  const _TaskList({
    required this.tasks,
    required this.currentUserId,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt_rounded, color: AppTheme.textMuted, size: 52),
            SizedBox(height: 16),
            Text(
              'Vazifalar yo\'q',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {},
      color: AppTheme.accentBlueLight,
      backgroundColor: AppTheme.bgCard,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: tasks.length,
        itemBuilder: (context, i) {
          final task = tasks[i];
          final isMyTask = task.assignedMemberId == currentUserId;
          return TaskCard(
            task: task,
            isMyTask: isMyTask,
            onComplete: isMyTask ? () => onComplete(task) : null,
          );
        },
      ),
    );
  }
}

// ─── Loading & Error states ───────────────────────────────
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: AppTheme.accentBlueLight,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Vazifalar yuklanmoqda...',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: AppTheme.textMuted, size: 52),
            const SizedBox(height: 16),
            Text(
              error,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Qayta urinish',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Chips & TabBar ───────────────────────────────────────
class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _SummaryChip(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 18, height: 18,
            decoration: BoxDecoration(
                color: color.withOpacity(0.25), shape: BoxShape.circle),
            child: Center(
              child: Text('$count',
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500)),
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
