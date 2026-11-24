import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/shoe.dart';
import '../../state/shoe_provider.dart';
import '../details/details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Shoe> results = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    results = context.read<ShoeProvider>().shoes;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void search(String query) {
    final shoes = context.read<ShoeProvider>().shoes;
    setState(() {
      results = shoes
          .where(
            (shoe) => shoe.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final shoeProvider = context.watch<ShoeProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Search'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xffF4F4F4),
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _controller,
                onChanged: search,
                decoration: const InputDecoration(
                  icon: Icon(LucideIcons.search, size: 20, color: Colors.grey),
                  hintText: 'Search Your Shoes',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (shoeProvider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  shoeProvider.errorMessage!,
                  style: TextStyle(color: Colors.orange.shade800),
                ),
              ),
            const Text(
              'Shoes',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: shoeProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : results.isEmpty
                      ? const Center(
                          child: Text(
                            'No shoes found',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final shoe = results[index];

                            return ListTile(
                              leading: Image.asset(
                                shoe.image,
                                width: 50,
                              ),
                              title: Text(shoe.name),
                              subtitle: Text('\$${shoe.price}'),
                              trailing: const Icon(
                                LucideIcons.chevronRight,
                                size: 18,
                                color: Colors.grey,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailsScreen(shoe: shoe),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
