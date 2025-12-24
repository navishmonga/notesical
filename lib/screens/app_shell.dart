import 'package:flutter/material.dart';
import 'package:sidebarx/sidebarx.dart';

class AppShell extends StatefulWidget {
  final Widget child;
  final Widget? fab;
  final String? appBarText;
  const AppShell({super.key, required this.child,this.fab, this.appBarText});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late SidebarXController controller;

  @override
  void initState() {
    super.initState();
    controller = SidebarXController(selectedIndex: 0, extended: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.appBarText ?? 'Notes'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      floatingActionButton: widget.fab,
      body: Row(
        children: [
          SidebarX(
            controller: controller,
            theme: SidebarXTheme(
              width: 52,
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade900,
              ),
              textStyle: const TextStyle(color: Colors.white),
              iconTheme: const IconThemeData(color: Colors.white70),
            ),
            extendedTheme: const SidebarXTheme(
              width: 130,
            ),
            footerDivider: const Divider(color: Colors.white24),

            items: [
              SidebarXItem(
                icon: Icons.home,
                label: 'Home',
                onTap: () => Navigator.pushReplacementNamed(context, "/"),
              ),
              SidebarXItem(
                icon: Icons.edit,
                label: 'Notes',
                onTap: () => Navigator.pushReplacementNamed(context, "/editor"),
              ),
            ],

            footerItems: [
              SidebarXItem(
                icon: Icons.settings,
                label: 'Settings',
                onTap: () {},
              ),
            ],
          ),

          Expanded(child: widget.child),
        ],
      ),
    );
  }
}
