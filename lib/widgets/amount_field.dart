import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../theme.dart';

/// A numeric input that keeps the raw text the user typed, while accepting
/// programmatic values (presets, currency switches) without fighting the cursor.
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.value,
    required this.onChanged,
    this.prefix,
    this.style,
    this.hint = '0',
    this.textAlign = TextAlign.left,
    this.autofocus = false,
    this.maxLines = 1,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final String? prefix;
  final TextStyle? style;
  final String hint;
  final TextAlign textAlign;
  final bool autofocus;
  final int maxLines;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _display(widget.value));
    _focus = FocusNode();
  }

  @override
  void didUpdateWidget(AmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.value - parseAmount(_controller.text)).abs() > 0.0001) {
      final text = _display(widget.value);
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  String _display(double value) {
    if (value <= 0) return '';
    return groupDigits(value, decimals: smartDecimals(value));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style =
        widget.style ??
        const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
          color: Palette.text,
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (widget.prefix != null && widget.prefix!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(
              widget.prefix!,
              style: style.copyWith(color: Palette.muted),
            ),
          ),
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            textAlign: widget.textAlign,
            maxLines: widget.maxLines,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            style: style,
            cursorColor: Palette.lime,
            cursorWidth: 1.6,
            cursorHeight: style.fontSize! * 1.05,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              LengthLimitingTextInputFormatter(15),
            ],
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: widget.hint,
              hintStyle: style.copyWith(color: Palette.faint),
            ),
            onChanged: (String raw) => widget.onChanged(parseAmount(raw)),
          ),
        ),
      ],
    );
  }
}

/// A single-line name field for the item being judged.
class NameField extends StatefulWidget {
  const NameField({
    super.key,
    required this.value,
    required this.onChanged,
    this.hint = 'What is it?',
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  State<NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<NameField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(NameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text && widget.value != oldWidget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      maxLength: 40,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: Palette.text,
      ),
      cursorColor: Palette.lime,
      cursorWidth: 1.6,
      decoration: InputDecoration(
        isDense: true,
        counterText: '',
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: widget.hint,
        hintStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Palette.faint,
        ),
      ),
    );
  }
}
