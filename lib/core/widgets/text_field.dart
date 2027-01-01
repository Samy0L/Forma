import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'chat_composer.dart';
import 'icons/app_icon.dart';
import 'pressable.dart';

/// Câmpul de formular din ContNou / Autentificare: etichetă 13/600 (cu o notă opțională 500 `text3`,
/// ex. „· opțional”), la 6 px câmpul de 48 (rază 12, contur `lineStrong`, fundal `surface`,
/// text 15, padding 14) și, dedesubt, o explicație 12 `text3` sau eroarea în [AppColors.danger].
///
/// Construit pe `EditableText` (fără Material), ca [ChatComposer]. Câmpul activ are conturul
/// în culoarea textului (designul nu arată starea activă).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.labelNote,
    this.labelAction,
    this.placeholder,
    this.hint,
    this.error,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.obscure = false,
    this.showPasswordLabel,
    this.hidePasswordLabel,
    this.leadingIcon,
    this.prefixText,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.labelVisible = true,
    this.compact = false,
    this.lines = 1,
    this.unit,
    this.prominent = false,
  }) : assert(!obscure || (showPasswordLabel != null && hidePasswordLabel != null));

  final String label;

  /// După etichetă, 500 `text3` („· opțional”).
  final String? labelNote;

  /// În dreapta etichetei (Autentificare: „Ai uitat parola?”).
  final Widget? labelAction;
  final TextEditingController controller;
  final String? placeholder;

  /// Explicația de sub câmp (12 `text3`); [error] o înlocuiește.
  final String? hint;
  final String? error;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;

  /// Parolă: caractere ascunse și butonul ochi („Arată parola” / „Ascunde parola”).
  final bool obscure;
  final String? showPasswordLabel;
  final String? hidePasswordLabel;

  /// Iconiță 18 în stânga, la 14 px (Localitate: lupa).
  final AppIconData? leadingIcon;

  /// Căsuța din stânga câmpului, la 8 px (Telefon: „+40”), fundal `surfaceSubtle`, 15/600.
  final String? prefixText;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// `false`: eticheta nu se vede (rămâne pentru cititorul de ecran), ca la căutarea din bara de sus a
  /// panoului de administrare.
  final bool labelVisible;

  /// Câmpul mic din bara de sus a panoului (Admin.dc.html): rază 10, fundal `surfaceSubtle`, text 14,
  /// 44 înălțime (designul are 40, dar zona de atingere nu coboară sub 44). Fără [leadingIcon].
  final bool compact;

  /// Peste 1: un text mai lung (anunțurile din panou), cu atâtea rânduri vizibile; câmpul crește
  /// cu încă 4 rânduri, apoi derulează. Enter trece pe rândul următor.
  final int lines;

  /// Câmpul unei măsuri (NutritieDate): 52 înălțime, cifra Archivo 24 și unitatea 14/500 în dreapta.
  final String? unit;

  /// Căutarea din AdaugaAliment: 52 înălțime, rază 14, contur de 2 în culoarea textului, text 16.
  final bool prominent;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final TextSelectionGestureDetectorBuilder _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  FocusNode? _ownFocus;
  bool _visible = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.removeListener(_changed);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  static final TextStyle _unitStyle = AppTypography.inter(size: 14, weight: 500);

  /// Cât ocupă unitatea, la mărimea de text aleasă pe telefon.
  double _unitWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: widget.unit, style: _unitStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textStyle = widget.compact
        ? AppTypography.inter(size: 14, lineHeight: 20)
        : widget.unit != null
        ? AppTypography.numberNutrition(24)
        : AppTypography.inter(size: widget.prominent ? 16 : 15, lineHeight: 20);
    final tall = widget.unit != null || widget.prominent;
    final error = widget.error;
    final below = error ?? widget.hint;
    final borderColor = error != null ? AppColors.danger : (_focus.hasFocus || widget.prominent ? p.text : p.lineStrong);
    final empty = widget.controller.text.isEmpty;
    final placeholder = widget.placeholder;
    final multiline = widget.lines > 1;
    final textAlignment = multiline ? AlignmentDirectional.topStart : AlignmentDirectional.centerStart;

    final field = Semantics(
      label: widget.unit == null ? widget.label : '${widget.label}, ${widget.unit}',
      textField: true,
      child: _gestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: Container(
          height: multiline ? null : (widget.compact ? AppSizes.minTouchTarget : (tall ? 52 : 48)),
          padding: EdgeInsetsDirectional.only(
            start: widget.leadingIcon != null ? 42 : AppSpacing.s14,
            end: widget.obscure
                ? 52
                : widget.unit != null
                ? _unitWidth(context) + AppSpacing.s14 + AppSpacing.s6
                : AppSpacing.s14,
            top: multiline ? AppSpacing.s14 : 0,
            bottom: multiline ? AppSpacing.s14 : 0,
          ),
          decoration: BoxDecoration(
            color: widget.compact ? p.surfaceSubtle : p.surface,
            border: Border.all(color: borderColor, width: widget.prominent ? 2 : 1),
            borderRadius: AppRadii.circular(
              widget.compact
                  ? AppRadii.innerLarge
                  : widget.prominent
                  ? AppRadii.button
                  : AppRadii.control,
            ),
          ),
          alignment: textAlignment,
          child: Stack(
            alignment: textAlignment,
            children: [
              if (empty && placeholder != null)
                Positioned.fill(
                  child: Align(
                    alignment: textAlignment,
                    child: ExcludeSemantics(
                      child: Text(
                        placeholder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle.withColor(AppColors.placeholder),
                      ),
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
                keyboardType: multiline
                    ? TextInputType.multiline
                    : (widget.obscure && _visible ? TextInputType.visiblePassword : widget.keyboardType),
                textInputAction: multiline ? TextInputAction.newline : widget.textInputAction,
                textCapitalization: widget.textCapitalization,
                autofillHints: widget.autofillHints,
                obscureText: widget.obscure && !_visible,
                autocorrect: !widget.obscure && widget.keyboardType != TextInputType.emailAddress,
                enableSuggestions: !widget.obscure,
                minLines: multiline ? widget.lines : null,
                maxLines: multiline ? widget.lines + 4 : 1,
                inputFormatters: [
                  if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength),
                  ...?widget.inputFormatters,
                ],
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                rendererIgnoresPointer: true,
                contextMenuBuilder: _contextMenu,
              ),
            ],
          ),
        ),
      ),
    );

    final withDecorations = Stack(
      children: [
        field,
        if (widget.leadingIcon case final icon?)
          PositionedDirectional(
            start: AppSpacing.s14,
            top: tall ? 17 : 15,
            child: ExcludeSemantics(child: AppIcon(icon, size: 18, color: p.text2)),
          ),
        if (widget.unit case final unit?)
          PositionedDirectional(
            end: AppSpacing.s14,
            top: 0,
            height: 52,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: Center(child: Text(unit, style: _unitStyle.withColor(p.text2))),
              ),
            ),
          ),
        if (widget.obscure)
          PositionedDirectional(
            end: 2,
            top: 2,
            child: Pressable(
              onTap: () => setState(() => _visible = !_visible),
              semanticLabel: _visible ? widget.hidePasswordLabel : widget.showPasswordLabel,
              excludeChildSemantics: true,
              child: SizedBox.square(
                dimension: AppSizes.minTouchTarget,
                child: Center(child: AppIcon(_visible ? AppIcons.eyeOff : AppIcons.eye, size: 20, color: p.text2)),
              ),
            ),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelVisible)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      text: widget.label,
                      children: [
                        if (widget.labelNote case final note?)
                          TextSpan(
                            text: ' $note',
                            style: AppTypography.inter(size: 13, weight: 500).withColor(p.text3),
                          ),
                      ],
                    ),
                    style: AppTypography.inter(size: 13, weight: 600).withColor(p.text),
                  ),
                ),
              ),
              ?widget.labelAction,
            ],
          ),
        // Cu [labelAction] rândul are deja 44 (zona de atingere), cu spațiu sub text.
        if (widget.labelVisible && widget.labelAction == null) const SizedBox(height: AppSpacing.s6),
        if (widget.prefixText case final prefix?)
          Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.surfaceSubtle,
                    border: Border.all(color: p.lineStrong),
                    borderRadius: AppRadii.circular(AppRadii.control),
                  ),
                  child: Text(prefix, style: AppTypography.inter(size: 15, weight: 600).withColor(p.text)),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(child: withDecorations),
            ],
          )
        else
          withDecorations,
        if (below != null) ...[
          const SizedBox(height: AppSpacing.s6),
          Semantics(
            liveRegion: error != null,
            child: Text(
              below,
              style: AppTypography.inter(
                size: 12,
                lineHeight: 16,
              ).withColor(error != null ? AppColors.danger : p.text3),
            ),
          ),
        ],
      ],
    );
  }

  static Widget _contextMenu(BuildContext context, EditableTextState state) {
    if (SystemContextMenu.isSupportedByField(state)) {
      return SystemContextMenu.editableText(editableTextState: state);
    }
    return ChatContextMenu(anchors: state.contextMenuAnchors, items: state.contextMenuButtonItems);
  }
}

