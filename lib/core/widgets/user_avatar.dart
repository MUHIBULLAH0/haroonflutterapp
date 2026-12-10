import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/user_profile_service.dart';

/// Displays the user's profile photo from:
/// 1) In-session cached gallery photo in `UserProfileService` (when current user)
/// 2) Explicit `photoUrl` (network URL or base64 data URI from Firestore/gallery)
/// 3) FirebaseAuth `currentUser.photoURL`
/// 4) Default bundled avatar asset fallback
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
    if (useCurrentUserFallback) {
      final cached = UserProfileService.instance.cachedPhotoUrl?.trim();
      if (cached != null && cached.isNotEmpty) {
        return cached;
      }
    }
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

  Uint8List? _decodeDataUri(String uri) {
    try {
      final commaIndex = uri.indexOf(',');
      if (commaIndex == -1) return null;
      return base64Decode(uri.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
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
    return ListenableBuilder(
      listenable: UserProfileService.instance,
      builder: (context, _) {
        final resolvedUrl = _resolvePhotoUrl();
        if (resolvedUrl != null) {
          if (resolvedUrl.startsWith('data:image/')) {
            final bytes = _decodeDataUri(resolvedUrl);
            if (bytes != null) {
              return Image.memory(
                bytes,
                fit: fit,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) => _buildFallback(),
              );
            }
          } else if (resolvedUrl.startsWith('http://') ||
              resolvedUrl.startsWith('https://')) {
            return Image.network(
              resolvedUrl,
              fit: fit,
              errorBuilder: (context, error, stackTrace) => _buildFallback(),
            );
          }
        }
        return _buildFallback();
      },
    );
  }
}

/// Displays the user's profile cover banner (gallery/Firestore `coverUrl`
/// with fallback to `assets/images/avatars/profile_banner.png`).
class UserCoverImage extends StatelessWidget {
  final String? coverUrl;
  final String fallbackAsset;

  const UserCoverImage({
    super.key,
    this.coverUrl,
    this.fallbackAsset = 'assets/images/avatars/profile_banner.png',
  });

  Uint8List? _decodeDataUri(String uri) {
    try {
      final commaIndex = uri.indexOf(',');
      if (commaIndex == -1) return null;
      return base64Decode(uri.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _buildFallback() {
    return Image.asset(
      fallbackAsset,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(color: AppColors.cardColor);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: UserProfileService.instance,
      builder: (context, _) {
        final cached = UserProfileService.instance.cachedCoverUrl?.trim();
        final explicit = coverUrl?.trim();
        final resolved = (cached != null && cached.isNotEmpty)
            ? cached
            : (explicit != null && explicit.isNotEmpty ? explicit : null);

        if (resolved != null) {
          if (resolved.startsWith('data:image/')) {
            final bytes = _decodeDataUri(resolved);
            if (bytes != null) {
              return Image.memory(
                bytes,
                width: double.infinity,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) => _buildFallback(),
              );
            }
          } else if (resolved.startsWith('http://') ||
              resolved.startsWith('https://')) {
            return Image.network(
              resolved,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildFallback(),
            );
          }
        }
        return _buildFallback();
      },
    );
  }
}
