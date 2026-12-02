import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_share_tray.dart';
import '../../../shared/widgets/user_avatar.dart';

/// Pantalla de tarjeta compartible tras publicar una solicitud de recomendación
/// (`03 Home/02 Recomendacion/03.png`).
class RecommendationShareScreen extends StatelessWidget {
  final String userName;
  final String username;
  final String initials;
  final PickedImage? customPhoto;
  final String? photoUrl;
  final String headline;
  final String? location;
  final String details;

  const RecommendationShareScreen({
    super.key,
    required this.userName,
    required this.username,
    required this.initials,
    this.customPhoto,
    this.photoUrl,
    required this.headline,
    this.location,
    required this.details,
  });

  String get _firstName {
    final trimmed = userName.trim();
    if (trimmed.isEmpty) return 'Athlete';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get _displayHandle {
    final clean = username.trim().replaceFirst(RegExp(r'^@+'), '');
    if (clean.isEmpty) return '@creds';
    return '@$clean';
  }

  String get _locationHeadline {
    final loc = (location ?? '').trim();
    final head = headline.trim();
    if (loc.isNotEmpty && head.isNotEmpty && loc != head) {
      return '$head · $loc';
    }
    return loc.isNotEmpty ? loc : head;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.close_rounded,
            color: AppColors.textPrimary,
            size: 24,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Área central gris suave con la tarjeta compartible
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.inputSurface,
                padding: EdgeInsets.symmetric(horizontal: 1.5.rem),
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(1.25.rem),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18.0),
                      border: Border.all(color: AppColors.border, width: 1.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            UserAvatar(
                              size: 3.0.rem, // 48 px
                              initials: initials,
                              customPhoto: customPhoto,
                              photoUrl: photoUrl,
                            ),
                            SizedBox(width: 0.875.rem),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 0.9375.rem,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    _displayHandle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 0.8125.rem,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.125.rem),

                        Text.rich(
                          TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 0.9375.rem,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    '$_firstName is looking for ${headline.trim()} in ',
                              ),
                              const WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' ${(location ?? '').trim().isNotEmpty ? location!.trim() : 'Lima'}.',
                              ),
                            ],
                          ),
                        ),

                        if (details.trim().isNotEmpty) ...[
                          SizedBox(height: 0.75.rem),
                          Text(
                            details.trim(),
                            style: GoogleFonts.poppins(
                              fontSize: 0.8125.rem,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),

            AppShareTray(
              title: 'Share your post',
              clipboardText:
                  '$_firstName is looking for recommendations: $_locationHeadline',
              copiedMessage: 'Recommendation link copied',
            ),
          ],
        ),
      ),
    );
  }
}
