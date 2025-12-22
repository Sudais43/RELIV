# 🎨 Reliv Theme System Guide

## Overview

This document describes the complete Light & Dark theme implementation for the Reliv app. The theme system is **centralized, consistent, and scalable**, automatically updating the entire UI when switching between Light and Dark modes.

---

## 🌈 Brand Color Palette

All colors are derived from the following **fixed brand palette**:

| Color Name    | Hex Code  | Usage                                      |
|---------------|-----------|---------------------------------------------|
| **Dark Cyan** | `#119DA4` | Primary Action (Light Mode)                |
| **Cerulean**  | `#0C7489` | Secondary / Dark Mode Primary              |
| **Dark Teal** | `#13505B` | Dark Surface / Body Text (Light Mode)      |
| **Near Black**| `#040404` | Dark Background / Main Text (Light Mode)   |
| **Dust Grey** | `#D7D9CE` | Light Background / Light Text (Dark Mode)  |

### Additional Semantic Colors
- **Success**: `#10B981` (Green)
- **Warning**: `#F59E0B` (Amber)
- **Error**: `#EF4444` (Red)

---

## 📂 File Structure

```
lib/
├── core/
│   └── theme/
│       ├── color_system.dart    # Centralized color definitions
│       └── app_theme.dart       # Light & Dark theme configurations
└── main.dart                     # Theme application
```

---

## 🌤️ Light Theme Mapping

| Role                  | Color                | Usage                                    |
|-----------------------|----------------------|------------------------------------------|
| **Scaffold Background** | Dust Grey          | App canvas                               |
| **Primary**           | Dark Cyan            | CTAs, focus states, active navigation    |
| **Secondary**         | Cerulean             | Icons, badges, secondary actions         |
| **Surface**           | White                | Cards, sheets, inputs                    |
| **Text Primary**      | Near Black           | Headings, important labels               |
| **Text Secondary**    | Dark Teal            | Body text, descriptions                  |
| **Text Tertiary**     | Cerulean (60% opacity) | Hints, disabled states              |
| **Borders & Dividers**| Cerulean (10-20% opacity) | Subtle separators                |

---

## 🌙 Dark Theme Mapping

| Role                  | Color                | Usage                                    |
|-----------------------|----------------------|------------------------------------------|
| **Scaffold Background** | Near Black         | App canvas                               |
| **Primary**           | Cerulean             | CTAs, focus states, active navigation    |
| **Secondary**         | Dark Cyan            | Icons, badges, secondary actions         |
| **Surface**           | Dark Teal            | Cards, sheets, inputs                    |
| **Text Primary**      | Dust Grey            | Headings, important labels               |
| **Text Secondary**    | Dust Grey (60-75% opacity) | Body text                        |
| **Text Tertiary**     | Dust Grey (lower opacity) | Hints, disabled states            |
| **Borders & Dividers**| Dust Grey (10-20% opacity) | Subtle separators                |

---

## 🛠️ How to Use the Theme System

### 1. Access Theme Colors in Widgets

Use the `Theme.of(context)` or `ColorSystem.fromContext(context)` to access colors:

```dart
// Option 1: Via ColorScheme (Recommended)
final primary = Theme.of(context).colorScheme.primary;
final surface = Theme.of(context).colorScheme.surface;
final textColor = Theme.of(context).colorScheme.onSurface;

// Option 2: Via ColorPalette Extension
final palette = ColorSystem.fromContext(context);
final primary = palette.primary;
final accent = palette.accent;
final textPrimary = palette.textPrimary;

// Option 3: Static helper in AppTheme
final colors = AppTheme.colors(context);
```

### 2. Apply Theme Colors to Widgets

#### Buttons
```dart
ElevatedButton(
  onPressed: () {},
  child: Text('Primary Action'), // Uses theme automatically
)

OutlinedButton(
  onPressed: () {},
  child: Text('Secondary Action'), // Uses theme automatically
)
```

#### Text
```dart
Text(
  'Heading',
  style: Theme.of(context).textTheme.displayLarge,
)

Text(
  'Body text',
  style: AppTheme.body(context),
)
```

#### Cards
```dart
Card(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Text('Card content'),
  ),
) // Automatically uses theme surface color
```

#### Input Fields
```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Email',
    hintText: 'you@example.com',
  ),
) // Automatically uses theme input decoration
```

#### Custom Containers
```dart
Container(
  color: Theme.of(context).colorScheme.surface,
  child: Text(
    'Content',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurface,
    ),
  ),
)
```

### 3. Component-Level Theme Usage

All major Flutter components are themed:

