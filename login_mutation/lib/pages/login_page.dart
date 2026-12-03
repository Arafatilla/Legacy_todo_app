import 'package:flutter/material.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mutations/login_mutation.dart';
import '../repositories/auth_repository.dart';
import 'home_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // to avoid the memory leaks we will override the dispose method to dispose both the email and the password controllers when the login page is disposed
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // we'll set the listen function's type to LoginState and the listen target to loginProvider
    ref.listen<MutationState<void>>(loginMutation, (previous, next) {
      if (next is MutationSuccess) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      } else if (next is MutationError) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar() // used the cascade operator
          ..showSnackBar(SnackBar(content: Text(next.error.toString())));
      }
    });
    // here we'll read teh state changes of the loginMutation not the loginProvider
    final loginstate = ref.watch(loginMutation);

    return Scaffold(
      appBar: AppBar(title: const Text("Login (Mutation Ver.)")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: "password"),
              obscureText: true,
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loginstate is MutationPending
                    ? null
                    : () {
                        loginMutation
                            .run(
                              ref,
                              (tsx) => LoginActions.login(
                                tsx,
                                email: _emailController.text,
                                password: _passwordController.text,
                              ),
                            )
                            .ignore();

                        /* loginMutation.run(
                          ref,
                          (tsx) async {
                            /* inside the callback of the run function we'll 
                          read the Authrepository using the get method of the Mutation Transaction tsx this allows us to safely access the repository instance and executre the login function */

                            await tsx
                                .get(authRepositoryProvider)
                                .login(
                                  _emailController.text,
                                  _passwordController.text,
                                );
                          },
                        ).ignore(); */
                        /*we chain .ignore() to prevent errors that 
                            occur during async operations from being exposed 
                            to debug console without seperate processing */
                      },
                child: loginstate is MutationPending
                    ? const CircularProgressIndicator()
                    : const Text("Login"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
