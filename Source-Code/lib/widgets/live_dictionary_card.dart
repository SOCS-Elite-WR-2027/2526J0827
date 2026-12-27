import 'package:material_ui/material_ui.dart';
import 'package:wordiva/models/dictionary_entry.dart';
import 'package:wordiva/services/dictionary_api_service.dart';
import 'package:wordiva/services/dictionary_audio_service.dart';
import 'package:wordiva/state/wordiva_controller.dart';

/// Fetches and renders live meanings, phonetics, pronunciation audio,
/// synonyms, antonyms, and examples from the free Dictionary API.
class LiveDictionaryCard extends StatefulWidget {
  const LiveDictionaryCard({
    super.key,
    required this.word,
    this.service,
    this.audioService,
    this.entry,
    this.maxDefinitionsPerMeaning = 3,
    this.onSelectWord,
    this.controller,
  });

  final String word;
  final DictionaryApiService? service;
  final DictionaryAudioService? audioService;
  final DictionaryEntry? entry;
  final int maxDefinitionsPerMeaning;
  final ValueChanged<String>? onSelectWord;
  final WordivaController? controller;

  @override
  State<LiveDictionaryCard> createState() => _LiveDictionaryCardState();
}

class _LiveDictionaryCardState extends State<LiveDictionaryCard> {
  late DictionaryApiService _service;
  DictionaryAudioService? _ownedAudio;
  late DictionaryAudioService _audioService;
  Future<DictionaryLookupResult>? _future;
  String? _playingUrl;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DictionaryApiService.shared;
    _ownedAudio = widget.audioService == null ? DictionaryAudioService() : null;
    _audioService = widget.audioService ?? _ownedAudio!;
    _future = widget.entry == null ? _service.lookup(widget.word) : null;
  }

  @override
  void didUpdateWidget(LiveDictionaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word != widget.word ||
        oldWidget.service != widget.service ||
        oldWidget.entry != widget.entry) {
      _service = widget.service ?? DictionaryApiService.shared;
      _future = widget.entry == null ? _service.lookup(widget.word) : null;
      _playingUrl = null;
    }
    if (oldWidget.audioService != widget.audioService) {
      _ownedAudio?.dispose();
      _ownedAudio = widget.audioService == null
          ? DictionaryAudioService()
          : null;
      _audioService = widget.audioService ?? _ownedAudio!;
    }
  }

  @override
  void dispose() {
    _ownedAudio?.dispose();
    super.dispose();
  }

  void _retry() {
    if (widget.entry != null) return;
    setState(() {
      _future = _service.lookup(widget.word);
    });
  }

  Future<void> _playAudio(String url, String fallbackWord) async {
    setState(() => _playingUrl = url);
    final played = await _audioService.play(url, fallbackWord: fallbackWord);
    if (!mounted) return;
    setState(() => _playingUrl = null);
    if (!played && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pronunciation audio unavailable')),
      );
    }
  }

  Future<void> _speak(String word) async {
    final spoken = await _audioService.speak(word);
    if (!mounted) return;
    if (!spoken) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech playback unavailable')),
      );
    }
  }

  Widget _details(DictionaryEntry entry, {bool offline = false}) {
    return _DictionaryDetails(
      entry: entry,
      maxDefinitionsPerMeaning: widget.maxDefinitionsPerMeaning,
      playingUrl: _playingUrl,
      onPlayAudio: _playAudio,
      onSpeak: _speak,
      onSelectWord: widget.onSelectWord,
      offline: offline,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cloud_done_rounded, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Live Dictionary',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (widget.controller != null)
                  ListenableBuilder(
                    listenable: widget.controller!,
                    builder: (context, _) {
                      final favorite = widget.controller!.isFavorite(
                        widget.entry?.word ?? widget.word,
                      );
                      return IconButton(
                        tooltip: favorite ? 'Remove favorite' : 'Add favorite',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.controller!.toggleFavorite(
                          widget.entry?.word ?? widget.word,
                        ),
                        icon: Icon(
                          favorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 20,
                          color: favorite ? scheme.primary : null,
                        ),
                      );
                    },
                  ),
                IconButton(
                  tooltip: 'Refresh definition',
                  visualDensity: VisualDensity.compact,
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Meanings, phonetics & pronunciation from dictionaryapi.dev',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (widget.entry != null)
              _details(widget.entry!)
            else
              FutureBuilder<DictionaryLookupResult>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Looking up "${widget.word}"…',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final result = snapshot.data;
                  if (result == null || !result.isSuccess) {
                    return _ErrorState(
                      message:
                          result?.message ?? 'Dictionary service unavailable.',
                      onRetry: _retry,
                    );
                  }

                  return _details(result.entry!, offline: result.fromOffline);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                'Live lookup unavailable',
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(message, style: textTheme.bodyMedium),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _DictionaryDetails extends StatelessWidget {
  const _DictionaryDetails({
    required this.entry,
    required this.maxDefinitionsPerMeaning,
    required this.playingUrl,
    required this.onPlayAudio,
    required this.onSpeak,
    required this.onSelectWord,
    this.offline = false,
  });

  final DictionaryEntry entry;
  final int maxDefinitionsPerMeaning;
  final String? playingUrl;
  final Future<void> Function(String url, String fallbackWord) onPlayAudio;
  final Future<void> Function(String word) onSpeak;
  final ValueChanged<String>? onSelectWord;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final examples = _collectExamples(entry);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              entry.word,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (offline)
              Chip(
                avatar: const Icon(Icons.offline_bolt_rounded, size: 14),
                label: const Text('Offline'),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ),
          ],
        ),
        const SizedBox(height: 10),
        _PronunciationSection(
          entry: entry,
          playingUrl: playingUrl,
          onPlayAudio: onPlayAudio,
          onSpeak: onSpeak,
        ),
        const SizedBox(height: 18),
        _SectionLabel(
          icon: Icons.menu_book_rounded,
          title: 'Meanings',
          count: entry.meanings.length,
        ),
        const SizedBox(height: 8),
        ...entry.meanings.map(
          (meaning) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    meaning.partOfSpeech.isEmpty
                        ? 'Definition'
                        : meaning.partOfSpeech,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...meaning.definitions
                    .take(maxDefinitionsPerMeaning)
                    .toList()
                    .asMap()
                    .entries
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.key + 1}. ',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                item.value.definition,
                                style: textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        if (examples.isNotEmpty) ...[
          const SizedBox(height: 4),
          _SectionLabel(
            icon: Icons.format_quote_rounded,
            title: 'Examples',
            count: examples.length,
          ),
          const SizedBox(height: 8),
          ...examples
              .take(4)
              .map(
                (example) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      '“$example”',
                      style: textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
        ],
        if (entry.synonyms.isNotEmpty) ...[
          const SizedBox(height: 8),
          _SectionLabel(
            icon: Icons.sync_alt_rounded,
            title: 'Synonyms',
            count: entry.synonyms.length,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: entry.synonyms
                .take(12)
                .map(
                  (syn) => onSelectWord == null
                      ? Chip(
                          label: Text(syn),
                          visualDensity: VisualDensity.compact,
                        )
                      : ActionChip(
                          label: Text(syn),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onSelectWord!(syn),
                        ),
                )
                .toList(),
          ),
        ],
        if (entry.antonyms.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SectionLabel(
            icon: Icons.compare_arrows_rounded,
            title: 'Antonyms',
            count: entry.antonyms.length,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: entry.antonyms
                .take(12)
                .map(
                  (ant) => onSelectWord == null
                      ? Chip(
                          label: Text(ant),
                          visualDensity: VisualDensity.compact,
                        )
                      : ActionChip(
                          label: Text(ant),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onSelectWord!(ant),
                        ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 8),
        Text(
          '$count',
          style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _PronunciationSection extends StatelessWidget {
  const _PronunciationSection({
    required this.entry,
    required this.playingUrl,
    required this.onPlayAudio,
    required this.onSpeak,
  });

  final DictionaryEntry entry;
  final String? playingUrl;
  final Future<void> Function(String url, String fallbackWord) onPlayAudio;
  final Future<void> Function(String word) onSpeak;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final phonetics = entry.phonetics
        .where((p) => (p.text != null && p.text!.isNotEmpty) || p.audio != null)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.record_voice_over_rounded,
              size: 18,
              color: scheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Phonetics & Pronunciation',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (phonetics.isEmpty && entry.displayPhonetic == null)
          Text(
            'No phonetic transcription available',
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (phonetics.isEmpty && entry.displayPhonetic != null)
                _PhoneticTile(
                  label: entry.displayPhonetic!,
                  accent: null,
                  isPlaying: false,
                  onPlay: null,
                ),
              ...phonetics.map((phonetic) {
                final audio = phonetic.audio;
                return _PhoneticTile(
                  label: phonetic.text ?? _audioAccent(audio ?? ''),
                  accent: audio == null ? null : _audioAccent(audio),
                  isPlaying: audio != null && playingUrl == audio,
                  onPlay: audio == null
                      ? null
                      : () => onPlayAudio(audio, entry.word),
                );
              }),
              FilledButton.tonal(
                onPressed: () => onSpeak(entry.word),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.volume_up_rounded, size: 18),
                    const SizedBox(width: 6),
                    const Text('Speak'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  static String _audioAccent(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('-us') || lower.contains('/us')) return 'US audio';
    if (lower.contains('-uk') ||
        lower.contains('/uk') ||
        lower.contains('gb')) {
      return 'UK audio';
    }
    if (lower.contains('-au')) return 'AU audio';
    return 'Audio';
  }
}

class _PhoneticTile extends StatelessWidget {
  const _PhoneticTile({
    required this.label,
    required this.accent,
    required this.isPlaying,
    required this.onPlay,
  });

  final String label;
  final String? accent;
  final bool isPlaying;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final accentLabel = accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isPlaying ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (accentLabel != null) ...[
            Text(
              accentLabel,
              style: textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: isPlaying ? scheme.onPrimaryContainer : scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onPlay != null) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onPlay,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  isPlaying
                      ? Icons.pause_circle_rounded
                      : Icons.play_circle_outline_rounded,
                  size: 20,
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

List<String> _collectExamples(DictionaryEntry entry) {
  final seen = <String>{};
  final result = <String>[];
  for (final meaning in entry.meanings) {
    for (final definition in meaning.definitions) {
      final example = definition.example?.trim();
      if (example != null && example.isNotEmpty && seen.add(example)) {
        result.add(example);
      }
    }
  }
  return result;
}
