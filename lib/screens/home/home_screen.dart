import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/task_service.dart';
import '../../services/token_storage.dart';
import '../../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  bool _loading = true;
  String? _error;

  // User info (TokenStorage dan)
  String _userName = '';
  String _userInitials = '';
  String _houseName = '';
  String? _userId;
  String? _houseId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    // Token storage dan user ma'lumotlarini olish
    await _loadUserInfo();
    if (!mounted) return;

    // Tasklarni API dan olish
    final result = await TaskService.getTodayTasks(houseId: _houseId);
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _loading = false;
        _error = result.error;
      });
      return;
    }

    setState(() {
      _tasks = result.tasks;
      _loading = false;
    });
  }

  Future<void> _loadUserInfo() async {
    final name = await TokenStorage.getUserName() ?? 'Foydalanuvchi';
    final userId = await TokenStorage.getUserId();
    final houseId = await TokenStorage.getHouseId();
    final houseName = await TokenStorage.getHouseName() ?? 'Mening uyim';

    final parts = name.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();

    if (mounted) {
      setState(() {
        _userName = name;
        _userInitials = initials;
        _houseName = houseName;
        _userId = userId;
        _houseId = houseId;
      });
    }
  }

  Future<void> _completeTask(Task task) async {
    final result = await TaskService.completeTask(task.id);
    if (!mounted) return;

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result.error ?? 'Xato'),
        backgroundColor: AppTheme.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }

    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == task.id);
      if (idx != -1 && result.task != null) {
        _tasks[idx] = result.task!;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final myTasks = _tasks.where((t) => t.assignedMemberId == _userId).toList();
    final completed =
        _tasks.where((t) => t.status == TaskStatus.completed).length;
    final pending = _tasks
        .where((t) =>
            t.status == TaskStatus.pending || t.status == TaskStatus.inProgress)
        .length;
    final missed = _tasks.where((t) => t.status == TaskStatus.missed).length;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.accentBlueLight,
        backgroundColor: AppTheme.bgCard,
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(child: _buildHeader(context)),

            // ── Stats ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                        child: StatMiniCard(
                      label: 'Bajarildi',
                      value: '$completed',
                      color: AppTheme.success,
                      icon: Icons.check_circle_rounded,
                    )),
                    const SizedBox(width: 10),
                    Expanded(
                        child: StatMiniCard(
                      label: 'Kutilmoqda',
                      value: '$pending',
                      color: AppTheme.pending,
                      icon: Icons.schedule_rounded,
                    )),
                    const SizedBox(width: 10),
                    Expanded(
                        child: StatMiniCard(
                      label: 'O\'tkazildi',
                      value: '$missed',
                      color: AppTheme.danger,
                      icon: Icons.cancel_rounded,
                    )),
                  ],
                ),
              ),
            ),

            // ── My tasks today ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: SectionHeader(title: 'Bugungi vazifalarim'),
              ),
            ),

            if (_loading)
              const SliverToBoxAdapter(child: _LoadingCard())
            else if (_error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _ErrorCard(error: _error!, onRetry: _loadData),
                ),
              )
            else if (myTasks.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _EmptyCard(
                    icon: Icons.check_circle_outline_rounded,
                    message: 'Bugun sizga vazifa yo\'q!',
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TaskCard(
                      task: myTasks[i],
                      isMyTask: true,
                      onComplete: () => _completeTask(myTasks[i]),
                    ),
                  ),
                  childCount: myTasks.length,
                ),
              ),

            // ── All today tasks ──
            if (!_loading && _error == null && _tasks.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: SectionHeader(title: 'Bugun barcha vazifalar'),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TaskCard(task: _tasks[i]),
                  ),
                  childCount: _tasks.length,
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Xayrli tong'
        : hour < 17
            ? 'Xayrli kun'
            : 'Xayrli kech';

    // Tokendan avatar — initials dan yasalgan placeholder Member
    final fakeMember = Member(
      id: _userId ?? '0',
      name: _userName,
      username: '',
      avatarInitials: _userInitials.isEmpty ? 'U' : _userInitials,
      avatarColor: AppTheme.accentBlueLight,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.bgDark, AppTheme.bgCard.withOpacity(0.5)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting,',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _userName.split(' ').first,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              // Notification bell
              Container(
                padding: const EdgeInsets.all(10),
                decoration: AppTheme.cardDecoration(borderRadius: 12),
                child: const Icon(Icons.notifications_outlined,
                    color: AppTheme.textSecondary, size: 22),
              ),
              const SizedBox(width: 10),
              // Drawer open button
              GestureDetector(
                onTap: () => Scaffold.of(context).openDrawer(),
                child: MemberAvatar(
                    member: fakeMember, showBorder: true, size: 42),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // House info card - clickable to manage house
          GestureDetector(
            onTap: () => _showHouseManagement(context),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F2040), Color(0xFF0A1830)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentBlue.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.accentBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.home_rounded,
                        color: AppTheme.accentBlueLight, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _houseName,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${_tasks.length} ta bugungi vazifa',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accentBlue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_tasks.where((t) => t.status == TaskStatus.completed).length}/${_tasks.length}',
                      style: const TextStyle(
                        color: AppTheme.accentBlueLight,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ), // Close GestureDetector
        ],
      ),
    );
  }

  // House management dialog
  void _showHouseManagement(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _HouseManagementSheet(
        houseName: _houseName,
        onAddTask: () {
          Navigator.pop(context);
          // TODO: Show add task dialog
        },
        onEditHouse: () {
          Navigator.pop(context);
          // TODO: Show edit house dialog
        },
      ),
    );
  }
}

// ─── Helper widgets ───────────────────────────────────────
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: AppTheme.cardDecoration(),
        child: const Center(
          child: CircularProgressIndicator(
            color: AppTheme.accentBlueLight,
            strokeWidth: 2.5,
          ),
        ),
      ),
    );
  }
}

// ─── House Management Sheet ───────────────────────────────────────
class _HouseManagementSheet extends StatelessWidget {
  final String houseName;
  final VoidCallback onAddTask;
  final VoidCallback onEditHouse;

  const _HouseManagementSheet({
    required this.houseName,
    required this.onAddTask,
    required this.onEditHouse,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.glassWhiteMid,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            houseName,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Uyni boshqarish',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          // Add Task button
          _HouseMenuItem(
            icon: Icons.add_task_rounded,
            label: 'Vazifa qo\'shish',
            color: AppTheme.accentBlue,
            onTap: onAddTask,
          ),
          const SizedBox(height: 12),
          // Edit House button
          _HouseMenuItem(
            icon: Icons.edit_rounded,
            label: 'Uy ma\'lumotlarini tahrirlash',
            color: AppTheme.warning,
            onTap: onEditHouse,
          ),
          const SizedBox(height: 12),
          // Members button
          _HouseMenuItem(
            icon: Icons.people_rounded,
            label: 'A\'zolarni ko\'rish',
            color: AppTheme.success,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _HouseMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _HouseMenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded, color: color, size: 22),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorCard({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.danger.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.danger.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, color: AppTheme.danger, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(error,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13)),
          ),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.danger.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: AppTheme.danger, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.success, size: 40),
          const SizedBox(height: 12),
          Text(message,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}
