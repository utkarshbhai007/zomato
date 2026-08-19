class AddOnOption {
  final String id;
  final String name;
  final int priceMinor; // In minor units (paise)

  const AddOnOption({
    required this.id,
    required this.name,
    required this.priceMinor,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'priceMinor': priceMinor,
    };
  }

  factory AddOnOption.fromJson(Map<String, dynamic> json) {
    return AddOnOption(
      id: json['id'] as String,
      name: json['name'] as String,
      priceMinor: json['priceMinor'] as int? ?? 0,
    );
  }
}

class AddOnGroup {
  final String id;
  final String title;
  final bool isRequired;
  final int minSelection;
  final int maxSelection;
  final List<AddOnOption> options;

  const AddOnGroup({
    required this.id,
    required this.title,
    this.isRequired = false,
    this.minSelection = 0,
    this.maxSelection = 1,
    required this.options,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isRequired': isRequired,
      'minSelection': minSelection,
      'maxSelection': maxSelection,
      'options': options.map((e) => e.toJson()).toList(),
    };
  }

  factory AddOnGroup.fromJson(Map<String, dynamic> json) {
    return AddOnGroup(
      id: json['id'] as String,
      title: json['title'] as String,
      isRequired: json['isRequired'] as bool? ?? false,
      minSelection: json['minSelection'] as int? ?? 0,
      maxSelection: json['maxSelection'] as int? ?? 1,
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => AddOnOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
