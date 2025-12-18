class Role {
  static const String adminRole = "event_admin";
  static const String vendorRole = "event_vendor";
  static const String superAdminRole = "superadmin";

  static parseRole(String role) {
    if (role == adminRole) {
      return "Administrador";
    } else if (role == superAdminRole) {
      return "Super Administrador";
    } else if (role == vendorRole) {
      return "Vendedor";
    } else {
      return "Error decifrando rol";
    }
  }
}
