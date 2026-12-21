import 'package:material_ui/material_ui.dart';

class ListingAmenityOption {
  final String title;
  final String description;
  final IconData icon;

  const ListingAmenityOption({
    required this.title,
    required this.description,
    required this.icon,
  });
}

class ListingViewingWindow {
  final String title;
  final String hours;

  const ListingViewingWindow({required this.title, required this.hours});
}

class ListingStepTwoData {
  static const amenities = [
    ListingAmenityOption(
      title: 'High-grade POP Ceiling with Ambient LED Cove',
      description: 'Architectural layered ceiling, perimeter wall lighting and dimmable ambient cove.',
      icon: Icons.lightbulb_outline,
    ),
    ListingAmenityOption(
      title: 'Automated Motorized Security Gate + Intercom',
      description:
          'Remote sensors, two-way audio gate station and keypad override.',
      icon: Icons.meeting_room_outlined,
    ),
    ListingAmenityOption(
      title: 'Fitted Italian Cabinetry & Quartz Pantry',
      description:
          'Soft-close joinery, high-capacity dry pantry and quartz worktops.',
      icon: Icons.kitchen_outlined,
    ),
    ListingAmenityOption(
      title: 'Full Architectural POP Wall Moulding & Niches',
      description: 'Bespoke wall accents and integrated gallery lighting.',
      icon: Icons.photo_library_outlined,
    ),
    ListingAmenityOption(
      title: 'Water Treatment Plant / Reverse Osmosis',
      description: 'Multi-stage borehole purification & sediment filtration.',
      icon: Icons.water_drop_outlined,
    ),
    ListingAmenityOption(
      title: 'Inverter / Solar Backup Pre-wiring Conduit',
      description:
          'Dedicated battery trunking and ATS panel for seamless switchover.',
      icon: Icons.solar_power_outlined,
    ),
    ListingAmenityOption(
      title: 'Dedicated Transformer (500kVA)',
      description: 'Independent feeder line minimizing local grid outages.',
      icon: Icons.bolt,
    ),
  ];

  static const paymentTerms = ['Annually', 'Bi-annually', 'Monthly'];
  static const viewingDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const viewingWindows = [
    ListingViewingWindow(title: 'Morning Slot', hours: '10:00am - 1:00pm'),
    ListingViewingWindow(title: 'Afternoon Slot', hours: '2:00pm - 5:00pm'),
  ];
}
