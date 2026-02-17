import 'package:flutter/material.dart';

class AppStrings {
  final Locale locale;
  AppStrings(this.locale);

  bool get isTurkish => locale.languageCode == 'tr';

  String get appTitle => isTurkish ? 'Yapılacaklar' : 'To Do';
  String get appSubtitle => isTurkish ? 'Görevlerinizi verimli yönetin' : 'Manage your tasks efficiently';
  String get searchHint => isTurkish ? 'Görev ara...' : 'Search tasks...';
  String get quickAddHint => isTurkish ? 'Hızlı ekle: başlık, tarih, #etiket' : 'Quick add: title, date, #tag';
  String get settings => isTurkish ? 'Ayarlar' : 'Settings';
  String get darkMode => isTurkish ? 'Karanlık mod' : 'Dark Mode';
  String get showCompleted => isTurkish ? 'Tamamlananları göster' : 'Show Completed Tasks';
  String get suggestedForYou => isTurkish ? 'Sizin için önerilenler' : 'Suggested for you';
  String get list => isTurkish ? 'Liste' : 'List';
  String get myDay => isTurkish ? 'Günüm' : 'My Day';
  String get kanban => isTurkish ? 'Tablo' : 'Board';
  String get kanbanDescription => isTurkish
      ? 'Görevleri Bekleyen, Devam eden ve Tamamlanan sütunlarına göre görüntüleyin. Uzun basıp sürükleyerek taşıyabilirsiniz.'
      : 'View tasks in Pending, In Progress and Completed columns. Long-press and drag to move.';
  String get calendar => isTurkish ? 'Takvim' : 'Calendar';
  String get all => isTurkish ? 'Tümü' : 'All';
  String get pending => isTurkish ? 'Bekleyen' : 'Pending';
  String get inProgress => isTurkish ? 'Devam eden' : 'In Progress';
  String get completed => isTurkish ? 'Tamamlanan' : 'Completed';
  String get newTask => isTurkish ? 'Yeni görev' : 'New Task';
  String get noTasksFound => isTurkish ? 'Görev bulunamadı' : 'No tasks found';
  String get statsTotal => isTurkish ? 'Toplam' : 'Total';
  String get statsCompleted => isTurkish ? 'Tamamlanan' : 'Completed';
  String get statsPending => isTurkish ? 'Bekleyen' : 'Pending';
  String get statsOverdue => isTurkish ? 'Gecikmiş' : 'Overdue';

  // Add/Edit Task screen
  String get editTask => isTurkish ? 'Görevi düzenle' : 'Edit Task';
  String get taskTitle => isTurkish ? 'Görev başlığı' : 'Task Title';
  String get taskTitleHint => isTurkish ? 'Görev başlığını girin' : 'Enter task title';
  String get description => isTurkish ? 'Açıklama' : 'Description';
  String get descriptionHint => isTurkish ? 'Açıklama girin (isteğe bağlı)' : 'Enter task description (optional)';
  String get category => isTurkish ? 'Kategori' : 'Category';
  String get categoryHint => isTurkish ? 'Örn: İş, Kişisel, Sağlık' : 'e.g., Work, Personal, Health';
  String get tags => isTurkish ? 'Etiketler' : 'Tags';
  String get tagsHint => isTurkish ? 'Etiketleri virgülle ayırın' : 'Separate tags with commas';
  String get priority => isTurkish ? 'Öncelik' : 'Priority';
  String get dueDate => isTurkish ? 'Bitiş tarihi' : 'Due Date';
  String get selectDate => isTurkish ? 'Tarih seç' : 'Select date';
  String get selectTime => isTurkish ? 'Saat seç' : 'Select time';
  String get save => isTurkish ? 'Kaydet' : 'Save';
  String get update => isTurkish ? 'Güncelle' : 'Update';
  String get delete => isTurkish ? 'Sil' : 'Delete';
  String get done => isTurkish ? 'Tamamla' : 'Done';
  String get cancel => isTurkish ? 'İptal' : 'Cancel';
  String get priorityHigh => isTurkish ? 'Yüksek' : 'High';
  String get priorityMedium => isTurkish ? 'Orta' : 'Medium';
  String get priorityLow => isTurkish ? 'Düşük' : 'Low';
  String get deleteTask => isTurkish ? 'Görevi sil' : 'Delete Task';
  String get deleteTaskConfirm => isTurkish ? 'Bu görevi silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.' : 'Are you sure you want to delete this task? This action cannot be undone.';
  String get taskDeleted => isTurkish ? 'Görev silindi' : 'Task deleted';
  String get taskSaved => isTurkish ? 'Görev kaydedildi' : 'Task saved';
  String get taskUpdated => isTurkish ? 'Görev güncellendi' : 'Task updated';
  String get taskTitleRequired => isTurkish ? 'Görev başlığı gerekli' : 'Task title is required';

