import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_search_field.dart';

class SearchTextField extends StatelessWidget {
  const SearchTextField({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.search_text,
    child: AppSearchField(
      readOnly: true,
      hint: context.l10n.search_text,
      onTap: () {
        unawaited(context.push(AppRoutes.search));
      },
    ),
  );
}
