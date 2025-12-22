# 🎨 RELIV LUXURY THEME GUIDE

## Overview
A sophisticated, premium color system inspired by luxury brands and high-end design. Rich jewel tones, elegant purples, soft neutrals, and refined shadows create an upscale aesthetic throughout the app.

---

## 🎯 Core Luxury Colors

### Primary Colors
- **Royal Purple** `#7C3AED` - Primary actions, CTAs, main brand color
- **Deep Violet** `#6D28D9` - Rich secondary for depth and luxury
- **Amethyst** `#9333EA` - Vibrant accent for highlights and focus states

### Accent Colors
- **Soft Lavender** `#DDD6FE` - Light accents, gentle borders
- **Rose Gold** `#F4C2C2` - Warm highlights, premium feel
- **Champagne** `#FEF3C7` - Light warmth, subtle backgrounds
- **Coral** `#FB923C` - Energetic orange for activity tracking

### Neutrals
- **Deep Navy** `#1E293B` - Dark background for sophistication
- **Charcoal** `#334155` - Elevated dark surfaces
- **Slate** `#475569` - Secondary text in dark mode
- **Silver** `#94A3B8` - Tertiary text, icons
- **Warm Grey** `#F8FAFC` - Light mode background
- **Pure White** `#FFFFFF` - Cards, surfaces, crisp clarity

### Jewel Tones (Semantic)
- **Emerald** `#10B981` - Success states, nutrition
- **Amber** `#F59E0B` - Warnings, medication tracking
- **Ruby** `#EF4444` - Errors, important alerts
- **Sapphire** `#3B82F6` - Info, medication tracking

---

## ✨ Luxury Gradients

### 💜 Royal Gradient
```dart
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [royalPurple, deepViolet],
)
```
**Use for:** Hero elements, primary CTAs, premium cards

### 🌸 Rose Gradient
```dart
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [roseGold, blushPink],
)
```
**Use for:** Warm accents, onboarding, welcome screens

### 🌙 Twilight Gradient
```dart
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [deepNavy, deepViolet],
)
```
**Use for:** Dark mode hero sections, sophisticated backgrounds

### 💎 Jewel Gradient
```dart
LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [amethyst, royalPurple],
)
```
**Use for:** Active states, focused elements, premium highlights

---

## 🌫️ Sophisticated Shadows

### Luxury Screen Shadow
```dart
AppTheme.subtleScreenShadow(isDark: bool)
```
**Multi-layered shadow system:**
- Layer 1: Deep Navy/Navy @ 4-12% alpha, 16px blur
- Layer 2: Royal Purple @ 2-6% alpha, 24px blur

**Purpose:** Adds elegant depth to all screen scaffolds without being intrusive

### Royal Glow Shadow
```dart
AppTheme.royalGlow(isDark: bool)
```
**Dual-layer glow:**
- Inner glow: 40% alpha, 28px blur
- Outer glow: 15% alpha, 44px blur

**Purpose:** Focused elements, active buttons, premium CTAs

### Card Shadow
```dart
AppTheme.cardShadow(isDark: bool)
```
**Luxury floating effect:**
- Primary shadow: 8-20% alpha, 20px blur
- Accent shadow: Purple tint at 3-8% alpha, 32px blur

**Purpose:** Elevated cards, modals, floating UI elements

### Luxury Gradient Decoration
```dart
AppTheme.luxuryGradientDecoration(
  borderRadius: 16,
  withShadow: true,
  customGradient: AppColors.royalGradient,
)
```
**Combined gradient + shadow:**
- Royal Purple shadow: 35% alpha, 24px blur, 10px offset
- Deep Violet shadow: 15% alpha, 40px blur, 20px offset

---

## 🎨 Light Mode Palette

### Background & Surface
- **Background:** Warm Grey `#F8FAFC` - Clean, refined canvas
- **Surface:** Pure White `#FFFFFF` - Crisp cards and sheets
- **Border:** Soft Lavender `#DDD6FE` - Gentle, unobtrusive

