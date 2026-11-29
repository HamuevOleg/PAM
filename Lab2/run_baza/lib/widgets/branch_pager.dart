import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Keeps branch navigators alive while a single horizontal viewport moves them.
class BranchPager extends StatefulWidget {
  const BranchPager({super.key, required this.shell, required this.children});
  final StatefulNavigationShell shell;
  final List<Widget> children;

  @override
  State<BranchPager> createState() => _BranchPagerState();
}

class _BranchPagerState extends State<BranchPager> {
  late final PageController _controller = PageController(
    initialPage: widget.shell.currentIndex,
  );
  late int _visible = widget.shell.currentIndex;
  bool _moving = false;
  bool _programmatic = false;
  int _transition = 0;

  @override
  void didUpdateWidget(BranchPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shell.currentIndex == widget.shell.currentIndex) return;
    final target = widget.shell.currentIndex;
    if (!_moving && _visible == target) return;
    final transition = ++_transition;
    _programmatic = true;
    _moving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || transition != _transition || !_controller.hasClients) {
        return;
      }
      FocusManager.instance.primaryFocus?.unfocus();
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.jumpToPage(target);
      } else {
        await _controller.animateToPage(
          target,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOutCubic,
        );
      }
      if (!mounted || transition != _transition) return;
      setState(() {
        _visible = target;
        _programmatic = false;
        _moving = false;
      });
    });
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || _programmatic) return false;
    if (notification is ScrollStartNotification) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _moving = true);
    } else if (notification is ScrollEndNotification) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _programmatic) return;
        setState(() => _moving = false);
        if (widget.shell.currentIndex != _visible) {
          widget.shell.goBranch(_visible);
        }
      });
    }
    return false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const roots = {'/home', '/races', '/transfers', '/plan', '/profile'};
    final canSwipe = roots.contains(GoRouterState.of(context).uri.path);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: PageView(
        key: const Key('branch-pager'),
        controller: _controller,
        physics: canSwipe && !_programmatic
            ? const PageScrollPhysics(parent: ClampingScrollPhysics())
            : const NeverScrollableScrollPhysics(),
        onPageChanged: (index) => _visible = index,
        children: [
          for (var index = 0; index < widget.children.length; index++)
            Offstage(
              offstage: !_moving && index != _visible,
              child: TickerMode(
                enabled: _moving || index == _visible,
                child: ExcludeFocus(
                  excluding: index != widget.shell.currentIndex,
                  child: ExcludeSemantics(
                    excluding: index != widget.shell.currentIndex,
                    child: widget.children[index],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
