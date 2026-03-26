import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ─── Member ───────────────────────────────────────────────
class Member {
  final String id;
  final String name;
  final String username;
  final String avatarInitials;
  final Color avatarColor;
  int tasksCompleted;
  int tasksMissed;
  int tasksLate;
  int tasksTotal;

  Member({
    required this.id,
    required this.name,
    required this.username,
    required this.avatarInitials,
    required this.avatarColor,
    this.tasksCompleted = 0,
    this.tasksMissed = 0,
    this.tasksLate = 0,
    this.tasksTotal = 0,
  });

  double get completionRate =>
      tasksTotal == 0 ? 0 : (tasksCompleted / tasksTotal * 100);
}

// ─── Chore Category ───────────────────────────────────────
class ChoreCategory {
  final String id;
  final String name;
  final String nameUz;
  final IconData icon;
  final Color color;
  int totalCompleted;
  int totalMissed;

  ChoreCategory({
    required this.id,
    required this.name,
    required this.nameUz,
    required this.icon,
    required this.color,
    this.totalCompleted = 0,
    this.totalMissed = 0,
  });
}

// ─── Task Status ──────────────────────────────────────────
enum TaskStatus { pending, inProgress, completed, late, missed }

extension TaskStatusExt on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Kutilmoqda';
      case TaskStatus.inProgress:
        return 'Jarayonda';
      case TaskStatus.completed:
        return 'Bajarildi';
      case TaskStatus.late:
        return 'Kech bajarildi';
      case TaskStatus.missed:
        return 'O\'tkazib yuborildi';
    }
  }

  Color get color {
    switch (this) {
      case TaskStatus.pending:
        return AppTheme.pending;
      case TaskStatus.inProgress:
        return AppTheme.accentCyan;
      case TaskStatus.completed:
        return AppTheme.success;
      case TaskStatus.late:
        return AppTheme.warning;
      case TaskStatus.missed:
        return AppTheme.danger;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskStatus.pending:
        return Icons.schedule_rounded;
      case TaskStatus.inProgress:
        return Icons.play_circle_rounded;
      case TaskStatus.completed:
        return Icons.check_circle_rounded;
      case TaskStatus.late:
        return Icons.warning_rounded;
      case TaskStatus.missed:
        return Icons.cancel_rounded;
    }
  }
}

// ─── Task ─────────────────────────────────────────────────
class Task {
  final String id;
  final String categoryId;
  final String categoryName;
  final Color categoryColor;
  final IconData categoryIcon;
  final String assignedMemberId;
  final String assignedMemberName;
  final DateTime dueDate;
  TaskStatus status;
  String? note;
  DateTime? completedAt;

  Task({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.assignedMemberId,
    required this.assignedMemberName,
    required this.dueDate,
    this.status = TaskStatus.pending,
    this.note,
    this.completedAt,
  });

  bool get isOverdue =>
      DateTime.now().isAfter(dueDate) && status == TaskStatus.pending;

  bool get isToday {
    final now = DateTime.now();
    return dueDate.year == now.year &&
        dueDate.month == now.month &&
        dueDate.day == now.day;
  }
}

// ─── House ────────────────────────────────────────────────
class House {
  final String id;
  final String name;
  final String inviteCode;
  final List<Member> members;

  House({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.members,
  });
}

// ─── App State / Mock Data ────────────────────────────────
class AppData {
  static final List<Member> members = [
    Member(
      id: '1',
      name: 'Ali Karimov',
      username: 'ali_k',
      avatarInitials: 'AK',
      avatarColor: AppTheme.accentBlueLight,
      tasksCompleted: 18,
      tasksMissed: 2,
      tasksLate: 3,
      tasksTotal: 23,
    ),
    Member(
      id: '2',
      name: 'Hasan Toshev',
      username: 'hasan_t',
      avatarInitials: 'HT',
      avatarColor: AppTheme.success,
      tasksCompleted: 21,
      tasksMissed: 1,
      tasksLate: 1,
      tasksTotal: 23,
    ),
    Member(
      id: '3',
      name: 'Vali Umarov',
      username: 'vali_u',
      avatarInitials: 'VU',
      avatarColor: AppTheme.warning,
      tasksCompleted: 14,
      tasksMissed: 5,
      tasksLate: 4,
      tasksTotal: 23,
    ),
    Member(
      id: '4',
      name: 'Saidakbar',
      username: 'said_a',
      avatarInitials: 'SA',
      avatarColor: AppTheme.accentCyan,
      tasksCompleted: 16,
      tasksMissed: 3,
      tasksLate: 4,
      tasksTotal: 23,
    ),
  ];

