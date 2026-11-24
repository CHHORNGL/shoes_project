import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/shoe.dart';
import '../../state/app_store.dart';

class DetailsScreen extends StatefulWidget {
  final Shoe shoe;

  const DetailsScreen({super.key, required this.shoe});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late int selectedSize;

  @override
  void initState() {
    super.initState();
    selectedSize = widget.shoe.sizes.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Men's Shoes"),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                widget.shoe.image,
                height: 220,
                cacheHeight: 440,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "BEST SELLER",
              style: TextStyle(
                color: Colors.blue,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.shoe.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "\$${widget.shoe.price}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Modern and stylish shoes designed for comfort and flexibility.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            const Text(
              "Select Size",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 45,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.shoe.sizes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final size = widget.shoe.sizes[index];
                  final isSelected = size == selectedSize;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedSize = size;
                      });
                    },
                    child: Container(
                      width: 45,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blue
                            : const Color(0xffF4F4F4),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        size.toString(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  context.read<AppStore>().addToCart(
                        widget.shoe,
                        selectedSize,
                      );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Added size $selectedSize to cart"),
                    ),
                  );

                  Navigator.pop(context);
                },
                child: const Text(
                  "Add To Cart",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
