import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/library_provider.dart';
import '../../models/models.dart';

class AddLibraryBookScreen extends StatefulWidget {
  final LibraryBook? book;
  const AddLibraryBookScreen({super.key, this.book});

  @override
  State<AddLibraryBookScreen> createState() => _AddLibraryBookScreenState();
}

class _AddLibraryBookScreenState extends State<AddLibraryBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _isbnController = TextEditingController();
  final _quantityController = TextEditingController();
  final _categoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author;
      _isbnController.text = widget.book!.isbn;
      _quantityController.text = widget.book!.quantity.toString();
      _categoryController.text = widget.book!.category ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _quantityController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _saveBook() async {
    if (_formKey.currentState!.validate()) {
      final quantity = int.tryParse(_quantityController.text) ?? 0;
      final book = LibraryBook(
        id: widget.book?.id,
        title: _titleController.text,
        author: _authorController.text,
        isbn: _isbnController.text,
        quantity: quantity,
        availableQuantity: widget.book == null ? quantity : (widget.book!.availableQuantity + (quantity - widget.book!.quantity)),
        category: _categoryController.text,
      );

      final provider = context.read<LibraryProvider>();
      bool success;
      if (widget.book == null) {
        success = await provider.addBook(book);
      } else {
        success = await provider.updateBook(book);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Book saved successfully')),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save book')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.book == null ? 'Add Library Book' : 'Edit Library Book',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModuleHeader(
                title: widget.book == null ? 'Add Library Book' : 'Edit Library Book',
                subtitle: 'Enter book details and quantity',
                showBackButton: false,
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Book Title',
                        controller: _titleController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter a title' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Author',
                        controller: _authorController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter an author' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'ISBN',
                        controller: _isbnController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter ISBN' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Category',
                        controller: _categoryController,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Quantity',
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter quantity' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: widget.book == null ? 'Add Book' : 'Update Book',
                onPressed: _saveBook,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
