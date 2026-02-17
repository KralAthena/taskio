import 'dart:ui';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/task_provider.dart';
import '../constants/app_colors.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/search_bar.dart';
import '../widgets/filter_chip.dart';
import '../widgets/app_icon.dart';
import '../utils/page_transitions.dart';
import '../utils/adaptive_ui.dart';
import '../utils/task_parser.dart';
import '../l10n/app_strings.dart';

import 'add_task_screen.dart';
import 'settings_screen.dart';
import 'task_details_screen.dart';

enum ViewMode { list, myDay, kanban, calendar }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  ViewMode _viewMode = ViewMode.list;
  DateTime _selectedCalendarDate = DateTime.now();
  final TextEditingController _quickAddController = TextEditingController();
  late ConfettiController _confettiController;
  late AnimationController _headerAnimationController;
  late AnimationController _fabAnimationController;
  late Animation<double> _headerSlideAnimation;
  late Animation<double> _headerFadeAnimation;
  late Animation<double> _fabScaleAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500), // Faster header animation
      vsync: this,
    );
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200), // Faster FAB animation
      vsync: this,
    );

    _headerSlideAnimation = Tween<double>(
      begin: -50.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _headerFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeOut,
    ));

    _fabScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.elasticOut,
    ));

    _tabController.addListener(() {
      setState(() {});
    });

    _confettiController = ConfettiController(duration: const Duration(seconds: 2));

    // Start animations
    _headerAnimationController.forward();
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _quickAddController.dispose();
    _confettiController.dispose();
    _headerAnimationController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Scaffold(
          body: Stack(
            children: [
              Container(
            decoration: BoxDecoration(
              gradient: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkGradient
                : AppColors.lightGradient,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildPremiumHeader(context, taskProvider),
                  _buildEnhancedStatsSection(context, taskProvider),
                  _buildQuickAdd(context, taskProvider),
                  _buildSearchAndFilters(context, taskProvider),
                  _buildViewModeSelector(context),
                  Expanded(
                    child: _buildViewContent(context, taskProvider),
                  ),
                ],
              ),
            ),
          ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  maxBlastForce: 20,
                  minBlastForce: 10,
                  gravity: 0.2,
                  shouldLoop: false,
                  colors: const [
                    AppColors.primaryPurple,
                    AppColors.secondaryRose,
                    AppColors.success,
                    AppColors.accentYellow,
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: _buildPremiumFAB(context),
        );
      },
    );
  }

  Widget _buildPremiumHeader(BuildContext context, TaskProvider taskProvider) {
    final strings = AppStrings(Localizations.localeOf(context));
    return AnimatedBuilder(
      animation: _headerAnimationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _headerSlideAnimation.value),
          child: Opacity(
            opacity: _headerFadeAnimation.value,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const AppIcon(size: 48, showShadow: false),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    strings.appTitle,
                                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: MediaQuery.sizeOf(context).width < 360 ? 24 : 28,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                strings.appSubtitle,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildThemeToggleButton(context, taskProvider),
                  const SizedBox(width: 12),
                  _buildSettingsButton(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeToggleButton(BuildContext context, TaskProvider taskProvider) {
    return Container(
      decoration: BoxDecoration(
        gradient: Theme.of(context).brightness == Brightness.dark
          ? AppColors.cardGradientDark 
          : AppColors.cardGradientLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowPurple,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Haptic feedback for premium feel
            HapticFeedback.selectionClick();
            taskProvider.toggleDarkMode();
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150), // Faster transition
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: child,
                );
              },
              child: Icon(
                taskProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                key: ValueKey(taskProvider.isDarkMode),
                color: AppColors.primaryPurple,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: Theme.of(context).brightness == Brightness.dark
          ? AppColors.cardGradientDark
          : AppColors.cardGradientLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowPurple,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            _showSettingsScreen(context);
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            child: Icon(
              Icons.settings,
              color: AppColors.primaryPurple,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedStatsSection(BuildContext context, TaskProvider taskProvider) {
    final strings = AppStrings(Localizations.localeOf(context));
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isNarrow = screenWidth < 380;
    final cardWidth = isNarrow ? 88.0 : 100.0;
    final cardHeight = isNarrow ? 68.0 : 72.0;
    return SizedBox(
      height: cardHeight + 8,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          StatsCard(
            title: strings.statsTotal,
            value: taskProvider.totalTasks.toString(),
            icon: Icons.task_alt,
            color: AppColors.primaryPurple,
            width: cardWidth,
            height: cardHeight,
          ),
          SizedBox(width: isNarrow ? 8 : 12),
          StatsCard(
            title: strings.statsCompleted,
            value: taskProvider.completedTasks.toString(),
            icon: Icons.check_circle,
            color: AppColors.success,
            width: cardWidth,
            height: cardHeight,
          ),
          SizedBox(width: isNarrow ? 8 : 12),
          StatsCard(
            title: strings.statsPending,
            value: taskProvider.pendingTasks.toString(),
            icon: Icons.schedule,
            color: AppColors.warning,
            width: cardWidth,
            height: cardHeight,
          ),
          SizedBox(width: isNarrow ? 8 : 12),
          StatsCard(
            title: strings.statsOverdue,
            value: taskProvider.overdueTasks.toString(),
            icon: Icons.warning,
            color: AppColors.error,
            width: cardWidth,
            height: cardHeight,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAdd(BuildContext context, TaskProvider taskProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                ),
              ),
              child: TextField(
                controller: _quickAddController,
                decoration: InputDecoration(
                  hintText: AppStrings(Localizations.localeOf(context)).quickAddHint,
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submitQuickAdd(context, taskProvider),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _submitQuickAdd(context, taskProvider),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowPurple,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showSuggestedTasks(context, taskProvider),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Icon(
                  Icons.lightbulb_outline,
                  color: AppColors.accentYellow,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submitQuickAdd(BuildContext context, TaskProvider taskProvider) {
    final text = _quickAddController.text.trim();
    if (text.isEmpty) return;
    final parsed = TaskParser.parse(text);
    if (parsed.title.isEmpty) return;
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: parsed.title,
      createdAt: DateTime.now(),
      dueDate: parsed.dueDate,
      priority: parsed.priority,
      tags: parsed.tags,
      category: parsed.category,
    );
    taskProvider.addTask(task);
    _quickAddController.clear();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings(Localizations.localeOf(context)).taskAdded(parsed.title)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showSuggestedTasks(BuildContext context, TaskProvider taskProvider) {
    final suggested = taskProvider.myDayTasks;
    final strings = AppStrings(Localizations.localeOf(context));
    if (suggested.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.noSuggestedTasks),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.5,
        decoration: BoxDecoration(
          color: Theme.of(ctx).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowPurple,
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, color: AppColors.accentYellow, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    strings.suggestedForYouTitle,
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: suggested.length,
                itemBuilder: (context, index) {
                  final task = suggested[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskCard(
                      task: task,
                      onTap: () {
                        Navigator.pop(ctx);
                        _showTaskDetails(context, task);
                      },
                      onStatusChanged: (t) {
                        taskProvider.toggleTaskStatus(t.id);
                      },
                      onDelete: (t) => _deleteTask(t),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context, TaskProvider taskProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: EdgeInsets.fromLTRB(12, 10, 12, _viewMode == ViewMode.list ? 8 : 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomSearchBar(
                  onChanged: taskProvider.setSearchQuery,
                  hintText: AppStrings(Localizations.localeOf(context)).searchHint,
                ),
                if (_viewMode != ViewMode.list) ...[
                  const SizedBox(height: 10),
                  _buildFilterChips(context, taskProvider),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, TaskProvider taskProvider) {
    final strings = AppStrings(Localizations.localeOf(context));
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        children: [
          CustomFilterChip(
            label: strings.all,
            isSelected: taskProvider.statusFilter == null,
            onTap: () => taskProvider.setStatusFilter(null),
          ),
          const SizedBox(width: 8),
          CustomFilterChip(
            label: strings.pending,
            isSelected: taskProvider.statusFilter == TaskStatus.pending,
            onTap: () => taskProvider.setStatusFilter(TaskStatus.pending),
          ),
          const SizedBox(width: 8),
          CustomFilterChip(
            label: strings.inProgress,
            isSelected: taskProvider.statusFilter == TaskStatus.inProgress,
            onTap: () => taskProvider.setStatusFilter(TaskStatus.inProgress),
          ),
          const SizedBox(width: 8),
          CustomFilterChip(
            label: strings.completed,
            isSelected: taskProvider.statusFilter == TaskStatus.completed,
            onTap: () => taskProvider.setStatusFilter(TaskStatus.completed),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildViewModeSelector(BuildContext context) {
    final strings = AppStrings(Localizations.localeOf(context));
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(left: 4, right: 24),
        children: [
          _viewModeChip(context, ViewMode.list, Icons.list_alt, strings.list),
          const SizedBox(width: 10),
          _viewModeChip(context, ViewMode.myDay, Icons.today, strings.myDay),
          const SizedBox(width: 10),
          _viewModeChip(context, ViewMode.kanban, Icons.view_kanban, strings.kanban, tooltip: strings.kanbanDescription),
          const SizedBox(width: 10),
          _viewModeChip(context, ViewMode.calendar, Icons.calendar_month, strings.calendar),
        ],
      ),
    );
  }

  Widget _viewModeChip(BuildContext context, ViewMode mode, IconData icon, String label, {String? tooltip}) {
    final isSelected = _viewMode == mode;
    final isNarrow = MediaQuery.sizeOf(context).width < 380;
    final chip = GestureDetector(
      onTap: () => setState(() => _viewMode = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: BoxConstraints(minWidth: isNarrow ? 72 : 90),
        padding: EdgeInsets.symmetric(horizontal: isNarrow ? 10 : 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : Theme.of(context).cardColor.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.transparent : Theme.of(context).dividerColor.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: isNarrow ? 18 : 20, color: isSelected ? Colors.white : Theme.of(context).iconTheme.color),
            SizedBox(width: isNarrow ? 6 : 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontSize: isNarrow ? 12 : 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (tooltip != null && tooltip.isNotEmpty) {
      return Tooltip(message: tooltip, waitDuration: const Duration(milliseconds: 500), child: chip);
    }
    return chip;
  }

  Widget _buildViewContent(BuildContext context, TaskProvider taskProvider) {
    switch (_viewMode) {
      case ViewMode.list:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTabBar(context),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 120),
                child: _buildTaskContent(context, taskProvider),
              ),
            ),
          ],
        );
      case ViewMode.myDay:
        return _buildTaskList(
          taskProvider.myDayTasks,
          AppStrings(Localizations.localeOf(context)).nothingForToday,
        );
      case ViewMode.kanban:
        return _buildKanbanView(context, taskProvider);
      case ViewMode.calendar:
        return _buildCalendarView(context, taskProvider);
    }
  }

  double _kanbanColumnWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w < 360 ? 140.0 : 160.0;
  }

  Widget _buildKanbanView(BuildContext context, TaskProvider taskProvider) {
    final strings = AppStrings(Localizations.localeOf(context));
    final colWidth = _kanbanColumnWidth(context);
    final pending = taskProvider.tasks.where((t) => t.status == TaskStatus.pending).toList();
    final inProgress = taskProvider.tasks.where((t) => t.status == TaskStatus.inProgress).toList();
    final completed = taskProvider.tasks.where((t) => t.status == TaskStatus.completed).toList();
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ListView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomPad),
      physics: const BouncingScrollPhysics(),
      children: [
        SizedBox(
          width: colWidth,
          child: _kanbanColumn(context, taskProvider, strings.pending, TaskStatus.pending, pending, colWidth),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: colWidth,
          child: _kanbanColumn(context, taskProvider, strings.inProgress, TaskStatus.inProgress, inProgress, colWidth),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: colWidth,
          child: _kanbanColumn(context, taskProvider, strings.completed, TaskStatus.completed, completed, colWidth),
        ),
      ],
    );
  }

  Widget _kanbanColumn(BuildContext context, TaskProvider taskProvider, String title, TaskStatus status, List<Task> tasks, double colWidth) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkCard.withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder.withValues(alpha: 0.5) : AppColors.lightBorder.withValues(alpha: 0.6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primaryPurple,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${tasks.length}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryPurple,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: tasks.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 36,
                              color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.35),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings(Localizations.localeOf(context)).noTasksFound,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DragTarget<Task>(
                            onAcceptWithDetails: (details) {
                              context.read<TaskProvider>().updateTask(details.data.copyWith(status: status));
                            },
                            builder: (context, candidateData, rejectedData) {
                              return LongPressDraggable<Task>(
                                data: task,
                                feedback: Material(
                                  elevation: 12,
                                  borderRadius: BorderRadius.circular(14),
                                  shadowColor: AppColors.primaryPurple.withValues(alpha: 0.25),
                                  child: SizedBox(
                                    width: colWidth - 20,
                                    child: _KanbanTaskTile(task: task),
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.4,
                                  child: _KanbanTaskTile(
                                    task: task,
                                    onTap: () => _showTaskDetails(context, task),
                                  ),
                                ),
                                child: _KanbanTaskTile(
                                  task: task,
                                  onTap: () => _showTaskDetails(context, task),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarView(BuildContext context, TaskProvider taskProvider) {
    final strings = AppStrings(Localizations.localeOf(context));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasksForDate = taskProvider.tasksForDate(_selectedCalendarDate);
    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCard.withValues(alpha: 0.5)
                        : Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder.withValues(alpha: 0.4) : AppColors.lightBorder.withValues(alpha: 0.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.05),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: _buildTableCalendar(context, taskProvider),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        strings.calendarTasksOn(_selectedCalendarDate),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.85),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (tasksForDate.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: Text(
                  strings.noTasksOnThisDay,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              104 + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = tasksForDate[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Slidable(
                      key: ValueKey(task.id),
                      startActionPane: ActionPane(
                        motion: const DrawerMotion(),
                        extentRatio: 0.25,
                        children: [
                          SlidableAction(
                            onPressed: (_) {
                              if (task.status != TaskStatus.completed) {
                                _toggleTaskStatus(task);
                                _confettiController.play();
                              }
                            },
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            icon: Icons.check_circle,
                            label: AppStrings(Localizations.localeOf(context)).done,
                          ),
                        ],
                      ),
                      endActionPane: ActionPane(
                        motion: const DrawerMotion(),
                        extentRatio: 0.25,
                        children: [
                          SlidableAction(
                            onPressed: (_) => _deleteTask(task),
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
                            icon: Icons.delete,
                            label: AppStrings(Localizations.localeOf(context)).delete,
                          ),
                        ],
                      ),
                      child: TaskCard(
                        task: task,
                        onTap: () => _showTaskDetails(context, task),
                        onStatusChanged: (t) => _toggleTaskStatus(t),
                        onDelete: (t) => _deleteTask(t),
                      ),
                    ),
                  );
                },
                childCount: tasksForDate.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTableCalendar(BuildContext context, TaskProvider taskProvider) {
    final loc = Localizations.localeOf(context);
    final localeStr = loc.languageCode == 'tr' ? 'tr_TR' : loc.toString();
    return TableCalendar(
      locale: localeStr,
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _selectedCalendarDate,
      selectedDayPredicate: (day) => _isSameDay(_selectedCalendarDate, day),
      onDaySelected: (selectedDay, focusedDay) {
        if (!_isSameDay(_selectedCalendarDate, selectedDay)) {
          setState(() => _selectedCalendarDate = selectedDay);
        }
      },
      calendarFormat: CalendarFormat.month,
      eventLoader: (day) => taskProvider.tasksForDate(day),
      daysOfWeekHeight: 32,
      rowHeight: 40,
      calendarStyle: CalendarStyle(
        cellPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        selectedDecoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        todayDecoration: BoxDecoration(
          color: AppColors.primaryPurple.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        markerDecoration: BoxDecoration(
          color: AppColors.secondaryRose,
          shape: BoxShape.circle,
        ),
        defaultTextStyle: TextStyle(
          fontSize: 14,
          color: Theme.of(context).textTheme.bodyMedium?.color,
          fontWeight: FontWeight.w500,
        ),
        selectedTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        todayTextStyle: TextStyle(
          color: AppColors.primaryPurple,
          fontWeight: FontWeight.w600,
        ),
      ),
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        leftChevronIcon: Icon(Icons.chevron_left_rounded, color: Theme.of(context).iconTheme.color, size: 28),
        rightChevronIcon: Icon(Icons.chevron_right_rounded, color: Theme.of(context).iconTheme.color, size: 28),
        titleTextStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
        headerPadding: const EdgeInsets.only(bottom: 16),
      ),
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildTabBar(BuildContext context) {
    final strings = AppStrings(Localizations.localeOf(context));
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      padding: const EdgeInsets.fromLTRB(6, 4, 14, 6),
      decoration: BoxDecoration(
        gradient: Theme.of(context).brightness == Brightness.dark
            ? AppColors.cardGradientDark
            : AppColors.cardGradientLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowPurple,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowPurple,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.85),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
        labelPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        tabs: [
          Tab(child: Text(strings.all)),
          Tab(child: Text(strings.pending)),
          Tab(child: Text(strings.inProgress)),
          Tab(child: Text(strings.completed)),
        ],
      ),
    );
  }

  Widget _buildTaskContent(BuildContext context, TaskProvider taskProvider) {
    final strings = AppStrings(Localizations.localeOf(context));
    return TabBarView(
      controller: _tabController,
      physics: const BouncingScrollPhysics(),
      children: [
        _buildTaskList(taskProvider.filteredTasks, strings.noTasksFound),
        _buildTaskList(
          taskProvider.tasks.where((task) => task.status == TaskStatus.pending).toList(),
          strings.noPendingTasks,
        ),
        _buildTaskList(
          taskProvider.tasks.where((task) => task.status == TaskStatus.inProgress).toList(),
          strings.noTasksInProgress,
        ),
        _buildTaskList(
          taskProvider.tasks.where((task) => task.status == TaskStatus.completed).toList(),
          strings.noCompletedTasks,
        ),
      ],
    );
  }

  Widget _buildTaskList(List<Task> tasks, String emptyMessage) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    if (tasks.isEmpty) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + bottomPadding),
        children: [
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: isDark ? AppColors.cardGradientDark : AppColors.cardGradientLight,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowPurple,
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.task_alt,
                    size: 64,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.3),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Shimmer.fromColors(
            baseColor: isDark ? AppColors.darkCard : AppColors.shimmerBase,
            highlightColor: isDark ? AppColors.darkBorder : AppColors.shimmerHighlight,
            child: Column(
              children: List.generate(3, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              )),
            ),
          ),
        ],
      );
    }

    return AnimationLimiter(
        child: PerformanceUtils.optimizedListView(
          padding: EdgeInsets.fromLTRB(
            AdaptiveUI.getSpacing(context, mobile: 16, tablet: 24, desktop: 32),
            16,
            AdaptiveUI.getSpacing(context, mobile: 16, tablet: 24, desktop: 32),
            104 + bottomPadding,
          ),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 200),
              child: SlideAnimation(
                verticalOffset: 20.0,
                child: FadeInAnimation(
                  child: Slidable(
                    key: ValueKey(task.id),
                    startActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      extentRatio: 0.25,
                      children: [
                        SlidableAction(
                          onPressed: (_) {
                            if (task.status != TaskStatus.completed) {
                              _toggleTaskStatus(task);
                              _confettiController.play();
                            }
                          },
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          icon: Icons.check_circle,
                          label: AppStrings(Localizations.localeOf(context)).done,
                        ),
                      ],
                    ),
                    endActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      extentRatio: 0.25,
                      children: [
                        SlidableAction(
                          onPressed: (_) => _deleteTask(task),
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: AppStrings(Localizations.localeOf(context)).delete,
                        ),
                      ],
                    ),
                    child: TaskCard(
                      task: task,
                      onTap: () => _showTaskDetails(context, task),
                      onStatusChanged: (t) => _toggleTaskStatus(t),
                      onDelete: (t) => _deleteTask(t),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
  }

  Widget _buildPremiumFAB(BuildContext context) {
    return AnimatedBuilder(
      animation: _fabAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _fabScaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowPurple,
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Semantics(
              button: true,
              label: AppStrings(Localizations.localeOf(context)).newTask,
              child: FloatingActionButton(
                onPressed: () => _showAddTaskScreen(context),
                backgroundColor: Colors.transparent,
                elevation: 0,
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSettingsScreen(BuildContext context) {
    Navigator.push(
      context,
      PageTransitions.slideTransition(
        page: const SettingsScreen(),
        beginOffset: const Offset(1.0, 0.0),
      ),
    );
  }

  void _showAddTaskScreen(BuildContext context) {
    Navigator.push(
      context,
      PageTransitions.scaleTransition(
        page: const AddTaskScreen(),
      ),
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    Navigator.push(
      context,
      PageTransitions.heroTransition(
        page: TaskDetailsScreen(task: task),
      ),
    );
  }

  void _toggleTaskStatus(Task task) {
    final wasInProgress = task.status == TaskStatus.inProgress;
    context.read<TaskProvider>().toggleTaskStatus(task.id);
    if (wasInProgress) _confettiController.play();
  }

  void _deleteTask(Task task) {
    final strings = AppStrings(Localizations.localeOf(context));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(strings.deleteTask),
        content: Text(strings.deleteTaskConfirmMessage(task.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskProvider>().deleteTask(task.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(strings.taskDeletedSnack),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
  }
}

/// Kompakt Kanban kartı: sadece başlık, öncelik ve tarih.
class _KanbanTaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const _KanbanTaskTile({required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface.withValues(alpha: 0.5)
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: task.isOverdue
                  ? AppColors.error.withValues(alpha: 0.25)
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder).withValues(alpha: 0.4),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: task.status == TaskStatus.completed ? TextDecoration.lineThrough : null,
                        color: task.status == TaskStatus.completed
                            ? Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.65)
                            : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: task.priorityColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              if (task.dueDate != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 12, color: AppColors.warning.withValues(alpha: 0.9)),
                    const SizedBox(width: 4),
                    Text(
                      task.formattedDueDate,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
