# 🎨 Unified Theme System - Implementation Guide

## Overview

Your School ERP System now has a **centralized, unified theme system** that ensures complete consistency across all portals and modules.

---

## 📦 Theme Architecture

### 1. **AppColors** (`lib/themes/app_colors.dart`)
Centralized color palette with all colors, gradients, and shadows.

### 2. **AppTheme** (`lib/themes/app_theme.dart`)
Theme configuration that uses AppColors and provides backward-compatible aliases.

### 3. **AppSpacing** (`lib/utils/utils.dart`)
Consistent spacing system.

### 4. **AppRadius** (`lib/utils/utils.dart`)
Consistent border radius values.

---

## 🎨 Color System

### Primary Colors
```dart
AppColors.primary        // #2563EB - Main brand color
AppColors.primaryDark    // #1E40AF
AppColors.primaryLight   // #EFF6FF
AppColors.primaryMuted   // #DBEAFE

AppColors.secondary      // #4F46E5 - Secondary brand
AppColors.tertiary       // #1E293B - Dark accent
```

### Status Colors
```dart
AppColors.success        // #10B981 - Green
AppColors.warning        // #FFF59E0B - Amber
AppColors.error          // #FFEF4444 - Red
AppColors.info           // #FF3B82F6 - Blue
```

### Neutral Colors
```dart
AppColors.background     // #F8FAFC - Page background
AppColors.surface        // #FFFFFF - Card background
AppColors.border         // #FFE2E8F0 - Borders

AppColors.textPrimary    // #0F172A - Main text
AppColors.textSecondary  // #475569 - Secondary text
AppColors.textMuted      // #94A3B8 - Muted text
```

### Gradients
```dart
AppColors.primaryGradient    // Blue to Indigo
AppColors.successGradient    // Emerald gradient
AppColors.dangerGradient     // Pink to Rose
AppColors.adminGradient      // Purple gradient
AppColors.teacherGradient    // Pink to Rose
AppColors.studentGradient    // Sky blue gradient
AppColors.parentGradient     // Emerald gradient
```

### Shadows
```dart
AppColors.shadowSm     // Small shadow
AppColors.shadowMd     // Medium shadow (cards)
AppColors.shadowLg     // Large shadow
AppColors.shadowXl     // Extra large
AppColors.shadowPrimary // Primary colored shadow
AppColors.shadowHover  // Hover state shadow
```

---

## 📝 Usage Guidelines

### ✅ DO Use Centralized Colors:

```dart
// GOOD - Using AppColors
Container(
  color: AppColors.primary,
  child: Text(
    'Hello',
    style: TextStyle(color: AppColors.textPrimary),
  ),
)

// GOOD - Using AppTheme (backward compatible)
Container(
  color: AppTheme.primaryBlue,
  child: Text(
    'Hello',
    style: TextStyle(color: AppTheme.textDark),
  ),
)

// GOOD - Using Theme.of(context)
Container(
  color: Theme.of(context).colorScheme.primary,
)
```

### ❌ DON'T Use Hardcoded Colors:

```dart
// BAD - Hardcoded color
Container(
  color: Color(0xFF2563EB),  // ❌ Don't do this
)

// BAD - Inline hex color
Text(
  'Hello',
  style: TextStyle(
    color: Color(0xFF0F172A),  // ❌ Don't do this
  ),
)
```

---

## 🔄 Migration Examples

### Before (Hardcoded):
```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [Color(0xFF43e97b), Color(0xFF38f9d7)],
    ),
    color: Color(0xFFF8FAFC),
    border: Border.all(color: Color(0xFFE2E8F0)),
  ),
  child: Text(
    'Title',
    style: TextStyle(color: Color(0xFF0F172A)),
  ),
)
```

### After (Centralized):
```dart
Container(
  decoration: BoxDecoration(
    gradient: AppColors.successGradient,
    color: AppColors.background,
    border: Border.all(color: AppColors.border),
  ),
  child: Text(
    'Title',
    style: TextStyle(color: AppColors.textPrimary),
  ),
)
```

---

## 🎯 Portal-Specific Gradients

Each portal has its own gradient for branding:

```dart
// Admin Portal
gradient: AppColors.adminGradient  // Purple

// Teacher Portal
gradient: AppColors.teacherGradient  // Pink to Rose

// Student Portal
gradient: AppColors.studentGradient  // Sky Blue

// Parent Portal
gradient: AppColors.parentGradient  // Emerald
```

---

## 🎨 Status Color Helper

Automatically get color based on status:

```dart
Color statusColor = AppColors.getStatusColor('active');    // Success (Green)
Color statusColor = AppColors.getStatusColor('pending');   // Warning (Amber)
Color statusColor = AppColors.getStatusColor('inactive');  // Error (Red)
```

