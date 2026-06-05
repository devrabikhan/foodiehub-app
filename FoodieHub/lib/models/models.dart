// ── UserModel ──────────────────────────────────────────────
class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? profileImage;

  UserModel({required this.id, required this.name, required this.email,
    this.phone, this.address, this.profileImage});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'], name: j['name'], email: j['email'],
    phone: j['phone'], address: j['address'], profileImage: j['profile_image'],
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'email': email,
    'phone': phone, 'address': address, 'profile_image': profileImage,
  };

  UserModel copyWith({String? name, String? phone, String? address, String? profileImage}) =>
    UserModel(id: id, name: name ?? this.name, email: email,
      phone: phone ?? this.phone, address: address ?? this.address,
      profileImage: profileImage ?? this.profileImage);
}

// ── CategoryModel ──────────────────────────────────────────
class CategoryModel {
  final int id;
  final String name;
  final String? image;
  final String? description;

  CategoryModel({required this.id, required this.name, this.image, this.description});

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
    id: j['id'], name: j['name'], image: j['image'], description: j['description'],
  );
}

// ── FoodItemModel ──────────────────────────────────────────
class FoodItemModel {
  final int id;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final String? image;
  final bool isFeatured;
  final bool isAvailable;
  final double rating;
  final int totalReviews;
  final int prepTimeMins;
  final String? categoryName;

  FoodItemModel({
    required this.id, required this.categoryId, required this.name,
    this.description, required this.price, this.image,
    this.isFeatured = false, this.isAvailable = true,
    this.rating = 0.0, this.totalReviews = 0, this.prepTimeMins = 20,
    this.categoryName,
  });

  factory FoodItemModel.fromJson(Map<String, dynamic> j) => FoodItemModel(
    id: j['id'],
    categoryId: j['category_id'],
    name: j['name'],
    description: j['description'],
    price: double.parse(j['price'].toString()),
    image: j['image'],
    isFeatured: j['is_featured'] == 1 || j['is_featured'] == true,
    isAvailable: j['is_available'] == 1 || j['is_available'] == true,
    rating: double.parse((j['rating'] ?? 0).toString()),
    totalReviews: j['total_reviews'] ?? 0,
    prepTimeMins: j['prep_time_mins'] ?? 20,
    categoryName: j['category_name'],
  );
}

// ── CartItemModel ──────────────────────────────────────────
class CartItemModel {
  final int id;
  final int cartId;
  final int foodItemId;
  int quantity;
  final String? specialInstructions;
  final String name;
  final double price;
  final String? image;
  double lineTotal;

  CartItemModel({
    required this.id, required this.cartId, required this.foodItemId,
    required this.quantity, this.specialInstructions, required this.name,
    required this.price, this.image, required this.lineTotal,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> j) => CartItemModel(
    id: j['id'],
    cartId: j['cart_id'],
    foodItemId: j['food_item_id'],
    quantity: j['quantity'],
    specialInstructions: j['special_instructions'],
    name: j['name'],
    price: double.parse(j['price'].toString()),
    image: j['image'],
    lineTotal: double.parse(j['line_total'].toString()),
  );
}

// ── OrderModel ─────────────────────────────────────────────
class OrderModel {
  final int id;
  final double totalAmount;
  final double deliveryFee;
  final String status;
  final String deliveryAddress;
  final String paymentMethod;
  final String paymentStatus;
  final String? notes;
  final String createdAt;
  List<OrderItemModel> items;

  OrderModel({
    required this.id, required this.totalAmount, required this.deliveryFee,
    required this.status, required this.deliveryAddress,
    required this.paymentMethod, required this.paymentStatus,
    this.notes, required this.createdAt, this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
    id: j['id'],
    totalAmount: double.parse(j['total_amount'].toString()),
    deliveryFee: double.parse(j['delivery_fee'].toString()),
    status: j['status'],
    deliveryAddress: j['delivery_address'],
    paymentMethod: j['payment_method'],
    paymentStatus: j['payment_status'],
    notes: j['notes'],
    createdAt: j['created_at'],
    items: (j['items'] as List? ?? [])
        .map((i) => OrderItemModel.fromJson(i)).toList(),
  );
}

class OrderItemModel {
  final int id;
  final int foodItemId;
  final int quantity;
  final double unitPrice;
  final String name;
  final String? image;

  OrderItemModel({required this.id, required this.foodItemId, required this.quantity,
    required this.unitPrice, required this.name, this.image});

  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
    id: j['id'],
    foodItemId: j['food_item_id'],
    quantity: j['quantity'],
    unitPrice: double.parse(j['unit_price'].toString()),
    name: j['name'],
    image: j['image'],
  );
}
