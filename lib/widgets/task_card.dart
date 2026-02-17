import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/task.dart';
import '../constants/app_colors.dart';
import '../l10n/app_strings.dart';
import '../utils/neumorphism.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback? onTap;
  final Function(Task)? onStatusChanged;
  final Function(Task)? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onStatusChanged,
    this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, 0.02),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: SlideTransition(
            position: _slideAnimation,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: widget.task.isOverdue 
                        ? AppColors.error.withValues(alpha: 0.3)
                        : Theme.of(context).dividerColor.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                                      child: MicroInteractions.rippleEffect(
                      onTap: () {
                        // Haptic feedback for premium feel
                        HapticFeedback.lightImpact();
                        widget.onTap?.call();
                      },
                      rippleColor: AppColors.primaryPurple,
                      borderRadius: 24,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: widget.task.status == TaskStatus.completed
                          ? LinearGradient(
                              colors: [
                                AppColors.success.withValues(alpha: 0.1),
                                AppColors.success.withValues(alpha: 0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : Theme.of(context).brightness == Brightness.dark
                            ? AppColors.cardGradientDark
                            : AppColors.cardGradientLight,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowPurple,
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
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
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            widget.task.title,
                                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                              decoration: widget.task.status == TaskStatus.completed
                                                ? TextDecoration.lineThrough
                                                : null,
                                              color: widget.task.status == TaskStatus.completed
                                                ? Theme.of(context).textTheme.titleLarge?.color?.withValues(alpha: 0.6)
                                                : null,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        _buildPriorityIndicator(),
                                      ],
                                    ),
                                    if (widget.task.description != null && widget.task.description!.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        widget.task.description!,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              _buildStatusButton(),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              if (widget.task.dueDate != null) ...[
                                _buildDueDateChip(),
                                const SizedBox(width: 12),
                              ],
                              if (widget.task.category != null) ...[
                                _buildCategoryChip(),
                                const SizedBox(width: 12),
                              ],
                              const Spacer(),
                              _buildActionButtons(),
                            ],
                          ),
                          if (widget.task.tags.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _buildTagsRow(),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriorityIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.task.priorityColor.withValues(alpha: 0.1),
            widget.task.priorityColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.task.priorityColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.task.priorityIcon,
            size: 14,
            color: widget.task.priorityColor,
          ),
          const SizedBox(width: 6),
          Text(
            widget.task.priorityText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: widget.task.priorityColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton() {
    return MicroInteractions.bounceOnTap(
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onStatusChanged?.call(widget.task);
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getStatusColor().withValues(alpha: 0.1),
              _getStatusColor().withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _getStatusColor().withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _getStatusColor().withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          widget.task.statusIcon,
          size: 20,
          color: _getStatusColor(),
        ),
      ),
    );
  }

  Widget _buildDueDateChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.task.isOverdue 
              ? AppColors.error.withValues(alpha: 0.1)
              : AppColors.info.withValues(alpha: 0.1),
            widget.task.isOverdue 
              ? AppColors.error.withValues(alpha: 0.05)
              : AppColors.info.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.task.isOverdue 
            ? AppColors.error.withValues(alpha: 0.3)
            : AppColors.info.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule,
            size: 14,
            color: widget.task.isOverdue ? AppColors.error : AppColors.info,
          ),
          const SizedBox(width: 6),
          Text(
            widget.task.formattedDueDate,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: widget.task.isOverdue ? AppColors.error : AppColors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.secondaryRose.withValues(alpha: 0.1),
            AppColors.secondaryRose.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.secondaryRose.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        AppStrings(Localizations.localeOf(context)).getCategoryDisplay(widget.task.category!),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryRose,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.onDelete != null) ...[
          MicroInteractions.bounceOnTap(
            onTap: () {
              HapticFeedback.heavyImpact();
              widget.onDelete?.call(widget.task);
            },
            scale: 0.9,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.error.withValues(alpha: 0.1),
                    AppColors.error.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.delete_outline,
                size: 18,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTagsRow() {
    final s = AppStrings(Localizations.localeOf(context));
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.task.tags.map((tag) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryPurple.withValues(alpha: 0.1),
              AppColors.primaryPurple.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.primaryPurple.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Text(
          '#${s.getTagDisplay(tag)}',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.primaryPurple,
            fontWeight: FontWeight.w500,
          ),
        ),
      )).toList(),
    );
  }

  Color _getStatusColor() {
    switch (widget.task.status) {
      case TaskStatus.pending:
        return AppColors.warning;
      case TaskStatus.inProgress:
        return AppColors.info;
      case TaskStatus.completed:
        return AppColors.success;
      case TaskStatus.cancelled:
        return AppColors.error;
    }
  }
}
