class AddressModel {
  final int id;
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String buildingNumber;
  final String floor;
  final String apartment;
  final String landmark;
  final String phoneNumber;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.buildingNumber,
    required this.floor,
    required this.apartment,
    required this.landmark,
    required this.phoneNumber,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'],
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'] ?? '',
      buildingNumber: json['buildingNumber'] ?? '',
      floor: json['floor'] ?? '',
      apartment: json['apartment'] ?? '',
      landmark: json['landmark'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      isDefault: json['isDefault'] ?? false,
    );
  }
}