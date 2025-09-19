class Product {
  final int? id;
  final String nome;
  final double preco;
  final String descricao;

  Product({
    this.id,
    required this.nome,
    required this.preco,
    required this.descricao,
  });

  // Convert Product object to Map for database operations
  Map<String, dynamic> toMap() {
    return {'id': id, 'nome': nome, 'preco': preco, 'descricao': descricao};
  }

  // Create Product object from Map (database result)
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toInt(),
      nome: map['nome'] ?? '',
      preco: map['preco']?.toDouble() ?? 0.0,
      descricao: map['descricao'] ?? '',
    );
  }

  // Create Product object from JSON (API response)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toInt(),
      nome: json['nome'] ?? '',
      preco: json['preco']?.toDouble() ?? 0.0,
      descricao: json['descricao'] ?? '',
    );
  }

  // Convert Product object to JSON for API requests
  Map<String, dynamic> toJson() {
    return {'id': id, 'nome': nome, 'preco': preco, 'descricao': descricao};
  }

  // Create a copy of the product with modified fields
  Product copyWith({int? id, String? nome, double? preco, String? descricao}) {
    return Product(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      preco: preco ?? this.preco,
      descricao: descricao ?? this.descricao,
    );
  }

  @override
  String toString() {
    return 'Product{id: $id, nome: $nome, preco: $preco, descricao: $descricao}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        other.id == id &&
        other.nome == nome &&
        other.preco == preco &&
        other.descricao == descricao;
  }

  @override
  int get hashCode {
    return id.hashCode ^ nome.hashCode ^ preco.hashCode ^ descricao.hashCode;
  }
}
