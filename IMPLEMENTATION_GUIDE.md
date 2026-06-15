# School Settings & Notification System - Implementation Guide

## ✅ COMPLETED IMPLEMENTATIONS

### 1. School Settings Model Enhancement ✅
**File:** `lib/models/models.dart`
- ✅ Added `logoBytes` and `stampBytes` fields to SchoolSettings
- ✅ Added `copyWith` method for immutable updates
- ✅ Updated `fromJson` and `toJson` to handle all fields

### 2. SettingsModel Enhancement ✅
**File:** `lib/models/settings_model.dart`
- ✅ Added all missing fields: website, motto, registrationNo, academicSession, stampPath, examPassPercentage
- ✅ Updated `copyWith`, `toMap`, and `fromMap` methods

### 3. Model Mappers Updated ✅
**File:** `lib/services/model_mappers.dart`
- ✅ Updated `SettingsModelMapper` to include all fields
- ✅ Updated `PortalSettingsMapper` to include all fields

### 4. SchoolSettingsProvider Enhanced ✅
**File:** `lib/providers/providers.dart`
- ✅ Added getters for all settings fields
- ✅ Added `setSettings()`, `updateSettings()`, `updateSchoolLogoBytes()`, `updateSchoolStampBytes()` methods
- ✅ Fixed `saveSettings()` to use proper model conversion

---

## 📋 REMAINING IMPLEMENTATIONS

### Task 5: Complete Project Settings Screen

**File to update:** `lib/screens/project_settings_screen.dart`

Add these TextEditingControllers in `_ProjectSettingsScreenState`:
```dart
late TextEditingController _schoolWebsiteController;
late TextEditingController _principalNameController;
late TextEditingController _schoolMottoController;
late TextEditingController _registrationNoController;
late TextEditingController _academicSessionController;
String? _selectedStampPath;
String? _selectedStampName;
Uint8List? _selectedStampBytes;
```

In `initState()`, initialize them:
```dart
_schoolWebsiteController = TextEditingController();
_principalNameController = TextEditingController();
_schoolMottoController = TextEditingController();
_registrationNoController = TextEditingController();
_academicSessionController = TextEditingController();

// Load settings
WidgetsBinding.instance.addPostFrameCallback((_) {
  final settings = context.read<SchoolSettingsProvider>().settings;
  if (settings != null) {
    _schoolWebsiteController.text = settings.schoolWebsite;
    _principalNameController.text = settings.principalName;
    _schoolMottoController.text = settings.schoolMotto;
    _registrationNoController.text = settings.registrationNo;
    _academicSessionController.text = settings.academicSession;
  }
});
```

In `_saveSettings()`, update to include all fields:
```dart
final settings = SchoolSettings(
  id: existing?.id ?? '1',
  schoolName: _schoolNameController.text.trim(),
  schoolAddress: _schoolAddressController.text.trim(),
  schoolEmail: _schoolEmailController.text.trim(),
  schoolPhone: _schoolPhoneController.text.trim(),
  schoolWebsite: _schoolWebsiteController.text.trim(),
  principalName: _principalNameController.text.trim(),
  schoolMotto: _schoolMottoController.text.trim(),
  registrationNo: _registrationNoController.text.trim(),
  academicSession: _academicSessionController.text.trim(),
  examPassPercentage: int.parse(_examPassPercentageController.text),
  schoolLogoPath: _selectedLogoPath,
  stampPath: _selectedStampPath,
  logoBytes: _selectedLogoBytes,
  stampBytes: _selectedStampBytes,
);
```

Add stamp picker method similar to `_pickLogo()`:
```dart
Future<void> _pickStamp() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.image,
    allowMultiple: false,
    withData: true,
  );
  if (result == null || result.files.isEmpty) return;
  if (!mounted) return;
  
  final file = result.files.single;
  setState(() {
    _selectedStampPath = file.path ?? file.name;
    _selectedStampName = file.name;
    _selectedStampBytes = file.bytes;
  });
  context.read<SchoolSettingsProvider>().updateSchoolStampBytes(file.bytes);
}
```

Add form fields in the UI for all new fields.

---

### Task 6: Enhance Notification Repository

**File to update:** `lib/repositories/notification_repository.dart`

