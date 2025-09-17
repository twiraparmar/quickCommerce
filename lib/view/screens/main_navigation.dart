import 'dart:async';
import 'package:flutter/material.dart';
import 'package:blinkit_clone/view/screens/print_Store/print_screen.dart';
import 'package:blinkit_clone/view/screens/profile/profile_screen.dart';
import 'package:provider/provider.dart';
import '../../core/utils/custom_dialog.dart';
import '../../data/providers/theme_provider.dart';
import 'category/category_screen.dart';
import 'home_page/home.dart';
import 'order_again/order_again_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showBottomNavBar = true;
  Timer? _hideTimer;
  final Map<int, ScrollController> _scrollControllers = {};
  double _lastScrollPosition = 0;

  final List<Widget> _pages = [
    HomePage(),
    OrderAgainPage(),
    CategoryScreen(),
    PrintScreenPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize scroll controller for the first page
    _scrollControllers[0] = ScrollController();
    _scrollControllers[0]!.addListener(_handleScroll);
  }

  @override
  void dispose() {
    // Dispose all scroll controllers
    _scrollControllers.forEach((index, controller) {
      controller.removeListener(_handleScroll);
      controller.dispose();
    });
    _hideTimer?.cancel();
    super.dispose();
  }

  void _handleScroll() {
    final currentController = _scrollControllers[_currentIndex];
    if (currentController == null || !currentController.hasClients) return;

    final currentPosition = currentController.position.pixels;
    const scrollThreshold = 30.0;

    _hideTimer?.cancel();
    if ((currentPosition - _lastScrollPosition) > scrollThreshold) {
      if (_showBottomNavBar) {
        setState(() => _showBottomNavBar = false);
      }
    } else if (currentPosition <= 0 || currentPosition < _lastScrollPosition) {
      if (!_showBottomNavBar) {
        setState(() => _showBottomNavBar = true);
      }
    }

    _lastScrollPosition = currentPosition;
    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (!_showBottomNavBar) {
        setState(() => _showBottomNavBar = true);
      }
    });
  }

  Widget _buildCurrentPage() {
    // Initialize scroll controller for this page if it doesn't exist
    if (!_scrollControllers.containsKey(_currentIndex)) {
      _scrollControllers[_currentIndex] = ScrollController();
      _scrollControllers[_currentIndex]!.addListener(_handleScroll);
    }
    final currentPage = _pages[_currentIndex];
    // For HomePage, pass the scroll controller
    if (currentPage is HomePage) {
      return HomePage(scrollController: _scrollControllers[_currentIndex]);
    }
    // For other pages, wrap with NotificationListener
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        if (scrollNotification is ScrollUpdateNotification) {
          _handleScroll();
        }
        return false;
      },
      child: currentPage,
    );
  }

  Future<bool> _onWillPop() async {
    final shouldPop = await CustomDialog(
      context: context,
      title: "Exit App",
      message: "Are you sure you want to exit?",
      icon: Icon(Icons.exit_to_app, color: Colors.red, size: 28),
      buttons: [
        CustomDialogButton(
          text: "Cancel",
          onPressed: () => Navigator.pop(context, false),
        ),
        CustomDialogButton(
          text: "Exit",
          onPressed: () => Navigator.pop(context, true),
          textColor: Colors.red,
          borderColor: Colors.red.withOpacity(0.5),
          isBold: true,
        ),
      ],
    ).show<bool>();
    return shouldPop ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return WillPopScope(
      onWillPop: _onWillPop,
      child: SafeArea(
        child: Scaffold(
          body: _buildCurrentPage(),
          bottomNavigationBar: _buildBottomNavigationBar(theme),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(ThemeData theme) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: _showBottomNavBar ? kBottomNavigationBarHeight : 0,
      child: Wrap(
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(
                  color: Colors.grey[850]!,
                  width: 0.8,
                ),
              ),
            ),
            child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  type: BottomNavigationBarType.fixed,
                  items: [
                    BottomNavigationBarItem(
                      icon: AnimatedHomeIcon(isActive: _currentIndex == 0),
                      label: "Home",
                    ),
                    BottomNavigationBarItem(
                      icon: AnimatedHistoryIcon(isActive: _currentIndex == 1),
                      label: "Order",
                    ),
                    BottomNavigationBarItem(
                      icon:
                          AnimatedCategoriesIcon(isActive: _currentIndex == 2),
                      label: "Categories",
                    ),
                    BottomNavigationBarItem(
                      icon: AnimatedPrintIcon(isActive: _currentIndex == 3),
                      label: "Print",
                    ),
                    BottomNavigationBarItem(
                      icon: AnimatedProfileIcon(isActive: _currentIndex == 4),
                      label: "Profile",
                    ),
                  ],
                )),
          ),
        ],
      ),
    );
  }
}

