import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../widgets/empty_state.dart';
import '../../messages/views/message_screen.dart';
import '../cubit/channels_cubit.dart';
import '../cubit/channels_state.dart';
import 'channel_list_view.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoPane = constraints.maxWidth >= AppConstants.twoPaneBreakpoint;
        if (!twoPane) return const ChannelListView(twoPane: false);
        return Row(
          children: [
            const SizedBox(
              width: AppConstants.sidebarWidth,
              child: ChannelListView(twoPane: true),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: context.palette.divider,
            ),
            Expanded(
              child: BlocBuilder<ChannelsCubit, ChannelsState>(
                buildWhen: (previous, current) =>
                    previous.selectedUsername != current.selectedUsername,
                builder: (context, state) {
                  final username = state.selectedUsername;
                  if (username == null) {
                    return ColoredBox(
                      color: context.palette.chatBackground,
                      child: EmptyState(
                        icon: Icons.forum_outlined,
                        title: context.l10n.noSelectionTitle,
                        body: context.l10n.noSelectionBody,
                      ),
                    );
                  }
                  return MessageScreen(
                    key: ValueKey(username),
                    username: username,
                    twoPane: true,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
