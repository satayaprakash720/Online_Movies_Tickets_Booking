package util;

/**
 * Small command-line helper to generate a PBKDF2 hash for a password.
 *
 * Usage (from the project root, after compiling):
 *   java -cp build/classes util.PasswordTool "YourNewPassword"
 *
 * Copy the printed value into the users/admins table, e.g.:
 *   UPDATE admins SET password_hash = 'pbkdf2$sha256$...' WHERE email = 'admin@cinema.com';
 */
public final class PasswordTool {

    private PasswordTool() {
    }

    public static void main(String[] args) {
        if (args.length != 1 || args[0].isEmpty()) {
            System.err.println("Usage: java util.PasswordTool <password>");
            System.exit(1);
        }
        System.out.println(PasswordUtil.hash(args[0]));
    }
}
