import 'package:flutter_riverpod/experimental/mutation.dart';

import '../repositories/auth_repository.dart';

/* in the exisitng login_legacy app the loginNotifier acted as 
intermediary calling the authRepository and dirctly chanign the 
state However , since the login logic that we're implementing is 
concerned with the action itself rather then data persistence we'll 
modify to call the AuthRepository's login function dirctly from the UI */
final loginMutation = Mutation<void>();

abstract class LoginActions {
  static Future<void> login(
    MutationTransaction tsx, {
    required email,
    required password,
  }) async {
    await tsx.get(authRepositoryProvider).login(email, password);
  }
}