---

## 📐 Spacing System

Use consistent spacing from AppSpacing:

```dart
AppSpacing.xs   // 4.0
AppSpacing.sm   // 8.0
AppSpacing.md   // 12.0
AppSpacing.lg   // 16.0
AppSpacing.xl   // 24.0
AppSpacing.xxl  // 32.0
AppSpacing.xxxl // 48.0
```

### Example:
```dart
Padding(
  padding: EdgeInsets.all(AppSpacing.lg),
  child: SizedBox(height: AppSpacing.xl),
)
```

---

## 🔲 Border Radius

Use consistent border radius:

```dart
AppRadius.xs   // 4.0
AppRadius.sm   // 8.0
AppRadius.md   // 12.0
AppRadius.lg   // 16.0
AppRadius.xl   // 20.0
AppRadius.full // 9999.0 (circular)
```

### Example:
```dart
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(AppRadius.lg),
  ),
)
```

---

## 🌗 Dark Theme Support

All colors work with dark theme:

```dart
// Light theme
AppColors.background     // #F8FAFC (light gray)
AppColors.textPrimary    // #0F172A (dark)

// Dark theme (automatic)
AppColors.backgroundDark  // #0F172A (dark)
AppColors.textPrimaryDark // #F8FAFC (light)
```

---

## 📋 Quick Reference

### Common Replacements:

| Old (Hardcoded) | New (Centralized) |
|----------------|-------------------|
| `Color(0xFF2563EB)` | `AppColors.primary` |
| `Color(0xFF10B981)` | `AppColors.success` |
| `Color(0xFFEF4444)` | `AppColors.error` |
| `Color(0xFFF59E0B)` | `AppColors.warning` |
| `Color(0xFFF8FAFC)` | `AppColors.background` |
| `Color(0xFFE2E8F0)` | `AppColors.border` |
| `Color(0xFF0F172A)` | `AppColors.textPrimary` |
| `Color(0xFF475569)` | `AppColors.textSecondary` |

---

## 🎨 Complete Color Palette

### Blues:
- `AppColors.primary` - #2563EB
- `AppColors.primaryDark` - #1E40AF
- `AppColors.primaryLight` - #EFF6FF
- `AppColors.info` - #3B82F6
- `AppColors.accentSky` - #0EA5E9

### Greens:
- `AppColors.success` - #10B981
- `AppColors.accentEmerald` - #10B981
- `AppColors.accentTeal` - #0D9488

### Reds/Pinks:
- `AppColors.error` - #EF4444
- `AppColors.accentRose` - #E11D48
- `AppColors.accentPink` - #EC4899

### Yellows/Oranges:
- `AppColors.warning` - #F59E0B
- `AppColors.accentGold` - #D97706

### Purples:
- `AppColors.secondary` - #4F46E5
- `AppColors.accentViolet` - #7C3AED

### Grays (Slate):
- `AppColors.gray50` to `AppColors.gray900`

---

## ✅ Validation Checklist

When updating screens, verify:

- [ ] No hardcoded `Color(0xFF...)` values
- [ ] Using `AppColors` or `AppTheme` constants
- [ ] Gradients use centralized definitions
- [ ] Shadows use `AppColors.shadow*`
- [ ] Status colors use `AppColors.getStatusColor()`
- [ ] Portal colors use `AppColors.getPortalGradient()`
- [ ] Spacing uses `AppSpacing` constants
- [ ] Border radius uses `AppRadius` constants

---

## 🚀 Benefits

### 1. **Consistency**
- Same colors everywhere
- Professional appearance
- Unified brand identity

### 2. **Maintainability**
- Change color in one place
- Easy theme updates
- No hunting for hex codes

### 3. **Dark Theme**
- Automatic dark mode support
- Consistent across themes
- Easy to extend

### 4. **Developer Experience**
- IntelliSense support
- Named constants
- Self-documenting code

---

## 📚 Examples by Component

### Cards:
```dart
Card(
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    side: BorderSide(color: AppColors.border),
  ),
  child: Container(
    decoration: BoxDecoration(
      boxShadow: AppColors.shadowMd,
    ),
  ),
)
```

### Buttons:
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
  ),
)
```

### Forms:
```dart
TextField(
  decoration: InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: AppColors.border),
    ),
  ),
)
```

### Status Badges:
```dart
Container(
  padding: EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.xs,
  ),
  decoration: BoxDecoration(
    color: AppColors.getStatusColor(status).withValues(alpha: 0.1),
    borderRadius: BorderRadius.circular(AppRadius.full),
  ),
  child: Text(
    status,
    style: TextStyle(
      color: AppColors.getStatusColor(status),
    ),
  ),
)
```

---

*Created: June 5, 2026*  
*Purpose: Unified theme system for enterprise consistency*
