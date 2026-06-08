# Task 3-a: Flutter Screens Agent

## Task
Create 4 Flutter screen files for Zaxo app (Splash, Onboarding, Sign In, Sign Up)

## Work Log

### 1. splash_screen.dart
- Full animated splash screen (2.5s total duration)
- Deep navy background (#0F0F1A) with animated gradient mesh (4 radial gradient orbs via CustomPainter)
- "Z" logo container with primaryGradient, spring scale animation (0→1.2→1.0 via TweenSequence with elasticOut)
- 3 expanding glow ring pulses (opacity 0.6→0, CustomPainter)
- 50-particle burst with random velocities/angles/colors (CustomPainter)
- "Zaxo" text with fadeIn+slideY via flutter_animate (staggered 200ms after logo)
- Tagline "Message & Call Freely" with typewriter animation (60ms per char)
- Shimmer loading line sweep across bottom (CustomPainter with LinearGradient)
- BlocListener for AuthBloc to navigate to /home if authenticated or /onboarding otherwise
- Uses 4 AnimationControllers, TickerProviderStateMixin

### 2. onboarding_screen.dart
- 3-page PageView onboarding:
  - Page 1 "Free Messaging Forever": floating chat bubbles (sent/received gradient, vertical float)
  - Page 2 "Crystal Clear Calls": phone illustration (3D rotateY, pulsing scale, sound wave rings, call buttons)
  - Page 3 "Your Privacy Matters": lock icon (pulsing, encryption ring with rotating dashes CustomPainter, glow)
- Each page: staggered title fadeIn+slideY via flutter_animate, description fadeIn
- Morphing page indicator (dot→line with AnimatedContainer width 8→32)
- Skip button with fade on last page
- Next/Get Started gradient button with AnimatedSwitcher
- Navigates to /auth after completion

### 3. sign_in_screen.dart
- Animated gradient background with 6 floating orbs (sin/cos smooth motion CustomPainter)
- Glassmorphism card (AppTheme.glassDecoration, spring slide-up entrance)
- Neumorphic input fields (AppTheme.neumorphismDecoration, floating labels)
- Email regex validation, password with visibility toggle + strength indicator
- Gradient Sign In button (primaryGradient, AnimatedSwitcher for loading state)
- Google Sign In outlined button
- Forgot Password link, toggle to Sign Up
- Error banner with shake animation (8-step offset sequence)
- BlocListener for AuthBloc state management
- Private _PasswordStrength enum to avoid symbol conflicts

### 4. sign_up_screen.dart
- Same animated gradient background (6 floating orbs)
- Glassmorphism card with spring entrance
- Name/email/password/confirm password neumorphic fields with validation
- Password strength indicator bar (LayoutBuilder for proper width)
- Confirm password match validation
- Terms of Service checkbox with RichText links
- Create Account gradient button with loading state
- Google Sign Up outlined button
- Toggle to Sign In, error banner with shake animation
- SingleChildScrollView for keyboard handling
- BlocListener for AuthBloc, private _PasswordStrength enum

## Stage Summary
- All 4 screens production-ready with StatefulWidget, AnimationController, flutter_animate
- Full AuthBloc integration for sign-in/sign-up/Google auth
- Glassmorphism and neumorphism from AppTheme helpers
- CustomPainters for gradient mesh, particles, glow rings, shimmer, encryption ring, orbs
- Consistent use of AppColors, AppDimensions, AppAnimations, AppTypography constants
- GoRouter navigation to /onboarding, /auth, /home
