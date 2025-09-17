class Category {
  final int id;
  final int? catBeforeId;
  final String title;
  final List<SubCategory> subCategories;

  Category({
    required this.id,
    required this.catBeforeId,
    required this.title,
    required this.subCategories,
  });
}

class SubCategory {
  final int id;
  final String name;
  final String imageUrl;

  SubCategory({
    required this.id,
    required this.name,
    required this.imageUrl,
  });
}

final List<Category> categories = [
  Category(
    id: 1,
    catBeforeId: null,
    title: "Grocery & Kitchen",
    subCategories: [
      SubCategory(id: 101, name: "Vegetables & Fruits", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 102, name: "Atta, Rice & Dal", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 103, name: "Oil, Ghee & Masala", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 104, name: "Dairy, Bread & Eggs", imageUrl: "assets/images/demo_image.jpg"),
    ],
  ),
  Category(
    id: 2,
    catBeforeId: 1,
    title: "Snacks & Drinks",
    subCategories: [
      SubCategory(id: 201, name: "Chips & Namkeen", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 202, name: "Sweets & Chocolates", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 203, name: "Drinks & Juices", imageUrl: "assets/images/demo_image.jpg"),
    ],
  ),
  Category(
    id: 3,
    catBeforeId: 2,
    title: "Cleaning & Household",
    subCategories: [
      SubCategory(id: 301, name: "Detergents & Cleaners", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 302, name: "Fresheners & Repellents", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 303, name: "Brooms & Mops", imageUrl: "assets/images/demo_image.jpg"),
    ],
  ),
  Category(
    id: 4,
    catBeforeId: 3,
    title: "Personal Care",
    subCategories: [
      SubCategory(id: 401, name: "Bath & Body", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 402, name: "Hair Care", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 403, name: "Oral Care", imageUrl: "assets/images/demo_image.jpg"),
    ],
  ),
  Category(
    id: 5,
    catBeforeId: 4,
    title: "Baby Care",
    subCategories: [
      SubCategory(id: 501, name: "Diapers & Wipes", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 502, name: "Baby Food", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 503, name: "Lotions & Creams", imageUrl: "assets/images/demo_image.jpg"),
    ],
  ),
  Category(
    id: 6,
    catBeforeId: 5,
    title: "Home & Kitchen Needs",
    subCategories: [
      SubCategory(id: 601, name: "Cookware & Bakeware", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 602, name: "Storage Containers", imageUrl: "assets/images/demo_image.jpg"),
      SubCategory(id: 603, name: "Serveware", imageUrl: "assets/images/demo_image.jpg"),
    ],
  ),
];

