# Premium Theme Guide - Reliv Health App

## 🎨 Quick Reference

### Brand Colors
| Color | Hex | Purpose |
|-------|-----|---------|
| **Dark Cyan** | `#119DA4` | Primary CTAs, Active States |
| **Cerulean** | `#0C7489` | Dark Mode Primary |
| **Dark Teal** | `#13505B` | Dark Mode Surfaces |
| **Near Black** | `#040404` | Dark Background / Light Text |
| **Dust Grey** | `#D7D9CE` | Light Background / Dark Text |

---

## 📐 Accessing Colors

```dart
// Theme-aware colors
final colors = ColorSystem.fromContext(context);
Container(color: colors.primary);

// Direct access
Container(color: AppColors.darkCyan);
```

---

## ✨ Premium Visual Helpers

### 1. Brand Gradient
Perfect for hero sections, premium cards, CTAs:

```dart
Container(
  decoration: AppTheme.brandGradientDecoration(
    borderRadius: 16,
    withShadow: true, // Adds cyan glow
  ),
  child: Text('Premium Feature'),
)
```

### 2. Cyan Glow
Add glowing effects to focused elements:

```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: AppTheme.cyanGlow(strength: 0.3),
  ),
)
```

### 3. Card Shadow
Subtle depth for cards and containers:

```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: AppTheme.cardShadow(),
  ),
)
```

### 4. Accent Border
Highlight selected/active items:

```dart
Container(
  decoration: AppTheme.accentBorderDecoration(
    borderRadius: 8,
    borderWidth: 2,
  ),
)
```

---

## 🎭 Text Styles

All text styles auto-adjust for light/dark mode:

```dart
Text('Header', style: AppTheme.header(context))
Text('Subheader', style: AppTheme.subHeader(context))
Text('Body', style: AppTheme.body(context))
Text('Caption', style: AppTheme.caption(context))
Text('Overline', style: AppTheme.overline(context))
```

### Opacity Hierarchy

**Light Mode:**
- Primary: 1.0 (full)
- Secondary: 0.7
- Tertiary: 0.45
- Disabled: 0.4

**Dark Mode:**
- Primary: 1.0 (full)
- Secondary: 0.75
- Tertiary: 0.5
- Disabled: 0.4

---

## 🎨 Gradients

### Brand Gradient
Main cyan → cerulean gradient:

```dart
Container(
  decoration: BoxDecoration(
    gradient: AppColors.brandGradient,
  ),
)
```

### Light Accent Gradient
Subtle gradient for light mode:

```dart
Container(
  decoration: BoxDecoration(
    gradient: AppColors.lightAccentGradient,
  ),
)
```

### Dark Glow Gradient
Cyan glow for dark mode magic:

```dart
Container(
  decoration: BoxDecoration(
    gradient: AppColors.darkGlowGradient,
  ),
)
```

---

## 🔧 Complete Examples

### Premium Button
```dart
ElevatedButton(
  onPressed: () {},
  style: ElevatedButton.styleFrom(
    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
  ),
  child: Text('Get Started'),
)
// Automatically has cyan glow!
```

### Premium Card
```dart
Card(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Text('Card content'),
  ),
)
// Auto features:
// - Floating effect (alpha transparency in dark mode)
// - Cyan-tinted shadow
// - Proper depth
```

### Hero Section with Gradient
```dart
Container(
  padding: EdgeInsets.all(24),
  decoration: AppTheme.brandGradientDecoration(
    borderRadius: 24,
    withShadow: true,
  ),
  child: Column(
    children: [
      Text(
        'Welcome to Reliv',
        style: AppTheme.header(context).copyWith(
          color: Colors.white,
        ),
      ),
      SizedBox(height: 8),
      Text(
        'Track your health journey',
        style: AppTheme.body(context).copyWith(
          color: Colors.white70,
        ),
      ),
    ],
  ),
)
```

### Input Field
```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Email',
    hintText: 'Enter your email',
  ),
)
// Auto features:
// - Soft border (15% opacity unfocused)
// - Cyan glow on focus (80% opacity)
// - Smooth transitions
```

---

## 🌙 Light vs Dark Mode

### Light Mode
- Dust Grey background (`#D7D9CE`)
- Near Black text (`#040404`)
- Dark Cyan primary (`#119DA4`)
- White surfaces with subtle shadows
- Fresh, clean, breathable

### Dark Mode
- Near Black background (`#040404`)
- Dust Grey text (75% opacity for secondary)
- Cerulean primary (`#0C7489`)
- Dark Teal surfaces with alpha (0.92)
- Cyan-tinted glows for depth
- Layered, premium, aquatic

---

## 🚫 What NOT to Do

❌ **Don't paint everything cyan**
```dart
// Bad
Container(color: AppColors.darkCyan, child: Everything())
```

✅ **Do use cyan strategically**
```dart
// Good - accents only
IconButton(
  icon: Icon(Icons.favorite, color: colors.primary),
  onPressed: () {},
)
```

---

## 🎯 Best Practices

1. Use `ColorSystem.fromContext(context)` for theme-aware colors
2. Use helper methods instead of manual styling
3. Let text styles handle opacity automatically
4. Use gradients for hero/premium moments (not everywhere)
5. Test in both light and dark mode
6. Use semantic colors (`success`, `warning`, `error`)

---

## 🪄 Design Philosophy

> **"Cyan is an accent, not a paint bucket"**

- **Cyan/Cerulean** = Action, Focus, Energy (use sparingly)
- **Black/Grey** = Calm, Readable, Professional
- **Teal** = Structure, Depth, Surfaces

---

**Last Updated:** December 2025  
**Theme Version:** 2.0 (Premium Update)