// Custom animated home icon
class AnimatedHomeIcon extends StatefulWidget {
  final bool isActive;

  const AnimatedHomeIcon({super.key, required this.isActive});

  @override
  State<AnimatedHomeIcon> createState() => _AnimatedHomeIconState();
}

class _AnimatedHomeIconState extends State<AnimatedHomeIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedHomeIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.forward().then((_) => _controller.reverse());
      }
    }
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: widget.isActive
          ? Image.asset(
              'assets/images/menu_icons/home (3).png',
              height: 20,
              width: 20,
            )
          : Image.asset(
              'assets/images/menu_icons/home (2).png',
              height: 20,
              width: 20,
            ),
      // child: Icon(
      //   widget.isActive ? Icons.home_rounded : Icons.home_outlined,
      //   color: widget.isActive ? Colors.deepOrange : Colors.grey.shade600,
      // ),
    );
  }
}

// Custom animated history icon
class AnimatedHistoryIcon extends StatefulWidget {
  final bool isActive;

  const AnimatedHistoryIcon({super.key, required this.isActive});

  @override
  State<AnimatedHistoryIcon> createState() => _AnimatedHistoryIconState();
}
class _AnimatedHistoryIconState extends State<AnimatedHistoryIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedHistoryIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _animation,
      // child: Icon(
      //   widget.isActive ? Icons.history_rounded : Icons.history_outlined,
      //   color: widget.isActive ? Colors.deepOrange : Colors.grey.shade600,
      // ),
      child: widget.isActive
          ? Image.asset(
              'assets/images/menu_icons/history (3).png',
              height: 20,
              width: 20,
            )
          : Image.asset(
              'assets/images/menu_icons/history (2).png',
              height: 20,
              width: 20,
            ),
    );
  }
}

// Custom animated categories icon
class AnimatedCategoriesIcon extends StatefulWidget {
  final bool isActive;

  const AnimatedCategoriesIcon({super.key, required this.isActive});

  @override
  State<AnimatedCategoriesIcon> createState() => _AnimatedCategoriesIconState();
}

class _AnimatedCategoriesIconState extends State<AnimatedCategoriesIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedCategoriesIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.repeat(reverse: false);
      } else {
        _controller.stop();
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
        scale: _animation.drive(Tween<double>(begin: 0.9, end: 1.1)),
        child: widget.isActive
            ? Image.asset(
                'assets/images/menu_icons/category (1).png',
                height: 20,
                width: 20,
              )
            : Image.asset(
                'assets/images/menu_icons/category.png',
                height: 20,
                width: 20,
              ));
  }
}

// Custom animated print icon
class AnimatedPrintIcon extends StatefulWidget {
  final bool isActive;

  const AnimatedPrintIcon({super.key, required this.isActive});

  @override
  State<AnimatedPrintIcon> createState() => _AnimatedPrintIconState();
}

class _AnimatedPrintIconState extends State<AnimatedPrintIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedPrintIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _animation.drive(Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      )),
      child: widget.isActive
          ? Image.asset(
              'assets/images/menu_icons/printer.png',
              height: 20,
              width: 20,
            )
          : Image.asset(
              'assets/images/menu_icons/printer (1).png',
              height: 20,
              width: 20,
            ),
    );
  }
}

// Custom animated profile icon
class AnimatedProfileIcon extends StatefulWidget {
  final bool isActive;

  const AnimatedProfileIcon({super.key, required this.isActive});

  @override
  State<AnimatedProfileIcon> createState() => _AnimatedProfileIconState();
}

class _AnimatedProfileIconState extends State<AnimatedProfileIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedProfileIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: widget.isActive
          ? Image.asset(
              'assets/images/menu_icons/profile-picture.png',
              height: 20,
              width: 20,
            )
          : Image.asset(
              'assets/images/menu_icons/profile-picture (1).png',
              height: 20,
              width: 20,
            ),
    );
  }
}


