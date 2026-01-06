class UserSession {
  static bool isExhibitorLoggedIn = false;
  static bool isOrganizerLoggedIn = false;
  static bool isAdminLoggedIn = false;

  static bool hasRegistered = false;

  // Basic user info
  static String? userId;
  static String? userEmail;
  static String? userRole;

  // Additional user info
  static String? userName;
  static String? userCompany;

  static void _reset() {
    isExhibitorLoggedIn = false;
    isOrganizerLoggedIn = false;
    isAdminLoggedIn = false;
    userId = null;
    userEmail = null;
    userRole = null;
    userName = null;
    userCompany = null;
  }

  static void loginAsExhibitor({String? id, String? email}) {
    _reset();
    isExhibitorLoggedIn = true;
    userRole = 'exhibitor';
    userId = id;
    userEmail = email;
  }

  static void loginAsOrganizer({String? id, String? email}) {
    _reset();
    isOrganizerLoggedIn = true;
    userRole = 'organizer';
    userId = id;
    userEmail = email;
  }

  static void loginAsAdmin({String? id, String? email}) {
    _reset();
    isAdminLoggedIn = true;
    userRole = 'admin';
    userId = id;
    userEmail = email;
  }

  static void markRegistered() {
    hasRegistered = true;
  }

  static void logout() {
    _reset();
    hasRegistered = false;
  }

  /// Login from Firebase User + admin whitelist
  static void loginWithFirebaseUser(dynamic user) {
    _reset();
    userId = user.uid;
    userEmail = user.email;

    const adminEmails = [
      'admin123@gmail.com',
    ];

    if (adminEmails.contains(user.email)) {
      loginAsAdmin(id: user.uid, email: user.email);
    } else {
      // Exhibitor / Organizer handled via Firestore
    }
  }
}
