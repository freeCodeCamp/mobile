import 'dart:async';
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html_table/flutter_html_table.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/routing/news.dart';
import 'package:freecodecamp/widgets/html_handler/code_block.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as parser;
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

final Map<String, Style> defaultStyles = {
  'h1': Style(
    margin: Margins.only(left: 2, top: 32, right: 2),
    fontSize: FontSize.xxLarge,
  ),
  'h2': Style(
    margin: Margins.only(left: 2, top: 32, right: 2),
    fontSize: FontSize.xxLarge,
  ),
  'h3': Style(
    margin: Margins.only(left: 2, top: 32, right: 2),
    fontSize: FontSize.xLarge,
  ),
  'h4': Style(
    margin: Margins.only(left: 2, top: 32, right: 2),
    fontSize: FontSize.large,
  ),
  'h5': Style(
    margin: Margins.only(left: 2, top: 32, right: 2),
    fontSize: FontSize.large,
  ),
  'h6': Style(
    margin: Margins.only(left: 2, top: 32, right: 2),
    fontSize: FontSize.large,
  ),
  // highlighted-text is excluded so it inherits its parent's size.
  '*:not(h1):not(h2):not(h3):not(h4):not(h5):not(h6):not(.highlighted-text)':
      Style(fontSize: FontSize.xLarge),
  'body': Style(
    fontFamily: 'Lato',
    padding: HtmlPaddings.only(left: 4, right: 4),
  ),
  'strong': Style(fontWeight: FontWeight.bold),
  'a': Style(textDecoration: TextDecoration.underline),
  'p': Style(fontSize: FontSize(20), margin: Margins.only(top: 8, bottom: 8)),
  'ol': Style(padding: HtmlPaddings.only(inlineStart: 24)),
  'ul': Style(padding: HtmlPaddings.only(inlineStart: 24)),
  'li': Style(margin: Margins.only(top: 4), lineHeight: const LineHeight(1.5)),
  'li p': Style(margin: Margins.zero),
  'li ol': Style(margin: Margins.zero),
  'li ul': Style(margin: Margins.zero),
  'td': Style(padding: HtmlPaddings.all(12), fontSize: FontSize.medium),
  'th': Style(padding: HtmlPaddings.all(12)),
  'th strong': Style(fontSize: FontSize.medium),
  'figure': Style(margin: Margins.zero, textAlign: TextAlign.center),
  'figcaption': Style(fontSize: FontSize.medium),
  'code': Style(fontFamily: 'monospace', fontSize: FontSize.xLarge),
  'pre': Style(fontFamily: 'monospace'),
};

final _listTagWhitespace = RegExp(r'\s*(</?(?:ol|ul|li)(?:\s[^>]*)?>)\s*');

// flutter_html lays out a nested list wrongly when it follows inline text in
// the same li: the list can land beside the last line of text. Wrapping that
// text in its own block keeps the text and the nested list as separate blocks.
void _wrapLeadingItemText(dom.Document document) {
  for (final item in document.querySelectorAll('li')) {
    final listIndex = item.nodes.indexWhere(
      (node) =>
          node is dom.Element &&
          (node.localName == 'ul' || node.localName == 'ol'),
    );
    if (listIndex <= 0) continue;
    final leading = item.nodes.sublist(0, listIndex).toList();
    for (final node in leading) {
      node.remove();
    }
    final wrapper = dom.Element.tag('div');
    for (final node in leading) {
      wrapper.append(node);
    }
    item.insertBefore(wrapper, item.firstChild);
  }
}

class HTMLParser {
  const HTMLParser({Key? key, required this.context});

  final BuildContext context;

  List<Widget> parse(
    String html, {
    bool isSelectable = true,
    Map<String, Style> customStyles = const {},
    bool plainCodeBlocks = false,
    bool outlinedInlineCode = false,
    bool enableTapActions = true,
  }) {
    // Whitespace between list tags becomes inline text nodes that make list
    // items flow like words and break their spacing.
    final result = parser.parse(
      html.replaceAllMapped(_listTagWhitespace, (match) => match[1]!),
    );
    _wrapLeadingItemText(result);
    if (!enableTapActions) {
      // flutter_html gives anchors their own tap recognizer even when its
      // onLinkTap callback is null. In answer choices, the card owns the tap.
      for (final anchor in result.querySelectorAll('a[href]')) {
        anchor.attributes.remove('href');
      }
    }

    List<Widget> elements = [];

    for (int i = 0; i < result.body!.children.length; i++) {
      elements.add(
        _parseHTMLWidget(
          result.body!.children[i].outerHtml,
          isSelectable,
          customStyles,
          plainCodeBlocks,
          enableTapActions,
          outlinedInlineCode,
        ),
      );
    }

    return elements;
  }