- ✅ **AppBar**: Background, text, icons
- ✅ **Buttons**: Elevated, Outlined, Text
- ✅ **Cards**: Background, borders, elevation
- ✅ **Text Fields**: Fill color, borders, focus states
- ✅ **Bottom Navigation**: Background, selected/unselected items
- ✅ **Switches & Checkboxes**: Active/inactive states
- ✅ **Dialogs**: Background, shape
- ✅ **Snackbars**: Background, text
- ✅ **Dividers**: Color, thickness

---

## 🎯 Theme Usage Best Practices

### ✅ DO

- **Use semantic roles** from `ColorScheme`:
  - `primary` for CTAs and key actions
  - `secondary` for supporting elements
  - `surface` for cards and containers
  - `onSurface` for text on surfaces
  
- **Use theme extensions** for custom colors:
  ```dart
  final palette = ColorSystem.fromContext(context);
  final foodColor = palette.foodColor;
  ```

- **Respect opacity guidelines**:
  - Borders: 10-20% opacity
  - Disabled states: 30-50% opacity
  - Secondary text: 60-75% opacity

### ❌ DON'T

- **Never hardcode colors**:
  ```dart
  // ❌ BAD
  Container(color: Color(0xFF119DA4))
  
  // ✅ GOOD
  Container(color: Theme.of(context).colorScheme.primary)
  ```

- **Never create color instances directly**:
  ```dart
  // ❌ BAD
  Text('Hello', style: TextStyle(color: Colors.blue))
  
  // ✅ GOOD
  Text('Hello', style: Theme.of(context).textTheme.bodyMedium)
  ```

- **Avoid mixing theme and hardcoded colors**

---

## 🔄 Switching Themes

The app respects the system theme by default:

```dart
MaterialApp(
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: ThemeMode.system, // Follows device brightness
)
```

### Manual Theme Control (Optional)

To implement manual theme switching:

1. Store theme preference in Hive:
```dart
final settingsBox = Hive.box('settings');
final isDark = settingsBox.get('isDarkMode', defaultValue: false);
```

2. Update MaterialApp:
```dart
MaterialApp(
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
)
```

3. Add toggle in Settings:
```dart
Switch(
  value: isDark,
  onChanged: (value) {
    settingsBox.put('isDarkMode', value);
    setState(() {});
  },
)
```

---

## 📱 Component Examples

### Dashboard Cards
```dart
GlassCard(
  child: Column(
    children: [
      Text(
        'Today\'s Summary',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Text(
        '1,250 calories logged',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ],
  ),
)
```

### Navigation Items
```dart
BottomNavigationBar(
  items: [
    BottomNavigationBarItem(
      icon: Icon(Icons.home),
      label: 'Home',
    ),
  ],
) // Colors handled by theme automatically
```

### Forms
```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Medication Name',
    prefixIcon: Icon(Icons.medication),
  ),
) // All styling from theme
```

---

## 🎨 Functional Colors

For health tracking features, use functional colors from the palette:

```dart
final palette = ColorSystem.fromContext(context);

// Activity (Calories Burned)
Icon(Icons.fitness_center, color: palette.activityColor) // Red

// Food (Calories Eaten)
Icon(Icons.restaurant, color: palette.foodColor) // Blue

// Medication
Icon(Icons.medication, color: palette.medicationColor) // Amber
```

---

## 🚀 Extending the Theme

If you need to add new colors:

1. **Add to ColorPalette** in `color_system.dart`:
```dart
class ColorPalette extends ThemeExtension<ColorPalette> {
  final Color myNewColor;
  
  const ColorPalette({
    // ... existing colors
    required this.myNewColor,
  });
}
```

2. **Define in light and dark palettes**:
```dart
static const ColorPalette light = ColorPalette(
  // ... existing colors
  myNewColor: Color(0xFF123456),
);

static const ColorPalette dark = ColorPalette(
  // ... existing colors
  myNewColor: Color(0xFF654321),
);
```

3. **Use in widgets**:
```dart
final palette = ColorSystem.fromContext(context);
Container(color: palette.myNewColor)
```

---

## 📊 Theme Verification

Run these checks to ensure theme compliance:

1. **No hardcoded colors**:
   ```bash
   grep -r "Color(0x" lib/
   ```

2. **Analyze for unused imports**:
   ```bash
   flutter analyze
   ```

3. **Visual test**: Toggle device dark mode and verify all screens look correct.

---

## 🎯 Summary

- ✅ **Centralized**: All colors defined in `color_system.dart`
- ✅ **Consistent**: Full Light/Dark mode parity
- ✅ **Scalable**: Easy to extend with new colors
- ✅ **Maintainable**: No widget-level color overrides
- ✅ **Automatic**: UI updates instantly when theme switches

**The entire app now uses ONLY the brand colors and responds dynamically to Light/Dark mode changes!**
