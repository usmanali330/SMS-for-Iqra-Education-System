# Enterprise School Management System

A complete, production-level Flutter application for managing school operations including examinations, notifications, reminders, transportation, library management, and more.

## 🎯 Features

### 1. **Examination Module**
- Manage examinations, marking, and results
- Class management
- DMC generation
- Promotion tracking
- Result reporting

### 2. **Notifications & Reminders**
- Send instant notifications to students, teachers, and parents
- Create scheduled reminders with specific dates and times
- Track notification history

### 3. **Transport Management**
- Manage transport routes
- Track vehicle assignments
- Adjust transport fees

### 4. **Library Management**
- Maintain library book inventory
- Issue and track books
- Monitor book availability

### 5. **Timetable Management**
- Auto-generate class timetables
- Manage periods and subjects
- Print formatted timetables

### 6. **Accounting Module**
- Generate and print Monthly Fee Receipts
- Record and manage student fee payments with validation
- Track outstanding student dues with search and filter functionality
- Dashboard for staff salary overview and payouts
- Manage salary records and configurations

### 7. **School Settings**
- Configure school information
- Set exam pass percentage
- Upload school logo
- Manage contact details

## 📱 Responsive Design

The application is fully responsive and works seamlessly on:
- **Mobile Devices** (Android & iOS)
- **Tablets**
- **Desktop & Web**

Adaptive layouts automatically adjust UI based on screen size:
- Mobile: Single column layouts
- Tablet: 3-column grid layouts
- Desktop: Full-featured UI with sidebar navigation

## 🏗️ Project Structure

```
lib/
├── main.dart                           # App entry point
├── themes/
│   └── app_theme.dart                 # Light & Dark themes
├── models/
│   └── models.dart                    # Data models
├── providers/
│   └── providers.dart                 # State management
├── screens/
│   ├── home_screen.dart               # Main navigation screen
│   ├── examination_screen.dart         # Exam dashboard
│   ├── notification_screen.dart        # Notification management
│   ├── reminder_screen.dart            # Reminder management
│   ├── transport_routes_screen.dart    # Transport management
│   ├── library_books_screen.dart       # Library management
│   ├── timetable_screen.dart           # Timetable management
│   └── project_settings_screen.dart    # School settings
├── widgets/
│   └── widgets.dart                   # Reusable UI components
└── utils/
    └── utils.dart                     # Constants & helper functions
```

## 📦 Dependencies

### Core
- `flutter` - UI Framework
- `provider` ^6.0.0 - State Management

### Navigation
- `go_router` ^10.0.0 - Advanced routing

### API & Http
- `dio` ^5.3.0 - HTTP client

### Images
- `cached_network_image` ^3.3.0 - Image caching

### UI Enhancements
- `shimmer` ^3.0.0 - Loading shimmer effects
- `google_fonts` ^6.1.0 - Custom fonts

### Date/Time
- `intl` ^0.19.0 - Internationalization

## 🎨 Design System

### Colors
- **Primary Blue**: #2563EB
- **Secondary Gray**: #6B7280
- **Success Green**: #10B981
- **Error Red**: #EF4444
- **Warning Amber**: #FB923C

### Typography
Powered by Google Fonts (Poppins family):
- Headings: Bold weights (600-700)
- Body text: Regular weight (400)
- Labels: Medium weight (500)

### Spacing Scale
- xs: 4px
- sm: 8px
- md: 12px
- lg: 16px
- xl: 24px
- xxl: 32px
- xxxl: 48px

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest stable version)
- Dart SDK (included with Flutter)

### Installation Steps

1. **Clone the repository**
   ```bash
   cd C:\Users\Usman Ali\Desktop\school_management_system
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

4. **For specific platforms**
   ```bash
   # Android
   flutter run -d android

   # iPhone/iOS
   flutter run -d ios

   # Web
   flutter run -d chrome

   # Windows Desktop
   flutter run -d windows
   ```

## 🔧 Project Configuration

### pubspec.yaml
The project uses optimized dependencies for production use:
- Material 3 design system enabled
- Google Fonts integration
- Provider for efficient state management
- Comprehensive error handling

### Themes
The app includes complete light and dark themes:
- Automatic theme switching
- Consistent component styling
- Proper color contrast
- Accessible typography

## 📝 Data Models

### User
```dart
class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? avatar;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatar,
  });
}
```

### Examination
```dart
class Examination {
  final String id;
  final String name;
  final DateTime date;
  final int totalMarks;
  final int passMarks;

  Examination({
    required this.id,
    required this.name,
    required this.date,
    required this.totalMarks,
    required this.passMarks,
  });
}
```

### NotificationModel
```dart
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String target;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.createdAt,
  });
}
```

### Reminder
```dart
class Reminder {
  final String id;
  final String title;
  final String message;
  final String target;
  final DateTime remindAt;
  final DateTime createdAt;

  Reminder({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.remindAt,
    required this.createdAt,
  });
}
```

### TransportRoute
```dart
class TransportRoute {
  final String id;
  final String vehicleNo;
  final String routeName;
  final double fee;

  TransportRoute({
    required this.id,
    required this.vehicleNo,
    required this.routeName,
    required this.fee,
  });
}
```

### LibraryBook
```dart
class LibraryBook {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final int quantity;
  final int availableQuantity;

  LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.quantity,
    required this.availableQuantity,
  });
}
```

### TimetableEntry
```dart
class TimetableEntry {
  final String id;
  final String className;
  final String day;
  final String period;
  final String subject;
  final String teacher;
  final String? override;

