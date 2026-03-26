import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/task_service.dart';
import '../../services/token_storage.dart';
import '../../widgets/common_widgets.dart';

class HouseScreen extends StatefulWidget {
  const HouseScreen({super.key});

  @override
  State<HouseScreen> createState() => _HouseScreenState();
}

class _HouseScreenState extends State<HouseScreen> {
  String _houseName = '';
  String? _houseId;
  String _inviteCode = '';
  List<Task> _tasks = [];
  List<Member> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final houseName = await TokenStorage.getHouseName() ?? 'Mening uyim';
    final houseId = await TokenStorage.getHouseId();

    setState(() {
      _houseName = houseName;
      _houseId = houseId;
      _inviteCode = 'XND-${DateTime.now().millisecondsSinceEpoch % 10000}';
      _members = AppData.members;
    });

    // Load tasks
    final result = await TaskService.getTasks(houseId: houseId);
    if (mounted && result.success) {
      setState(() {
        _tasks = result.tasks;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  void _showAddTaskDialog() {
    final nameCtrl = TextEditingController();
    String selectedMember = _members.isNotEmpty ? _members.first.id : '';
    String selectedCategory = 'Idishlar';

    final categories = [
      'Idishlar',
      'Tozalash',
      'Non pishirish',
      'Suv',
      'Chiqindi'
    ];
    final categoryColors = [
      AppTheme.dishColor,
      AppTheme.cleanColor,
      AppTheme.breadColor,
      AppTheme.waterColor,
      AppTheme.trashColor,
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              const Text('Yangi vazifa',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  )),
              const SizedBox(height: 20),
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Vazifa nomi',
                  labelStyle: const TextStyle(color: AppTheme.textSecondary),
                  filled: true,
                  fillColor: AppTheme.bgCardLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.glassWhiteMid),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Kategoriya',
                  style:
                      TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List.generate(
                    categories.length,
                    (i) => GestureDetector(
                          onTap: () => setModalState(
                              () => selectedCategory = categories[i]),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: selectedCategory == categories[i]
                                  ? categoryColors[i].withOpacity(0.2)
                                  : AppTheme.bgCardLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selectedCategory == categories[i]
                                    ? categoryColors[i]
                                    : AppTheme.glassWhiteMid,
                              ),
                            ),
                            child: Text(
                              categories[i],
                              style: TextStyle(
                                color: selectedCategory == categories[i]
                                    ? categoryColors[i]
                                    : AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )),
              ),
              const SizedBox(height: 16),
              if (_members.isNotEmpty) ...[
                const Text('A\'zo',
                    style:
                        TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _members
                      .map((m) => GestureDetector(
                            onTap: () =>
                                setModalState(() => selectedMember = m.id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: selectedMember == m.id
                                    ? AppTheme.accentBlue.withOpacity(0.2)
                                    : AppTheme.bgCardLight,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selectedMember == m.id
                                      ? AppTheme.accentBlue
                                      : AppTheme.glassWhiteMid,
                                ),
                              ),
                              child: Text(
                                m.name,
                                style: TextStyle(
                                  color: selectedMember == m.id
                                      ? AppTheme.accentBlueLight
                                      : AppTheme.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;

                    final result = await TaskService.createTask(
                      houseId: _houseId ?? '',
                      categoryId:
                          categories.indexOf(selectedCategory).toString(),
                      assignedMemberId: selectedMember,
                      dueDate: DateTime.now(),
                      note: nameCtrl.text.trim(),
                    );

                    if (result.success && mounted) {
                      Navigator.pop(context);
                      _loadData();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Vazifa qo\'shish',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditHouseDialog() {
    final nameCtrl = TextEditingController(text: _houseName);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const Text('Uyni tahrirlash',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                labelText: 'Uy nomi',
                labelStyle: const TextStyle(color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.bgCardLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.glassWhiteMid),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;

                  await TokenStorage.saveHouseId(
                      _houseId ?? '', nameCtrl.text.trim());

                  if (mounted) {
                    setState(() => _houseName = nameCtrl.text.trim());
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Saqlash',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMemberDialog() {
    final nameCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const Text('A\'zo qo\'shish',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                labelText: 'Ism',
                labelStyle: const TextStyle(color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.bgCardLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.glassWhiteMid),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;

                  final newMember = Member(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameCtrl.text.trim(),
                    username:
                        nameCtrl.text.trim().toLowerCase().replaceAll(' ', '_'),
                    avatarInitials: nameCtrl.text.trim().split(' ').length >= 2
                        ? '${nameCtrl.text.trim().split(' ')[0][0]}${nameCtrl.text.trim().split(' ')[1][0]}'
                            .toUpperCase()
                        : nameCtrl.text.trim().substring(0, 2).toUpperCase(),
                    avatarColor: AppTheme.accentBlueLight,
                    tasksCompleted: 0,
                    tasksMissed: 0,
                    tasksLate: 0,
                    tasksTotal: 0,
                  );

                  AppData.members.add(newMember);

                  if (mounted) {
                    setState(() => _members = List.from(AppData.members));
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('A\'zo qo\'shish',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInviteDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.glassWhiteMid,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Do\'stlarni taklif qiling',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 8),
            const Text(
              'Uyingizga qo\'shilish uchun kodni ulashing',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCardLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _inviteCode,
                    style: const TextStyle(
                      color: AppTheme.accentBlueLight,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kodni nusxalash uchun bosib turing',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _toggleTaskStatus(Task task) async {
    if (task.status == TaskStatus.completed) {
      // Mark as pending
      await TaskService.createTask(
        houseId: _houseId ?? '',
        categoryId: task.categoryId,
        assignedMemberId: task.assignedMemberId,
        dueDate: DateTime.now(),
        note: task.note,
      );
    } else {
      await TaskService.completeTask(task.id);
    }
    _loadData();
  }

  void _deleteTask(String taskId) async {
    await TaskService.deleteTask(taskId);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            backgroundColor: AppTheme.bgDark,
            expandedHeight: 140,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentBlue.withOpacity(0.3),
                      AppTheme.bgDark
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            title: Text(_houseName,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: _showEditHouseDialog,
              ),
            ],
          ),

          // Invite Code Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: _showInviteDialog,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.accentBlue.withOpacity(0.2),
                        AppTheme.bgCard
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.accentBlue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.person_add_rounded,
                            color: AppTheme.accentBlueLight, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Do\'stlarni taklif qiling',
                                style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                            Text('Kodni ko\'rish uchun bosing',
                                style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppTheme.textMuted),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Members Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('A\'zolar',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      )),
                  IconButton(
                    icon: const Icon(Icons.person_add_rounded,
                        color: AppTheme.success, size: 20),
                    onPressed: _showAddMemberDialog,
                  ),
                ],
              ),
            ),
          ),

          // Members List
          SliverToBoxAdapter(
            child: SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _members.length,
                itemBuilder: (ctx, i) {
                  final member = _members[i];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      children: [
                        MemberAvatar(member: member, size: 48),
                        const SizedBox(height: 4),
                        Text(member.name.split(' ').first,
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 11)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Tasks Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Vazifalar',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      )),
                  IconButton(
                    icon: const Icon(Icons.add_rounded,
                        color: AppTheme.accentBlue, size: 20),
                    onPressed: _showAddTaskDialog,
                  ),
                ],
              ),
            ),
          ),

          // Tasks List
          _loading
              ? const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child:
                          CircularProgressIndicator(color: AppTheme.accentBlue),
                    ),
                  ),
                )
              : _tasks.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text('Vazifalar yo\'q',
                              style: TextStyle(color: AppTheme.textMuted)),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                          final task = _tasks[i];
                          final isCompleted =
                              task.status == TaskStatus.completed;

                          return Dismissible(
                            key: Key(task.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: AppTheme.danger.withOpacity(0.2),
                              child: const Icon(Icons.delete_rounded,
                                  color: AppTheme.danger),
                            ),
                            onDismissed: (_) => _deleteTask(task.id),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              child: GestureDetector(
                                onTap: () => _toggleTaskStatus(task),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? AppTheme.success.withOpacity(0.1)
                                        : AppTheme.bgCard,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isCompleted
                                          ? AppTheme.success.withOpacity(0.3)
                                          : AppTheme.glassWhiteMid,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: task.categoryColor
                                              .withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Icon(task.categoryIcon,
                                            color: task.categoryColor,
                                            size: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(task.categoryName,
                                                style: TextStyle(
                                                  color: isCompleted
                                                      ? AppTheme.textMuted
                                                      : AppTheme.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                  decoration: isCompleted
                                                      ? TextDecoration
                                                          .lineThrough
                                                      : null,
                                                )),
                                            Text(task.assignedMemberName,
                                                style: const TextStyle(
                                                    color:
                                                        AppTheme.textSecondary,
                                                    fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      if (isCompleted)
                                        const Icon(Icons.check_circle_rounded,
                                            color: AppTheme.success, size: 22)
                                      else
                                        const Icon(Icons.circle_outlined,
                                            color: AppTheme.textMuted,
                                            size: 22),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: _tasks.length,
                      ),
                    ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}
