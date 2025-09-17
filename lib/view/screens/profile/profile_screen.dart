import 'dart:math';

import 'package:blinkit_clone/view/screens/profile/profile_page_list/address_screen.dart';
import 'package:blinkit_clone/view/screens/profile/profile_page_list/gst_add_bottomsheet.dart';
import 'package:blinkit_clone/view/screens/profile/profile_page_list/theme_selection.dart';
import 'package:blinkit_clone/view/screens/wishlist/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/custom_dialog.dart';
import '../../../data/providers/theme_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  bool _isAppearanceExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _animation;
  Offset? _tapPosition;
  // Track which theme we're transitioning to
  ThemeMode? _transitionToTheme;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800), // Fix: milliseconds not microseconds
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startThemeAnimation(Offset position, ThemeMode newTheme) {
    setState(() {
      _tapPosition = position;
    });

    _animationController.forward(from: 0).then((_) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      themeProvider.setTheme(newTheme);
      Future.delayed(const Duration(milliseconds: 100), () {
        setState(() {
          _tapPosition = null;
          _transitionToTheme = null;
        });
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final colorScheme = theme.colorScheme;

print("_transitionToTheme :: ${_transitionToTheme}");
    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            centerTitle: true,
            leading: Navigator.of(context).canPop()
                ? IconButton(
              icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
              onPressed: () {
                Navigator.of(context).pop();
              },
            )
                : null,
            title: const Text(
              "Profile",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Your existing content here (keep all your existing content)
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.orange,
                      child: Icon(Icons.person, size: 32, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Ravi",
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.phone, size: 16, color: Colors.grey),
                            SizedBox(width: 4),
                            Text("+91-9726518596", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.cake, size: 16, color: Colors.grey),
                            SizedBox(width: 4),
                            Text("22 Sep 1995", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    _ProfileTopButton(icon: Icons.account_balance_wallet, label: "Blinkit Money"),
                    _ProfileTopButton(icon: Icons.support_agent, label: "Support"),
                    _ProfileTopButton(icon: Icons.payment, label: "Payments"),
                  ],
                ),
                const SizedBox(height: 20),

                /// App Update Available
                _ProfileTile(
                  icon: Icons.update,
                  title: "App Update Available",
                  trailing: Text("v17.21.9", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  onTap: () {
                    CustomDialog(
                      context: context,
                      message: "Feature Under Implementation",
                      buttons: [
                        CustomDialogButton(
                          text: "Cancel",
                          onPressed: () => Navigator.pop(context, false),
                        ),
                      ],
                    ).show();
                  },
                ),

                /// Appearance
                Column(
                  children: [
                    _ProfileTile(
                      icon: Icons.wb_sunny_outlined,
                      title: "Appearance",
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Theme.of(context).brightness == Brightness.light ? "Light" : "Dark",
                            style: TextStyle(color: theme.hintColor, fontSize: 14),
                          ),
                          Icon(
                              _isAppearanceExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              color: theme.hintColor
                          ),
                        ],
                      ),
                      onTap: () {
                        setState(() {
                          _isAppearanceExpanded = !_isAppearanceExpanded;
                        });
                      },
                    ),

                    // Expanded theme options
                    if (_isAppearanceExpanded)
                      ThemeOptionsSection(
                        onThemeSelected: () {
                          setState(() {
                            _isAppearanceExpanded = false;
                          });
                        },
                        onThemeTapped: (ThemeMode newTheme, Offset position) {
                          _transitionToTheme = newTheme;
                          _startThemeAnimation(position, newTheme);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionTitle("YOUR INFORMATION"),
                _ProfileTile(icon: Icons.receipt_long, title: "Your orders", onTap: (){
                  CustomDialog(
                    context: context,
                    message: "Feature Under Implementation",
                    buttons: [
                      CustomDialogButton(
                        text: "Cancel",
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ],
                  ).show();
                }),
                _ProfileTile(icon: Icons.favorite_border, title: "Your wishlist", onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder:(context) => WishlistPage()));
                }),
                _ProfileTile(icon: Icons.bookmark_border, title: "Bookmarked recipes", onTap: (){
                  CustomDialog(
                    context: context,
                    message: "Feature Under Implementation",
                    buttons: [
                      CustomDialogButton(
                        text: "Cancel",
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ],
                  ).show();
                }),
                _ProfileTile(icon: Icons.description_outlined, title: "Your prescriptions", onTap: (){
                  CustomDialog(
                    context: context,
                    message: "Feature Under Implementation",
                    buttons: [
                      CustomDialogButton(
                        text: "Cancel",
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ],
                  ).show();
                }),
                _ProfileTile(icon: Icons.location_on_outlined, title: "Address book", onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AddressListPage()));
                }),
                _ProfileTile(
                  icon: Icons.picture_as_pdf,
                  title: "GST details",
                  onTap: () {
                    _showGSTDetailsBottomSheet(context);
                  },
                ),
                _ProfileTile(icon: Icons.card_giftcard, title: "E-gift cards", onTap: (){
                  CustomDialog(
                    context: context,
                    message: "Feature Under Implementation",
                    buttons: [
                      CustomDialogButton(
                        text: "Cancel",
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ],
                  ).show();
                }),

                const SizedBox(height: 20),
                _SectionTitle("FEEDING INDIA"),

                _ProfileTile(icon: Icons.favorite, title: "Your impact", onTap: (){
                  CustomDialog(
                    context: context,
                    message: "Feature Under Implementation",
                    buttons: [
                      CustomDialogButton(
                        text: "Cancel",
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ],
                  ).show();
                }),
                _ProfileTile(icon: Icons.receipt, title: "Get Feeding India receipt", onTap: (){
                  CustomDialog(
                    context: context,
                    message: "Feature Under Implementation",
                    buttons: [
                      CustomDialogButton(
                        text: "Cancel",
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ],
                  ).show();
                }),
              ],
            ),
          ),
        ),

        // Theme transition overlay - This should be at the root level of the Stack
// Theme transition overlay - This should be at the root level of the Stack
        if (_tapPosition != null && _transitionToTheme != null)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                // Determine which theme to show in the animation
                final bool showLightTheme = _transitionToTheme == ThemeMode.light;

                return ClipPath(
                  clipper: CircleRevealClipper(
                    percentage: _animation.value,
                    center: _tapPosition!,
                  ),
                  child: Theme(
                    data: showLightTheme ? ThemeData.light() : ThemeData.dark(),
                    child: _buildThemePreview(context),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }


  void _showGSTDetailsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled:
          true, // This allows the sheet to take up more screen space
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return const GSTDetailsBottomSheet();
      },
    );
  }
}

