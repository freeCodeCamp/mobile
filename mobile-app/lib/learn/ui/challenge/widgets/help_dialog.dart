import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/services/analytics_service.dart';
import 'package:url_launcher/url_launcher.dart';

const _forum = 'https://forum.freecodecamp.org';
const _readSearchAsk =
    '$_forum/t/how-to-get-help-when-you-are-stuck-coding/19514';
const _minDescription = 50;
// Keep the draft editable when the encoded URL exceeds the forum limit.
const _maxUrlLength = 8000;

Future<void> showHelpDialog(
  BuildContext context,
  Challenge challenge,
  String blockName, {
  String code = '',
}) async {
  final search = Uri.parse(
    '$_forum/search?q=${Uri.encodeComponent('$blockName - ${challenge.title} in:title')}',
  );

  final proceed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (context) => _HelpDialog(search: search),
  );
  if (proceed != true || !context.mounted) return;

  final opened = await showDialog<bool>(
    context: context,
    useSafeArea: false,
    barrierDismissible: false,
    builder: (context) => _CreatePostDialog(
      search: search,
      postUrl: (description) =>
          _forumPostUrl(challenge, blockName, description, code),
    ),
  );
  if (opened != true || !context.mounted) return;

  unawaited(
    ProviderScope.containerOf(context, listen: false)
        .read(analyticsProvider)
        .helpRequested(
          challengeId: challenge.id,
          superBlock: challenge.superBlock,
          block: challenge.block,
          challengeType: challenge.challengeType,
        ),
  );
}

Uri _forumPostUrl(
  Challenge challenge,
  String blockName,
  String description,
  String code,
) {
  final title = '$blockName - ${challenge.title}';
  final ending =
      '**Your mobile information:**\n```txt\n${Platform.operatingSystem} ${Platform.operatingSystemVersion}\n```\n\n'
      '**Challenge:** $title\n\n'
      '**Link to the challenge:**\n'
      'https://www.freecodecamp.org/learn/${challenge.superBlock}/${challenge.block}/${challenge.dashedName}';

  final body =
      "**Tell us what's happening:**\nDescribe your issue in detail here. \n\n$description \n\n"
      '${code.isEmpty ? '' : '**Your code so far**$code\n\n'}$ending';

  final base =
      '$_forum/new-topic?category=${Uri.encodeComponent(challenge.helpCategory)}&title=${Uri.encodeComponent(title)}&body=';
  final url = '$base${Uri.encodeComponent(body)}';

  return Uri.parse(url);
}

class _HelpDialog extends StatelessWidget {
  const _HelpDialog({required this.search});

