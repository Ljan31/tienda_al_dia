enum UserRole {
  owner,
  cashier;

  static UserRole? tryParse(String value) => values.asNameMap()[value];
}