Widget _buildThemePreview(BuildContext context) {
  return Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      centerTitle: true,
      leading: Navigator.of(context).canPop()
          ? IconButton(
        icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
        onPressed: () {},
      )
          : null,
      title: const Text(
        "Profile",
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    body: Container(color: Theme.of(context).scaffoldBackgroundColor),
  );
}


class CircleRevealClipper extends CustomClipper<Path> {
  final double percentage;
  final Offset center;

  CircleRevealClipper({required this.percentage, required this.center});

  @override
  Path getClip(Size size) {
    Path path = Path();
    // Calculate the maximum radius (diagonal of the screen)
    final double maxRadius = calculateMaxRadius(size, center);
    final double radius = maxRadius * percentage;

    path.addOval(Rect.fromCircle(center: center, radius: radius));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return true;
  }

  double calculateMaxRadius(Size size, Offset center) {
    final double w = center.dx > size.width / 2 ? center.dx : size.width - center.dx;
    final double h = center.dy > size.height / 2 ? center.dy : size.height - center.dy;
    return sqrt(w * w + h * h);
  }
}


class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Reusable Profile Tile
class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: theme.iconTheme.color),
      title: Text(title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: trailing ??
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}

/// Reusable Top Button Widget
class _ProfileTopButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProfileTopButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;

    return Expanded(
      child: Container(
        height: 80,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color:isDarkMode?Colors.black12 :Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: theme.iconTheme.color, size: 28),
            const SizedBox(height: 6),
            Text(label,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
