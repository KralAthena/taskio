import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../constants/app_colors.dart';
import '../l10n/app_strings.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _tagsController = TextEditingController();
  final _estimatedMinutesController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  TaskPriority _selectedPriority = TaskPriority.medium;
  bool _isEditing = false;
  bool _isRecurring = false;
  String? _recurringPattern; // 'daily', 'weekly', 'monthly'

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _isEditing = true;
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description ?? '';
      _categoryController.text = widget.task!.category ?? '';
      _tagsController.text = widget.task!.tags.join(', ');
      _selectedDate = widget.task!.dueDate;
      _selectedPriority = widget.task!.priority;
      _isRecurring = widget.task!.isRecurring;
      _recurringPattern = widget.task!.recurringPattern;
      if (widget.task!.estimatedMinutes != null) {
        _estimatedMinutesController.text = widget.task!.estimatedMinutes.toString();
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _tagsController.dispose();
    _estimatedMinutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkGradient
            : AppColors.lightGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      20 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      _buildTitleField(),
                      const SizedBox(height: 20),
                      _buildDescriptionField(),
                      const SizedBox(height: 20),
                      _buildCategoryField(),
                      const SizedBox(height: 20),
                      _buildTagsField(),
                      const SizedBox(height: 20),
                      _buildPrioritySelector(),
                      const SizedBox(height: 20),
                      _buildDateTimeSelector(),
                      const SizedBox(height: 20),
                      _buildEstimatedMinutesField(),
                      const SizedBox(height: 20),
                      _buildRecurringSection(),
                      const SizedBox(height: 40),
                      _buildSaveButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isEditing ? AppStrings(Localizations.localeOf(context)).editTask : AppStrings(Localizations.localeOf(context)).newTask,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (_isEditing)
            IconButton(
              onPressed: _deleteTask,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.delete,
                  size: 20,
                  color: AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    final s = AppStrings(Localizations.localeOf(context));
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: TextFormField(
        controller: _titleController,
        decoration: InputDecoration(
          labelText: s.taskTitle,
          hintText: s.taskTitleHint,
          prefixIcon: Icon(
            Icons.title,
            color: AppColors.primaryPurple,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return s.taskTitleRequired;
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDescriptionField() {
    final s = AppStrings(Localizations.localeOf(context));
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: TextFormField(
        controller: _descriptionController,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: s.description,
          hintText: s.descriptionHint,
          prefixIcon: Icon(
            Icons.description,
            color: AppColors.primaryPurple,
          ),
          alignLabelWithHint: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCategoryField() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, _) {
        final s = AppStrings(Localizations.localeOf(context));
        final categories = taskProvider.categories;
        final query = _categoryController.text.trim().toLowerCase();
        final suggestions = query.isEmpty
            ? categories
            : categories.where((c) =>
                s.getCategoryDisplay(c).toLowerCase().contains(query) ||
                c.toLowerCase().contains(query)).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                ),
              ),
              child: TextFormField(
                controller: _categoryController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: s.category,
                  hintText: s.categoryHint,
                  prefixIcon: Icon(
                    Icons.category,
                    color: AppColors.secondaryRose,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: suggestions.take(5).map((c) {
                  final label = s.getCategoryDisplay(c);
                  return GestureDetector(
                    onTap: () {
                      _categoryController.text = label;
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryRose.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.secondaryRose.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(label, style: TextStyle(fontSize: 12, color: AppColors.secondaryRose)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildTagsField() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, _) {
        final s = AppStrings(Localizations.localeOf(context));
        final allTags = taskProvider.allTags;
        final query = _tagsController.text.trim().toLowerCase();
        final suggestions = query.isEmpty
            ? allTags
            : allTags.where((t) =>
                s.getTagDisplay(t).toLowerCase().contains(query) ||
                t.toLowerCase().contains(query)).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                ),
              ),
              child: TextFormField(
                controller: _tagsController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: s.tags,
                  hintText: s.tagsHint,
                  prefixIcon: Icon(
                    Icons.tag,
                    color: AppColors.primaryPurple,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: suggestions.take(8).map((tag) {
                  final label = s.getTagDisplay(tag);
                  return GestureDetector(
                    onTap: () {
                      final current = _tagsController.text.trim();
                      final toAdd = current.isEmpty ? label : '$current, $label';
                      _tagsController.text = toAdd;
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text('#$label', style: TextStyle(fontSize: 12, color: AppColors.primaryPurple)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPrioritySelector() {
    final s = AppStrings(Localizations.localeOf(context));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.priority,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: TaskPriority.values.map((priority) {
              final isSelected = _selectedPriority == priority;
              final label = priority == TaskPriority.high ? s.priorityHigh : priority == TaskPriority.medium ? s.priorityMedium : s.priorityLow;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedPriority = priority),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: isSelected ? _getPriorityGradient(priority) : null,
                      color: isSelected ? null : Theme.of(context).cardColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected 
                          ? Colors.transparent 
                          : Theme.of(context).dividerColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _getPriorityIcon(priority),
                          color: isSelected ? Colors.white : _getPriorityColor(priority),
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          style: TextStyle(
                            color: isSelected ? Colors.white : _getPriorityColor(priority),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings(Localizations.localeOf(context)).dueDate,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: AppColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _selectedDate != null
                              ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                              : AppStrings(Localizations.localeOf(context)).selectDate,
                          style: TextStyle(
                            color: _selectedDate != null
                                ? Theme.of(context).textTheme.bodyMedium?.color
                                : Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: _selectTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: AppColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _selectedTime != null
                              ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}'
                              : AppStrings(Localizations.localeOf(context)).selectTime,
                          style: TextStyle(
                            color: _selectedTime != null
                                ? Theme.of(context).textTheme.bodyMedium?.color
                                : Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEstimatedMinutesField() {
    final s = AppStrings(Localizations.localeOf(context));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.estimatedMinutes,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _estimatedMinutesController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: s.estimatedMinutesHint,
              prefixIcon: Icon(Icons.timer_outlined, color: AppColors.info, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                ),
              ),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildRecurringSection() {
    final s = AppStrings(Localizations.localeOf(context));
    final patterns = [
      (null, s.none),
      ('daily', s.daily),
      ('weekly', s.weekly),
      ('monthly', s.monthly),
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.repeat, color: AppColors.secondaryRose, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.recurringTask,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch(
                value: _isRecurring,
                onChanged: (v) => setState(() {
                  _isRecurring = v;
                  if (!v) {
                    _recurringPattern = null;
                  } else {
                    _recurringPattern ??= 'daily';
                  }
                }),
                activeTrackColor: AppColors.secondaryRose.withValues(alpha: 0.5),
                activeThumbColor: AppColors.secondaryRose,
              ),
            ],
          ),
          if (_isRecurring) ...[
            const SizedBox(height: 16),
            Text(
              s.recurringPattern,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: patterns.map((p) {
                final value = p.$1;
                final label = p.$2;
                final selected = _recurringPattern == value;
                return GestureDetector(
                  onTap: () => setState(() => _recurringPattern = value),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.secondaryRose.withValues(alpha: 0.2)
                          : Theme.of(context).cardColor.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? AppColors.secondaryRose
                            : Theme.of(context).dividerColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? AppColors.secondaryRose : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowPurple,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _saveTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          _isEditing ? AppStrings(Localizations.localeOf(context)).update : AppStrings(Localizations.localeOf(context)).save,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final taskProvider = context.read<TaskProvider>();
      
      DateTime? dueDate;
      if (_selectedDate != null) {
        if (_selectedTime != null) {
          dueDate = DateTime(
            _selectedDate!.year,
            _selectedDate!.month,
            _selectedDate!.day,
            _selectedTime!.hour,
            _selectedTime!.minute,
          );
        } else {
          dueDate = _selectedDate;
        }
      }

      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      final estimatedMins = int.tryParse(_estimatedMinutesController.text.trim());
      final task = Task(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        createdAt: widget.task?.createdAt ?? DateTime.now(),
        dueDate: dueDate,
        priority: _selectedPriority,
        status: widget.task?.status ?? TaskStatus.pending,
        tags: tags,
        category: _categoryController.text.trim().isEmpty
            ? null
            : _categoryController.text.trim(),
        estimatedMinutes: estimatedMins,
        isRecurring: _isRecurring,
        recurringPattern: _isRecurring ? _recurringPattern : null,
      );

      final s = AppStrings(Localizations.localeOf(context));
      if (_isEditing) {
        taskProvider.updateTask(task);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.taskUpdated)),
        );
      } else {
        taskProvider.addTask(task);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.taskSaved)),
        );
      }

      Navigator.pop(context);
    }
  }

  void _deleteTask() {
    if (widget.task != null) {
      final s = AppStrings(Localizations.localeOf(context));
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.deleteTask),
          content: Text('${s.deleteTaskConfirm}\n\n"${widget.task!.title}"'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<TaskProvider>().deleteTask(widget.task!.id);
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.taskDeleted)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: Text(s.delete),
            ),
          ],
        ),
      );
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  LinearGradient _getPriorityGradient(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return const LinearGradient(
          colors: [AppColors.priorityHigh, AppColors.secondaryRose],
        );
      case TaskPriority.medium:
        return const LinearGradient(
          colors: [AppColors.priorityMedium, AppColors.accentOrange],
        );
      case TaskPriority.low:
        return const LinearGradient(
          colors: [AppColors.priorityLow, AppColors.accentGreen],
        );
    }
  }

  IconData _getPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Icons.priority_high;
      case TaskPriority.medium:
        return Icons.remove;
      case TaskPriority.low:
        return Icons.keyboard_arrow_down;
    }
  }
}
