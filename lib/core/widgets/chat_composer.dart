import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'icon_button.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Bara de scriere din Comunitate: „+” (atașează), câmpul „Scrie un mesaj grupului…” și
/// „Trimite”. Fundal `bg`, linie sus `line`, padding 10 / 16, la 8 px între elemente.
///
/// Câmpul e construit pe `EditableText` (fără Material): 44 de înălțime, crește până la
/// [maxLines] rânduri; meniul copiere / lipire e cel al sistemului pe iOS, al nostru în rest.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.fieldLabel,
    required this.attachLabel,
    required this.sendLabel,
    required this.onAttach,
    required this.onSend,
    this.focusNode,
    this.maxLength,
    this.maxLines = 4,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String placeholder;

  /// Eticheta accesibilă a câmpului („Mesaj”).
  final String fieldLabel;
  final String attachLabel;
  final String sendLabel;
  final VoidCallback? onAttach;

  /// `null`: „Trimite” e dezactivat (ex. mesaj gol).
  final VoidCallback? onSend;

  /// Câte caractere se pot scrie (în grafeme).
  final int? maxLength;
  final int maxLines;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final TextSelectionGestureDetectorBuilder _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(ChatComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textStyle = AppTypography.inter(size: 15, lineHeight: 20);
    final empty = widget.controller.text.isEmpty;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.background,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppIconButton(icon: AppIcons.plus, semanticLabel: widget.attachLabel, onPressed: widget.onAttach),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Semantics(
                label: widget.fieldLabel,
                textField: true,
                child: _gestures.buildGestureDetector(
                  behavior: HitTestBehavior.translucent,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppSizes.control),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: 11),
                    decoration: BoxDecoration(
                      color: p.surface,
                      border: Border.all(color: p.lineStrong),
                      borderRadius: AppRadii.circular(AppRadii.control),
                    ),
                    child: Stack(
                      children: [
                        if (empty)
                          Positioned.fill(
                            child: ExcludeSemantics(
                              child: Text(
                                widget.placeholder,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyle.withColor(p.text3),
                              ),
                            ),
                          ),
                        EditableText(
                          key: editableTextKey,
                          controller: widget.controller,
                          focusNode: _focus,
                          style: textStyle.withColor(p.text),
                          cursorColor: p.text,
                          backgroundCursorColor: p.text3,
                          selectionColor: AppColors.volt,
                          selectionControls: emptyTextSelectionControls,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          textCapitalization: TextCapitalization.sentences,
                          minLines: 1,
                          maxLines: widget.maxLines,
                          inputFormatters: [
                            if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength),
                          ],
                          rendererIgnoresPointer: true,
                          contextMenuBuilder: _contextMenu,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            AppIconButton(
              icon: AppIcons.arrowRight,
              semanticLabel: widget.sendLabel,
              variant: AppIconButtonVariant.filled,
              iconStrokeWidth: 2.2,
              onPressed: widget.onSend,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _contextMenu(BuildContext context, EditableTextState state) {
    if (SystemContextMenu.isSupportedByField(state)) {
      return SystemContextMenu.editableText(editableTextState: state);
    }
    return ChatContextMenu(anchors: state.contextMenuAnchors, items: state.contextMenuButtonItems);
  }
}

/// Meniul copiere / lipire peste câmp (Android): pastilă `ink`, texte 14/600 `onDark`.
class ChatContextMenu extends StatelessWidget {
  const ChatContextMenu({super.key, required this.anchors, required this.items});

  final TextSelectionToolbarAnchors anchors;
  final List<ContextMenuButtonItem> items;

  static String? _label(WidgetsLocalizations l, ContextMenuButtonItem item) =>
      item.label ??
      switch (item.type) {
        ContextMenuButtonType.cut => l.cutButtonLabel,
        ContextMenuButtonType.copy => l.copyButtonLabel,
        ContextMenuButtonType.paste => l.pasteButtonLabel,
        ContextMenuButtonType.selectAll => l.selectAllButtonLabel,
        ContextMenuButtonType.share => l.shareButtonLabel,
        ContextMenuButtonType.searchWeb => l.searchWebButtonLabel,
        ContextMenuButtonType.lookUp => l.lookUpButtonLabel,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l = WidgetsLocalizations.of(context);
    final buttons = [
      for (final item in items)
        if (_label(l, item) case final label?) (label, item.onPressed),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    const gap = 8.0;
    return CustomSingleChildLayout(
      delegate: TextSelectionToolbarLayoutDelegate(
        anchorAbove: anchors.primaryAnchor - const Offset(0, gap),
        anchorBelow: (anchors.secondaryAnchor ?? anchors.primaryAnchor) + const Offset(0, gap),
      ),
      child: Container(
        decoration: BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.circular(AppRadii.control)),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (label, onPressed) in buttons)
              Pressable(
                onTap: onPressed,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                  child: Center(
                    widthFactor: 1,
                    child: Text(label, style: AppTypography.label.withColor(AppColors.onDark)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
