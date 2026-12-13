import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.isDark,
    super.key,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  final bool isDark;

  String _localized(String en, String bn, BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'bn' ? bn : en;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notice.isRead;
    final category = notice.category.tr();
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isUnread
            ? (isDark ? const Color(0xFF1B3039) : Colors.white)
            : (isDark ? const Color(0xFF17232A) : const Color(0xFFFCFDFD)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread
              ? (isDark ? const Color(0xFF315461) : const Color(0xFFD5EAF0))
              : theme.dividerColor,
          width: isUnread ? 1.3 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isUnread
                          ? AppColors.paleTeal
                          : (isDark
                                ? const Color(0xFF26343B)
                                : const Color(0xFFF1F4F5)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      notice.category == 'exams'
                          ? Icons.campaign_outlined
                          : notice.category == 'classes'
                          ? Icons.groups_2_outlined
                          : Icons.flag_outlined,
                      color: isUnread ? AppColors.teal : Colors.blueGrey,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _localized(notice.titleEn, notice.titleBn, context),
                          style: TextStyle(
                            color: isUnread
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurface.withValues(
                                    alpha: 0.58,
                                  ),
                            fontWeight: isUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 14,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${notice.publishedAt.substring(0, 5)} · $category',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.55,
                            ),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isUnread) ...[
                    const SizedBox(width: 8),
                    Column(
                      children: [
                        Text(
                          'new'.tr(),
                          style: const TextStyle(
                            color: AppColors.teal,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              if (expanded) ...[
                const SizedBox(height: 13),
                Divider(color: theme.dividerColor, height: 1),
                const SizedBox(height: 12),
                Text(
                  _localized(notice.bodyEn, notice.bodyBn, context),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.82),
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
