from pathlib import Path

p = Path("lib/screens/auth_screen.dart")
s = p.read_text()
import_line = "import 'package:supabase_flutter/supabase_flutter.dart';"
app_import = "import 'screens/app_shell.dart';"

if app_import not in s:
    if import_line not in s:
        raise SystemExit("Supabase import not found; refusing auth patch.")
    s = s.replace(import_line, import_line + "\n" + app_import, 1)

old = r"""        await auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {
            'display_name': displayName.text.trim(),
            'date_of_birth': '\${dob.year.toString().padLeft(4, '0')}-\${dob.month.toString().padLeft(2, '0')}-\${dob.day.toString().padLeft(2, '0')}',
            'gender': 'Prefer to discuss',
          },
        );
        message = 'Account created. Check your email if confirmation is enabled, then sign in.';
        creatingAccount = false;"""

new = r"""        final response = await auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {
            'display_name': '\${displayName.text.trim()}',
            'date_of_birth': '\${dob.year.toString().padLeft(4, '0')}-\${dob.month.toString().padLeft(2, '0')}-\${dob.day.toString().padLeft(2, '0')}',
            'gender': 'Prefer to discuss',
          },
        );
        if (response.session != null && mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const AppShell()),
            (route) => false,
          );
          return;
        }
        message = 'Account created, but no sign-in session was returned. Email confirmation may still be enabled in Supabase.';
        creatingAccount = false;"""

if old in s:
    s = s.replace(old, new, 1)
elif "response.session != null" not in s or "const AppShell()" not in s:
    raise SystemExit("Expected sign-up handler not found; refusing to patch an unexpected source version.")

p.write_text(s)
if "response.session != null" not in s or "const AppShell()" not in s:
    raise SystemExit("Direct-entry auth patch verification failed.")
print("Verified: sign-up routes directly to AppShell when Supabase returns a session.")
