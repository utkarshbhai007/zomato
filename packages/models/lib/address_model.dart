class AddressModel {
  final String id;
  final String userId;
  final String label; // e.g. Home, Work, Other
  final double lat;
  final double lng;
  final String formattedAddress;
  final String? landmark;
  final String? houseNo;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.lat,
    required this.lng,
    required this.formattedAddress,
    this.landmark,
    this.houseNo,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'label': label,
      'lat': lat,
      'lng': lng,
      'formattedAddress': formattedAddress,
      'landmark': landmark,
      'houseNo': houseNo,
      'isDefault': isDefault,
    };
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      label: json['label'] as String? ?? 'Home',
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      formattedAddress: json['formattedAddress'] as String? ?? '',
      landmark: json['landmark'] as String?,
      houseNo: json['houseNo'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
