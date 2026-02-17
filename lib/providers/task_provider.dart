import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../services/notification_service.dart';

class Achievement {
  final String id;
  final String title;
  final IconData icon;
  final bool unlocked;
  const Achievement(this.id, this.title, this.icon, this.unlocked);
}

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  String _searchQuery = '';
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;
  String? _categoryFilter;
  bool _showCompleted = true;
  bool _isDarkMode = false;
  String _localeCode = 'en';
  DateTime? _lastCompletionDate;
  int _currentStreak = 0;
  int _totalCompletedCount = 0;

  List<Task> get tasks => _tasks;
  List<Task> get filteredTasks => _filteredTasks;
  String get searchQuery => _searchQuery;
  TaskStatus? get statusFilter => _statusFilter;
  TaskPriority? get priorityFilter => _priorityFilter;
  String? get categoryFilter => _categoryFilter;
  bool get showCompleted => _showCompleted;
  bool get isDarkMode => _isDarkMode;
  String get localeCode => _localeCode;
  int get currentStreak => _currentStreak;
  int get totalCompletedCount => _totalCompletedCount;

  List<Achievement> get achievements {
    return [
      Achievement('first_5', 'First 5 tasks', Icons.star, _totalCompletedCount >= 5),
      Achievement('first_10', '10 tasks done', Icons.star_half, _totalCompletedCount >= 10),
      Achievement('first_25', '25 tasks done', Icons.workspace_premium, _totalCompletedCount >= 25),
      Achievement('first_50', '50 tasks done', Icons.emoji_events, _totalCompletedCount >= 50),
      Achievement('streak_3', '3-day streak', Icons.local_fire_department, _currentStreak >= 3),
      Achievement('streak_7', '7-day streak', Icons.whatshot, _currentStreak >= 7),
    ];
  }

  // Statistics
  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((task) => task.status == TaskStatus.completed).length;
  int get pendingTasks => _tasks.where((task) => task.status == TaskStatus.pending).length;
  int get inProgressTasks => _tasks.where((task) => task.status == TaskStatus.inProgress).length;
  int get overdueTasks => _tasks.where((task) => task.isOverdue).length;
  int get dueTodayTasks => _tasks.where((task) => task.isDueToday).length;
  int get dueTomorrowTasks => _tasks.where((task) => task.isDueTomorrow).length;

  double get completionRate {
    if (_tasks.isEmpty) return 0.0;
    return completedTasks / totalTasks;
  }

  TaskProvider() {
    _loadTasks();
    _loadSettings();
    _loadGamification().then((_) => notifyListeners());
  }

  // CRUD Operations
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _saveTasks();
    _applyFilters();
    if (task.dueDate != null) {
      await NotificationService.scheduleTaskReminder(
        id: task.id.hashCode % 0x7FFFFFFF,
        title: task.title,
        dueDate: task.dueDate!,
      );
    }
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final old = _tasks[index];
      _tasks[index] = task;
      await _saveTasks();
      _applyFilters();
      if (old.dueDate != task.dueDate) {
        await NotificationService.cancelReminder(old.id.hashCode % 0x7FFFFFFF);
        if (task.dueDate != null) {
          await NotificationService.scheduleTaskReminder(
            id: task.id.hashCode % 0x7FFFFFFF,
            title: task.title,
            dueDate: task.dueDate!,
          );
        }
      }
      notifyListeners();
    }
  }

  Future<void> deleteTask(String taskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx != -1) {
      await NotificationService.cancelReminder(_tasks[idx].id.hashCode % 0x7FFFFFFF);
    }
    _tasks.removeWhere((t) => t.id == taskId);
    await _saveTasks();
    _applyFilters();
    notifyListeners();
  }

  Future<void> toggleTaskStatus(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      TaskStatus newStatus;
      
      switch (task.status) {
        case TaskStatus.pending:
          newStatus = TaskStatus.inProgress;
          break;
        case TaskStatus.inProgress:
          newStatus = TaskStatus.completed;
          break;
        case TaskStatus.completed:
          newStatus = TaskStatus.pending;
          break;
        case TaskStatus.cancelled:
          newStatus = TaskStatus.pending;
          break;
      }
      
      _tasks[index] = task.copyWith(status: newStatus);
      if (newStatus == TaskStatus.completed) {
        _updateStreakOnComplete();
      }
      await _saveTasks();
      _applyFilters();
      _saveGamification();
      notifyListeners();
    }
  }

  void _updateStreakOnComplete() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _totalCompletedCount++;
    if (_lastCompletionDate == null) {
      _currentStreak = 1;
      _lastCompletionDate = today;
      return;
    }
    final last = _lastCompletionDate!;
    final lastDay = DateTime(last.year, last.month, last.day);
    final diff = today.difference(lastDay).inDays;
    if (diff == 0) return;
    if (diff == 1) {
      _currentStreak++;
      _lastCompletionDate = today;
    } else {
      _currentStreak = 1;
      _lastCompletionDate = today;
    }
  }

  Future<void> _loadGamification() async {
    final prefs = await SharedPreferences.getInstance();
    _totalCompletedCount = prefs.getInt('totalCompletedCount') ?? 0;
    _currentStreak = prefs.getInt('currentStreak') ?? 0;
    final lastStr = prefs.getString('lastCompletionDate');
    if (lastStr != null) {
      _lastCompletionDate = DateTime.tryParse(lastStr);
    }
  }

  Future<void> _saveGamification() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('totalCompletedCount', _totalCompletedCount);
    await prefs.setInt('currentStreak', _currentStreak);
    await prefs.setString('lastCompletionDate', _lastCompletionDate?.toIso8601String() ?? '');
  }

  Future<void> updateTaskPriority(String taskId, TaskPriority priority) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(priority: priority);
      await _saveTasks();
      _applyFilters();
      notifyListeners();
    }
  }

  // Filtering
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setStatusFilter(TaskStatus? status) {
    _statusFilter = status;
    _applyFilters();
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? priority) {
    _priorityFilter = priority;
    _applyFilters();
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    _applyFilters();
    notifyListeners();
  }

  void toggleShowCompleted() {
    _showCompleted = !_showCompleted;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _priorityFilter = null;
    _categoryFilter = null;
    _showCompleted = true;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredTasks = _tasks.where((task) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final title = task.title.toLowerCase();
        final description = task.description?.toLowerCase() ?? '';
        final tags = task.tags.map((tag) => tag.toLowerCase()).join(' ');
        
        if (!title.contains(query) && 
            !description.contains(query) && 
            !tags.contains(query)) {
          return false;
        }
      }

      // Status filter
      if (_statusFilter != null && task.status != _statusFilter) {
        return false;
      }

      // Priority filter
      if (_priorityFilter != null && task.priority != _priorityFilter) {
        return false;
      }

      // Category filter
      if (_categoryFilter != null && task.category != _categoryFilter) {
        return false;
      }

      // Show completed filter
      if (!_showCompleted && task.status == TaskStatus.completed) {
        return false;
      }

      return true;
    }).toList();

    // Sort by priority and due date
    _filteredTasks.sort((a, b) {
      // First sort by priority (high to low)
      if (a.priority.index != b.priority.index) {
        return b.priority.index.compareTo(a.priority.index);
      }
      
      // Then sort by due date (earliest first)
      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      } else if (a.dueDate != null) {
        return -1;
      } else if (b.dueDate != null) {
        return 1;
      }
      
      // Finally sort by creation date (newest first)
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  // Grouped tasks for different views
  List<Task> get todayTasks {
    return _filteredTasks.where((task) => task.isDueToday).toList();
  }

  List<Task> get tomorrowTasks {
    return _filteredTasks.where((task) => task.isDueTomorrow).toList();
  }

  List<Task> get filteredOverdueTasks {
    return _filteredTasks.where((task) => task.isOverdue).toList();
  }

  List<Task> get noDueDateTasks {
    return _filteredTasks.where((task) => task.dueDate == null).toList();
  }

  List<Task> get upcomingTasks {
    return _filteredTasks.where((task) => 
      task.dueDate != null && 
      !task.isDueToday && 
      !task.isDueTomorrow && 
      !task.isOverdue
    ).toList();
  }

  /// Tasks for "My Day": due today + overdue (pending/in progress)
  List<Task> get myDayTasks {
    final today = _filteredTasks.where((t) => t.isDueToday).toList();
    final overdue = _filteredTasks.where((t) => t.isOverdue).toList();
    final ids = <String>{};
    final result = <Task>[];
    for (final t in [...overdue, ...today]) {
      if (ids.add(t.id)) result.add(t);
    }
    result.sort((a, b) {
      if (a.dueDate != null && b.dueDate != null) return a.dueDate!.compareTo(b.dueDate!);
      if (a.dueDate != null) return -1;
      if (b.dueDate != null) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return result;
  }

  /// Tasks for a specific date (for calendar view)
  List<Task> tasksForDate(DateTime date) {
    return _filteredTasks.where((task) {
      if (task.dueDate == null) return false;
      final d = task.dueDate!;
      return d.year == date.year && d.month == date.month && d.day == date.day;
    }).toList();
  }

  // Categories
  List<String> get categories {
    final categories = _tasks
        .where((task) => task.category != null)
        .map((task) => task.category!)
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }

  // Tags
  List<String> get allTags {
    final tags = <String>{};
    for (final task in _tasks) {
      tags.addAll(task.tags);
    }
    return tags.toList()..sort();
  }

  // Theme - Optimized for instant response
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    _saveSettings().catchError((error) {
      assert(false, 'Settings save error: $error');
    });
  }

  void setLocale(String code) {
    if (_localeCode == code) return;
    _localeCode = code;
    notifyListeners();
    _saveSettings().catchError((_) {});
  }

  // Persistence
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = _tasks.map((task) => task.toJson()).toList();
    await prefs.setString('tasks', jsonEncode(tasksJson));
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksString = prefs.getString('tasks');
    if (tasksString != null && tasksString.isNotEmpty) {
      final tasksJson = jsonDecode(tasksString) as List;
      _tasks = tasksJson.map((json) => Task.fromJson(json)).toList();
      _applyFilters();
    } else {
      final hasSeenSampleData = prefs.getBool('hasSeenSampleData') ?? false;
      if (!hasSeenSampleData) {
        addSampleData();
        await _saveTasks();
        await prefs.setBool('hasSeenSampleData', true);
      }
    }
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    await prefs.setBool('showCompleted', _showCompleted);
    await prefs.setString('localeCode', _localeCode);
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    _showCompleted = prefs.getBool('showCompleted') ?? true;
    _localeCode = prefs.getString('localeCode') ?? 'tr';
  }

  // Bulk operations
  Future<void> deleteCompletedTasks() async {
    _tasks.removeWhere((task) => task.status == TaskStatus.completed);
    await _saveTasks();
    _applyFilters();
    notifyListeners();
  }

  Future<void> markAllAsCompleted() async {
    for (int i = 0; i < _tasks.length; i++) {
      if (_tasks[i].status != TaskStatus.completed) {
        _tasks[i] = _tasks[i].copyWith(status: TaskStatus.completed);
      }
    }
    await _saveTasks();
    _applyFilters();
    notifyListeners();
  }

  /// Export all tasks as JSON string for backup.
  String exportToJson() {
    final list = _tasks.map((t) => t.toJson()).toList();
    return jsonEncode(list);
  }

  /// Import tasks from JSON string (merge by id; new ids are appended).
  Future<String?> importFromJson(String jsonString) async {
    try {
      final list = jsonDecode(jsonString) as List;
      final existingIds = _tasks.map((t) => t.id).toSet();
      var added = 0;
      for (final item in list) {
        final task = Task.fromJson(item as Map<String, dynamic>);
        if (!existingIds.contains(task.id)) {
          _tasks.add(task);
          existingIds.add(task.id);
          added++;
        }
      }
      await _saveTasks();
      _applyFilters();
      notifyListeners();
      return added > 0 ? 'Imported $added task(s).' : 'No new tasks to import.';
    } catch (e) {
      return null;
    }
  }

  // Sample data for testing (Türkçe yerelleştirilmiş)
  void addSampleData() {
    final sampleTasks = [
      Task(
        id: '1',
        title: 'Proje sunumunu hazırla',
        description: 'Yarınki toplantı için PowerPoint sunumu oluştur',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: TaskPriority.high,
        category: 'İş',
        tags: ['sunum', 'toplantı'],
      ),
      Task(
        id: '2',
        title: 'Alışveriş listesi',
        description: 'Market alışveriş listesi hazırla',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        dueDate: DateTime.now(),
        priority: TaskPriority.medium,
        category: 'Kişisel',
        tags: ['alışveriş', 'market'],
      ),
      Task(
        id: '3',
        title: 'Kod incelemesi',
        description: 'Pull request\'leri incele ve geri bildirim ver',
        createdAt: DateTime.now(),
        priority: TaskPriority.high,
        category: 'İş',
        tags: ['kod', 'inceleme'],
      ),
      Task(
        id: '4',
        title: 'Egzersiz',
        description: '30 dakika koşu veya yürüyüş',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        status: TaskStatus.completed,
        category: 'Sağlık',
        tags: ['egzersiz', 'sağlık'],
      ),
    ];

    _tasks.addAll(sampleTasks);
    _applyFilters();
    notifyListeners();
  }
}
