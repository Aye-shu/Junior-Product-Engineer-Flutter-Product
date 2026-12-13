import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/language_control.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/notice.dart';
import 'notices_controller.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_states.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  bool _unreadOnly = false;
  String _category = 'all';
  String? _expandedId;
  bool _debugFailNext = false;

  Future<void> _openNotice(Notice notice) async {
    setState(() => _expandedId = _expandedId == notice.id ? null : notice.id);
    if (!notice.isRead) {
      final success = await ref
          .read(noticesControllerProvider.notifier)
          .markRead(notice.id);
      if (!success && mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('save_failed'.tr()),
              action: SnackBarAction(
                label: 'retry'.tr(),
                onPressed: () async {
                  final retried = await ref
                      .read(noticesControllerProvider.notifier)
                      .markRead(notice.id);
                  if (!retried && mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('save_failed'.tr())));
                  }
                },
              ),
            ),
          );
      }
    }
  }

  Future<void> _markAllRead() async {
    final success = await ref
        .read(noticesControllerProvider.notifier)
        .markAllRead();
    if (!success && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('mark_all_failed'.tr()),
            action: SnackBarAction(
              label: 'retry'.tr(),
              onPressed: _markAllRead,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final noticesAsync = ref.watch(noticesControllerProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('notices'.tr()),
        actions: [
          const LanguageControl(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('debug_mode'.tr(), style: const TextStyle(fontSize: 11)),
              Switch.adaptive(
                value: _debugFailNext,
                onChanged: (value) {
                  setState(() => _debugFailNext = value);
                  if (value) {
                    ref
                        .read(noticesControllerProvider.notifier)
                        .failNextRequest();
                  }
                },
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: noticesAsync.when(
          loading: () => const NoticeLoadingState(),
          error: (error, stack) => NoticeErrorState(
            onRetry: () =>
                ref.read(noticesControllerProvider.notifier).refresh(),
          ),
          data: (notices) {
            final unreadCount = notices
                .where((notice) => !notice.isRead)
                .length;
            final visible = notices.where((notice) {
              if (_category != 'all' && notice.category != _category) {
                return false;
              }
              return !_unreadOnly || !notice.isRead;
            }).toList();

            return RefreshIndicator(
              color: AppColors.teal,
              onRefresh: () =>
                  ref.read(noticesControllerProvider.notifier).refresh(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'all'.tr(),
                            selected: !_unreadOnly,
                            onTap: () {
                              setState(() {
                                _unreadOnly = false;
                                _expandedId = null;
                              });
                              ref
                                  .read(noticesControllerProvider.notifier)
                                  .setUnreadFilter(false);
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'unread'.tr(),
                            selected: _unreadOnly,
                            count: unreadCount,
                            onTap: () {
                              setState(() {
                                _unreadOnly = true;
                                _expandedId = null;
                              });
                              ref
                                  .read(noticesControllerProvider.notifier)
                                  .setUnreadFilter(true);
                            },
                          ),
                          const Spacer(),
                          if (unreadCount > 0)
                            TextButton(
                              onPressed: _markAllRead,
                              child: Text(
                                'mark_all_read'.tr(),
                                style: const TextStyle(
                                  color: AppColors.teal,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 38,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        children: [
                          _CategoryChip(
                            label: 'all'.tr(),
                            selected: _category == 'all',
                            onTap: () => setState(() => _category = 'all'),
                          ),
                          const SizedBox(width: 8),
                          _CategoryChip(
                            label: 'exams'.tr(),
                            selected: _category == 'exams',
                            onTap: () => setState(() => _category = 'exams'),
                          ),
                          const SizedBox(width: 8),
                          _CategoryChip(
                            label: 'classes'.tr(),
                            selected: _category == 'classes',
                            onTap: () => setState(() => _category = 'classes'),
                          ),
                          const SizedBox(width: 8),
                          _CategoryChip(
                            label: 'general'.tr(),
                            selected: _category == 'general',
                            onTap: () => setState(() => _category = 'general'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: NoticeEmptyState(unreadOnly: _unreadOnly),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                      sliver: SliverList.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final notice = visible[index];
                          return NoticeCard(
                            notice: notice,
                            expanded: _expandedId == notice.id,
                            onTap: () => _openNotice(notice),
                            isDark: isDark,
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.teal : Theme.of(context).dividerColor,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : AppColors.paleTeal,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected
            ? Colors.white
            : Theme.of(context).colorScheme.onSurface,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      selectedColor: AppColors.teal,
      backgroundColor: Colors.transparent,
      side: BorderSide(
        color: selected ? AppColors.teal : Theme.of(context).dividerColor,
      ),
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 5),
    );
  }
}
