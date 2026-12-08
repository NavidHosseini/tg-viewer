import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/network/app_exceptions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/channel_username.dart';
import '../../../data/models/channel.dart';
import '../../../data/repositories/channel_content_repository.dart';
import '../cubit/channels_cubit.dart';
import '../widgets/channel_avatar.dart';

class ChannelEditorView extends StatefulWidget {
  const ChannelEditorView({super.key, this.existing});

  final Channel? existing;

  @override
  State<ChannelEditorView> createState() => _ChannelEditorViewState();
}

class _ChannelEditorViewState extends State<ChannelEditorView> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.existing == null ? '' : '@${widget.existing!.username}',
  );
  ChannelPreviewData? _preview;
  bool _lookingUp = false;
  String? _lookupNote;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final normalized = ChannelUsername.normalize(_controller.text);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? l10n.addChannel : l10n.editChannel,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _controller,
            autofocus: widget.existing == null,
            decoration: InputDecoration(
              labelText: l10n.usernameLabel,
              hintText: l10n.usernameHint,
              filled: true,
              fillColor: palette.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (_) => setState(() {
              _preview = null;
              _lookupNote = null;
            }),
          ),
          const SizedBox(height: 8),
          Text(
            normalized == null
                ? l10n.invalidUsername
                : l10n.normalizedAs(normalized),
            style: AppTextStyles.meta.copyWith(
              color: normalized == null
                  ? palette.danger
                  : palette.secondaryText,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _lookingUp ? null : _lookup,
            child: Text(_lookingUp ? l10n.fetchingPreview : l10n.preview),
          ),
          if (_lookupNote != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _lookupNote!,
                style: AppTextStyles.preview.copyWith(
                  color: palette.secondaryText,
                ),
              ),
            ),
          if (_preview != null) ...[
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ChannelAvatar(
                label: _preview!.title,
                cacheKey: _preview!.avatarPath,
              ),
              title: Text(_preview!.title, style: AppTextStyles.title),
              subtitle: Text(
                _preview!.subscribers == null
                    ? _preview!.description
                    : l10n.subscribersCount(_preview!.subscribers!),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _lookup() async {
    setState(() {
      _lookingUp = true;
      _lookupNote = null;
    });
    try {
      final preview = await context.read<ChannelsCubit>().preview(
        _controller.text,
      );
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _lookingUp = false;
      });
    } on InvalidUsernameException {
      if (!mounted) return;
      setState(() {
        _lookingUp = false;
        _lookupNote = context.l10n.invalidUsername;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _lookingUp = false;
        _lookupNote = context.l10n.previewFailed;
      });
    }
  }

  Future<void> _save() async {
    final cubit = context.read<ChannelsCubit>();
    final saved = await cubit.saveChannel(
      existing: widget.existing,
      raw: _controller.text,
    );
    if (!mounted) return;
    if (!saved) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.channelSaved)));
    Navigator.of(context).pop();
  }
}
