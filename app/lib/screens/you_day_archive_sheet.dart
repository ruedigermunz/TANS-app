import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:store/store.dart';

import '../data/database.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../devices/day_archive.dart';
import '../sand_l10n.dart';
import 'training/common.dart' show showSandSheet;

/// Opens the archive on iPhone so that a Mac is not required to export.
Future<void> showDayArchiveSheet(BuildContext context) async {
  final db = AppScope.dbOf(context);
  await showSandSheet<void>(context, (_) => _DayArchiveSheet(db));
}

String get archiveTitle => sandL10n.localeName.startsWith('de') ? 'Tagesarchive' : 'Day archives';
String get archiveSubtitle => sandL10n.localeName.startsWith('de')
    ? 'Heutige Daten und gespeicherte Tagesdateien teilen'
    : 'Share today’s data and saved daily files';

class _DayArchiveSheet extends StatefulWidget {
  const _DayArchiveSheet(this.db);
  final AppDatabase db;

  @override
  State<_DayArchiveSheet> createState() => _DayArchiveSheetState();
}

class _DayArchiveSheetState extends State<_DayArchiveSheet> {
  late final Future<Directory> _docs = getApplicationDocumentsDirectory();
  Future<bool> _localEnabled = localArchiveEnabled();
  bool _busy = false;
  String? _message;
  bool get _de => sandL10n.localeName.startsWith('de');

  Future<void> _share({File? archive}) async {
    if (_busy) return;
    final box = context.findRenderObject();
    final origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final docs = await _docs;
      final output = Directory('${docs.path}/exports/day-files');
      final List<File> files;
      if (archive == null) {
        files = await writeTodaySnapshot(widget.db, output);
      } else {
        await output.create(recursive: true);
        final folder = await output.createTemp('day-copy-');
        final copy = await archive.copy('${folder.path}/${archive.uri.pathSegments.last}');
        DayFile.parse(await copy.readAsBytes());
        files = [copy];
      }
      if (!mounted) return;
      if (files.isEmpty) {
        setState(() => _message = _de
            ? 'Keine gespeicherten Armbanddaten für heute. Synchronisiere das Armband zuerst.'
            : 'No stored strap data for today. Sync your strap first.');
        return;
      }
      // This is a deliberate user action. No uploads or automatic sharing.
      await SharePlus.instance.share(ShareParams(
        files: [for (final f in files) XFile(f.path, mimeType: 'application/octet-stream')],
        sharePositionOrigin: origin,
      ));
    } catch (_) {
      if (mounted) {
        setState(() => _message = _de
            ? 'Tagesdatei konnte nicht geteilt werden. Bitte erneut versuchen.'
            : 'Could not share the day file. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleLocalCopies(bool enabled) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await setLocalArchiveEnabled(enabled);
      if (!mounted) return;
      setState(() {
        _localEnabled = Future.value(enabled);
        _message = enabled
            ? (_de ? 'Lokale Kopien werden beim nächsten Synchronisieren angelegt.'
                : 'Local copies will be saved on the next sync.')
            : (_de ? 'Vorhandene lokale Kopien bleiben erhalten.'
                : 'Existing local copies are kept.');
      });
    } catch (_) {
      if (mounted) {
        setState(() => _message = _de
            ? 'Einstellung konnte nicht gespeichert werden.'
            : 'Could not save the setting.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(archiveTitle, style: SandType.title.copyWith(color: c.text)),
          const SizedBox(height: Gap.s8),
          Text(
            _de
                ? 'Wähle im Teilen-Menü „In Dateien sichern“. Kein Mac nötig. Die Dateien enthalten private Gesundheits- und Bluetooth-Daten.'
                : 'Choose Save to Files in the share menu. No Mac needed. These files contain private health and Bluetooth data.',
            style: SandType.subhead.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: Gap.s16),
          SandRow(
            title: _de ? 'Heute exportieren (Zwischenstand)' : 'Export today (partial)',
            subtitle: _de ? 'Bereits synchronisierte Daten, inklusive der aktuellen Stunde.'
                : 'Data synced so far, including the current hour.',
            onTap: _busy ? null : () => _share(),
          ),
          FutureBuilder<bool>(
            future: _localEnabled,
            builder: (context, snap) => SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(_de ? 'Lokale Kopien behalten' : 'Keep local copies',
                  style: SandType.body.copyWith(color: c.text)),
              subtitle: Text(
                _de ? 'Bis $localArchiveQuotaMiB MiB; keine automatische Löschung dieser Kopien.'
                    : 'Up to $localArchiveQuotaMiB MiB; these copies are not automatically deleted.',
                style: SandType.subhead.copyWith(color: c.textSecondary),
              ),
              value: snap.data ?? false,
              onChanged: _busy || !snap.hasData ? null : _toggleLocalCopies,
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.s8),
              child: Text(_message!, style: SandType.subhead.copyWith(color: c.warning)),
            ),
          const SizedBox(height: Gap.s16),
          Text(_de ? 'Gespeicherte Tagesdateien' : 'Saved day files',
              style: SandType.headline.copyWith(color: c.text)),
          const SizedBox(height: Gap.s4),
          Text(
            _de
                ? 'Fertige Tage erscheinen nach dem Tageswechsel und einem weiteren vollständigen Synchronisieren. Dateien in der Warteschlange bleiben bis zu 14 Tage verfügbar. Lokale Kopien bleiben erhalten, bis du sie in Dateien löschst.'
                : 'Finished days appear after midnight and a subsequent sync. Pending files are kept for up to 14 days. Local copies stay until you delete them in Files.',
            style: SandType.subhead.copyWith(color: c.textSecondary),
          ),
          FutureBuilder<Directory>(
            future: _docs,
            builder: (context, snap) {
              if (snap.hasError) {
                return Text(_de ? 'Archiv nicht verfügbar' : 'Archive unavailable');
              }
              final docs = snap.data;
              if (docs == null) return const LinearProgressIndicator();
              final retained = Directory('${docs.path}/local-days');
              final files = availableDayArchives(Directory('${docs.path}/archive'), retainedDir: retained);
              if (files.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: Gap.s8),
                  child: Text(_de ? 'Keine fertigen Tagesdateien verfügbar.' : 'No finished day files available.',
                      style: SandType.subhead.copyWith(color: c.textSecondary)),
                );
              }
              return Column(children: [
                for (final file in files) SandRow(
                  title: file.uri.pathSegments.last,
                  subtitle: file.parent.path == retained.path
                      ? (_de ? 'Lokale Kopie' : 'Local copy')
                      : (_de ? 'Tagesarchiv' : 'Pending day file'),
                  onTap: _busy ? null : () => _share(archive: file),
                ),
              ]);
            },
          ),
        ],
      ),
    );
  }
}
