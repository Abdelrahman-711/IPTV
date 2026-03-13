import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';

/// A wrapper widget that provides TV remote / D-pad focus management.
/// Wraps any child widget with focus detection, visual focus indicator,
/// and keyboard/remote event handling.
class TvFocusWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback? onSelect;
  final VoidCallback? onFocus;
  final VoidCallback? onBlur;
  final bool autofocus;
  final FocusNode? focusNode;
  final double focusBorderWidth;
  final Color focusBorderColor;
  final BorderRadius? borderRadius;
  final double focusScale;

  const TvFocusWrapper({
    super.key,
    required this.child,
    this.onSelect,
    this.onFocus,
    this.onBlur,
    this.autofocus = false,
    this.focusNode,
    this.focusBorderWidth = 2.0,
    this.focusBorderColor = AppColors.primary,
    this.borderRadius,
    this.focusScale = 1.05,
  });

  @override
  State<TvFocusWrapper> createState() => _TvFocusWrapperState();
}

class _TvFocusWrapperState extends State<TvFocusWrapper>
    with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: widget.focusScale).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _handleFocusChange(bool hasFocus) {
    setState(() => _isFocused = hasFocus);
    if (hasFocus) {
      _scaleController.forward();
      widget.onFocus?.call();
    } else {
      _scaleController.reverse();
      widget.onBlur?.call();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.select ||
          event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.gameButtonA) {
        widget.onSelect?.call();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      onFocusChange: _handleFocusChange,
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        onTap: widget.onSelect,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
              border: _isFocused
                  ? Border.all(
                      color: widget.focusBorderColor,
                      width: widget.focusBorderWidth,
                    )
                  : null,
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: widget.focusBorderColor.withValues(alpha: 0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}


/// A widget that handles D-pad navigation within a scrollable list.
/// Ensures proper scroll-to-focus behavior for TV remotes.
class TvScrollController {
  final ScrollController scrollController;
  final double itemExtent;

  TvScrollController({
    ScrollController? scrollController,
    this.itemExtent = 200,
  }) : scrollController = scrollController ?? ScrollController();

  void scrollToIndex(int index) {
    final offset = index * itemExtent;
    scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void dispose() {
    scrollController.dispose();
  }
}

/// Detects whether the current device is a TV platform.
bool isTvDevice(BuildContext context) {
  final size = MediaQuery.of(context).size;
  final shortestSide = size.shortestSide;
  // TV screens typically have a shortest side > 600 and are landscape
  return shortestSide > 600 && size.width > size.height;
}
