import 'dart:io';

import 'package:blinkit_clone/core/theme/app_colors.dart';
import 'package:blinkit_clone/data/hive_storage/cart_Service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../data/models/document_print_job.dart';
import '../cart/cart.dart';

class DocumentsPage extends StatefulWidget {
  final List<PlatformFile> uploadedFiles;

  const DocumentsPage({super.key, required this.uploadedFiles});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}
class _DocumentsPageState extends State<DocumentsPage> {
  int _copies = 1;
  bool _isColored = true;
  bool _isPortrait = true;
  int _currentPageIndex = 0;

  final CartService _cartService = CartService();

  @override
  Widget build(BuildContext context) {
    if (widget.uploadedFiles.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Uploaded Documents'),
        ),
        body: Center(
          child: Text('No documents uploaded yet'),
        ),
      );
    }

    final file = widget.uploadedFiles[_currentPageIndex];
    final totalPrice = _isColored ? _copies * 10 : _copies * 3;

    return Scaffold(
      appBar: AppBar(
        title: Text   ('Print Preview'),
      ),
      body: Column(
        children: [
          // PDF Preview Section
          Expanded(
            child: Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: file.name.toLowerCase().endsWith('.pdf')
                  ? SfPdfViewer.file(
                File(file.path!),
                onPageChanged: (PdfPageChangedDetails details) {
                  setState(() {
                    _currentPageIndex = details.newPageNumber - 1;
                  });
                },
              )
                  : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.description,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Preview not available for ${file.name.split('.').last.toUpperCase()} files',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Print Options Section
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
             // color: Colors.grey.shade50,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Number of copies
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Number of copies',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.remove),
                          onPressed: () {
                            if (_copies > 1) {
                              setState(() => _copies--);
                            }
                          },
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_copies',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () {
                            setState(() => _copies++);
                          },
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 16),

                // Choose print color
                Text(
                  'Choose print color',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildColorOption(
                        title: 'Coloured',
                        price: '₹10/page',
                        isSelected: _isColored,
                        onTap: () => setState(() => _isColored = true),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildColorOption(
                        title: 'B & W',
                        price: '₹3/page',
                        isSelected: !_isColored,
                        onTap: () => setState(() => _isColored = false),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16),

                // Choose print orientation
                Text(
                  'Choose print orientation',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildOrientationOption(
                        title: 'Portrait',
                        size: '8.3 x 11.7 in',
                        isSelected: _isPortrait,
                        onTap: () => setState(() => _isPortrait = true),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildOrientationOption(
                        title: 'Landscape',
                        size: '11.7 x 8.3 in',
                        isSelected: !_isPortrait,
                        onTap: () => setState(() => _isPortrait = false),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                // Total price
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                //    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total ${_copies} page${_copies > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '₹$totalPrice',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16),

                // Add to cart button
                ElevatedButton(
                  onPressed: () {
                    _addToCart(totalPrice);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Add to cart',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorOption({
    required String title,
    required String price,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ?  AppColors.primaryLight.withValues(alpha: 0.3) : Colors.white,
          border: Border.all(
            color: isSelected ?AppColors.primaryLight : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ?AppColors.primaryLight : Colors.black,
              ),
            ),
            SizedBox(height: 4),
            Text(
              price,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ?AppColors.primaryLight : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrientationOption({
    required String title,
    required String size,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight.withValues(alpha: 0.3) : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primaryLight : Colors.black,
              ),
            ),
            SizedBox(height: 4),
            Text(
              size,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ?AppColors.primaryLight: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart(int totalPrice) async {
    final file = widget.uploadedFiles[_currentPageIndex];

    // Create a unique ID for this document print job
    final String id = 'doc_${DateTime.now().millisecondsSinceEpoch}';

    final document = DocumentPrintJob(
      id: id,
      fileName: file.name,
      copies: _copies,
      isColored: _isColored,
      isPortrait: _isPortrait,
      totalPrice: totalPrice,
      filePath: file.path!,
      addedAt: DateTime.now(),
    );

    try {
      await _cartService.addDocumentToCart(document);
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => CartPage()));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added to cart - ₹$totalPrice'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add to cart: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// For non-PDF files, you might want a simple list view
class DocumentsListPage extends StatelessWidget {
  final List<PlatformFile> uploadedFiles;

  const DocumentsListPage({super.key, required this.uploadedFiles});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Uploaded Documents'),
      ),
      body: ListView.builder(
        itemCount: uploadedFiles.length,
        itemBuilder: (context, index) {
          final file = uploadedFiles[index];
          return ListTile(
            leading: Icon(Icons.description),
            title: Text(file.name),
            subtitle: Text('${(file.size / 1024).toStringAsFixed(1)} KB'),
            trailing: IconButton(
              icon: Icon(Icons.print),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DocumentsPage(
                      uploadedFiles: [file], // Pass single file for print preview
                    ),
                  ),
                );
              },
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DocumentsPage(
                    uploadedFiles: [file], // Pass single file for print preview
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}