  final Uri search;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: FccDesignColors.of(context).accentText,
                  radius: 22,
                  child: const Icon(Icons.feedback_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Stuck? Get help',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _HelpStep(
              number: 1,
              child: _LinkedText(
                before: 'Try ',
                link: 'Read-Search-Ask',
                after: ' first.',
                url: Uri.parse(_readSearchAsk),
              ),
            ),
            const SizedBox(height: 12),
            const _HelpStep(
              number: 2,
              child: Text('Search the forum for your question.'),
            ),
            const SizedBox(height: 12),
            const _HelpStep(
              number: 3,
              child: Text(
                'Still stuck? Post it. We add your code and the challenge link.',
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => launchUrl(search),
              icon: const Icon(Icons.search),
              label: const Text('Search the forum'),
            ),
            const SizedBox(height: 12),
            _PrimaryButton(
              label: 'Create a post',
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Not now',
                style: TextStyle(
                  color: FccDesignColors.of(context).accentText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpStep extends StatelessWidget {
  const _HelpStep({required this.number, required this.child});

  final int number;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: colors.surfaceContainer,
          foregroundColor: colors.onSurface,
          child: Text(
            '$number',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DefaultTextStyle.merge(
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontSize: 15),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _CreatePostDialog extends StatefulWidget {
  const _CreatePostDialog({required this.search, required this.postUrl});

  final Uri search;
  final Uri Function(String description) postUrl;

  @override
  State<_CreatePostDialog> createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<_CreatePostDialog> {
  final _description = TextEditingController();
  bool _triedReadSearchAsk = false;
  bool _searched = false;
  bool _opening = false;
  String? _launchError;

  Future<void> _openForum() async {
    setState(() {
      _opening = true;
      _launchError = null;
    });
    try {
      final opened = await launchUrl(widget.postUrl(_description.text));
      if (!mounted) return;
      if (opened) {
        // NOTE: true tells showHelpDialog the forum post opened.
        Navigator.of(context).pop(true);
        return;
      }
    } catch (_) {
      // Retain the draft if the browser cannot be opened.
    }
    if (mounted) {
      setState(() {
        _opening = false;
        _launchError =
            'Could not open the forum. Your draft is still here. Try again.';
      });
    }
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final remaining = _minDescription - _description.text.length;
    final tooLong =
        widget.postUrl(_description.text).toString().length >= _maxUrlLength;
    final canSubmit =
        _triedReadSearchAsk &&
        _searched &&
        remaining <= 0 &&
        !tooLong &&
        !_opening;

    final footerHint = !(_triedReadSearchAsk && _searched)
        ? 'Tick both boxes to post.'
        : remaining > 0
        ? 'Add $remaining more ${remaining == 1 ? 'character' : 'characters'} to post.'
        : tooLong
        ? 'Your description is too long. Shorten it to post.'
        : null;

    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Create a post',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Before you post, please confirm:',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Statement(
                        semanticLabel:
                            'I have tried the Read-Search-Ask method',
                        value: _triedReadSearchAsk,
                        onChanged: (v) =>
                            setState(() => _triedReadSearchAsk = v),
                        child: _LinkedText(
                          before: 'I have tried the ',
                          link: 'Read-Search-Ask',
                          after: ' method',
                          url: Uri.parse(_readSearchAsk),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Statement(
                        semanticLabel:
                            'I have searched for similar questions that have already been answered on the forum',
                        value: _searched,
                        onChanged: (v) => setState(() => _searched = v),
                        child: _LinkedText(
                          before: 'I have searched for ',
                          link:
                              'similar questions that have already been answered on the forum',
                          url: widget.search,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Describe your issue',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _description,
                        onChanged: (_) => setState(() => _launchError = null),
                        minLines: 5,
                        maxLines: 8,
                        decoration: InputDecoration(
                          errorMaxLines: 4,
                          errorText: tooLong
                              ? 'This description is too long to open on the forum. Shorten it before continuing; your text has been kept.'
                              : null,
                          hintText: 'Describe your issue in detail here...',
                        ),
                      ),
                      if (tooLong) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Shorten your description to continue.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: colors.outlineVariant),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "We'll attach automatically",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const _Attachment('Your code so far'),
                              const _Attachment('Your device information'),
                              const _Attachment(
                                'The challenge and a link to it',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (footerHint != null) ...[
                      Text(
                        footerHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (_launchError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _launchError!,
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                    _PrimaryButton(
                      label: _opening ? 'Opening forum…' : 'Post to the forum',
                      onPressed: canSubmit ? _openForum : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Attachment extends StatelessWidget {
  const _Attachment(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Icon(
          Icons.check,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _Statement extends StatelessWidget {
  const _Statement({
    required this.semanticLabel,
    required this.value,
    required this.onChanged,
    required this.child,
  });

  final bool value;
  final String semanticLabel;
  final ValueChanged<bool> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        label: semanticLabel,
        checked: value,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(8),
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: value
                      ? Theme.of(context).colorScheme.onSurface
                      : Colors.transparent,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: value
                    ? Icon(
                        Icons.check,
                        size: 18,
                        color: Theme.of(context).colorScheme.surface,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 4),
      Expanded(
        child: Padding(padding: const EdgeInsets.only(top: 10), child: child),
      ),
    ],
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 50),
      textStyle: const TextStyle(
        fontFamily: 'Lato',
        fontSize: 17,
        fontWeight: FontWeight.w900,
      ),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

class _LinkedText extends StatefulWidget {
  const _LinkedText({
    required this.before,
    required this.link,
    this.after = '',
    required this.url,
  });
  final String before;
  final String link;
  final String after;
  final Uri url;

  @override
  State<_LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<_LinkedText> {
  late final _recognizer = TapGestureRecognizer()
    ..onTap = () => launchUrl(widget.url);

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: widget.before),
        TextSpan(
          text: widget.link,
          recognizer: _recognizer,
          style: TextStyle(
            color: FccDesignColors.of(context).accentText,
            decoration: TextDecoration.underline,
            decorationColor: FccDesignColors.of(context).accentText,
          ),
        ),
        TextSpan(text: widget.after),
      ],
    ),
    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 15),
  );
}
