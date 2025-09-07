import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:country_code_picker/country_code_picker.dart';
import '../providers/auth_provider.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _phoneController = TextEditingController();
  final _phoneOtpController = TextEditingController();
  final _emailController = TextEditingController();

  String _selectedCountryCode = "+1"; // default to USA
  bool _otpSent = false;
  String? _phoneUsed;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Account")),
      body: authState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
        data: (state) {
          final session = state.session;

          if (session == null) {
            // Not logged in
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ================= Phone OTP =================
                  const Text("Login with Phone OTP", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CountryCodePicker(
                        onChanged: (code) {
                          setState(() {
                            _selectedCountryCode = code.dialCode ?? "+1";
                          });
                        },
                        initialSelection: 'US',
                        favorite: const ['+1', 'US'],
                      ),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: "Phone number",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    child: const Text("Send SMS OTP"),
                    onPressed: () async {
                      final phone = "$_selectedCountryCode${_phoneController.text.trim()}";
                      if (phone.isEmpty) return;

                      try {
                        final client = ref.read(supabaseClientProvider);
                        await client.auth.signInWithOtp(
                          phone: phone,
                          shouldCreateUser: true,
                        );
                        setState(() {
                          _otpSent = true;
                          _phoneUsed = phone;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("OTP sent to $phone")),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error: $e")),
                        );
                      }
                    },
                  ),
                  if (_otpSent) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phoneOtpController,
                      decoration: const InputDecoration(
                        labelText: "Enter SMS OTP",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      child: const Text("Verify SMS OTP"),
                      onPressed: () async {
                        try {
                          final client = ref.read(supabaseClientProvider);
                          await client.auth.verifyOTP(
                            type: OtpType.sms,
                            phone: _phoneUsed!,
                            token: _phoneOtpController.text.trim(),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Phone login successful")),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error: $e")),
                          );
                        }
                      },
                    ),
                  ],

                  const Divider(height: 40),

                  // ================= Email (Magic Link) =================
                  const Text("Login with Email", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    child: const Text("Send Login Link"),
                    onPressed: () async {
                      try {
                        final client = ref.read(supabaseClientProvider);
                        await client.auth.signInWithOtp(
                          email: _emailController.text.trim(),
                          emailRedirectTo: 'quickbrew://login-callback',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Check your email for the login link")),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error: $e")),
                        );
                      }
                    },
                  ),

                  const Divider(height: 40),

                  // ================= Google =================
                  ElevatedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text("Login with Google"),
                    onPressed: () async {
                      try {
                        final client = ref.read(supabaseClientProvider);
                        await client.auth.signInWithOAuth(OAuthProvider.google);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error: $e")),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  // ================= Apple (iOS only) =================
                  ElevatedButton.icon(
                    icon: const Icon(Icons.apple),
                    label: const Text("Login with Apple"),
                    onPressed: () async {
                      try {
                        final client = ref.read(supabaseClientProvider);
                        await client.auth.signInWithOAuth(OAuthProvider.apple);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error: $e")),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          }

          // ✅ Logged in state
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Logged in as: ${session.user.email ?? session.user.phone ?? "Anonymous"}"),
                const SizedBox(height: 16),
                ElevatedButton(
                  child: const Text("Logout"),
                  onPressed: () async {
                    final client = ref.read(supabaseClientProvider);
                    await client.auth.signOut();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