Add these methods:
```dart
Future<List<AppNotification>> getAllNotifications({
  int limit = 100,
  int offset = 0,
  String? search,
  String? category,
  String? priority,
}) async {
  final db = await _dbHelper.database;
  if (db == null) return [];

  String? whereClause;
  List<dynamic> whereArgs = [];

  if (search != null || category != null || priority != null) {
    List<String> conditions = [];
    if (search != null) {
      conditions.add('(title LIKE ? OR description LIKE ?)');
      whereArgs.addAll(['%$search%', '%$search%']);
    }
    if (category != null) {
      conditions.add('category = ?');
      whereArgs.add(category);
    }
    if (priority != null) {
      conditions.add('priority = ?');
      whereArgs.add(priority);
    }
    whereClause = conditions.join(' AND ');
  }

  final List<Map<String, dynamic>> maps = await db.query(
    DatabaseConstants.tableNotifications,
    where: whereClause,
    whereArgs: whereArgs,
    orderBy: 'created_date DESC',
    limit: limit,
    offset: offset,
  );
  
  return List.generate(maps.length, (i) => AppNotification.fromJson(maps[i]));
}

Future<int> updateNotification(AppNotification notification) async {
  final db = await _dbHelper.database;
  if (db == null) return 0;
  
  final data = notification.toJson();
  data.remove('id');
  
  return await db.update(
    DatabaseConstants.tableNotifications,
    data,
    where: 'id = ?',
    whereArgs: [notification.id],
  );
}

Future<int> archiveNotification(String id) async {
  final db = await _dbHelper.database;
  if (db == null) return 0;
  
  return await db.update(
    DatabaseConstants.tableNotifications,
    {'is_archived': 1},
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<int> getNotificationCountForUser(String userId, String role, {String? classId}) async {
  final db = await _dbHelper.database;
  if (db == null) return 0;
  
  final readIds = await getReadNotificationIds(userId);
  final readClause = readIds.isEmpty ? '1=1' : 'id NOT IN (${readIds.join(',')})';
  
  String whereClause = "($readClause) AND (target_users = 'All'";
  List<dynamic> whereArgs = [];
  
  whereClause += " OR target_users LIKE ?";
  whereArgs.add('%$role%');
  
  if (classId != null) {
    whereClause += " OR target_users LIKE ?";
    whereArgs.add('%$classId%');
  }
  
  whereClause += ')';
  
  final result = await db.rawQuery(
    'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableNotifications} WHERE $whereClause',
    whereArgs,
  );
  
  return Sqflite.firstIntValue(result) ?? 0;
}
```

---

### Task 7: Enhance Notification Provider

**File to update:** `lib/providers/providers.dart` - NotificationProvider class

Replace the existing NotificationProvider with this enhanced version:
```dart
class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();
  List<AppNotification> _notifications = [];
  List<String> _readIds = [];
  bool _isLoading = false;
  String? _error;
  int _totalNotifications = 0;
  bool _isLoadingMore = false;
  int _offset = 0;
  static const int _limit = 50;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !_readIds.contains(n.id)).length;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalNotifications => _totalNotifications;
  bool get hasMore => _notifications.length < _totalNotifications;
  bool get isLoadingMore => _isLoadingMore;

  Future<void> fetchNotifications(int userId, {String? role, String? classId, bool refresh = false}) async {
    if (refresh) {
      _offset = 0;
      _notifications.clear();
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newNotifications = await _repository.getNotifications(
        role: role,
        classId: classId,
        limit: _limit,
        offset: _offset,
      );
      
      _readIds = await _repository.getReadNotificationIds(userId.toString());
      
      if (refresh) {
        _notifications = newNotifications;
      } else {
        _notifications.addAll(newNotifications);
      }
      
      _offset += newNotifications.length;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllNotifications({bool refresh = false}) async {
    if (refresh) {
      _offset = 0;
      _notifications.clear();
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newNotifications = await _repository.getAllNotifications(
        limit: _limit,
        offset: _offset,
      );
      
      if (refresh) {
        _notifications = newNotifications;
      } else {
        _notifications.addAll(newNotifications);
      }
      
      _offset += newNotifications.length;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreNotifications() async {
    if (_isLoadingMore || !hasMore) return;
    
    _isLoadingMore = true;
    notifyListeners();

    try {
      final newNotifications = await _repository.getNotifications(
        limit: _limit,
        offset: _offset,
      );
      
      _notifications.addAll(newNotifications);
      _offset += newNotifications.length;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchSummary() async {
    try {
      _totalNotifications = await _repository.getNotificationCount();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addNotification(AppNotification notification) async {
    try {
      await _repository.insertNotification(notification);
      _notifications.insert(0, notification);
      _totalNotifications++;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateNotification(AppNotification notification) async {
    try {
      await _repository.updateNotification(notification);
      final index = _notifications.indexWhere((n) => n.id == notification.id);
      if (index != -1) {
        _notifications[index] = notification;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _repository.deleteNotification(id);
      _notifications.removeWhere((n) => n.id == id);
      _totalNotifications--;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId, String userId) async {
    try {
      await _repository.markAsRead(notificationId, userId);
      if (!_readIds.contains(notificationId)) {
        _readIds.add(notificationId);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      for (final notification in _notifications) {
        if (!_readIds.contains(notification.id)) {
          await _repository.markAsRead(notification.id, userId);
          _readIds.add(notification.id);
        }
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  bool isRead(String notificationId) => _readIds.contains(notificationId);

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }
}
```

