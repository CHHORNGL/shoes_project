import 'package:flutter/material.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  double price = 200;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Filters"),
        actions: const [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text("RESET", style: TextStyle(color: Colors.blue)),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Gender", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: genderChip("Men", true),
            ),

            const SizedBox(height: 20),
            const Text("Price", style: TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              min: 0,
              max: 500,
              value: price,
              onChanged: (v) => setState(() => price = v),
            ),
            Text("\$0 - \$${price.toInt()}"),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Apply"),
              ),
            )
          ],
        ),
      ),
    );
  }

  List<Widget> genderChip(String text, bool selected) {
    return [
      ChoiceChip(
        label: Text(text),
        selected: selected,
        onSelected: (_) {},
      )
    ];
  }
}
