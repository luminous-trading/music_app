import 'package:flutter/material.dart';

/// テキストが長い場合に自動スクロールするウィジェット
class ScrollingText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final int maxLines;
  final TextAlign textAlign;
  final Duration scrollDuration;
  final Duration pauseDuration;

  const ScrollingText({
    super.key,
    required this.text,
    this.style,
    this.maxLines = 1,
    this.textAlign = TextAlign.left,
    this.scrollDuration = const Duration(seconds: 8),
    this.pauseDuration = const Duration(seconds: 2),
  });

  @override
  State<ScrollingText> createState() => _ScrollingTextState();
}

class _ScrollingTextState extends State<ScrollingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _needsScrolling = false;
  final GlobalKey _textKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.scrollDuration,
    );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkIfScrollingNeeded();
    });
  }

  @override
  void didUpdateWidget(ScrollingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller.reset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkIfScrollingNeeded();
      });
    }
  }

  void _checkIfScrollingNeeded() {
    final RenderBox? renderBox =
        _textKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final textPainter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: widget.maxLines,
      textDirection: TextDirection.ltr,
    )..layout();

    final needsScrolling = textPainter.width > renderBox.size.width;

    if (mounted) {
      setState(() {
        _needsScrolling = needsScrolling;
      });

      if (_needsScrolling) {
        _startScrolling();
      }
    }
  }

  void _startScrolling() async {
    await Future.delayed(widget.pauseDuration);
    if (mounted && _needsScrolling) {
      _controller.repeat(reverse: false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_needsScrolling) {
      return Text(
        widget.text,
        key: _textKey,
        style: widget.style,
        maxLines: widget.maxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: widget.textAlign,
      );
    }

    return ClipRect(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final textPainter = TextPainter(
                text: TextSpan(text: widget.text, style: widget.style),
                maxLines: widget.maxLines,
                textDirection: TextDirection.ltr,
              )..layout();

              final offset = (textPainter.width - constraints.maxWidth + 50) *
                  _animation.value;

              return Transform.translate(
                offset: Offset(-offset, 0),
                child: Text(
                  '${widget.text}    ${widget.text}',
                  key: _textKey,
                  style: widget.style,
                  maxLines: widget.maxLines,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                  textAlign: widget.textAlign,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
