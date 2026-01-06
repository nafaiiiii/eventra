import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Sidebar extends StatelessWidget {
  final String currentRoute;
  final Function toggleSidebar;

  const Sidebar({
    Key? key,
    required this.currentRoute,
    required this.toggleSidebar,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFF854F6C),
        child: Column(
          children: [
            DrawerHeader(
              child: Row(
                children: const [
                  Icon(Icons.event, size: 36, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Eventra',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            _sidebarItem(context, 'Dashboard', Icons.dashboard, '/admin/dashboard'),
            _sidebarItem(context, 'Booth Management', Icons.view_module, '/admin/booths'),
            _sidebarItem(context, 'Exhibition Management', Icons.business, '/admin/exhibitions'),
            _sidebarItem(context, 'Floor Plan', Icons.map, '/admin/floorplan'),
            _sidebarItem(context, 'User Management', Icons.person, '/admin/users'),
          ],
        ),
      ),
    );
  }

  Widget _sidebarItem(BuildContext context, String title, IconData icon, String route) {
    final isSelected = currentRoute == route;

    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: () {
        toggleSidebar();
        if (!isSelected) {
          GoRouter.of(context).go(route);
        }
      },
    );
  }
}