---

### Task 8: Create Notification Center Screen

**Create new file:** `lib/screens/notification_center_screen.dart`

This screen should include:
- All notifications list with search
- Filter by category, priority, date
- Mark all as read button
- Delete selected notifications
- Export notifications
- Unread/Read tabs
- Notification cards with icons based on category
- Red badge for unread notifications
- Pagination support

---

### Task 9: Enhance Reminder Repository

**Check if exists:** `lib/repositories/reminder_repository.dart`

If it doesn't exist, create it with full CRUD operations:
```dart
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/models.dart';

class ReminderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertReminder(Reminder reminder) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = reminder.toJson();
    data.remove('id');
    return await db.insert(DatabaseConstants.tableReminders, data);
  }

  Future<List<Reminder>> getReminders({
    String? userId,
    bool? isCompleted,
    String? type,
    String? priority,
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (userId != null) {
      whereClause = 'assigned_user = ?';
      whereArgs.add(userId);
    }
    
    if (isCompleted != null) {
      whereClause = whereClause != null 
        ? '$whereClause AND is_completed = ?'
        : 'is_completed = ?';
      whereArgs.add(isCompleted ? 1 : 0);
    }

    if (type != null) {
      whereClause = whereClause != null 
        ? '$whereClause AND reminder_type = ?'
        : 'reminder_type = ?';
      whereArgs.add(type);
    }

    if (priority != null) {
      whereClause = whereClause != null 
        ? '$whereClause AND priority = ?'
        : 'priority = ?';
      whereArgs.add(priority);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableReminders,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'reminder_date ASC, reminder_time ASC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) => Reminder.fromJson(maps[i]));
  }

  Future<int> updateReminder(Reminder reminder) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = reminder.toJson();
    data.remove('id');
    return await db.update(
      DatabaseConstants.tableReminders,
      data,
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<int> deleteReminder(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableReminders,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markAsCompleted(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.update(
      DatabaseConstants.tableReminders,
      {'is_completed': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Reminder>> getUpcomingReminders({String? userId}) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final today = DateTime.now().toIso8601String().split('T')[0];
    
    String whereClause = 'reminder_date >= ? AND is_completed = 0';
    List<dynamic> whereArgs = [today];
    
    if (userId != null) {
      whereClause += ' AND assigned_user = ?';
      whereArgs.add(userId);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableReminders,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'reminder_date ASC, reminder_time ASC',
      limit: 20,
    );

    return List.generate(maps.length, (i) => Reminder.fromJson(maps[i]));
  }
}
```

---

### Task 10: Apply School Settings Globally

**Search and replace hardcoded school names in:**

1. **Login Screen** - Use `context.watch<SchoolSettingsProvider>().schoolName`
2. **Dashboard Headers** - Replace hardcoded names
3. **Sidebar Header** - Already implemented in `home_screen.dart`
4. **All Portals** - Admin, Teacher, Student, Parent

