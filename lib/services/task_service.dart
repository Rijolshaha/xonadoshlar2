import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/models.dart';

// Mock data mode - set to true to use mock data instead of API
const bool _useMockData = true;

/// Task (vazifa) operatsiyalari uchun service
class TaskService {
  // Mock data
  static final List<Task> _mockTasks = [
    Task(
      id: '1',
      categoryId: '1',
      categoryName: 'Idishlar',
      categoryColor: const Color(0xFF2D8EFF),
      categoryIcon: Icons.soup_kitchen_rounded,
      assignedMemberId: '1',
      assignedMemberName: 'Ali',
      dueDate: DateTime.now(),
      status: TaskStatus.pending,
    ),
    Task(
      id: '2',
      categoryId: '2',
      categoryName: 'Tozalash',
      categoryColor: const Color(0xFF22D3A5),
      categoryIcon: Icons.cleaning_services_rounded,
      assignedMemberId: '2',
      assignedMemberName: 'Akmal',
      dueDate: DateTime.now(),
      status: TaskStatus.inProgress,
    ),
    Task(
      id: '3',
      categoryId: '3',
      categoryName: 'Non pishirish',
      categoryColor: const Color(0xFFFFB547),
      categoryIcon: Icons.bakery_dining_rounded,
      assignedMemberId: '1',
      assignedMemberName: 'Ali',
      dueDate: DateTime.now(),
      status: TaskStatus.completed,
      completedAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    Task(
      id: '4',
      categoryId: '4',
      categoryName: 'Suv',
      categoryColor: const Color(0xFF00D4FF),
      categoryIcon: Icons.water_drop_rounded,
      assignedMemberId: '3',
      assignedMemberName: 'Dilshod',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      status: TaskStatus.missed,
    ),
  ];

  // ── Get tasks ──────────────────────────────────────────
  static Future<TaskListResult> getTasks({
    String? houseId,
    String? filter, // today | pending | missed | completed
  }) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));

      List<Task> filtered = List.from(_mockTasks);

      if (filter == 'today') {
        filtered = _mockTasks
            .where((t) =>
                t.dueDate.day == DateTime.now().day &&
                t.dueDate.month == DateTime.now().month &&
                t.dueDate.year == DateTime.now().year)
            .toList();
      } else if (filter == 'pending') {
        filtered = _mockTasks
            .where((t) =>
                t.status == TaskStatus.pending ||
                t.status == TaskStatus.inProgress)
            .toList();
      } else if (filter == 'completed') {
        filtered =
            _mockTasks.where((t) => t.status == TaskStatus.completed).toList();
      } else if (filter == 'missed') {
        filtered = _mockTasks
            .where((t) =>
                t.status == TaskStatus.missed || t.status == TaskStatus.late)
            .toList();
      }

      return TaskListResult.ok(filtered);
    }

    final query = <String, String>{};
    if (houseId != null) query['houseId'] = houseId;
    if (filter != null) query['filter'] = filter;

    final res = await ApiService.get('/tasks', auth: true, query: query);

    if (!res.success) {
      return TaskListResult.fail(res.error ?? 'Vazifalarni olishda xato');
    }

    final list = res.data['tasks'] as List<dynamic>;
    final tasks =
        list.map((t) => _parseTask(t as Map<String, dynamic>)).toList();

    return TaskListResult.ok(tasks);
  }

  // ── Get today's tasks ──────────────────────────────────
  static Future<TaskListResult> getTodayTasks({String? houseId}) =>
      getTasks(houseId: houseId, filter: 'today');

  // ── Complete task ──────────────────────────────────────
  static Future<TaskResult> completeTask(String taskId) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      // Update mock task status
      final index = _mockTasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final updated = Task(
          id: _mockTasks[index].id,
          categoryId: _mockTasks[index].categoryId,
          categoryName: _mockTasks[index].categoryName,
          categoryColor: _mockTasks[index].categoryColor,
          categoryIcon: _mockTasks[index].categoryIcon,
          assignedMemberId: _mockTasks[index].assignedMemberId,
          assignedMemberName: _mockTasks[index].assignedMemberName,
          dueDate: _mockTasks[index].dueDate,
          status: TaskStatus.completed,
          note: _mockTasks[index].note,
          completedAt: DateTime.now(),
        );
        _mockTasks[index] = updated;
        return TaskResult.ok(updated);
      }
      return TaskResult.fail('Vazifa topilmadi');
    }

    final res = await ApiService.patch(
      '/tasks/$taskId/complete',
      {'completedAt': DateTime.now().toIso8601String()},
      auth: true,
    );

    if (!res.success) {
      return TaskResult.fail(res.error ?? 'Vazifani bajarishda xato');
    }

    final task = _parseTask(res.data['task'] as Map<String, dynamic>);
    return TaskResult.ok(task);
  }

  // ── Miss task ──────────────────────────────────────────
  static Future<TaskResult> missTask(String taskId) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final index = _mockTasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final updated = Task(
          id: _mockTasks[index].id,
          categoryId: _mockTasks[index].categoryId,
          categoryName: _mockTasks[index].categoryName,
          categoryColor: _mockTasks[index].categoryColor,
          categoryIcon: _mockTasks[index].categoryIcon,
          assignedMemberId: _mockTasks[index].assignedMemberId,
          assignedMemberName: _mockTasks[index].assignedMemberName,
          dueDate: _mockTasks[index].dueDate,
          status: TaskStatus.missed,
          note: _mockTasks[index].note,
        );
        _mockTasks[index] = updated;
        return TaskResult.ok(updated);
      }
      return TaskResult.fail('Vazifa topilmadi');
    }

    final res = await ApiService.patch(
      '/tasks/$taskId/miss',
      {},
      auth: true,
    );

    if (!res.success) {
      return TaskResult.fail(res.error ?? 'Xato');
    }

    final task = _parseTask(res.data['task'] as Map<String, dynamic>);
    return TaskResult.ok(task);
  }

  // ── Create task (admin) ────────────────────────────────
  static Future<TaskResult> createTask({
    required String houseId,
    required String categoryId,
    required String assignedMemberId,
    required DateTime dueDate,
    String? note,
  }) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final newTask = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        categoryId: categoryId,
        categoryName: 'Yangi vazifa',
        categoryColor: const Color(0xFF2D8EFF),
        categoryIcon: Icons.task_rounded,
        assignedMemberId: assignedMemberId,
        assignedMemberName: 'A\'zo',
        dueDate: dueDate,
        status: TaskStatus.pending,
        note: note,
      );
      _mockTasks.add(newTask);
      return TaskResult.ok(newTask);
    }

    final res = await ApiService.post(
      '/tasks',
      {
        'houseId': houseId,
        'categoryId': categoryId,
        'assignedMemberId': assignedMemberId,
        'dueDate': dueDate.toIso8601String(),
        if (note != null) 'note': note,
      },
      auth: true,
    );

    if (!res.success) {
      return TaskResult.fail(res.error ?? 'Vazifa yaratishda xato');
    }

    final task = _parseTask(res.data['task'] as Map<String, dynamic>);
    return TaskResult.ok(task);
  }

  // ── Delete task ───────────────────────────────────────
  static Future<bool> deleteTask(String taskId) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      _mockTasks.removeWhere((t) => t.id == taskId);
      return true;
    }

    final res = await ApiService.delete('/tasks/$taskId', auth: true);
    return res.success;
  }

  // ── Parse task from JSON ───────────────────────────────
  static Task _parseTask(Map<String, dynamic> t) {
    return Task(
      id: t['id'].toString(),
      categoryId: t['categoryId'].toString(),
      categoryName: t['categoryName']?.toString() ?? 'Vazifa',
      categoryColor: _hexToColor(t['categoryColor']?.toString() ?? '#2D8EFF'),
      categoryIcon: _iconFromString(t['categoryIcon']?.toString()),
      assignedMemberId: t['assignedMemberId'].toString(),
      assignedMemberName: t['assignedMemberName']?.toString() ?? '',
      dueDate: DateTime.parse(t['dueDate'].toString()),
      status: _parseStatus(t['status']?.toString()),
      note: t['note']?.toString(),
      completedAt: t['completedAt'] != null
          ? DateTime.tryParse(t['completedAt'].toString())
          : null,
    );
  }

  static TaskStatus _parseStatus(String? s) {
    switch (s) {
      case 'inProgress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      case 'late':
        return TaskStatus.late;
      case 'missed':
        return TaskStatus.missed;
      default:
        return TaskStatus.pending;
    }
  }

  static Color _hexToColor(String hex) {
    try {
      final h = hex.replaceAll('#', '');
      return Color(int.parse('FF$h', radix: 16));
    } catch (_) {
      return const Color(0xFF2D8EFF);
    }
  }

  static IconData _iconFromString(String? name) {
    const map = <String, IconData>{
      'soup_kitchen': Icons.soup_kitchen_rounded,
      'cleaning_services': Icons.cleaning_services_rounded,
      'bakery_dining': Icons.bakery_dining_rounded,
      'water_drop': Icons.water_drop_rounded,
      'delete': Icons.delete_rounded,
      'bathroom': Icons.bathroom_rounded,
      'kitchen': Icons.kitchen_rounded,
    };
    return map[name] ?? Icons.task_rounded;
  }
}

// ── Result classes ─────────────────────────────────────

class TaskListResult {
  final bool success;
  final String? error;
  final List<Task> tasks;

  const TaskListResult._({
    required this.success,
    this.error,
    this.tasks = const [],
  });

  factory TaskListResult.ok(List<Task> tasks) =>
      TaskListResult._(success: true, tasks: tasks);

  factory TaskListResult.fail(String error) =>
      TaskListResult._(success: false, error: error);
}

class TaskResult {
  final bool success;
  final String? error;
  final Task? task;

  const TaskResult._({required this.success, this.error, this.task});

  factory TaskResult.ok(Task task) => TaskResult._(success: true, task: task);

  factory TaskResult.fail(String error) =>
      TaskResult._(success: false, error: error);
}