  // Settings screen
  String get appearance => isTurkish ? 'Görünüm' : 'Appearance';
  String get darkModeDescription => isTurkish ? 'Açık ve koyu tema arasında geçiş yapın' : 'Switch between light and dark themes';
  String get taskManagement => isTurkish ? 'Görev yönetimi' : 'Task Management';
  String get showCompletedDescription => isTurkish ? 'Tamamlanan görevleri listede göster' : 'Display completed tasks in the list';
  String get progress => isTurkish ? 'İlerleme' : 'Progress';
  String get dayStreak => isTurkish ? 'gün seri' : 'day streak';
  String get tasksCompleted => isTurkish ? 'görev tamamlandı' : 'tasks completed';
  String get achievements => isTurkish ? 'Başarılar' : 'Achievements';
  String get dataAndBackup => isTurkish ? 'Veri ve yedekleme' : 'Data & Backup';
  String get language => isTurkish ? 'Dil' : 'Language';
  String get about => isTurkish ? 'Hakkında' : 'About';
  String get exportShareBackup => isTurkish ? 'Yedekle ve paylaş' : 'Export & Share backup';
  String get importFromJson => isTurkish ? 'JSON\'dan içe aktar' : 'Import from JSON';
  String get version => isTurkish ? 'Sürüm' : 'Version';
  String get developer => isTurkish ? 'Geliştirici' : 'Developer';
  String get appTeam => isTurkish ? 'Taskio Ekibi' : 'Taskio Team';
  String get importFailed => isTurkish ? 'İçe aktarma başarısız. Geçersiz dosya.' : 'Import failed. Invalid file.';

  // Task Details screen
  String get taskDetails => isTurkish ? 'Görev detayları' : 'Task Details';
  String get descriptionLabel => isTurkish ? 'Açıklama' : 'Description';
  String get status => isTurkish ? 'Durum' : 'Status';
  String get priorityLabel => isTurkish ? 'Öncelik' : 'Priority';
  String get dueDateLabel => isTurkish ? 'Bitiş tarihi' : 'Due Date';
  String get categoryLabel => isTurkish ? 'Kategori' : 'Category';
  String get tagsLabel => isTurkish ? 'Etiketler' : 'Tags';
  String get taskInfo => isTurkish ? 'Görev bilgisi' : 'Task Info';
  String get created => isTurkish ? 'Oluşturulma' : 'Created';
  String get estimatedTime => isTurkish ? 'Tahmini süre' : 'Estimated Time';
  String get actualTime => isTurkish ? 'Gerçekleşen süre' : 'Actual Time';
  String get recurring => isTurkish ? 'Tekrarlayan' : 'Recurring';
  String get minutes => isTurkish ? 'dakika' : 'minutes';
  String get todayAt => isTurkish ? 'Bugün saat' : 'Today at';
  String get yesterdayAt => isTurkish ? 'Dün saat' : 'Yesterday at';
  String get daysAgo => isTurkish ? 'gün önce' : 'days ago';
  String get deleteTaskConfirmShort => isTurkish ? 'Bu görevi silmek istediğinize emin misiniz? Bu işlem geri alınamaz.' : 'Are you sure you want to delete this task? This action cannot be undone.';

