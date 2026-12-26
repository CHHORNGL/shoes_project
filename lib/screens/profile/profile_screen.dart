import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../widgets/store_shell.dart';
import '../../widgets/store_style.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final form = GlobalKey<FormState>();
  late final email = TextEditingController(
    text: context.read<AppStore>().userEmail ?? '',
  );
  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return StoreShell(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 44),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const PageIntro('On this device', 'YOUR PROFILE.'),
                    const SizedBox(height: 20),
                    Text(
                      store.isLoggedIn
                          ? 'Your email is saved on this device.'
                          : 'Save your email on this device.',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                      validator: (v) =>
                          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                              .hasMatch(v?.trim() ?? '')
                          ? null
                          : 'Enter a valid email address',
                    ),
                    const SizedBox(height: 16),
                    StoreAction('Save profile', () async {
                      if (!form.currentState!.validate()) return;
                      await store.saveLocalProfile(email.text.trim());
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile saved on this device'),
                        ),
                      );
                    }),
                    if (store.isLoggedIn)
                      TextButton(
                        onPressed: () async {
                          await store.logout();
                          if (mounted) email.clear();
                        },
                        child: const Text('Clear profile email'),
                      ),
                    const Divider(height: 32),
                    for (final e in {
                      'Saved pairs': '/saved',
                      'Order history': '/orders',
                      'Notifications': '/notifications',
                    }.entries)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(switch (e.value) {
                          '/saved' => Icons.favorite_border,
                          '/orders' => Icons.receipt_long_outlined,
                          _ => Icons.notifications_none,
                        }, color: olive),
                        title: Text(e.key),
                        trailing: const Icon(Icons.north_east, size: 17),
                        onTap: () => visit(context, e.value),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
