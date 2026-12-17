import 'shoe.dart';

// Editorial groupings for the bundled catalog. An API category takes precedence.
const _collections = {
  'Nike Jordan': 'Basketball',
  'Nike Air Max': 'Lifestyle',
  'Nike Club Max': 'Lifestyle',
  'Nike Pegasus Premium': 'Running',
  'Nike ZoomX Invincible Run Flyknit': 'Running',
  'Nike Air Zoom G.T. Cut Academy': 'Basketball',
  'ReactX Rejuven8': 'Lifestyle',
  'Kobe 1 Protro': 'Basketball',
};
String collectionOf(Shoe shoe) =>
    shoe.category ?? _collections[shoe.name] ?? 'Footwear';
String productRoute(Shoe shoe) => '/product/${Uri.encodeComponent(shoe.name)}';
