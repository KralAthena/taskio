import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart' show getTemporaryDirectory;
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/task_provider.dart';
import '../constants/app_colors.dart';
import '../l10n/app_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                child: _buildSettingsList(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final s = AppStrings(Localizations.localeOf(context));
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
          Text(
            s.settings,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    final s = AppStrings(Localizations.localeOf(context));
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomPadding),
            children: [
              _buildSectionHeader(context, s.appearance),
              _buildThemeToggle(context, taskProvider),
              const SizedBox(height: 20),
              _buildSectionHeader(context, s.taskManagement),
              _buildShowCompletedToggle(context, taskProvider),
              const SizedBox(height: 20),
              _buildSectionHeader(context, s.progress),
              _buildStreakCard(context, taskProvider),
              const SizedBox(height: 12),
              _buildAchievementsSection(context, taskProvider),
              const SizedBox(height: 20),
              _buildSectionHeader(context, s.dataAndBackup),
              _buildExportImport(context, taskProvider),
              const SizedBox(height: 20),
              _buildSectionHeader(context, s.language),
              _buildLanguageSelector(context, taskProvider),
              const SizedBox(height: 20),
              _buildSectionHeader(context, s.about),
              _buildAboutItem(context, s.version, '1.0.0'),
              _buildAboutItem(context, s.developer, s.appTeam),
              SizedBox(height: 20 + bottomPadding),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.primaryPurple,
        ),
      ),
    );
  }

  Widget _buildThemeToggle(BuildContext context, TaskProvider taskProvider) {
    final s = AppStrings(Localizations.localeOf(context));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            taskProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            color: AppColors.primaryPurple,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.darkMode,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  s.darkModeDescription,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: taskProvider.isDarkMode,
            onChanged: (value) => taskProvider.toggleDarkMode(),
            activeThumbColor: AppColors.primaryPurple,
          ),
        ],
      ),
    );
  }

  Widget _buildShowCompletedToggle(BuildContext context, TaskProvider taskProvider) {
    final s = AppStrings(Localizations.localeOf(context));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: AppColors.success,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.showCompleted,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  s.showCompletedDescription,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: taskProvider.showCompleted,
            onChanged: (value) => taskProvider.toggleShowCompleted(),
            activeThumbColor: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, TaskProvider taskProvider) {
    final s = AppStrings(Localizations.localeOf(context));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.local_fire_department, color: AppColors.accentOrange, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${taskProvider.currentStreak} ${s.dayStreak}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${taskProvider.totalCompletedCount} ${s.tasksCompleted}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection(BuildContext context, TaskProvider taskProvider) {
    final s = AppStrings(Localizations.localeOf(context));
    final achievements = taskProvider.achievements;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.achievements,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPurple,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: achievements.map((a) {
              return Tooltip(
                message: a.title,
                child: Icon(
                  a.icon,
                  size: 28,
                  color: a.unlocked ? AppColors.accentYellow : Theme.of(context).iconTheme.color?.withValues(alpha: 0.3),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildExportImport(BuildContext context, TaskProvider taskProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final json = taskProvider.exportToJson();
                final dir = await getTemporaryDirectory();
                final path = '${dir.path}/taskio_backup_${DateTime.now().millisecondsSinceEpoch}.json';
                final file = File(path);
                await file.writeAsString(json);
                await Share.shareXFiles([XFile(path)], text: 'Taskio backup');
              },
              icon: const Icon(Icons.upload_file),
              label: Text(AppStrings(Localizations.localeOf(context)).exportShareBackup),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['json'],
                );
                if (result == null || result.files.single.path == null) return;
                final path = result.files.single.path!;
                final file = File(path);
                final jsonString = await file.readAsString();
                final msg = await taskProvider.importFromJson(jsonString);
                if (context.mounted) {
                  final s = AppStrings(Localizations.localeOf(context));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(msg ?? s.importFailed),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.download),
              label: Text(AppStrings(Localizations.localeOf(context)).importFromJson),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryPurple,
                side: const BorderSide(color: AppColors.primaryPurple),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context, TaskProvider taskProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.language, color: AppColors.primaryPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              taskProvider.localeCode == 'tr' ? 'Türkçe' : 'English',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'en', label: Text('EN'), icon: Icon(Icons.translate)),
              ButtonSegment(value: 'tr', label: Text('TR'), icon: Icon(Icons.translate)),
            ],
            selected: {taskProvider.localeCode},
            onSelectionChanged: (Set<String> selected) {
              taskProvider.setLocale(selected.first);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutItem(BuildContext context, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

}
