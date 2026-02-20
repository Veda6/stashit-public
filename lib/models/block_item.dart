// lib/models/block_item.dart

class BlockItem {
  final String id;
  final String name;
  final String? description;
  final String? quantity;
  final String? unit;
  final bool isCompleted;
  final Map<String, dynamic> properties;

  const BlockItem({
    required this.id,
    required this.name,
    this.description,
    this.quantity,
    this.unit,
    this.isCompleted = false,
    this.properties = const {},
  });

  factory BlockItem.fromJson(Map<String, dynamic> json) => BlockItem(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'],
        quantity: json['quantity'],
        unit: json['unit'],
        isCompleted: json['isCompleted'] ?? false,
        properties: Map<String, dynamic>.from(json['properties'] ?? {}),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'quantity': quantity,
        'unit': unit,
        'isCompleted': isCompleted,
        'properties': properties,
      };

  BlockItem copyWith({
    String? id,
    String? name,
    String? description,
    String? quantity,
    String? unit,
    bool? isCompleted,
    Map<String, dynamic>? properties,
  }) {
    return BlockItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isCompleted: isCompleted ?? this.isCompleted,
      properties: properties ?? this.properties,
    );
  }

  String get displayQuantity {
    if (quantity == null) return '';
    return unit != null ? '$quantity $unit' : quantity!;
  }

  /// Get a type-safe property value with default
  T getProperty<T>(String key, T defaultValue) {
    return properties[key] as T? ?? defaultValue;
  }
}
