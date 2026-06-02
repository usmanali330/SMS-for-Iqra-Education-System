import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class LibraryBooksScreen extends StatefulWidget {
  const LibraryBooksScreen({super.key});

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
    _tabController = TabController(length: 2, vsync: this);
    _issueDate = DateTime.now();
    _dueDate = DateTime.now().add(const Duration(days: 30));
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

  void _addBook() {
    if (_bookFormKey.currentState!.validate()) {
      setState(() {
        _isLoadingBook = true;
      });

      Future.delayed(const Duration(seconds: 1), () {
        final book = LibraryBook(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          author: _authorController.text,
          isbn: _isbnController.text,
          quantity: int.parse(_quantityController.text),
          availableQuantity: int.parse(_quantityController.text),
        );

        if (!mounted) return;
        context.read<LibraryProvider>().addBook(book);

        setState(() {
          _isLoadingBook = false;
        });

        _titleController.clear();
        _authorController.clear();
        _isbnController.clear();
        _quantityController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book added successfully!')),
        );
      });
    }
  }

  void _issueBook() {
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

      Future.delayed(const Duration(seconds: 1), () {
        final issue = BookIssue(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          bookId: _selectedBook!,
          studentName: _studentController.text,
          issueDate: _issueDate!,
          dueDate: _dueDate!,
        );

        if (!mounted) return;
        context.read<LibraryProvider>().addIssue(issue);

        setState(() {
          _isLoadingIssue = false;
        });

        _studentController.clear();
        _selectedBook = null;
        _issueDate = DateTime.now();
        _dueDate = DateTime.now().add(const Duration(days: 30));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Book issued successfully!')),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Library',
            subtitle: 'Manage books and student issues',
          ),
          const SizedBox(height: AppSpacing.lg),
          TabBar(
            controller: _tabController,
            labelColor: AppTheme.primaryBlue,
            unselectedLabelColor: AppTheme.secondaryGray,
            indicatorColor: AppTheme.primaryBlue,
            tabs: const [
              Tab(text: 'Library Books'),
              Tab(text: 'Issue Book'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Library Books Tab
                SingleChildScrollView(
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
                                  if (!isMobile)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: CustomTextField(
                                            label: 'Title',
                                            hint: 'Enter book title',
                                            controller: _titleController,
                                            required: true,
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Title is required';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.lg),
                                        Expanded(
                                          child: CustomTextField(
                                            label: 'Author',
                                            hint: 'Enter author name',
                                            controller: _authorController,
                                            required: true,
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Author is required';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.lg),
                                        Expanded(
                                          child: CustomTextField(
                                            label: 'ISBN',
                                            hint: 'Enter ISBN',
                                            controller: _isbnController,
                                            required: true,
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'ISBN is required';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.lg),
                                        Expanded(
                                          child: CustomTextField(
                                            label: 'Quantity',
                                            hint: 'Enter quantity',
                                            controller: _quantityController,
                                            keyboardType: TextInputType.number,
                                            required: true,
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Quantity is required';
                                              }
                                              if (int.tryParse(value) == null) {
                                                return 'Enter a valid number';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    Column(
                                      children: [
                                        CustomTextField(
                                          label: 'Title',
                                          hint: 'Enter book title',
                                          controller: _titleController,
                                          required: true,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Title is required';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        CustomTextField(
                                          label: 'Author',
                                          hint: 'Enter author name',
                                          controller: _authorController,
                                          required: true,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Author is required';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        CustomTextField(
                                          label: 'ISBN',
                                          hint: 'Enter ISBN',
                                          controller: _isbnController,
                                          required: true,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'ISBN is required';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        CustomTextField(
                                          label: 'Quantity',
                                          hint: 'Enter quantity',
                                          controller: _quantityController,
                                          keyboardType: TextInputType.number,
                                          required: true,
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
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

                            return Container(
                              decoration: BoxDecoration(
                                color: AppTheme.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: Column(
                                children: [
                                  const DataTableHeader(
                                    columns: ['Title', 'Author', 'ISBN', 'Qty'],
                                  ),
                                  ...provider.books.asMap().entries.map((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final book = entry.value;
                                    return DataTableRow(
                                      values: [
                                        book.title,
                                        book.author,
                                        book.isbn,
                                        '${book.quantity}',
                                      ],
                                      isEven: index % 2 == 0,
                                    );
                                  }),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // Issue Book Tab
                SingleChildScrollView(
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
                                      return CustomDropdown<String>(
                                        label: 'Book',
                                        value: _selectedBook,
                                        items: provider.books
                                            .map((b) => b.id)
                                            .toList(),
                                        itemLabelBuilder: (id) {
                                          final book = provider.books
                                              .firstWhere(
                                                (b) => b.id == id,
                                                orElse: () => LibraryBook(
                                                  id: '',
                                                  title: '',
                                                  author: '',
                                                  isbn: '',
                                                  quantity: 0,
                                                  availableQuantity: 0,
                                                ),
                                              );
                                          return book.title;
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
                                    label: 'Student',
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
                                  if (!isMobile)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildDateField(
                                            'Issue Date',
                                            _issueDate,
                                            (date) => setState(
                                              () => _issueDate = date,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.lg),
                                        Expanded(
                                          child: _buildDateField(
                                            'Due Date',
                                            _dueDate,
                                            (date) =>
                                                setState(() => _dueDate = date),
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    Column(
                                      children: [
                                        _buildDateField(
                                          'Issue Date',
                                          _issueDate,
                                          (date) =>
                                              setState(() => _issueDate = date),
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        _buildDateField(
                                          'Due Date',
                                          _dueDate,
                                          (date) =>
                                              setState(() => _dueDate = date),
                                        ),
                                      ],
                                    ),
                                  const SizedBox(height: AppSpacing.xl),
                                  PrimaryButton(
                                    label: 'Issue',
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
                ),
              ],
            ),
          ),
        ],
      ),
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
        const SizedBox(height: 8),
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
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.secondaryGrayLight
                  : const Color(0xFF374151),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.mediumGray
                    : const Color(0xFF4B5563),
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
