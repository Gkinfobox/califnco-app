import 'package:cloud_firestore/cloud_firestore.dart';
import 'constants.dart';

// (slug, name, category, retail price, wholesale price, stock)
const _items = <(String, String, String, int, int, int)>[
  // Purifiers
  ('ro-uv-7l', 'RO + UV Water Purifier 7L', 'Purifiers', 12499, 9799, 40),
  ('ro-uv-tds-8l', 'RO + UV + TDS Controller Purifier 8L', 'Purifiers', 13999, 10999, 35),
  ('ro-uf-9l', 'RO + UF Water Purifier 9L', 'Purifiers', 14999, 11799, 30),
  ('ro-mineral-10l', 'RO Purifier with Mineral Cartridge 10L', 'Purifiers', 16499, 12999, 25),
  ('uv-uf-6l', 'UV + UF Water Purifier 6L', 'Purifiers', 7999, 6199, 50),
  ('uv-gravity-12l', 'Gravity Based UV Water Purifier 12L', 'Purifiers', 3999, 3099, 60),
  ('ro-wall-15l', 'Wall Mount RO Purifier 15L', 'Purifiers', 17999, 14199, 20),
  ('ro-undersink-12l', 'Under Sink RO System 12L', 'Purifiers', 19999, 15799, 15),
  ('ro-copper-9l', 'RO + Copper Water Purifier 9L', 'Purifiers', 18499, 14599, 20),
  ('ro-alkaline-8l', 'Alkaline RO Water Purifier 8L', 'Purifiers', 20999, 16599, 18),
  ('commercial-ro-25lph', 'Commercial RO Plant 25 LPH', 'Purifiers', 32999, 27499, 8),
  ('commercial-ro-50lph', 'Commercial RO Plant 50 LPH', 'Purifiers', 54999, 46999, 5),
  // Dispensers
  ('hot-cold-floor', 'Hot & Cold Water Dispenser (Floor Standing)', 'Dispensers', 11999, 9399, 25),
  ('hot-normal-floor', 'Hot & Normal Water Dispenser', 'Dispensers', 8999, 6999, 25),
  ('top-load', 'Top Loading Bottle Dispenser', 'Dispensers', 6499, 4999, 30),
  ('bottom-load', 'Bottom Loading Water Dispenser', 'Dispensers', 13999, 10999, 20),
  ('table-top', 'Table Top Hot & Cold Dispenser', 'Dispensers', 7499, 5799, 30),
  ('ro-hot-cold-combo', 'RO Purifier with Hot & Cold Dispenser', 'Dispensers', 24999, 19799, 12),
  ('cooler-ss-40l', 'Stainless Steel Water Cooler 40L', 'Dispensers', 28999, 23499, 10),
  ('bottle-pump', 'Manual Bottle Pump Dispenser', 'Dispensers', 399, 299, 200),
  // Pumps
  ('booster-pump-75', 'RO Booster Pump 75 GPD', 'Pumps', 1899, 1449, 80),
  ('booster-pump-100', 'RO Booster Pump 100 GPD', 'Pumps', 2199, 1699, 70),
  ('dc-diaphragm-24v', '24V DC Diaphragm Pump', 'Pumps', 1299, 999, 60),
  ('pressure-pump-half-hp', '0.5 HP Pressure Booster Pump', 'Pumps', 5499, 4299, 25),
  ('self-priming-1hp', '1 HP Self Priming Pump', 'Pumps', 6999, 5499, 20),
  ('submersible-half-hp', '0.5 HP Submersible Pump', 'Pumps', 4999, 3899, 25),
  ('dosing-pump', 'Chemical Dosing Pump', 'Pumps', 3499, 2699, 15),
  ('centrifugal-1hp', '1 HP Centrifugal Monoblock Pump', 'Pumps', 7499, 5899, 15),
  // Filters
  ('sediment-10', 'Sediment Filter Cartridge 10 inch', 'Filters', 249, 179, 150),
  ('carbon-block-10', 'Carbon Block Filter 10 inch', 'Filters', 399, 299, 120),
  ('gac-10', 'GAC Carbon Filter 10 inch', 'Filters', 349, 259, 120),
  ('pp-spun-5', 'PP Spun Filter 5 Micron', 'Filters', 199, 139, 200),
  ('ro-membrane-75', 'RO Membrane 75 GPD', 'Filters', 1299, 949, 60),
  ('ro-membrane-100', 'RO Membrane 100 GPD', 'Filters', 1599, 1199, 50),
  ('uf-membrane', 'UF Membrane Cartridge', 'Filters', 899, 659, 50),
  ('mineral-cartridge', 'Mineral Cartridge', 'Filters', 449, 329, 90),
  ('alkaline-cartridge', 'Alkaline Cartridge', 'Filters', 549, 399, 80),
  ('post-carbon-inline', 'Inline Post Carbon Filter', 'Filters', 149, 99, 200),
  ('big-blue-20', 'Whole House Filter 20 inch', 'Filters', 4999, 3899, 15),
  ('iron-removal', 'Iron Removal Filter', 'Filters', 3499, 2699, 15),
  // Spares
  ('uv-lamp-11w', 'UV Lamp 11W', 'Spares', 349, 249, 100),
  ('uv-lamp-16w', 'UV Lamp 16W', 'Spares', 449, 329, 100),
  ('uv-choke', 'UV Choke / Ballast', 'Spares', 299, 219, 100),
  ('smps-24v', '24V SMPS Power Adapter', 'Spares', 449, 329, 100),
  ('solenoid-valve', 'Solenoid Valve 24V (Inlet)', 'Spares', 349, 259, 100),
  ('tds-meter', 'Digital TDS Meter', 'Spares', 299, 219, 120),
  ('pressure-switch', 'High Pressure Switch', 'Spares', 249, 179, 100),
  ('float-valve', 'Float Valve for Tank', 'Spares', 199, 139, 100),
  ('ro-tank-12l', 'RO Storage Tank 12L', 'Spares', 899, 679, 40),
  ('purifier-tap', 'Purifier Tap / Faucet', 'Spares', 149, 99, 200),
  ('flow-restrictor', 'Flow Restrictor 300 ml', 'Spares', 99, 69, 200),
  ('membrane-housing', 'RO Membrane Housing', 'Spares', 399, 289, 60),
  ('ro-tubing-10m', 'RO Tubing 1/4 inch (10 m)', 'Spares', 299, 219, 80),
  ('fitting-pack', 'Quick-Connect Fitting Pack', 'Spares', 249, 179, 100),
];

String _desc(String name, String cat) => switch (cat) {
  'Purifiers' => '$name for safe, great-tasting drinking water. 1-year warranty.',
  'Dispensers' => '$name. Durable build, easy to clean, 1-year warranty.',
  'Pumps' => '$name. Reliable performance for purifier and plumbing use.',
  'Filters' => '$name. Replace every 6 to 12 months for best water quality.',
  _ => '$name. Genuine-quality spare, easy to install.',
};

Future<void> seedProducts() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();
  for (final (slug, name, cat, price, wholesale, stock) in _items) {
    batch.set(db.collection('products').doc(slug), {
      'name': name,
      'category': cat,
      'description': _desc(name, cat),
      'imageUrl': productImageUrl(slug),
      'price': price,
      'wholesalePrice': wholesale,
      'stock': stock,
      'active': true,
    });
  }
  await batch.commit(); // using the slug as document ID means re-running it just overwrites
}