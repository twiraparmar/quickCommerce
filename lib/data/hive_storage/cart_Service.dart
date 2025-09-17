import 'package:hive/hive.dart';
import '../models/product_model.dart';
import '../models/document_print_job.dart';

class CartService {
  static const String _cartBoxName = 'cart';
  static const String _documentsBoxName = 'document_cart';

  Box<Product>? _cartBox;
  Box<DocumentPrintJob>? _documentsBox;

  // For products
  Future<Box<Product>> get productBox async {
    _cartBox ??= await Hive.openBox<Product>(_cartBoxName);
    return _cartBox!;
  }

  // For document print jobs
  Future<Box<DocumentPrintJob>> get documentsBox async {
    _documentsBox ??= await Hive.openBox<DocumentPrintJob>(_documentsBoxName);
    return _documentsBox!;
  }

  // Add a product to cart
  Future<void> addProductToCart(Product product) async {
    final box = await productBox;
    await box.put(product.id, product);
  }

  // Add a document print job to cart
  Future<void> addDocumentToCart(DocumentPrintJob document) async {
    final box = await documentsBox;
    await box.put(document.id, document);
  }

  // Get all products from cart
  Future<List<Product>> getCartProducts() async {
    final box = await productBox;
    return box.values.toList();
  }

  // Get all document print jobs from cart
  Future<List<DocumentPrintJob>> getCartDocuments() async {
    final box = await documentsBox;
    return box.values.toList();
  }

  // Get a product by ID
  Future<Product?> getProductById(String productId) async {
    final box = await productBox;
    return box.get(productId);
  }

  // Get a document by ID
  Future<DocumentPrintJob?> getDocumentById(String documentId) async {
    final box = await documentsBox;
    return box.get(documentId);
  }

  // Remove a product from cart
  Future<void> removeProductFromCart(String productId) async {
    final box = await productBox;
    await box.delete(productId);
  }

  // Remove a document from cart
  Future<void> removeDocumentFromCart(String documentId) async {
    final box = await documentsBox;
    await box.delete(documentId);
  }

  // Update product quantity
  Future<void> updateProductQuantity(String productId, int newQuantity) async {
    final box = await productBox;
    final product = box.get(productId);
    if (product != null) {
      product.quantity = newQuantity;
      await box.put(productId, product);
    }
  }

  // Update document copies
  Future<void> updateDocumentCopies(String documentId, int newCopies) async {
    final box = await documentsBox;
    final document = box.get(documentId);
    if (document != null) {
      // Create a new document with updated copies
      final updatedDocument = DocumentPrintJob(
        id: document.id,
        fileName: document.fileName,
        copies: newCopies,
        isColored: document.isColored,
        isPortrait: document.isPortrait,
        totalPrice: document.isColored ? newCopies * 10 : newCopies * 3,
        filePath: document.filePath,
        addedAt: document.addedAt,
      );
      await box.put(documentId, updatedDocument);
    }
  }

  // Clear all products from cart
  Future<void> clearProductsCart() async {
    final box = await productBox;
    await box.clear();
  }

  // Clear all documents from cart
  Future<void> clearDocumentsCart() async {
    final box = await documentsBox;
    await box.clear();
  }

  // Get total product count
  Future<int> getProductCount() async {
    final box = await productBox;
    return box.length;
  }

  // Get total document count
  Future<int> getDocumentCount() async {
    final box = await documentsBox;
    return box.length;
  }

  // Get total cart item count (products + documents)
  Future<int> getTotalCartItemCount() async {
    final productCount = await getProductCount();
    final documentCount = await getDocumentCount();
    return productCount + documentCount;
  }
}
// import 'package:hive/hive.dart';
// import '../models/product_model.dart';
//
// class CartService {
//   static const String _cartBoxName = 'cart';
//   Box<Product>? _cartBox;
//
//   // Renamed from 'box' to avoid conflicts
//   Future<Box<Product>> get boxData async {
//     _cartBox ??= await Hive.openBox<Product>(_cartBoxName);
//     return _cartBox!;
//   }
//
//   Future<void> addToCart(Product product) async {
//     final box = await boxData;
//     await box.put(product.id, product);
//   }
//
//   Future<List<Product>> getCartItems() async {
//     final box = await boxData;
//     return box.values.toList();
//   }
//
//   Future<Product?> getProductById(String productId) async {
//     final box = await boxData;
//     return box.get(productId);
//   }
//
//   Future<void> removeFromCart(String productId) async {
//     final box = await boxData;
//     await box.delete(productId);
//   }
//
//   Future<void> updateQuantity(String productId, int newQuantity) async {
//     final box = await boxData;
//     final product = box.get(productId);
//     if (product != null) {
//       product.quantity = newQuantity;
//       await box.put(productId, product);
//     }
//   }
//
//   Future<void> clearCart() async {
//     final box = await boxData;
//     await box.clear();
//   }
//
//   Future<int> getCartItemCount() async {
//     final box = await boxData;
//     return box.length;
//   }
//
//   // Added back openCartBox for backward compatibility
//   Future<Box<Product>> openCartBox() async {
//     return await boxData;
//   }
// }