/// Un câmp care arată ca [AppTextField] dar deschide o alegere (Localitate → căutarea în listă).
class AppFieldButton extends StatelessWidget {
  const AppFieldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.value,
    this.placeholder,
    this.hint,
    this.error,
    this.leadingIcon,
  });

  final String label;
  final String? value;
  final String? placeholder;
  final String? hint;
  final String? error;
  final AppIconData? leadingIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final below = error ?? hint;
    final value = this.value;
    final shown = value ?? placeholder ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Text(label, style: AppTypography.inter(size: 13, weight: 600).withColor(p.text))),
        const SizedBox(height: AppSpacing.s6),
        Pressable(
          onTap: onPressed,
          feedback: PressFeedback.none,
          semanticLabel: value == null ? '$label, ${placeholder ?? ''}' : '$label, $value',
          excludeChildSemantics: true,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
            decoration: BoxDecoration(
              color: p.surface,
              border: Border.all(color: error != null ? AppColors.danger : p.lineStrong),
              borderRadius: AppRadii.circular(AppRadii.control),
            ),
            child: Row(
              children: [
                if (leadingIcon case final icon?) ...[
                  AppIcon(icon, size: 18, color: p.text2),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    shown,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.inter(
                      size: 15,
                      lineHeight: 20,
                    ).withColor(value == null ? AppColors.placeholder : p.text),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (below != null) ...[
          const SizedBox(height: AppSpacing.s6),
          Semantics(
            liveRegion: error != null,
            child: Text(
              below,
              style: AppTypography.inter(
                size: 12,
                lineHeight: 16,
              ).withColor(error != null ? AppColors.danger : p.text3),
            ),
          ),
        ],
      ],
    );
  }
}