  TimetableEntry({
    required this.id,
    required this.className,
    required this.day,
    required this.period,
    required this.subject,
    required this.teacher,
    this.override,
  });
}
```

### SchoolSettings
```dart
class SchoolSettings {
  final String id;
  final String schoolName;
  final String schoolAddress;
  final String schoolEmail;
  final String schoolPhone;
  final int examPassPercentage;
  final String? schoolLogoPath;

  SchoolSettings({
    required this.id,
    required this.schoolName,
    required this.schoolAddress,
    required this.schoolEmail,
    required this.schoolPhone,
    required this.examPassPercentage,
    this.schoolLogoPath,
  });
}
```

## 🛠️ State Management with Provider

The app uses Provider for efficient state management:

### Providers
- `ThemeProvider` - Light/Dark mode toggle
- `UserProvider` - Current user state
- `ExaminationProvider` - Exam data
- `NotificationProvider` - Notifications
- `ReminderProvider` - Reminders
- `TransportProvider` - Transport routes
- `LibraryProvider` - Books and issues
- `TimetableProvider` - Timetables
- `SchoolSettingsProvider` - School configuration

## 🎭 Reusable Widgets

### Custom Components
- `CustomAppBar` - Consistent app bar
- `PrimaryButton` - Primary action button
- `CustomTextField` - Form input field
- `CustomDropdown` - Dropdown selector
- `FeatureCard` - Dashboard feature card
- `EmptyState` - Empty state display
- `LoadingWidget` - Loading indicator
- `ErrorWidget` - Error display
- `InfoCard` - Information display
- `DataTableHeader` & `DataTableRow` - Table components
- `SectionTitle` - Section dividers

## 📱 Responsive Utilities

The app includes responsive helpers:
- `ResponsiveSize.isMobile()` - Width < 600px
- `ResponsiveSize.isTablet()` - Width 600-1200px
- `ResponsiveSize.isDesktop()` - Width > 1200px
- `getResponsivePadding()` - Dynamic padding
- `getResponsiveFontSize()` - Adaptive font sizes

## 🔒 Null Safety

All code is 100% null-safe using Dart's null safety features. No null reference errors possible after compilation.

## 📊 Navigation Flow

1. **Startup** → AuthWrapper (checks user state)
2. **Home Screen** → Navigation rail (desktop) or drawer
3. **Sub-screens** → Individual module screens
4. **Forms** → Data input and validation
5. **Settings** → Configuration management

## 🎨 Theme System

### Light Theme
- Clean white backgrounds
- Blue accent colors
- High contrast text
- Subtle shadows

### Dark Theme
- Dark gray backgrounds
- Softer colors
- Readable text colors
- Night mode optimized

## 🔄 Data Flow

1. User interacts with UI
2. Widgets update provider
3. Provider notifies listeners
4. UI rebuilds with new data
5. Data persists in provider

## ⚙️ Configuration

### App Settings
Located in `utils/utils.dart`:
- API base URL
- Animation durations
- Pagination size
- Date formats

### Theme Colors
Located in `themes/app_theme.dart`:
- Primary colors
- Secondary colors
- Status colors
- Custom gradients

## 📚 Helper Functions

### Date/Time Utilities
- `DateTimeHelper.formatDate()` - Format dates
- `DateTimeHelper.formatDateTime()` - Format date-time
- `DateTimeHelper.getRelativeTime()` - Relative time display

### String Extensions
- `String.capitalize()` - Capitalize first letter
- `String.isValidEmail()` - Email validation
- `String.isValidPhone()` - Phone validation

### Responsive
- `ResponsiveSize` - Screen size detection

## 🧪 Testing

The project can be tested on:
- Physical devices (Android/iOS)
- Emulators/Simulators
- Web browsers
- Desktop applications

## 🚀 Performance Optimizations

- Lazy loading of screens
- Efficient state management
- Minimal rebuilds with Provider
- Cached network images
- Optimized animations

## 🔐 Security Considerations

- Form validation for all inputs
- Email and phone validation
- Safe async/await handling
- Null-checked context usage
- Error handling on all operations

## 📖 Best Practices

- **Code Organization**: Modular folder structure
- **Naming**: Consistent naming conventions
- **Comments**: Documented key functions
- **Error Handling**: Try-catch blocks where needed
- **UI Patterns**: Reusable widget components
- **State Management**: Single source of truth

## 🎯 Extension Points

To extend the application:

1. **Add New Model**: Create in `models/models.dart`
2. **Add Provider**: Create in `providers/providers.dart`
3. **Add Screen**: Create in `screens/` directory
4. **Add Widget**: Create in `widgets/widgets.dart`
5. **Add Routes**: Configure in navigation

## 📞 Support

For API integration:
- Replace mock data with actual API calls
- Update `AppConstants.baseUrl` in `utils/utils.dart`
- Use `dio` package for HTTP requests
- Add error handling and retries

## 📄 License

This project is configured as a private package (publish_to: 'none').

## ✨ Key Features Summary

✅ Full-featured school management system
✅ Responsive design (mobile, tablet, desktop)
✅ Light and dark themes
✅ Comprehensive state management
✅ Form validation
✅ Error handling
✅ Smooth animations
✅ Beautiful UI components
✅ Production-ready code
✅ Null-safe Dart code
✅ Easy to extend and maintain
✅ Professional design patterns

---

**Version**: 1.0.0
**Last Updated**: May 2026
**Flutter**: Latest Stable Version

