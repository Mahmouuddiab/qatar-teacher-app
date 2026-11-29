class UpdateProfileParams {
  final String fullName;
  final String phoneNumber;

  const UpdateProfileParams({
    required this.fullName,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'phoneNumber': phoneNumber,
  };
}