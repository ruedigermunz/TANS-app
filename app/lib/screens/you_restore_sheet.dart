import 'package:flutter/material.dart';

import '../data/restore.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../design/statistics.dart' show KeyValueTable;
import 'training/common.dart' show showSandSheet;
import '../sand_l10n.dart';

/// Asks before a restore replaces the phone's data.
Future<bool> showRestoreSheet(BuildContext context, RestorePreview preview) async {
  return await showSandSheet<bool>(context, (_) => RestoreSheet(preview: preview)) ?? false;
}

class RestoreSheet extends StatefulWidget {
  const RestoreSheet({super.key, required this.preview, this.onRestore});
  final RestorePreview preview;

  /// When set, the sheet runs the restore itself and pops true on success.
  final Future<void> Function()? onRestore;

  @override
  State<RestoreSheet> createState() => _RestoreSheetState();
}

class _RestoreSheetState extends State<RestoreSheet> {
  bool _busy = false;
  String? _failure;

  Future<void> _run() async {
    final restore = widget.onRestore;
    if (restore == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await restore();
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = sandL10n.couldnTRestoreYourCurrentDataIs;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final p = widget.preview;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(sandL10n.restoreFromSANDExport, style: SandType.title.copyWith(color: c.text)),
        const SizedBox(height: Gap.s8),
        Text(
          sandL10n.thisReplacesEverythingOnThisPhoneWith,
          style: SandType.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: Gap.s16),
        KeyValueTable([
          (sandL10n.nights, '${p.nights}'),
          (sandL10n.sessions, '${p.sessions}'),
          (sandL10n.days, '${p.days}'),
          (sandL10n.exportLabel, _when(p.exportedAt)),
        ]),
        const SizedBox(height: Gap.s24),
        SandButton(
          _busy ? 'Restoring…' : sandL10n.replaceCurrentData,
          color: c.warning,
          onTap: _busy ? null : _run,
          feel: Feel.commit,
        ),
        const SizedBox(height: Gap.s8),
        SandButton(sandL10n.cancel, color: c.text, kind: SandButtonKind.text, height: 44, onTap: _busy ? null : () => Navigator.of(context).pop(false)),
        if (_failure != null) ...[
          const SizedBox(height: Gap.s8),
          Text(_failure!, style: SandType.subhead.copyWith(color: c.warning)),
        ],
      ],
    );
  }
}

String _when(DateTime? at) {
  if (at == null) return '–';
  final months = [sandL10n.jan, sandL10n.feb, sandL10n.mar, sandL10n.apr, sandL10n.may, sandL10n.jun, sandL10n.jul, sandL10n.aug, sandL10n.sep, sandL10n.oct, sandL10n.nov, sandL10n.dec];
  String two(int v) => v.toString().padLeft(2, '0');
  return '${at.day} ${months[at.month - 1]} ${at.year}, ${two(at.hour)}:${two(at.minute)}';
}
