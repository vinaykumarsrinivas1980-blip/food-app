part of '../home_screen.dart';

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.dashboard, required this.profile});

  final DashboardSnapshot dashboard;
  final UserProfile? profile;

  void _showProfileSheet(BuildContext context) {
    final age = profile?.age;
    final height = profile?.height;
    final weightLabel = profile?.weight == null
        ? dashboard.currentWeightLabel
        : '${profile!.weight!.toStringAsFixed(1)} kg';
    final goalLabel = profile?.goal ?? dashboard.goalLabel;
    final professionLabel =
        (profile?.profession?.trim().isNotEmpty ?? false)
            ? profile!.profession!.trim()
            : 'Not set';
    final bio = profile?.bio?.trim();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _ProfileAvatar(
                      initials: _initialsFromName(dashboard.name),
                      photoUrl: profile?.photoUrl,
                      size: 54,
                      radius: 18,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dashboard.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dashboard.email,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF6F6A64),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _ProfileInfoTile(
                      label: 'Profession',
                      value: professionLabel,
                      icon: Icons.work_outline,
                    ),
                    _ProfileInfoTile(
                      label: 'Goal',
                      value: goalLabel,
                      icon: Icons.flag_rounded,
                    ),
                    _ProfileInfoTile(
                      label: 'Age',
                      value: age == null ? '0 yrs' : '$age yrs',
                      icon: Icons.cake_outlined,
                    ),
                    _ProfileInfoTile(
                      label: 'Height',
                      value: height == null
                          ? '0 cm'
                          : '${height.toStringAsFixed(0)} cm',
                      icon: Icons.height,
                    ),
                    _ProfileInfoTile(
                      label: 'Weight',
                      value: weightLabel,
                      icon: Icons.monitor_weight_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _promptProfileDetails(context);
                    },
                    icon: const Icon(Icons.manage_accounts_outlined),
                    label: const Text('Edit profile'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).pushNamed(AppRoutes.healthBand);
                    },
                    icon: const Icon(Icons.bluetooth_connected),
                    label: const Text('Add device / Band Control'),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Bio',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF111111),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    (bio == null || bio.isEmpty)
                        ? 'No bio added yet.'
                        : bio,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6F6A64),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _promptBio(context);
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit bio'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _showPhotoOptions(context);
                    },
                    icon: Icon(
                      (profile?.photoUrl?.trim().isNotEmpty ?? false)
                          ? Icons.photo_camera_back_outlined
                          : Icons.add_a_photo_outlined,
                    ),
                    label: Text(
                      (profile?.photoUrl?.trim().isNotEmpty ?? false)
                          ? 'Change profile photo'
                          : 'Add profile photo',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final nameParts = dashboard.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();
    final initials = nameParts.isEmpty
        ? 'H'
        : nameParts.map((part) => part.substring(0, 1).toUpperCase()).join();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, ${dashboard.name}',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: const Color(0xFF131313),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _HeaderChip(
                    icon: Icons.flag_rounded,
                    label: dashboard.goalLabel,
                    backgroundColor: const Color(0xFFFFE9DB),
                    foregroundColor: const Color(0xFFFF6A1B),
                  ),
                  _HeaderChip(
                    icon: Icons.monitor_weight_outlined,
                    label: dashboard.currentWeightLabel,
                    backgroundColor: const Color(0xFFE5F1FF),
                    foregroundColor: const Color(0xFF2F80ED),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HeaderActionButton(
              icon: Icons.bluetooth_connected,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.healthBand),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: () => _showProfileSheet(context),
              borderRadius: BorderRadius.circular(18),
              child: _ProfileAvatar(
                initials: initials,
                photoUrl: profile?.photoUrl,
                size: 58,
                radius: 18,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _initialsFromName(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    final initials = parts.take(2).map((part) => part[0]).join();
    return initials.isEmpty ? 'H' : initials.toUpperCase();
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({
    required this.icon,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: _softCardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foregroundColor ?? const Color(0xFF111111)),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: foregroundColor ?? const Color(0xFF111111),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _softCardShadow,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: const Color(0xFF111111)),
      ),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F1EC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF3A3A3A)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF6F6A64),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.initials,
    required this.photoUrl,
    required this.size,
    required this.radius,
  });

  final String initials;
  final String? photoUrl;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = photoUrl?.trim();
    final hasPhoto = trimmedUrl != null && trimmedUrl.isNotEmpty;
    final imageProvider = hasPhoto ? _resolveImageProvider(trimmedUrl) : null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFA36C), Color(0xFFFF6A1B)],
        ),
        image: imageProvider == null
            ? null
            : DecorationImage(
                image: imageProvider,
                fit: BoxFit.cover,
              ),
      ),
      alignment: Alignment.center,
      child: hasPhoto
          ? null
          : Text(
              initials,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }

  ImageProvider? _resolveImageProvider(String value) {
    final trimmedValue = value.trim();
    if (trimmedValue.isEmpty) {
      return null;
    }

    if (trimmedValue.startsWith('http://') ||
        trimmedValue.startsWith('https://') ||
        trimmedValue.startsWith('blob:')) {
      return NetworkImage(trimmedValue);
    }

    if (kIsWeb) {
      return null;
    }

    final uri = Uri.tryParse(trimmedValue);
    final filePath = uri != null && uri.scheme == 'file'
        ? uri.toFilePath(windows: Platform.isWindows)
        : trimmedValue;
    if (filePath.isEmpty) {
      return null;
    }

    final file = File(filePath);
    if (!file.existsSync()) {
      return null;
    }

    return FileImage(file);
  }
}

