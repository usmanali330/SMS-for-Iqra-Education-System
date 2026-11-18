import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../themes/app_tokens.dart';

class LibraryBooksScreen extends StatefulWidget {
  final bool fromAdministrator;

  const LibraryBooksScreen({
    super.key,
    this.fromAdministrator = false,
  });

  @override
  State<LibraryBooksScreen> createState() => _LibraryBooksScreenState();
}

class _LibraryBooksScreenState extends State<LibraryBooksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _bookFormKey = GlobalKey<FormState>();
  final _issueFormKey = GlobalKey<FormState>();

  // Book form controllers
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _isbnController = TextEditingController();
  final _quantityController = TextEditingController();

  // Issue form controllers
  final _studentController = TextEditingController();
  String? _selectedBook;
  DateTime? _issueDate;
  DateTime? _dueDate;

  bool _isLoadingBook = false;
  bool _isLoadingIssue = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _issueDate = DateTime.now();
    _dueDate = DateTime.now().add(const Duration(days: 30));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryProvider>().fetchBooks();
      context.read<LibraryProvider>().fetchActiveIssues();
      context.read<LibraryProvider>().fetchHistory();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _quantityController.dispose();
    _studentController.dispose();
    super.dispose();
  }

  void _addBook() async {
    if (_bookFormKey.currentState!.validate()) {
      setState(() {
        _isLoadingBook = true;
      });

      final book = LibraryBook(
        title: _titleController.text,
        author: _authorController.text,
        isbn: _isbnController.text,
        quantity: int.parse(_quantityController.text),
        availableQuantity: int.parse(_quantityController.text),
      );

      final success = await context.read<LibraryProvider>().addBook(book);

      if (mounted) {
        setState(() {
          _isLoadingBook = false;
        });

        if (success) {
          _titleController.clear();
          _authorController.clear();
          _isbnController.clear();
          _quantityController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Book added successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to add book')),
          );
        }
      }
    }
  }

  void _issueBook() async {
    if (_issueFormKey.currentState!.validate()) {
      if (_selectedBook == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please select a book')));
        return;
      }

      setState(() {
        _isLoadingIssue = true;
      });

      final issue = BookIssue(
        bookId: int.tryParse(_selectedBook!),
        studentName: _studentController.text,
        issueDate: _issueDate!,
        dueDate: _dueDate!,
        status: 'issued',
      );

      final success = await context.read<LibraryProvider>().issueBook(issue);

      if (mounted) {
        setState(() {
          _isLoadingIssue = false;
        });

        if (success) {
          _studentController.clear();
          _selectedBook = null;
          _issueDate = DateTime.now();
          _dueDate = DateTime.now().add(const Duration(days: 30));

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Book issued successfully!')),
          );
          _tabController.animateTo(2); // Switch to Issued Books tab
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to issue book')),
          );
        }
      }
    }
  }

  void _returnBook(String issueId) async {
    final provider = context.read<LibraryProvider>();
    final success = await provider.returnBook(issueId);
    if (mounted) {
      if (success) {
        provider.fetchHistory();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book returned successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to return book')),
        );
      }
    }
  }

  void _showEditBookDialog(LibraryBook book) {
    final titleController = TextEditingController(text: book.title);
    final authorController = TextEditingController(text: book.author);
    final isbnController = TextEditingController(text: book.isbn);
    final quantityController = TextEditingController(text: book.quantity.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Book'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: authorController,
                  decoration: const InputDecoration(labelText: 'Author'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: isbnController,
                  decoration: const InputDecoration(labelText: 'ISBN'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: quantityController,
                  decoration: const InputDecoration(labelText: 'Total Quantity'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final updatedBook = book.copyWith(
                  title: titleController.text,
                  author: authorController.text,
                  isbn: isbnController.text,
                  quantity: int.parse(quantityController.text),
                  // Note: In a real app, adjusting available quantity when total changes is tricky
                );
                final provider = context.read<LibraryProvider>();
                await provider.updateBook(updatedBook);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Library'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: ModuleHeader(
              title: 'Library',
              subtitle: 'Manage books and student issues',
              showBackButton: false,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryBlue,
              unselectedLabelColor: AppTheme.secondaryGray,
              indicatorColor: AppTheme.primaryBlue,
              tabs: const [
                Tab(text: 'Books'),
                Tab(text: 'Issue Book'),
                Tab(text: 'Issued Books'),
                Tab(text: 'History'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Library Books Tab
                _buildBooksTabContent(),
                // Issue Book Tab
                _buildIssueBookTabContent(),
                // Issued Books Tab
                _buildIssuedBooksTabContent(),
                // History Tab
                _buildHistoryTabContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBooksTabContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _bookFormKey,
                  child: Column(
                    children: [
                      AdaptiveFormGrid(
                        children: [
                          CustomTextField(
                            label: 'Title',
                            hint: 'Enter book title',
                            controller: _titleController,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Title is required';
                              }
                              return null;
                            },
                          ),
                          CustomTextField(
                            label: 'Author',
                            hint: 'Enter author name',
                            controller: _authorController,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Author is required';
                              }
                              return null;
                            },
                          ),
                          CustomTextField(
                            label: 'ISBN',
                            hint: 'Enter ISBN',
                            controller: _isbnController,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ISBN is required';
                              }
                              return null;
                            },
                          ),
                          CustomTextField(
                            label: 'Quantity',
                            hint: 'Enter quantity',
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Quantity is required';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Enter a valid number';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: 'Add Book',
                        onPressed: _addBook,
                        isLoading: _isLoadingBook,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Consumer<LibraryProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const LoadingWidget();
                }

                if (provider.books.isEmpty) {
                  return const EmptyState(
                    icon: Icons.library_books,
                    title: 'No Books',
                    message: 'Add a book to see it here',
                  );
                }

                return OverflowFix.scrollableTable(
                  context: context,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(AppTokens.radius12),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Column(
                      children: [
                        const DataTableHeader(
                          columns: [
                            'Title',
                            'Author',
                            'ISBN',
                            'Qty',
                            'Avail',
                          ],
                        ),
                        ...provider.books.asMap().entries.map((entry) {
                          final index = entry.key;
                          final book = entry.value;
                          return DataTableRow(
                            values: [
                              book.title,
                              book.author,
                              book.isbn,
                              '${book.quantity}',
                              '${book.availableQuantity}',
                            ],
                            isEven: index % 2 == 0,
                            onDelete: () => provider.deleteBook(book.id!),
                            onEdit: () => _showEditBookDialog(book),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIssueBookTabContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _issueFormKey,
                  child: Column(
                    children: [
                      Consumer<LibraryProvider>(
                        builder: (context, provider, _) {
                          final availableBooks = provider.books
                              .where((b) => b.availableQuantity > 0)
                              .toList();
                          return CustomDropdown<String>(
                            label: 'Book',
                            value: _selectedBook,
                            items: availableBooks.map((b) => b.id!).toList(),
                            itemLabelBuilder: (id) {
                              final book = availableBooks.firstWhere(
                                (b) => b.id == id,
                                orElse: () => LibraryBook(
                                  id: '',
                                  title: 'Not Found',
                                  author: '',
                                  isbn: '',
                                  quantity: 0,
                                  availableQuantity: 0,
                                ),
                              );
                              return '${book.title} (${book.availableQuantity} left)';
                            },
                            onChanged: (value) {
                              setState(() {
                                _selectedBook = value;
                              });
                            },
                            required: true,
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomTextField(
                        label: 'Student Name',
                        hint: 'Enter student name',
                        controller: _studentController,
                        required: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Student name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AdaptiveFormGrid(
                        children: [
                          _buildDateField(
                            'Issue Date',
                            _issueDate,
                            (date) => setState(() => _issueDate = date),
                          ),
                          _buildDateField(
                            'Due Date',
                            _dueDate,
                            (date) => setState(() => _dueDate = date),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: 'Issue Book',
                        onPressed: _issueBook,
                        isLoading: _isLoadingIssue,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIssuedBooksTabContent() {
    return Consumer<LibraryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const LoadingWidget();
        }

        if (provider.issues.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_turned_in_outlined,
            title: 'No Active Issues',
            message: 'Issued books will appear here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          itemCount: provider.issues.length,
          itemBuilder: (context, index) {
            final issue = provider.issues[index];
            final book = provider.books.firstWhere(
              (b) => b.id == issue.bookId.toString(),
              orElse: () => LibraryBook(
                title: 'Unknown Book',
                author: '',
                isbn: '',
                quantity: 0,
                availableQuantity: 0,
              ),
            );

            final bool isOverdue = issue.isOverdue;
            final double fine = issue.calculatedFine;

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ListTile(
                title: Text(book.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Student: ${issue.studentName}'),
                    Row(
                      children: [
                        Text(
                          'Due: ${DateFormat('dd/MM/yyyy').format(issue.dueDate)}',
                          style: TextStyle(
                            color: isOverdue ? AppTheme.errorRed : null,
                            fontWeight: isOverdue ? FontWeight.bold : null,
                          ),
                        ),
                        if (fine > 0) ...[
                          const SizedBox(width: AppTokens.space8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.errorRed.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Fine: \$${fine.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: AppTheme.errorRed,
                                fontSize: AppTokens.font12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                trailing: TextButton(
                  onPressed: () => _returnBook(issue.id!),
                  child: const Text('Return'),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHistoryTabContent() {
    return Consumer<LibraryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const LoadingWidget();
        }

        if (provider.history.isEmpty) {
          return const EmptyState(
            icon: Icons.history,
            title: 'No History',
            message: 'Returned books will appear here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          itemCount: provider.history.length,
          itemBuilder: (context, index) {
            final issue = provider.history[index];
            final book = provider.books.firstWhere(
              (b) => b.id == issue.bookId.toString(),
              orElse: () => LibraryBook(
                title: 'Unknown Book',
                author: '',
                isbn: '',
                quantity: 0,
                availableQuantity: 0,
              ),
            );

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ListTile(
                title: Text(book.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Student: ${issue.studentName}'),
                    Text(
                      'Returned on: ${issue.returnDate != null ? DateFormat('dd/MM/yyyy').format(issue.returnDate!) : 'N/A'}',
                    ),
                  ],
                ),
                trailing: issue.fine > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8, vertical: AppTokens.space4),
                        decoration: BoxDecoration(
                          color: AppTheme.errorRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Fine: \$${issue.fine.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppTheme.errorRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : const Text(
                        'No Fine',
                        style: TextStyle(color: AppTokens.success, fontWeight: FontWeight.bold),
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDateField(
    String label,
    DateTime? value,
    ValueChanged<DateTime> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: label,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              TextSpan(
                text: ' *',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: AppTheme.errorRed),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              onChanged(picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).inputDecorationTheme.fillColor ??
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: Theme.of(context).dividerColor,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    value != null
                        ? DateFormat('dd/MM/yyyy').format(value)
                        : 'dd/MM/yyyy',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