  // Add Task - extra fields
  String get estimatedMinutes => isTurkish ? 'Tahmini süre (dakika)' : 'Estimated time (min)';
  String get estimatedMinutesHint => isTurkish ? 'İsteğe bağlı' : 'Optional';
  String get recurringTask => isTurkish ? 'Tekrarlayan görev' : 'Recurring task';
  String get recurringPattern => isTurkish ? 'Tekrar sıklığı' : 'Repeat';
  String get daily => isTurkish ? 'Günlük' : 'Daily';
  String get weekly => isTurkish ? 'Haftalık' : 'Weekly';
  String get monthly => isTurkish ? 'Aylık' : 'Monthly';
  String get none => isTurkish ? 'Yok' : 'None';

  // Home - empty states
  String get nothingForToday => isTurkish ? 'Bugün için bir şey yok. Görev ekleyin veya tarih seçin!' : 'Nothing for today. Add tasks or pick a due date!';
  String get noTasksOnThisDay => isTurkish ? 'Bu günde görev yok' : 'No tasks on this day';
  String calendarTasksOn(DateTime date) =>
      isTurkish
          ? '${date.day}/${date.month}/${date.year} tarihli görevler'
          : 'Tasks on ${date.day}/${date.month}/${date.year}';
  String get noPendingTasks => isTurkish ? 'Bekleyen görev yok' : 'No pending tasks';
  String get noTasksInProgress => isTurkish ? 'Devam eden görev yok' : 'No tasks in progress';
  String get noCompletedTasks => isTurkish ? 'Tamamlanan görev yok' : 'No completed tasks';

  String taskAdded(String title) => isTurkish ? 'Eklendi: $title' : 'Added: $title';
  String get noSuggestedTasks => isTurkish ? 'Bugün için önerilen görev yok. Tarih ekleyin veya Günüm\'e geçin!' : 'No suggested tasks for today. Add due dates or switch to My Day!';
  String get suggestedForYouTitle => isTurkish ? 'Sizin için önerilenler' : 'Suggested for you';
  String deleteTaskConfirmMessage(String title) => isTurkish ? '"$title" görevini silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.' : 'Are you sure you want to delete "$title"? This action cannot be undone.';
  String get taskDeletedSnack => isTurkish ? 'Görev silindi' : 'Task deleted';

  // Category display (Yeni görev - kategori önerileri)
  String getCategoryDisplay(String value) {
    final lower = value.toLowerCase().trim();
    if (isTurkish) {
      switch (lower) {
        case 'work': case 'iş': return 'İş';
        case 'personal': case 'kişisel': return 'Kişisel';
        case 'health': case 'sağlık': case 'saglik': return 'Sağlık';
        default: return value;
      }
    } else {
      switch (lower) {
        case 'iş': case 'work': return 'Work';
        case 'kişisel': case 'personal': case 'kisisel': return 'Personal';
        case 'sağlık': case 'saglik': case 'health': return 'Health';
        default: return value;
      }
    }
  }

  // Tag display (Yeni görev - etiket önerileri)
  String getTagDisplay(String value) {
    final raw = value.startsWith('#') ? value.substring(1) : value;
    final lower = raw.toLowerCase().trim();
    if (isTurkish) {
      switch (lower) {
        case 'code': case 'kod': return 'kod';
        case 'exercise': case 'egzersiz': return 'egzersiz';
        case 'grocery': case 'market': return 'market';
        case 'health': case 'sağlık': case 'saglik': return 'sağlık';
        case 'meeting': case 'toplantı': case 'toplanti': return 'toplantı';
        case 'presentation': case 'sunum': return 'sunum';
        case 'review': case 'inceleme': return 'inceleme';
        case 'shopping': case 'alışveriş': case 'alisveris': return 'alışveriş';
        default: return raw;
      }
    } else {
      switch (lower) {
        case 'kod': case 'code': return 'code';
        case 'egzersiz': case 'exercise': return 'exercise';
        case 'market': case 'grocery': return 'grocery';
        case 'sağlık': case 'saglik': case 'health': return 'health';
        case 'toplantı': case 'toplanti': case 'meeting': return 'meeting';
        case 'sunum': case 'presentation': return 'presentation';
        case 'inceleme': case 'review': return 'review';
        case 'alışveriş': case 'alisveris': case 'shopping': return 'shopping';
        default: return raw;
      }
    }
  }
}