**Example for any screen:**
```dart
// Before
Text('Modern Excellence School')

// After
final settings = context.watch<SchoolSettingsProvider>();
Text(settings.schoolName)
```

**For logos:**
```dart
// Before
Image.asset('assets/logo.png')

// After
final settings = context.watch<SchoolSettingsProvider>();
settings.schoolLogoBytes != null
  ? Image.memory(settings.schoolLogoBytes!)
  : Image.asset('assets/default_logo.png')
```

---

### Task 11: Implement Notification Badge System

**In app bar or header, add:**
```dart
Consumer<NotificationProvider>(
  builder: (context, provider, _) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(Icons.notifications),
          onPressed: () {
            Navigator.pushNamed(context, '/notification-center');
          },
        ),
        if (provider.unreadCount > 0)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                provider.unreadCount > 99 ? '99+' : '${provider.unreadCount}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  },
)
```

---

### Task 12: Create Dashboard Notification Widgets

**For each portal dashboard, add:**
```dart
Widget _buildNotificationWidget(BuildContext context) {
  return Consumer<NotificationProvider>(
    builder: (context, provider, _) {
      final unreadNotifications = provider.notifications
          .where((n) => !provider.isRead(n.id))
          .take(5)
          .toList();

      if (unreadNotifications.isEmpty) {
        return Center(child: Text('No new notifications'));
      }

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Notifications', style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/notification-center'),
                child: Text('View All'),
              ),
            ],
          ),
          ...unreadNotifications.map((notification) => _buildNotificationCard(notification)),
        ],
      );
    },
  );
}
```

---

### Task 13: Create Notification Delivery Helper

**Create new file:** `lib/services/notification_delivery_service.dart`

```dart
class NotificationDeliveryService {
  static bool shouldShowNotification(AppNotification notification, String userRole, {String? userClassId}) {
    final targetUsers = notification.targetUsers.toLowerCase();
    
    // Check if notification is for all users
    if (targetUsers == 'all') return true;
    
    // Check if notification targets this user's role
    final roleMap = {
      'admin': ['admin', 'super_admin'],
      'teacher': ['teacher'],
      'student': ['student'],
      'parent': ['parent'],
    };
    
    final userRoles = roleMap[userRole.toLowerCase()] ?? [];
    for (final role in userRoles) {
      if (targetUsers.contains(role)) return true;
    }
    
    // Check if notification targets specific class
    if (userClassId != null && targetUsers.contains(userClassId.toLowerCase())) {
      return true;
    }
    
    return false;
  }

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'examination':
        return Colors.orange;
      case 'attendance':
        return Colors.blue;
      case 'fees':
        return Colors.green;
      case 'events':
        return Colors.purple;
      case 'academic':
        return Colors.teal;
      case 'emergency':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'examination':
        return Icons.assignment;
      case 'attendance':
        return Icons.check_circle;
      case 'fees':
        return Icons.payment;
      case 'events':
        return Icons.event;
      case 'academic':
        return Icons.school;
      case 'emergency':
        return Icons.warning;
      default:
        return Icons.notifications;
    }
  }
}
```

---

## 🎯 IMPLEMENTATION PRIORITY

1. ✅ **DONE:** Model enhancements
2. ✅ **DONE:** Provider enhancements  
3. **HIGH:** Complete Project Settings Screen (Task 4)
4. **HIGH:** Enhance Notification Repository (Task 5)
5. **HIGH:** Enhance Notification Provider (Task 6)
6. **HIGH:** Create Notification Center (Task 7)
7. **MEDIUM:** Enhance Reminder Repository (Task 8)
8. **MEDIUM:** Apply Settings Globally (Task 11)
9. **MEDIUM:** Notification Badge System (Task 14)
10. **LOW:** Dashboard Widgets (Task 15)
11. **LOW:** Notification Delivery Helper (Task 16)
12. **LOW:** Apply to Reports/PDFs (Task 13)

---

## 📝 NEXT STEPS

Would you like me to:
1. Complete the Project Settings Screen with all fields?
2. Create the Notification Center Screen?
3. Apply school settings globally to all screens?
4. Implement the notification badge system?

Let me know which part you'd like me to implement next!
