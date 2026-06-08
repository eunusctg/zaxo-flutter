import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';
import 'package:zaxo/presentation/blocs/chat/chat_bloc.dart';

/// Screen to select contacts for starting a new chat or group
class ContactsScreen extends StatefulWidget {
  final bool isGroupCreation;

  const ContactsScreen({super.key, this.isGroupCreation = false});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _selectedContactIds = [];
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleContactSelection(String contactId) {
    setState(() {
      if (_selectedContactIds.contains(contactId)) {
        _selectedContactIds.remove(contactId);
      } else {
        _selectedContactIds.add(contactId);
      }
    });
  }

  void _startChat(String contactId) {
    context.read<ChatBloc>().add(
          ChatCreated(participantIds: [contactId], isGroup: false),
        );
  }

  void _createGroup() {
    if (_selectedContactIds.length < 2) {
      context.showSnackBar('Select at least 2 contacts for a group');
      return;
    }
    context.read<ChatBloc>().add(
          ChatCreated(
            participantIds: _selectedContactIds,
            isGroup: true,
            groupName: 'New Group',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Search contacts...',
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  border: InputBorder.none,
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : Text(
                widget.isGroupCreation
                    ? 'New Group (${_selectedContactIds.length})'
                    : 'Select Contact',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w600,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
          if (widget.isGroupCreation && _selectedContactIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.check, color: AppColors.secondary),
              onPressed: _createGroup,
            ),
        ],
      ),
      body: Column(
        children: [
          // Quick actions
          if (!widget.isGroupCreation) ...[
            _QuickActionTile(
              icon: Icons.group_add,
              title: 'New Group',
              subtitle: 'Create a group chat',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ContactsScreen(isGroupCreation: true),
                ),
              ),
            ),
            _QuickActionTile(
              icon: Icons.person_add,
              title: 'New Contact',
              subtitle: 'Add a contact to Zaxo',
              onTap: () {},
            ),
            const Divider(color: AppColors.outline, height: 1),
          ],

          // Selected contacts (for group creation)
          if (widget.isGroupCreation && _selectedContactIds.isNotEmpty)
            Container(
              height: 80,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMd,
                vertical: AppDimensions.paddingSm,
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedContactIds.length,
                itemBuilder: (context, index) {
                  final contactId = _selectedContactIds[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            const ProfileAvatar(size: AvatarSize.md),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: GestureDetector(
                                onTap: () => _toggleContactSelection(contactId),
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Contact',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          // Contact list
          Expanded(
            child: ListView.builder(
              itemCount: 15,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index) {
                return _ContactTile(
                  index: index,
                  isSelected: _selectedContactIds.contains('contact_$index'),
                  isGroupCreation: widget.isGroupCreation,
                  onTap: () {
                    if (widget.isGroupCreation) {
                      _toggleContactSelection('contact_$index');
                    } else {
                      _startChat('contact_$index');
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      onTap: onTap,
    );
  }
}

class _ContactTile extends StatelessWidget {
  final int index;
  final bool isSelected;
  final bool isGroupCreation;
  final VoidCallback onTap;

  const _ContactTile({
    required this.index,
    required this.isSelected,
    required this.isGroupCreation,
    required this.onTap,
  });

  static const _names = [
    'Sarah Chen', 'Alex Rivera', 'Emma Wilson', 'James Park',
    'Olivia Martinez', 'Liam Johnson', 'Sophia Lee', 'Noah Williams',
    'Ava Brown', 'Mia Davis', 'Ethan Garcia', 'Isabella Miller',
    'Lucas Anderson', 'Charlotte Taylor', 'Amelia Thomas',
  ];

  static const _abouts = [
    'Living my best life ✨', 'Coffee addict ☕', 'Explorer 🌍',
    'Coding my way through life 💻', 'Music is my therapy 🎵',
    'Fitness enthusiast 💪', 'Art lover 🎨', 'Gamer 🎮',
    'Book worm 📚', 'Foodie 🍕', 'Photographer 📸',
    'Traveler ✈️', 'Designer 🖌️', 'Musician 🎸', 'Dreamer 🌙',
  ];

  @override
  Widget build(BuildContext context) {
    final name = _names[index % _names.length];
    final about = _abouts[index % _abouts.length];
    final isOnline = index % 3 == 0;

    return ListTile(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          ProfileAvatar(size: AvatarSize.md),
          if (isOnline)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.onlineIndicator,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.background,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        name,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        about,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: isGroupCreation
          ? Checkbox(
              value: isSelected,
              onChanged: (_) => onTap(),
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            )
          : null,
      onTap: onTap,
    )
        .animate()
        .fadeIn(duration: 200.ms, delay: (index * 30).ms)
        .slideX(begin: -0.1, end: 0, duration: 200.ms, delay: (index * 30).ms);
  }
}

/// Invite screen to invite friends to Zaxo
class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Invite Friends',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'Outfit',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingXl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.tertiary],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.share,
                  color: Colors.white,
                  size: 48,
                ),
              )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut),
              const SizedBox(height: AppDimensions.paddingXl),
              const Text(
                'Share Zaxo with Friends',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontFamily: 'Outfit',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingMd),
              const Text(
                'Invite your friends and family to Zaxo for free messaging and calling. The more, the merrier!',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingXxl),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.share),
                label: const Text('Share Invite Link'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
