import 'package:flutter/material.dart';

// The class for one item in the catalog (from A1).
// In A3 I added a description so the detail screen has more to show.
class CatalogItem {
  final String name;
  final String category;
  final double price;
  final IconData icon;
  final String description;

  const CatalogItem({
    required this.name,
    required this.category,
    required this.price,
    required this.icon,
    required this.description,
  });
}

// The data for the shop (10 items, same as A1)
const List<CatalogItem> catalogItems = [
  CatalogItem(
    name: 'Laptop',
    category: 'Computers',
    price: 3500,
    icon: Icons.laptop,
    description: 'A light 14-inch laptop with 16 GB RAM and a 512 GB SSD. '
        'Good for study, coding and long days away from a charger.',
  ),
  CatalogItem(
    name: 'Smartphone',
    category: 'Phones',
    price: 2800,
    icon: Icons.smartphone,
    description: 'A 6.5-inch phone with a strong camera, 128 GB of storage '
        'and fast charging.',
  ),
  CatalogItem(
    name: 'Headphones',
    category: 'Audio',
    price: 350,
    icon: Icons.headphones,
    description: 'Wireless over-ear headphones with noise cancelling and up '
        'to 30 hours of battery.',
  ),
  CatalogItem(
    name: 'Keyboard',
    category: 'Accessories',
    price: 180,
    icon: Icons.keyboard,
    description: 'A mechanical keyboard with quiet switches and a white '
        'backlight.',
  ),
  CatalogItem(
    name: 'Mouse',
    category: 'Accessories',
    price: 90,
    icon: Icons.mouse,
    description: 'A small wireless mouse with silent clicks and a USB '
        'receiver.',
  ),
  CatalogItem(
    name: 'Monitor',
    category: 'Computers',
    price: 1200,
    icon: Icons.monitor,
    description: 'A 27-inch Full HD monitor with thin borders. Nice as a '
        'second screen.',
  ),
  CatalogItem(
    name: 'Smart Watch',
    category: 'Wearables',
    price: 950,
    icon: Icons.watch,
    description: 'Tracks steps, heart rate and sleep, and shows the '
        'notifications from your phone.',
  ),
  CatalogItem(
    name: 'Tablet',
    category: 'Computers',
    price: 1900,
    icon: Icons.tablet,
    description: 'A 10-inch tablet for reading, taking notes and watching '
        'videos.',
  ),
  CatalogItem(
    name: 'Camera',
    category: 'Photography',
    price: 2400,
    icon: Icons.camera_alt,
    description: 'A mirrorless camera with a 24 MP sensor and a kit lens.',
  ),
  CatalogItem(
    name: 'Printer',
    category: 'Office',
    price: 600,
    icon: Icons.print,
    description: 'A wireless printer that can print, scan and copy.',
  ),
];
