# Task 4-a: Flutter Screens & Widgets for Zaxo App

## Summary
Created 7 Flutter screen/widget files for the Zaxo WhatsApp clone app, implementing production-ready Dart code with rich animations, custom painters, glassmorphism effects, and full BLoC integration.

## Files Created

### 1. `lib/presentation/widgets/online_status_indicator.dart`
- `OnlineStatusIndicator` - Pulsing green circle with outer glow ring (CustomPainter)
- Color transitions: green (online) → grey (offline) → red (do-not-disturb)
- `AvatarWithStatus` - Positioning helper that places indicator at bottom-right of avatar
- Uses dual AnimationControllers: pulse scale loop + expanding/fading glow ring

### 2. `lib/presentation/widgets/glassmorphism_card.dart`
- `GlassmorphismCard` - BackdropFilter with configurable blur sigma (default 10)
- Semi-transparent background with gradient border
- Shadow with colored glow, hover/press effects
- `GradientBoxBorder` - Custom BoxBorder that paints gradient strokes
- AnimatedScale for press feedback, MouseRegion for hover

### 3. `lib/presentation/widgets/typing_indicator.dart`
- `TypingIndicator` - Three circles with staggered bounce animation
- Physics-based spring-like bounce per dot with stagger delay
- Primary color with varying opacity per dot
- Smooth enter/exit via FadeTransition + ScaleTransition
- `TypingBubble` - Pre-wrapped version for embedding in chat

### 4. `lib/presentation/widgets/message_bubble.dart`
- `MessageBubble` - CustomClipper for bubble tail on sent/received sides
- Gradient background for sent (primaryGradient), surface gradient for received
- Scale animation on appear, haptic feedback on tap/long-press/double-tap
- Full message type support: text, image, voice (waveform painter), video, document, location, contact
- Status icons: clock → check → double-check (blue for read)
- Star indicator, reply preview, deleted message state
- `_WaveformPainter` - Custom painter for voice message waveforms

### 5. `lib/presentation/screens/home/home_screen.dart`
- `HomeScreen` - Main scaffold with StatefulNavigationShell
- AppBar: "Zaxo" gradient text via ShaderMask, Search/Camera/More icons, online toggle with glowing dot
- Custom bottom nav with 4 tabs: Chats, Status, Calls, Settings
- `_PillIndicatorPainter` - CustomPainter for morphing pill selection indicator
- Active tab icon bounces with overshoot curve
- Badge counters on Chats (5) and Calls (2)
- FAB changes icon per tab; expands with blur overlay to reveal staggered mini-FABs

### 6. `lib/presentation/screens/chats/chat_list_screen.dart`
- `ChatListScreen` - SliverAppBar with blur effect on collapse
- Expandable search bar with morph animation and debounce (300ms)
- SliverList with BouncingScrollPhysics
- Section headers: "PINNED" / "RECENT" with SliverPersistentHeader + BackdropFilter
- Chat items: AvatarWithStatus, name, last message preview, timestamp, unread badge, pinned/muted icons
- Swipe via Slidable: right=archive (green), left=delete/mute/pin (StretchMotion)
- Long press: multi-select mode with animated checkboxes
- CupertinoSliverRefreshControl for pull-to-refresh
- Staggered entrance animations (fadeIn + slideX)
- `_EmptyChatState` with floating animation

### 7. `lib/presentation/screens/chats/chat_screen.dart`
- `ChatScreen` - Full chat UI with BLoC integration
- AppBar: back, contact avatar+name+status, video/audio call, more options
- Message list: reverse ListView with BouncingScrollPhysics, date separators
- MessageBubble for all message types with Slidable reply gesture
- Long press: bottom sheet context menu (Reply, Forward, Copy, Star, Delete)
- TypingBubble indicator
- Input bar: Glassmorphism (BackdropFilter), +, auto-expanding TextField, emoji, voice (long-press record), send (gradient circle, morphs from mic)
- Reply preview above input with cancel
- Emoji picker (emoji_picker_flutter)
- Encryption banner at top
- Scroll-to-bottom FAB with fade+scale animation
- Attachment bottom sheet with Document, Camera, Gallery, Audio, Location, Contact, Poll options

## Architecture Notes
- All screens use existing BLoC patterns (ChatBloc, MessageBloc)
- Imports match the specified project conventions
- Colors, dimensions, animations reference existing constants
- DateFormatter used for all timestamp formatting
- GoRouter for navigation with context.push()
