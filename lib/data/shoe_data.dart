import '../models/shoe.dart';

final List<Shoe> shoes = [
  Shoe(
    name: "Nike Jordan",
    image: "assets/images/shoe1.webp",
    price: 199.99,
    sizes: [38, 39, 40, 41],
  ),
  Shoe(
    name: "Nike Air Max",
    image: "assets/images/shoe2.png",
    price: 168.75,
    sizes: [40, 41, 42, 43],
  ),
  Shoe(
    name: "Nike Club Max",
    image: "assets/images/shoe3.webp",
    price: 99.99,
    sizes: [39, 40, 41],
  ),
  Shoe(
    name: "Nike Pegasus Premium",
    image: "assets/images/shoe4.png",
    price: 219.99,
    sizes: [40, 41, 42],
  ),
  Shoe(
    name: "Nike ZoomX Invincible Run Flyknit",
    image: "assets/images/shoe5.webp",
    price: 180.99,
    sizes: [41, 42, 43],
  ),
  Shoe(
    name: "Nike Air Zoom G.T. Cut Academy",
    image: "assets/images/shoe6.webp",
    price: 119.99,
    sizes: [39, 40, 41, 42],
  ),
  Shoe(
    name: "ReactX Rejuven8",
    image: "assets/images/shoe7.webp",
    price: 100.99,
    sizes: [38, 39, 40],
  ),
  Shoe(
    name: "Kobe 1 Protro",
    image: "assets/images/shoe8.webp",
    price: 279.99,
    sizes: [41, 42, 43],
  ),
];

void addShoe(Shoe shoe) {
  shoes.insert(0, shoe);
}

List<Shoe> getSeedShoes() {
  return shoes
      .map(
        (shoe) => Shoe(
          name: shoe.name,
          image: shoe.image,
          price: shoe.price,
          sizes: List<int>.from(shoe.sizes),
          category: shoe.category,
        ),
      )
      .toList();
}
