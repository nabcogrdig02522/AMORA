from pathlib import Path

auth_path = Path("lib/screens/auth_screen.dart")
auth = auth_path.read_text()
supabase_import = "import 'package:supabase_flutter/supabase_flutter.dart';"
app_import = "import 'app_shell.dart';"
if app_import not in auth:
    if supabase_import not in auth:
        raise SystemExit("Supabase import not found; refusing auth patch.")
    auth = auth.replace(supabase_import, supabase_import + "\\n" + app_import, 1)

old_signup = r"""        await auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {
            'display_name': displayName.text.trim(),
            'date_of_birth': '${dob.year.toString().padLeft(4, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}',
            'gender': 'Prefer to discuss',
          },
        );
        message = 'Account created. Check your email if confirmation is enabled, then sign in.';
        creatingAccount = false;"""

new_signup = r"""        final response = await auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {
            'display_name': displayName.text.trim(),
            'date_of_birth': '${dob.year.toString().padLeft(4, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}',
            'gender': 'Prefer to discuss',
          },
        );
        if (response.session != null && mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => AppShell(initialIndex: 2)),
            (route) => false,
          );
          return;
        }
        message = 'Account created, but no sign-in session was returned. Check that email confirmation is disabled in Supabase.';
        creatingAccount = false;"""

if "response.session != null" not in auth:
    if old_signup not in auth:
        raise SystemExit("Expected sign-up handler not found; refusing to patch an unexpected source version.")
    auth = auth.replace(old_signup, new_signup, 1)
if "AppShell(initialIndex: 2)" not in auth:
    raise SystemExit("Direct sign-up navigation to profile setup was not applied.")
auth_path.write_text(auth)

shell_path = Path("lib/screens/app_shell.dart")
shell = shell_path.read_text()
old_widget = "  const AppShell({super.key});"
new_widget = "  const AppShell({super.key, this.initialIndex = 0});\n  final int initialIndex;"
if new_widget not in shell:
    if old_widget not in shell:
        raise SystemExit("AppShell constructor not found; refusing to patch unexpected source.")
    shell = shell.replace(old_widget, new_widget, 1)
if "int index = widget.initialIndex;" not in shell:
    if "int index = 0;" not in shell:
        raise SystemExit("AppShell selected-tab state not found.")
    shell = shell.replace("int index = 0;", "late int index;\n  @override\n  void initState() { super.initState(); index = widget.initialIndex; }", 1)
shell_path.write_text(shell)

if "response.session != null" not in auth or "AppShell(initialIndex: 2)" not in auth or "widget.initialIndex" not in shell:
    raise SystemExit("Sprint 10 registration/onboarding patch verification failed.")
print("Verified: successful sign-up enters AppShell directly on the Profile tab; existing sign-in opens the default Discover tab.")