### Text Hierarchy
- **Primary:** Deep Navy `#1E293B` - Strong, readable headers
- **Secondary:** Slate `#475569` - Body text, labels
- **Tertiary:** Silver `#94A3B8` - Hints, disabled states

### Interactive Elements
- **Primary Button:** Royal Purple with 35% shadow
- **Secondary Button:** Amethyst border, 2px weight
- **Input Fields:** Soft Lavender borders, Royal Purple focus (2.5px)

---

## 🌙 Dark Mode Palette

### Background & Surface
- **Background:** Deep Navy `#1E293B` - Sophisticated depth
- **Surface:** Charcoal `#334155` - Elevated, premium feel
- **Border:** Slate `#475569` - Subtle separation

### Text Hierarchy
- **Primary:** Pure White `#FFFFFF` - Crisp clarity
- **Secondary:** Silver `#94A3B8` - Soft, readable
- **Tertiary:** Slate `#475569` - Muted hints

### Interactive Elements
- **Primary Button:** Amethyst with 40% glow shadow
- **Secondary Button:** Amethyst border, Pure White text
- **Input Fields:** Charcoal fill, Amethyst focus glow

---

## 💡 Usage Guidelines

### Border Radius Standards
- **Buttons:** 16px (luxurious roundness)
- **Cards:** 20px (premium feel)
- **Inputs:** 16px (refined and modern)
- **Dialogs:** 24px (elegant modals)

### Elevation System
1. **Screen Level:** Subtle dual-layer screen shadows
2. **Card Level:** Floating card shadows with purple tint
3. **Button Level:** Royal glow for primary actions
4. **Focus Level:** Intense amethyst glow for focused elements

### Color Pairing Rules
✅ **Do:**
- Royal Purple + Deep Violet (primary gradient)
- Amethyst + Royal Purple (jewel gradient)
- Deep Navy + Pure White (high contrast)
- Soft Lavender + Champagne (subtle backgrounds)

❌ **Don't:**
- Mix warm (rose, coral) with cool (purple, navy) in same component
- Use high-contrast colors for subtle elements
- Override border radius standards without reason

---

## 🎯 Accessibility

### Contrast Ratios
- **Light Mode Text:** Deep Navy on Warm Grey = 14.8:1 (AAA)
- **Dark Mode Text:** Pure White on Deep Navy = 13.5:1 (AAA)
- **Buttons:** Royal Purple with White text = 8.2:1 (AA)

### Shadow Alpha Values
- **Light Mode:** 2-12% for subtlety
- **Dark Mode:** 6-20% for depth perception
- **Glows:** 15-40% for visual focus

---

## 🚀 Quick Reference

```dart
// Get theme-aware colors
final palette = AppTheme.colors(context);

// Use luxury decorations
Container(
  decoration: AppTheme.luxuryGradientDecoration(borderRadius: 20),
  child: ...,
)

// Apply luxury shadows
Container(
  decoration: BoxDecoration(
    color: AppColors.pureWhite,
    borderRadius: BorderRadius.circular(20),
    boxShadow: AppTheme.cardShadow(isDark: isDark),
  ),
  child: ...,
)

// Screen-level luxury depth
Scaffold(
  body: Container(
    decoration: BoxDecoration(
      boxShadow: AppTheme.subtleScreenShadow(isDark: isDark),
    ),
    child: ...,
  ),
)
```

---

## 🎨 Color Psychology

- **Purple/Violet:** Luxury, sophistication, creativity, premium quality
- **Rose Gold:** Warmth, elegance, modern luxury
- **Deep Navy:** Trust, professionalism, depth
- **Silver/Grey:** Refinement, balance, modern minimalism
- **Emerald/Jewels:** Success, vitality, premium experience

This luxury theme creates an **upscale, refined experience** that feels premium and sophisticated while maintaining excellent readability and usability.
