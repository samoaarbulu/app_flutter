import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_feedback.dart';
import '../../core/utils/app_rem.dart';

/// Bandeja inferior compartible reutilizable (`RecommendationShareScreen`,
/// `VisitShareScreen`, `Guide created`).
class AppShareTray extends StatelessWidget {
  final String title;
  final String clipboardText;
  final String copiedMessage;

  const AppShareTray({
    super.key,
    required this.title,
    required this.clipboardText,
    required this.copiedMessage,
  });

  static const _shareChannels = [
    (label: 'Copy link', icon: Icons.link_rounded),
    (label: 'WhatsApp', icon: Icons.chat_outlined),
    (label: 'Instagram', icon: Icons.camera_alt_outlined),
    (label: 'Messages', icon: Icons.sms_outlined),
    (label: 'More', icon: Icons.ios_share_rounded),
  ];

  void _handleChannelTap(BuildContext context, String channel) {
    HapticFeedback.selectionClick();
    if (channel == 'Copy link') {
      Clipboard.setData(ClipboardData(text: clipboardText));
      AppFeedback.showSuccess(context, copiedMessage);
      return;
    }
    AppFeedback.showSuccess(context, 'Shared via $channel');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: EdgeInsets.fromLTRB(1.0.rem, 1.125.rem, 1.0.rem, 1.25.rem),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 0.9375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 1.0.rem),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _shareChannels
                .map(
                  (channel) => InkWell(
                    onTap: () => _handleChannelTap(context, channel.label),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 0.25.rem,
                        vertical: 0.25.rem,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 3.0.rem, // 48 px
                            height: 3.0.rem,
                            decoration: const BoxDecoration(
                              color: AppColors.badgeSurface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              channel.icon,
                              size: 20,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 0.5.rem),
                          Text(
                            channel.label,
                            style: GoogleFonts.poppins(
                              fontSize: 0.75.rem,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
