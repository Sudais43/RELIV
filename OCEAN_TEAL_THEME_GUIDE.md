# 🌊 RELIV OCEAN-TEAL THEME GUIDE

## Overview
A sophisticated color system inspired by **Ascenity** colors with **teal differentiation**, creating a premium ocean depth aesthetic with enhanced cool dark UI.

---

## 🎨 Color Palette

### Primary Ocean Colors (Ascenity Base)
```dart
honolulu        #027BCE  // Primary action color - Deep ocean blue
robin           #1CCAD8  // Vibrant accent - Tropical cyan
phthalo         #0F4C81  // Deep secondary - Sea blue
oxford          #0A2239  // Dark background - Midnight ocean
snow            #FFFAFA  // Light background - Pure clarity
```

### Teal Differentiation Colors
```dart
tealBreeze      #14B8A6  // Teal-500 accent - Cool breeze
tealShimmer     #2DD4BF  // Teal-400 light - Shimmer effect
tealDepth       #0F766E  // Teal-700 deep - Deep waters
aquaMist        #CCFBF1  // Teal-100 subtle - Light mist
deepCyan        #0891B2  // Cyan-600 rich - Rich cyan
```

### Enhanced Neutrals
```dart
navyTeal        #0C3B4A  // Oxford + teal undertone
slateBlue       #1E3A5F  // Slate with blue tint
mistGrey        #ECFDFD  // Teal-tinted white
cloudWhite      #F0FDFA  // Soft teal white
```

### Status Colors
```dart
emerald         #10B981  // Success
amber           #F59E0B  // Warning
ruby            #EF4444  // Error
sapphire        #3B82F6  // Info
```

---

## 🌈 Gradients

### Ocean Gradient
Primary flow from Honolulu to Robin
```dart
AppColors.oceanGradient
```

### Tropical Gradient
Robin to Teal vibrance
```dart
AppColors.tropicalGradient
```

### Teal Shimmer Gradient
Teal accent gradient
```dart
AppColors.tealShimmerGradient
```

### Midnight Gradient
Deep dark mode: Oxford to Navy-Teal
```dart
AppColors.midnightGradient
```

### Deep Waters Gradient
Phthalo to Oxford depth
```dart
AppColors.deepWatersGradient
```

---

## 🎭 Theme Modes

### Light Mode — Ocean Clarity
- **Background**: Cloud White (#F0FDFA) - Soft teal-tinted
- **Surface**: Snow (#FFFAFA) - Crisp clarity
- **Primary**: Honolulu (#027BCE) - Deep ocean
- **Accent**: Teal Breeze (#14B8A6) - Cool teal
- **Text**: Oxford (#0A2239) - Deep navy text

### Dark Mode — Midnight Ocean (Enhanced Cool UI)
- **Background**: Oxford (#0A2239) - Midnight ocean depths
- **Surface**: Navy-Teal (#0C3B4A) - Teal-tinted surfaces
- **Primary**: Teal Shimmer (#2DD4BF) - Vibrant teal
- **Accent**: Robin (#1CCAD8) - Bright cyan
- **Text**: Snow (#FFFAFA) - Crisp white with teal-tinted body text

---

## ✨ Visual Effects

### Teal Glow
```dart
AppTheme.tealGlow(isDark: true)
```
Multi-layered shadows with teal shimmer for dark mode, teal breeze for light mode.

### Ocean Gradient Decoration
```dart
AppTheme.oceanGradientDecoration(
  borderRadius: 16,
  withShadow: true,
)
```

### Card Shadow
```dart
AppTheme.cardShadow(isDark: isDark)
```
Oxford-based shadows with honolulu/teal tints.

### Subtle Screen Shadow
```dart
AppTheme.subtleScreenShadow(isDark: isDark)
```
Light depth for scaffold containers.

---

## 🎯 Usage Guidelines

### Buttons
- **Primary CTA**: Teal Breeze (light) / Teal Shimmer (dark)
- **Secondary**: Honolulu outline
- **Text buttons**: Honolulu / Robin

### Cards
- Light: Snow (#FFFAFA) with subtle aqua mist borders
- Dark: Navy-Teal (#0C3B4A) with teal depth borders

### Inputs
- Border: Aqua Mist (light) / Teal Depth (dark)
- Focus: Honolulu (light) / Teal Shimmer (dark)

### Status Indicators
- **Activity**: Deep Cyan (#0891B2)
- **Nutrition**: Emerald (#10B981)
- **Medication**: Honolulu (#027BCE) / Robin (#1CCAD8)

---

## 🌟 Key Features

1. **Teal Differentiation**: Distinct teal accents separate it from pure Ascenity colors
2. **Enhanced Dark UI**: Cool, calming midnight ocean theme with teal shimmer
3. **Depth & Sophistication**: Multi-layered shadows with color tints
4. **Aquatic Aesthetic**: Ocean-inspired color harmony throughout
5. **Accessibility**: High contrast ratios maintained in both modes

---

## 📋 Migration Notes

### From Previous Theme
- Royal Purple → Honolulu Blue
- Amethyst → Teal Breeze
- Deep Violet → Phthalo Blue
- Deep Navy → Oxford
- Pure White → Snow
- Warm Grey → Cloud White

### Color System Enhancements
- Added 5 new teal variation colors
- Enhanced dark mode with teal undertones
- Improved gradient system with ocean-themed names
- Updated all shadows to use oxford/honolulu/teal tints

---

## 🚀 Implementation Status

✅ **Completed**
- Core color system updated with Ascenity + teal colors
- All gradients replaced with ocean-themed variants
- Light theme using Ocean Clarity palette
- Dark theme enhanced with Midnight Ocean palette
- All helper methods updated (gradients, glows, shadows)
- Text styles updated with oxford/snow colors
- Button themes using honolulu/teal colors
- Input fields with aqua mist/teal borders
- Card themes with navy-teal surfaces

✅ **Compilation Status**
- 0 errors
- 27 info warnings (linting suggestions only)

---

*Generated: December 22, 2025*
*Theme Version: Ocean-Teal 1.0*