  static final List<ChoreCategory> categories = [
    ChoreCategory(
      id: 'dish',
      name: 'Dishes',
      nameUz: 'Idish yuvish',
      icon: Icons.soup_kitchen_rounded,
      color: AppTheme.dishColor,
      totalCompleted: 28,
      totalMissed: 2,
    ),
    ChoreCategory(
      id: 'clean',
      name: 'Room Clean',
      nameUz: 'Xona tozalash',
      icon: Icons.cleaning_services_rounded,
      color: AppTheme.cleanColor,
      totalCompleted: 24,
      totalMissed: 4,
    ),
    ChoreCategory(
      id: 'bread',
      name: 'Bread',
      nameUz: 'Non keltirish',
      icon: Icons.bakery_dining_rounded,
      color: AppTheme.breadColor,
      totalCompleted: 30,
      totalMissed: 0,
    ),
    ChoreCategory(
      id: 'water',
      name: 'Water',
      nameUz: 'Suv keltirish',
      icon: Icons.water_drop_rounded,
      color: AppTheme.waterColor,
      totalCompleted: 22,
      totalMissed: 5,
    ),
    ChoreCategory(
      id: 'trash',
      name: 'Trash',
      nameUz: 'Axlat chiqarish',
      icon: Icons.delete_rounded,
      color: AppTheme.trashColor,
      totalCompleted: 26,
      totalMissed: 3,
    ),
    ChoreCategory(
      id: 'bath',
      name: 'Bathroom',
      nameUz: 'Hammom tozalash',
      icon: Icons.bathroom_rounded,
      color: AppTheme.bathColor,
      totalCompleted: 20,
      totalMissed: 6,
    ),
    ChoreCategory(
      id: 'kitchen',
      name: 'Kitchen',
      nameUz: 'Oshxona tozalash',
      icon: Icons.kitchen_rounded,
      color: AppTheme.kitchenColor,
      totalCompleted: 25,
      totalMissed: 2,
    ),
  ];

  static final List<Task> tasks = [
    Task(
      id: 't1',
      categoryId: 'dish',
      categoryName: 'Idish yuvish',
      categoryColor: AppTheme.dishColor,
      categoryIcon: Icons.soup_kitchen_rounded,
      assignedMemberId: '1',
      assignedMemberName: 'Ali Karimov',
      dueDate: DateTime.now().add(const Duration(hours: 2)),
      status: TaskStatus.inProgress,
    ),
    Task(
      id: 't2',
      categoryId: 'clean',
      categoryName: 'Xona tozalash',
      categoryColor: AppTheme.cleanColor,
      categoryIcon: Icons.cleaning_services_rounded,
      assignedMemberId: '2',
      assignedMemberName: 'Hasan Toshev',
      dueDate: DateTime.now().add(const Duration(hours: 4)),
      status: TaskStatus.pending,
    ),
    Task(
      id: 't3',
      categoryId: 'bread',
      categoryName: 'Non keltirish',
      categoryColor: AppTheme.breadColor,
      categoryIcon: Icons.bakery_dining_rounded,
      assignedMemberId: '3',
      assignedMemberName: 'Vali Umarov',
      dueDate: DateTime.now().subtract(const Duration(hours: 1)),
      status: TaskStatus.missed,
    ),
    Task(
      id: 't4',
      categoryId: 'water',
      categoryName: 'Suv keltirish',
      categoryColor: AppTheme.waterColor,
      categoryIcon: Icons.water_drop_rounded,
      assignedMemberId: '4',
      assignedMemberName: 'Saidakbar',
      dueDate: DateTime.now().add(const Duration(hours: 6)),
      status: TaskStatus.pending,
    ),
    Task(
      id: 't5',
      categoryId: 'trash',
      categoryName: 'Axlat chiqarish',
      categoryColor: AppTheme.trashColor,
      categoryIcon: Icons.delete_rounded,
      assignedMemberId: '1',
      assignedMemberName: 'Ali Karimov',
      dueDate: DateTime.now().subtract(const Duration(hours: 3)),
      status: TaskStatus.completed,
      completedAt:
          DateTime.now().subtract(const Duration(hours: 3, minutes: 30)),
    ),
    Task(
      id: 't6',
      categoryId: 'bath',
      categoryName: 'Hammom tozalash',
      categoryColor: AppTheme.bathColor,
      categoryIcon: Icons.bathroom_rounded,
      assignedMemberId: '2',
      assignedMemberName: 'Hasan Toshev',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      status: TaskStatus.pending,
    ),
    Task(
      id: 't7',
      categoryId: 'kitchen',
      categoryName: 'Oshxona tozalash',
      categoryColor: AppTheme.kitchenColor,
      categoryIcon: Icons.kitchen_rounded,
      assignedMemberId: '3',
      assignedMemberName: 'Vali Umarov',
      dueDate: DateTime.now().add(const Duration(days: 1, hours: 2)),
      status: TaskStatus.pending,
    ),
  ];

  // Dynamic user and house (loaded from TokenStorage)
  static String? _currentUserName;
  static String? _currentUsername;
  static String? _currentHouseName;
  static String? _currentHouseId;
  static String? _currentHouseInviteCode;

  static void setCurrentUser({
    required String name,
    required String username,
    String? houseId,
    String? houseName,
    String? inviteCode,
  }) {
    _currentUserName = name;
    _currentUsername = username;
    _currentHouseId = houseId;
    _currentHouseName = houseName;
    _currentHouseInviteCode = inviteCode;
  }

  static String get userName => _currentUserName ?? 'Foydalanuvchi';
  static String get userUsername => _currentUsername ?? 'user';
  static String get houseName => _currentHouseName ?? 'Mening uyim';
  static String? get houseId => _currentHouseId;
  static String? get houseInviteCode => _currentHouseInviteCode;

  static final House house = House(
    id: 'h1',
    name: 'Mustaqillik 23-uy',
    inviteCode: 'XND-7K29',
    members: members,
  );

  static Member get currentUser => Member(
        id: '1',
        name: userName,
        username: userUsername,
        avatarInitials: _getInitials(userName),
        avatarColor: AppTheme.accentBlueLight,
        tasksCompleted: 18,
        tasksMissed: 2,
        tasksLate: 3,
        tasksTotal: 23,
      );

  static String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }
}
