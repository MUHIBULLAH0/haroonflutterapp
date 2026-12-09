import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

/// Displays the user's network profile photo (e.g. Google/Firebase `photoURL`)
/// when available, falling back cleanly to the bundled default avatar asset.
class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String fallbackAsset;
  final BoxFit fit;
  final bool useCurrentUserFallback;

  const UserAvatar({
    super.key,
    this.photoUrl,
    this.fallbackAsset = 'assets/images/avatars/profile.png',
    this.fit = BoxFit.cover,
    this.useCurrentUserFallback = true,
  });

  String? _resolvePhotoUrl() {
    final explicit = photoUrl?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }
    if (useCurrentUserFallback && Firebase.apps.isNotEmpty) {
      final authUrl = FirebaseAuth.instance.currentUser?.photoURL?.trim();
      if (authUrl != null && authUrl.isNotEmpty) {
        return authUrl;
      }
    }
    return null;
  }

  Widget _buildFallback() {
    return Image.asset(
      fallbackAsset,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.person, color: Colors.white);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = _resolvePhotoUrl();
    if (resolvedUrl != null &&
        (resolvedUrl.startsWith('http://') ||
            resolvedUrl.startsWith('https://'))) {
      return Image.network(
        resolvedUrl,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }
    return _buildFallback();
  }
}
