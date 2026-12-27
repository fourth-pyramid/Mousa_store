import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';
import 'package:mousa_store/features/policies/presentation/bloc/policy_cubit.dart';

class PolicyPageView extends StatefulWidget {
  const PolicyPageView({
    required this.slug,
    required this.fallbackTitle,
    super.key,
  });

  final String slug;
  final String fallbackTitle;

  @override
  State<PolicyPageView> createState() => _PolicyPageViewState();
}

class _PolicyPageViewState extends State<PolicyPageView>
    with AutoRefreshOnReconnect<PolicyPageView> {
  late final PolicyCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<PolicyCubit>();
    unawaited(_cubit.loadPage(widget.slug));
  }

  @override
  void onReconnect() {
    if (mounted) {
      unawaited(_cubit.loadPage(widget.slug));
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: BlocBuilder<PolicyCubit, PolicyState>(
      builder: (context, state) {
        final title = state.page?.title.isNotEmpty ?? false
            ? state.page!.title
            : widget.fallbackTitle;

        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(
            child: switch (state.status) {
              RequestStatus.initial || RequestStatus.loading =>
                const AppSkeletonizer(
                  child: _PolicyBody(state: _placeholderPolicyState),
                ),
              RequestStatus.failure when state.isNotFound => AppEmptyState(
                title: title,
                description: context.l10n.content_not_available,
                icon: Icons.description_outlined,
                actionLabel: context.l10n.back_text,
                onActionTap: () => Navigator.of(context).pop(),
              ),
              RequestStatus.failure => AppErrorState(
                message: state.errorMessage ?? context.l10n.error_occurred_text,
                onRetry: () => unawaited(_cubit.loadPage(widget.slug)),
              ),
              RequestStatus.success => RefreshIndicator(
                color: context.colors.primary,
                onRefresh: () => _cubit.loadPage(widget.slug),
                child: _PolicyBody(state: state),
              ),
            },
          ),
        );
      },
    ),
  );
}

const PolicyState _placeholderPolicyState = PolicyState(
  status: RequestStatus.success,
  page: PolicyPageModel(
    slug: 'placeholder',
    title: 'Policy Title',
    subtitle:
        'Summary description placeholder explaining the policy details clearly for users.',
    updatedAt: '2026-12-24',
    sections: <PolicySectionModel>[
      PolicySectionModel(
        heading: 'Section Heading One',
        body:
            'Detailed policy paragraph placeholder text covering key terms and conditions for the store.',
        points: <String>[
          'First policy bullet point placeholder text.',
          'Second policy bullet point placeholder text.',
        ],
      ),
      PolicySectionModel(
        heading: 'Section Heading Two',
        body:
            'Another detailed paragraph placeholder describing rights, responsibilities, and timelines.',
        points: <String>[
          'Third policy bullet point placeholder text.',
        ],
      ),
      PolicySectionModel(
        heading: 'Section Heading Three',
        body:
            'Final policy section placeholder with contact guidance and general information.',
        points: <String>[],
      ),
    ],
  ),
);

class _PolicyBody extends StatelessWidget {
  const _PolicyBody({required this.state});

  final PolicyState state;

  @override
  Widget build(BuildContext context) {
    final page = state.page;
    if (page == null) {
      return const SizedBox.shrink();
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(context.spacing.lg),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
          if (page.subtitle.isNotEmpty) ...[
            Text(
              page.subtitle,
              style: context.typography.bodyLarge.copyWith(
                color: context.colors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (page.updatedAt != null && page.updatedAt!.isNotEmpty) ...[
            Builder(
              builder: (context) {
                final isAr =
                    Localizations.localeOf(context).languageCode == 'ar';
                return Text(
                  isAr
                      ? 'آخر تحديث: ${page.updatedAt!}'
                      : 'Last updated: ${page.updatedAt!}',
                  style: context.typography.caption.copyWith(
                    color: context.colors.textMuted,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
          ...page.sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section.heading.isNotEmpty) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        section.heading,
                        style: context.typography.titleMedium.copyWith(
                          color: context.colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (section.body.isNotEmpty)
                    Text(
                      section.body,
                      style: context.typography.body.copyWith(
                        color: context.colors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  if (section.points.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...section.points.map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: ExcludeSemantics(
                                child: Icon(
                                  Icons.circle,
                                  size: 6,
                                  color: context.colors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                point,
                                style: context.typography.body.copyWith(
                                  color: context.colors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
