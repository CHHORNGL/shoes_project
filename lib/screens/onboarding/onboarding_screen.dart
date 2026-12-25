import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../widgets/store_motion.dart';
import '../../widgets/store_style.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.step});
  final int step;
  static const pages = [
    (
      'assets/images/shoes1.webp',
      'FIND YOUR PAIR.',
      'Explore running, basketball and lifestyle footwear.',
    ),
    (
      'assets/images/shoes2.png',
      'YOUR ROTATION.',
      'Save the pairs you like and revisit them anytime.',
    ),
    (
      'assets/images/shoes3.png',
      'PICK YOUR SIZE.',
      'Choose an available size and add your pair to the bag.',
    ),
  ];

  Future<void> finish(BuildContext context) async {
    await context.read<AppStore>().finishWelcome();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (image, title, body) = pages[step];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(child: FittedBox(child: Brand())),
                      TextButton(
                        onPressed: () => finish(context),
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AspectRatio(
                    aspectRatio: 1.65,
                    child: ColoredBox(color: stone, child: ProductPhoto(image)),
                  ),
                  const SizedBox(height: 24),
                  StoreEntrance(
                    child: PageIntro('Welcome  /  ${step + 1} of 3', title),
                  ),
                  const SizedBox(height: 12),
                  Text(body, style: const TextStyle(fontSize: 17, height: 1.4)),
                  const SizedBox(height: 24),
                  StoreAction(step == 2 ? 'Get Started' : 'Next', () {
                    if (step == 2) {
                      finish(context);
                    } else {
                      Navigator.pushNamed(context, '/welcome/${step + 2}');
                    }
                  }, icon: Icons.arrow_forward),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