  Widget _parseHTMLWidget(
    String child, [
    bool isSelectable = true,
    Map<String, Style> customStyles = const {},
    bool plainCodeBlocks = false,
    bool enableTapActions = true,
    bool outlinedInlineCode = false,
  ]) {
    final colors = Theme.of(context).colorScheme;
    final themeStyles = <String, Style>{
      '*:not(h1):not(h2):not(h3):not(h4):not(h5):not(h6)': Style(
        color: colors.onSurface,
      ),
      'body': Style(color: colors.onSurface),
      for (final heading in ['h1', 'h2', 'h3', 'h4', 'h5', 'h6'])
        heading: Style(color: colors.onSurface),
      'a': Style(
        color: FccDesignColors.of(context).accentText,
        textDecorationColor: FccDesignColors.of(context).accentText,
      ),
      'td': Style(
        backgroundColor: colors.surface,
        color: colors.onSurface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      'th': Style(
        backgroundColor: colors.surfaceContainer,
        color: colors.onSurface,
      ),
      'th strong': Style(color: colors.onSurface),
      'code': Style(
        backgroundColor: colors.surfaceContainer,
        color: colors.onSurface,
      ),
      // Backticks in en-US, es, and zh-CN challenges produce this class.
      'span.highlighted-text': Style(backgroundColor: colors.surfaceContainer),
    };
    InlineSpan inlineCode(
      ExtensionContext child, {
      bool copyable = true,
      bool monospace = true,
    }) {
      final parsed = parser.parseFragment(child.innerHtml).text ?? '';
      final fontFamily = monospace
          ? customStyles['code']?.fontFamily ?? 'monospace'
          : 'Lato';
      final fontSize = monospace
          ? customStyles['code']?.fontSize?.value ?? 16
          : child.style?.fontSize?.value ?? FontSize.xLarge.value;
      // A WidgetSpan is atomic and cannot wrap across lines, so long code
      // becomes a plain text span that flows with the sentence. Highlighted
      // sentences get a higher limit so they keep the pill look.
      if (parsed.length > (monospace ? 24 : 60)) {
        return TextSpan(
          text: ' $parsed ',
          style: TextStyle(
            fontFamily: fontFamily,
            color: colors.onSurface,
            backgroundColor: outlinedInlineCode
                ? colors.surface
                : colors.surfaceContainer,
            fontSize: fontSize,
            letterSpacing: 0,
          ),
        );
      }
      final borderRadius = BorderRadius.circular(outlinedInlineCode ? 4 : 6);
      final pill = Container(
        padding: EdgeInsets.symmetric(horizontal: outlinedInlineCode ? 4 : 3),
        decoration: BoxDecoration(
          color: outlinedInlineCode ? colors.surface : colors.surfaceContainer,
          border: outlinedInlineCode
              ? Border.all(color: colors.outlineVariant)
              : null,
          borderRadius: borderRadius,
        ),
        child: Text(
          parsed,
          style: TextStyle(
            fontFamily: fontFamily,
            color: colors.onSurface,
            fontSize: fontSize,
            letterSpacing: 0,
            height: 1.25,
          ),
        ),
      );
      if (!copyable) {
        return WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: pill,
        );
      }
      return WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: InkWell(
          onTap: !enableTapActions
              ? null
              : () {
                  Clipboard.setData(ClipboardData(text: parsed));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Copied to clipboard: $parsed',
                        style: const TextStyle(fontSize: 20),
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
          borderRadius: borderRadius,
          child: pill,
        ),
      );
    }

    InlineSpan inlineKbd(ExtensionContext child) {
      final parsed = parser.parseFragment(child.innerHtml).text ?? '';
      // Monospace glyphs look taller than Lato at the same point size.
      final fontSize =
          (child.style?.fontSize?.value ?? FontSize.xLarge.value) * 0.9;
      return WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            border: Border(
              top: BorderSide(color: colors.outline),
              left: BorderSide(color: colors.outline),
              right: BorderSide(color: colors.outline),
              bottom: BorderSide(color: colors.outline, width: 2),
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            parsed,
            style: TextStyle(
              fontFamily: 'monospace',
              color: colors.onSurface,
              fontSize: fontSize,
              letterSpacing: 0,
              height: 1.25,
            ),
          ),
        ),
      );
    }

    Html htmlWidget = Html(
      shrinkWrap: true,
      data: child,
      style: mergeMaps(
        mergeMaps(defaultStyles, themeStyles, value: (s0, s1) => s0.merge(s1)),
        customStyles,
        value: (s0, s1) {
          return s0.merge(s1);
        },
      ),
      onLinkTap: enableTapActions
          ? (url, attributes, element) {
              launchUrl(Uri.parse(url!.trim()));
            }
          : null,
      extensions: [
        TagWrapExtension(
          tagsToWrap: {'table'},
          builder: (child) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: child,
            );
          },
        ),
        const TableHtmlExtension(),
        TagExtension(
          tagsToExtend: {'pre'},
          builder: (child) {
            final pre = child.element!;
            final code = pre.querySelector('code') ?? pre;
            final languageClass = RegExp(r'^(?:language|lang)-(.+)$');
            final language = [
              ...code.classes,
              ...pre.classes,
            ].map(languageClass.firstMatch).nonNulls.firstOrNull?.group(1);

            return Padding(
              padding: EdgeInsets.only(
                top: customStyles['pre']?.margin?.top?.value ?? 0,
              ),
              child: FccCodeBlock(
                code: code.text.trimRight(),
                language: language ?? '',
                fontSize: customStyles['pre']?.fontSize?.value ?? 13,
                plain: plainCodeBlocks,
                selectable: isSelectable,
              ),
            );
          },
        ),
        TagExtension(
          tagsToExtend: {'iframe'},
          builder: (child) {
            var isVideo = RegExp('youtube', caseSensitive: false);
            var videoUrl = child.attributes['src'];
            if (isVideo.hasMatch(videoUrl ?? '')) {
              var videoId = videoUrl?.split('/').last.split('?').first;

              if (videoId == null || videoId.isEmpty) {
                return const SizedBox.shrink();
              }
              return IgnorePointer(
                ignoring: !enableTapActions,
                child: _YouTubeEmbed(key: ValueKey(videoId), videoId: videoId),
              );
            }

            return Container();
          },
        ),
        TagExtension.inline(tagsToExtend: {'code'}, builder: inlineCode),
        TagExtension.inline(tagsToExtend: {'kbd'}, builder: inlineKbd),
        if (outlinedInlineCode)
          MatcherExtension.inline(
            matcher: (child) =>
                child.elementName == 'span' &&
                child.classes.contains('highlighted-text'),
            builder: (child) =>
                inlineCode(child, copyable: false, monospace: false),
          ),
        TagExtension(
          tagsToExtend: {'img'},
          builder: (child) {
            var imgUrl = child.attributes['src'] ?? '';
            var isDataUrl = Uri.parse(imgUrl).scheme == 'data';
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: InkWell(
                onTap: !enableTapActions
                    ? null
                    : () => NewsImageRoute(
                        $extra: imgUrl,
                        alt: child.attributes['alt'],
                        caption: child.element?.parent?.localName == 'figure'
                            ? child.element?.parent
                                  ?.querySelector('figcaption')
                                  ?.text
                                  .trim()
                            : child.attributes['title'],
                      ).push(context),
                child: isDataUrl
                    ? Image.memory(base64Decode(imgUrl.split(',').last))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final declaredWidth = double.tryParse(
                            child.attributes['width'] ?? '',
                          );
                          final declaredHeight = double.tryParse(
                            child.attributes['height'] ?? '',
                          );
                          final hasDimensions =
                              declaredWidth != null &&
                              declaredWidth.isFinite &&
                              declaredWidth > 0 &&
                              declaredHeight != null &&
                              declaredHeight.isFinite &&
                              declaredHeight > 0;
                          final availableWidth = constraints.hasBoundedWidth
                              ? constraints.maxWidth
                              : MediaQuery.sizeOf(context).width;
                          final width =
                              hasDimensions && declaredWidth < availableWidth
                              ? declaredWidth
                              : availableWidth;
                          // Undimensioned HTML images still reserve loading space.
                          final ratio = hasDimensions
                              ? declaredWidth / declaredHeight
                              : 16 / 9;
                          return CachedNetworkImage(
                            imageUrl: imgUrl,
                            width: width,
                            height: width / ratio,
                            fit: BoxFit.contain,
                          );
                        },
                      ),
              ),
            );
          },
        ),
        TagExtension(
          tagsToExtend: {'blockquote'},
          builder: (node) {
            HTMLParser innerParser = HTMLParser(context: context);
            List<Widget> blockQuoteWidgets = innerParser.parse(
              node.innerHtml,
              isSelectable: isSelectable,
              customStyles: customStyles,
              plainCodeBlocks: plainCodeBlocks,
              outlinedInlineCode: outlinedInlineCode,
              enableTapActions: enableTapActions,
            );

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: colors.outline, width: 2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(children: [...blockQuoteWidgets]),
                ),
              ),
            );
          },
        ),
      ],
    );

    if (isSelectable) {
      return SelectionArea(child: htmlWidget);
    } else {
      return htmlWidget;
    }
  }
}

// Owns the platform player independently of HTML parsing and reader styling.
class _YouTubeEmbed extends StatefulWidget {
  const _YouTubeEmbed({super.key, required this.videoId});

  final String videoId;

  @override
  State<_YouTubeEmbed> createState() => _YouTubeEmbedState();
}

class _YouTubeEmbedState extends State<_YouTubeEmbed> {
  late YoutubePlayerController _controller;

  YoutubePlayerController _createController() =>
      YoutubePlayerController.fromVideoId(
        videoId: widget.videoId,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
          strictRelatedVideos: true,
          origin: 'https://www.youtube-nocookie.com',
        ),
      );

  @override
  void initState() {
    super.initState();
    _controller = _createController();
  }

  @override
  void didUpdateWidget(covariant _YouTubeEmbed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      unawaited(_controller.close());
      _controller = _createController();
    }
  }

  @override
  void dispose() {
    unawaited(_controller.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => YoutubePlayer(
    key: ValueKey(widget.videoId),
    enableFullScreenOnVerticalDrag: false,
    controller: _controller,
  );
}
