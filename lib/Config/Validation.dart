bool isValidEmail(String? email) {
  if (email == null || email.trim().isEmpty) return false;

  final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
  return emailRegex.hasMatch(email.trim());
}
