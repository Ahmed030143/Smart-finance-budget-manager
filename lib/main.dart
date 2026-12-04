import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SmartFinanceApp());
}

// ============================================================================
// DATA MODELS & HELPERS
// ============================================================================

enum TransactionType { expense, income }

class CategoryInfo {
  final String name;
  final IconData icon;
  final Color color;
  final TransactionType type;

  const CategoryInfo({
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });
}

class TransactionModel {
  final String id;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;
  final String note;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.note,
  });
}

class BillReminder {
  final String id;
  String title;
  double amount;
  DateTime dueDate;
  String category;
  bool isRecurring;
  bool isPaid;

  BillReminder({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    required this.category,
    this.isRecurring = true,
    this.isPaid = false,
  });
}

class SavingsGoal {
  final String id;
  String title;
  double targetAmount;
  double savedAmount;
  IconData icon;

  SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    this.icon = Icons.flag_rounded,
  });
}

class AiInsight {
  final String title;
  final String message;
  final IconData icon;
  final Color color;

  AiInsight({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
  });
}

class UserAccount {
  String name;
  final String email;
  final String password;
  double monthlyBudget;
  Map<String, double> categoryBudgets;
  List<TransactionModel> transactions;
  List<BillReminder> bills;
  List<SavingsGoal> goals;
  String currency;
  bool isDarkMode;
  bool budgetAlertsEnabled;
  bool billRemindersEnabled;
  double alertThresholdPercent;

  UserAccount({
    required this.name,
    required this.email,
    required this.password,
    required this.monthlyBudget,
    required this.categoryBudgets,
    required this.transactions,
    required this.bills,
    required this.goals,
    this.currency = 'Rs.',
    this.isDarkMode = false,
    this.budgetAlertsEnabled = true,
    this.billRemindersEnabled = true,
    this.alertThresholdPercent = 80,
  });
}

class AppData {
  static const List<String> currencies = ['Rs.', '\$', '€', '£', 'AED'];

  static const List<CategoryInfo> categories = [
    CategoryInfo(
      name: 'Food',
      icon: Icons.fastfood_rounded,
      color: Color(0xFFE65100),
      type: TransactionType.expense,
    ),
    CategoryInfo(
      name: 'Transport',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF1565C0),
      type: TransactionType.expense,
    ),
    CategoryInfo(
      name: 'Education',
      icon: Icons.school_rounded,
      color: Color(0xFF6A1B9A),
      type: TransactionType.expense,
    ),
    CategoryInfo(
      name: 'Bills',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFC62828),
      type: TransactionType.expense,
    ),
    CategoryInfo(
      name: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFAD1457),
      type: TransactionType.expense,
    ),
    CategoryInfo(
      name: 'Health',
      icon: Icons.medical_services_rounded,
      color: Color(0xFF00838F),
      type: TransactionType.expense,
    ),
    CategoryInfo(
      name: 'Other',
      icon: Icons.category_rounded,
      color: Color(0xFF546E7A),
      type: TransactionType.expense,
    ),
    CategoryInfo(
      name: 'Salary',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF2E7D32),
      type: TransactionType.income,
    ),
    CategoryInfo(
      name: 'Allowance',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFF00695C),
      type: TransactionType.income,
    ),
    CategoryInfo(
      name: 'Freelance',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFF283593),
      type: TransactionType.income,
    ),
    CategoryInfo(
      name: 'Other Income',
      icon: Icons.attach_money_rounded,
      color: Color(0xFF558B2F),
      type: TransactionType.income,
    ),
  ];

  static Map<String, double> defaultCategoryBudgets() => {
    'Food': 5000,
    'Transport': 3000,
    'Education': 6000,
    'Bills': 5000,
    'Shopping': 4000,
    'Health': 2500,
    'Other': 2000,
  };

  static CategoryInfo getCategoryInfo(String name, TransactionType type) {
    return categories.firstWhere(
      (c) => c.name == name && c.type == type,
      orElse: () => CategoryInfo(
        name: name,
        icon: Icons.category_rounded,
        color: Colors.blueGrey,
        type: type,
      ),
    );
  }

  static String formatCurrency(double amount, String currency) {
    final isNeg = amount < 0;
    final absVal = amount.abs();
    final raw = absVal % 1 == 0
        ? absVal.toStringAsFixed(0)
        : absVal.toStringAsFixed(2);
    final parts = raw.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      buffer.write(intPart[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    final formatted = parts.length > 1 ? '$buffer.${parts[1]}' : '$buffer';
    return '${isNeg ? '-' : ''}$currency $formatted';
  }

  static String formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }

  static String formatShortDay(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[d.weekday - 1];
  }

  static UserAccount createDemoUser() {
    final now = DateTime.now();
    return UserAccount(
      name: 'Dhani Bux Bhayo',
      email: 'dhani@example.com',
      password: '123456',
      monthlyBudget: 25000,
      categoryBudgets: defaultCategoryBudgets(),
      transactions: [
        TransactionModel(
          id: 't1',
          amount: 35000,
          type: TransactionType.income,
          category: 'Salary',
          date: DateTime(now.year, now.month, 1),
          note: 'Monthly salary',
        ),
        TransactionModel(
          id: 't2',
          amount: 8500,
          type: TransactionType.income,
          category: 'Freelance',
          date: now.subtract(const Duration(days: 4)),
          note: 'Flutter UI freelance work',
        ),
        TransactionModel(
          id: 't3',
          amount: 4300,
          type: TransactionType.expense,
          category: 'Food',
          date: now.subtract(const Duration(days: 1)),
          note: 'Groceries & university lunch',
        ),
        TransactionModel(
          id: 't4',
          amount: 2400,
          type: TransactionType.expense,
          category: 'Transport',
          date: now.subtract(const Duration(days: 2)),
          note: 'Fuel & commute',
        ),
        TransactionModel(
          id: 't5',
          amount: 5200,
          type: TransactionType.expense,
          category: 'Education',
          date: now.subtract(const Duration(days: 3)),
          note: 'Semester books & printing',
        ),
        TransactionModel(
          id: 't6',
          amount: 3800,
          type: TransactionType.expense,
          category: 'Shopping',
          date: now,
          note: 'Shoes & accessories',
        ),
        TransactionModel(
          id: 't7',
          amount: 3200,
          type: TransactionType.expense,
          category: 'Bills',
          date: now.subtract(const Duration(days: 5)),
          note: 'Internet & mobile package',
        ),
      ],
      bills: [
        BillReminder(
          id: 'b1',
          title: 'Electricity Bill (SEPCO/KE)',
          amount: 4500,
          dueDate: now.add(const Duration(days: 2)),
          category: 'Bills',
          isRecurring: true,
        ),
        BillReminder(
          id: 'b2',
          title: 'Fiber Internet Bill',
          amount: 2500,
          dueDate: now.add(const Duration(days: 5)),
          category: 'Bills',
          isRecurring: true,
        ),
        BillReminder(
          id: 'b3',
          title: 'Monthly Mobile Package',
          amount: 1200,
          dueDate: now.subtract(const Duration(days: 1)),
          category: 'Bills',
          isRecurring: true,
        ),
      ],
      goals: [
        SavingsGoal(
          id: 'g1',
          title: 'New Laptop',
          targetAmount: 50000,
          savedAmount: 18500,
          icon: Icons.laptop_mac_rounded,
        ),
        SavingsGoal(
          id: 'g2',
          title: 'Emergency Fund',
          targetAmount: 20000,
          savedAmount: 12000,
          icon: Icons.shield_rounded,
        ),
      ],
    );
  }
}

// ============================================================================
// ROOT APP (AUTH + THEME STATE)
// ============================================================================

class SmartFinanceApp extends StatefulWidget {
  const SmartFinanceApp({super.key});

  @override
  State<SmartFinanceApp> createState() => _SmartFinanceAppState();
}

class _SmartFinanceAppState extends State<SmartFinanceApp> {
  final Map<String, UserAccount> _users = {};
  String? _activeEmail;

  @override
  void initState() {
    super.initState();
    final demo = AppData.createDemoUser();
    _users[demo.email] = demo;
    // Start at Login screen so user can experience full Login/Signup flow
    _activeEmail = null;
  }

  UserAccount? get _currentUser =>
      _activeEmail != null ? _users[_activeEmail] : null;

  bool _handleLogin(String email, String password) {
    final normalized = email.trim().toLowerCase();
    final user = _users[normalized];
    if (user != null && user.password == password) {
      setState(() => _activeEmail = normalized);
      return true;
    }
    return false;
  }

  String? _handleSignup(String name, String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (_users.containsKey(normalized)) {
      return 'An account with this email already exists.';
    }
    final newUser = UserAccount(
      name: name.trim(),
      email: normalized,
      password: password,
      monthlyBudget: 20000,
      categoryBudgets: AppData.defaultCategoryBudgets(),
      transactions: [],
      bills: [
        BillReminder(
          id: 'init_b1',
          title: 'Mobile Package',
          amount: 1000,
          dueDate: DateTime.now().add(const Duration(days: 7)),
          category: 'Bills',
          isRecurring: true,
        ),
      ],
      goals: [
        SavingsGoal(
          id: 'init_g1',
          title: 'First Savings Goal',
          targetAmount: 50000,
          savedAmount: 0,
          icon: Icons.laptop_mac_rounded,
        ),
      ],
    );
    setState(() {
      _users[normalized] = newUser;
      _activeEmail = normalized;
    });
    return null;
  }

  void _handleLogout() {
    setState(() => _activeEmail = null);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _currentUser?.isDarkMode ?? false;

    return MaterialApp(
      title: 'Finora Smart Expense Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F4C81),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F6FB),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF42A5F5),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: _currentUser == null
          ? AuthScreen(onLogin: _handleLogin, onSignup: _handleSignup)
          : MainShell(
              user: _currentUser!,
              onChanged: () => setState(() {}),
              onLogout: _handleLogout,
            ),
    );
  }
}

// ============================================================================
// LOGIN & SIGNUP SCREEN
// ============================================================================

class AuthScreen extends StatefulWidget {
  final bool Function(String email, String password) onLogin;
  final String? Function(String name, String email, String password) onSignup;

  const AuthScreen({super.key, required this.onLogin, required this.onSignup});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _obscurePassword = true;
  String? _errorMsg;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _errorMsg = null);
    if (!_formKey.currentState!.validate()) return;

    if (_isLogin) {
      final ok = widget.onLogin(_emailCtrl.text, _passCtrl.text);
      if (!ok) {
        setState(() => _errorMsg = 'Invalid email or password.');
      }
    } else {
      final err = widget.onSignup(
        _nameCtrl.text,
        _emailCtrl.text,
        _passCtrl.text,
      );
      if (err != null) {
        setState(() => _errorMsg = err);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A2E52), Color(0xFF1565C0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: Colors.white24,
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Smart Expense Tracker',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'AI Budget Planner & Finance Assistant',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(50),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Center(child: Text('Login')),
                                    selected: _isLogin,
                                    onSelected: (_) => setState(() {
                                      _isLogin = true;
                                      _errorMsg = null;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Center(child: Text('Sign Up')),
                                    selected: !_isLogin,
                                    onSelected: (_) => setState(() {
                                      _isLogin = false;
                                      _errorMsg = null;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            if (_errorMsg != null)
                              Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.red.withAlpha(25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _errorMsg!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            if (!_isLogin) ...[
                              TextFormField(
                                controller: _nameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                  ),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (v) {
                                  if (!_isLogin &&
                                      (v == null || v.trim().length < 2)) {
                                    return 'Enter your full name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) {
                                if (v == null ||
                                    !v.contains('@') ||
                                    !v.contains('.')) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passCtrl,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                                border: const OutlineInputBorder(),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 4) {
                                  return 'Password must be at least 4 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: _submit,
                                child: Text(
                                  _isLogin ? 'Login' : 'Create Account',
                                  style: const TextStyle(fontSize: 16),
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
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MAIN SHELL (5-TAB NAVIGATION)
// ============================================================================

class MainShell extends StatefulWidget {
  final UserAccount user;
  final VoidCallback onChanged;
  final VoidCallback onLogout;

  const MainShell({
    super.key,
    required this.user,
    required this.onChanged,
    required this.onLogout,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  int _plannerSubTab = 0; // 0: Budgets, 1: Bills, 2: Goals

  // History filters
  String _searchQuery = '';
  String _filterCategory = 'All';
  TransactionType? _filterType;

  // Report toggle
  bool _isWeeklyReport = false;

  UserAccount get u => widget.user;

  // Calculations
  double get _totalIncome => u.transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (s, t) => s + t.amount);

  double get _totalExpenses => u.transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (s, t) => s + t.amount);

  double get _balance => _totalIncome - _totalExpenses;

  double get _monthIncome {
    final now = DateTime.now();
    return u.transactions
        .where(
          (t) =>
              t.type == TransactionType.income &&
              t.date.year == now.year &&
              t.date.month == now.month,
        )
        .fold(0.0, (s, t) => s + t.amount);
  }

  double get _monthExpenses {
    final now = DateTime.now();
    return u.transactions
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              t.date.year == now.year &&
              t.date.month == now.month,
        )
        .fold(0.0, (s, t) => s + t.amount);
  }

  double _monthExpenseForCategory(String category) {
    final now = DateTime.now();
    return u.transactions
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              t.category == category &&
              t.date.year == now.year &&
              t.date.month == now.month,
        )
        .fold(0.0, (s, t) => s + t.amount);
  }

  // Reusable Card container that adapts safely to Light & Dark mode
  Widget _styledCard({required Widget child, EdgeInsets? padding}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
      ),
      child: child,
    );
  }

  // AI Smart Spending Suggestions Generator
  List<AiInsight> _generateAiInsights() {
    final List<AiInsight> insights = [];

    // 1. Category budget spikes
    String? highestCat;
    double highestCatVal = 0;
    for (final entry in u.categoryBudgets.entries) {
      final spent = _monthExpenseForCategory(entry.key);
      if (spent > highestCatVal) {
        highestCatVal = spent;
        highestCat = entry.key;
      }
      if (entry.value > 0) {
        final pct = (spent / entry.value) * 100;
        if (pct >= 80) {
          insights.add(
            AiInsight(
              title: '${entry.key} Alert (${pct.toStringAsFixed(0)}%)',
              message: pct >= 100
                  ? 'Your ${entry.key} expenses exceeded your ${AppData.formatCurrency(entry.value, u.currency)} budget. Pause non-essential spending here.'
                  : 'Your ${entry.key} spending reached ${pct.toStringAsFixed(0)}% of its limit. Slow down to stay on track.',
              icon: Icons.trending_up_rounded,
              color: pct >= 100 ? Colors.red : Colors.orange,
            ),
          );
        }
      }
    }

    // 2. Top spending reduction tip
    if (highestCat != null && highestCatVal > 0) {
      final potentialSave = (highestCatVal * 0.20).roundToDouble();
      insights.add(
        AiInsight(
          title: 'Smart Saving Opportunity',
          message:
              '$highestCat is your top expense (${AppData.formatCurrency(highestCatVal, u.currency)}). Reducing it by 20% can save ${AppData.formatCurrency(potentialSave, u.currency)} this month.',
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFF6A1B9A),
        ),
      );
    }

    // 3. Savings rate analysis
    if (_monthIncome > 0) {
      final netMonth = _monthIncome - _monthExpenses;
      if (netMonth < 0) {
        insights.add(
          AiInsight(
            title: 'Overspending Detected',
            message:
                'Monthly expenses exceed income by ${AppData.formatCurrency(netMonth.abs(), u.currency)}. Review variable categories like Shopping & Food.',
            icon: Icons.warning_amber_rounded,
            color: Colors.red,
          ),
        );
      } else {
        final rate = (netMonth / _monthIncome) * 100;
        insights.add(
          AiInsight(
            title: 'Monthly Savings Rate: ${rate.toStringAsFixed(0)}%',
            message: rate >= 20
                ? 'Great job! You are saving ${AppData.formatCurrency(netMonth, u.currency)} this month. Move some into your Savings Goals.'
                : 'You can save ${AppData.formatCurrency(netMonth, u.currency)} this month. Try aiming for at least 20% savings.',
            icon: Icons.insights_rounded,
            color: Colors.teal,
          ),
        );
      }
    }

    // 4. Unpaid bills check
    final unpaidBills = u.bills.where((b) => !b.isPaid).toList();
    if (unpaidBills.isNotEmpty) {
      final billSum = unpaidBills.fold(0.0, (s, b) => s + b.amount);
      insights.add(
        AiInsight(
          title: '${unpaidBills.length} Upcoming Bill(s)',
          message:
              'Keep ${AppData.formatCurrency(billSum, u.currency)} reserved for upcoming recurring bills.',
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFF1565C0),
        ),
      );
    }

    if (insights.isEmpty) {
      insights.add(
        AiInsight(
          title: 'AI Finance Assistant Ready',
          message: 'Add your income and expenses to unlock personalized spending suggestions and saving tips!',
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFF0F4C81),
        ),
      );
    }

    return insights;
  }

  // Transaction CRUD
  void _saveTransaction(TransactionModel item, {bool isEdit = false}) {
    setState(() {
      if (isEdit) {
        final idx = u.transactions.indexWhere((t) => t.id == item.id);
        if (idx != -1) u.transactions[idx] = item;
      } else {
        u.transactions.insert(0, item);
      }
      u.transactions.sort((a, b) => b.date.compareTo(a.date));
    });
    widget.onChanged();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEdit ? 'Transaction updated' : 'Transaction added'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (item.type == TransactionType.expense && u.budgetAlertsEnabled) {
      _checkBudgetAlerts(item.category);
    }
  }

  void _deleteTransaction(TransactionModel item) {
    setState(() {
      u.transactions.removeWhere((t) => t.id == item.id);
    });
    widget.onChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Transaction deleted'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              u.transactions.add(item);
              u.transactions.sort((a, b) => b.date.compareTo(a.date));
            });
            widget.onChanged();
          },
        ),
      ),
    );
  }

  void _checkBudgetAlerts(String category) {
    final List<String> warnings = [];
    if (u.monthlyBudget > 0) {
      final overallPct = (_monthExpenses / u.monthlyBudget) * 100;
      if (overallPct >= 100) {
        warnings.add(
          'Overall monthly budget exceeded (${overallPct.toStringAsFixed(0)}% used).',
        );
      } else if (overallPct >= u.alertThresholdPercent) {
        warnings.add(
          'Overall monthly budget reached ${overallPct.toStringAsFixed(0)}%.',
        );
      }
    }

    final catLimit = u.categoryBudgets[category];
    if (catLimit != null && catLimit > 0) {
      final catSpent = _monthExpenseForCategory(category);
      final catPct = (catSpent / catLimit) * 100;
      if (catPct >= 100) {
        warnings.add(
          '$category budget exceeded (${AppData.formatCurrency(catSpent, u.currency)} / ${AppData.formatCurrency(catLimit, u.currency)}).',
        );
      } else if (catPct >= u.alertThresholdPercent) {
        warnings.add(
          '$category budget reached ${catPct.toStringAsFixed(0)}% of its limit.',
        );
      }
    }

    if (warnings.isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange,
            size: 40,
          ),
          title: const Text('Budget Alert'),
          content: Text(warnings.join('\n\n')),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Got it'),
            ),
          ],
        ),
      );
    }
  }

  void _openTransactionForm({TransactionModel? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => TransactionFormSheet(
        currency: u.currency,
        existing: existing,
        onSave: (model) => _saveTransaction(model, isEdit: existing != null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboard(),
      _buildHistory(),
      _buildReports(),
      _buildPlanner(),
      _buildSettings(),
    ];

    const titles = [
      'Dashboard',
      'Transaction History',
      'Reports & Analytics',
      'Financial Planner',
      'Settings & Profile',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titles[_tabIndex],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            Text(
              'Hi, ${u.name}',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: u.isDarkMode ? 'Light Mode' : 'Dark Mode',
            icon: Icon(
              u.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              setState(() => u.isDarkMode = !u.isDarkMode);
              widget.onChanged();
            },
          ),
        ],
      ),
      body: pages[_tabIndex],
      floatingActionButton: _tabIndex <= 2
          ? FloatingActionButton.extended(
              onPressed: () => _openTransactionForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Planner',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 1. DASHBOARD TAB
  // ==========================================================================

  Widget _buildDashboard() {
    final insights = _generateAiInsights();
    final usedRatio = u.monthlyBudget > 0
        ? (_monthExpenses / u.monthlyBudget)
        : 0.0;
    final usedPct = usedRatio * 100;
    final recent = u.transactions.take(4).toList();
    final dueBills = u.bills.where((b) => !b.isPaid).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        // Finora-style Balance Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0A2E52), Color(0xFF1976D2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F4C81).withAlpha(65),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Net Balance',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                AppData.formatCurrency(_balance, u.currency),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _metricPill(
                      'Income',
                      AppData.formatCurrency(_totalIncome, u.currency),
                      Icons.arrow_downward_rounded,
                      Colors.greenAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _metricPill(
                      'Expenses',
                      AppData.formatCurrency(_totalExpenses, u.currency),
                      Icons.arrow_upward_rounded,
                      Colors.orangeAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // AI Smart Spending Suggestions Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFF7B1FA2),
                  size: 20,
                ),
                SizedBox(width: 6),
                Text(
                  'AI Smart Insights',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Text(
              'Live Analysis',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 128,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: insights.length,
            itemBuilder: (ctx, idx) {
              final item = insights[idx];
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return Container(
                width: 280,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: item.color.withAlpha(90)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(item.icon, color: item.color, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: item.color,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        item.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, height: 1.35),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Monthly Budget Progress
        _styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Monthly Budget',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _tabIndex = 3;
                      _plannerSubTab = 0;
                    }),
                    child: const Text('Manage'),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: usedRatio.clamp(0.0, 1.0),
                  minHeight: 10,
                  color: usedPct >= 100
                      ? Colors.red
                      : (usedPct >= u.alertThresholdPercent
                            ? Colors.orange
                            : const Color(0xFF1565C0)),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Spent: ${AppData.formatCurrency(_monthExpenses, u.currency)}',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  Text(
                    'Limit: ${AppData.formatCurrency(u.monthlyBudget, u.currency)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Bill Reminders Quick Banner
        if (u.billRemindersEnabled && dueBills.isNotEmpty)
          _styledCard(
            child: InkWell(
              onTap: () => setState(() {
                _tabIndex = 3;
                _plannerSubTab = 1;
              }),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.orange.withAlpha(35),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${dueBills.length} Pending Bill Reminder(s)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Next: ${dueBills.first.title} (${AppData.formatDate(dueBills.first.dueDate)})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),

        // Recent Transactions
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => setState(() => _tabIndex = 1),
              child: const Text('See All'),
            ),
          ],
        ),
        if (recent.isEmpty)
          _styledCard(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No transactions yet. Tap + Add to start!'),
              ),
            ),
          )
        else
          ...recent.map(_buildTransactionCard),
      ],
    );
  }

  Widget _metricPill(String label, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(25),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  val,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 2. HISTORY TAB
  // ==========================================================================

  Widget _buildHistory() {
    final cats = ['All', ...AppData.categories.map((c) => c.name).toSet()];

    final filtered = u.transactions.where((t) {
      if (_filterType != null && t.type != _filterType) return false;
      if (_filterCategory != 'All' && t.category != _filterCategory) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!t.category.toLowerCase().contains(q) &&
            !t.note.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search transactions...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filterType == null,
                      onSelected: (_) => setState(() => _filterType = null),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Expenses'),
                      selected: _filterType == TransactionType.expense,
                      onSelected: (_) =>
                          setState(() => _filterType = TransactionType.expense),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Income'),
                      selected: _filterType == TransactionType.income,
                      onSelected: (_) =>
                          setState(() => _filterType = TransactionType.income),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _filterCategory,
                      underline: const SizedBox(),
                      items: cats
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _filterCategory = v);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No transactions match your filter.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) => _buildTransactionCard(filtered[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(TransactionModel t) {
    final cat = AppData.getCategoryInfo(t.category, t.type);
    final isExp = t.type == TransactionType.expense;
    return _styledCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: cat.color.withAlpha(35),
          child: Icon(cat.icon, color: cat.color),
        ),
        title: Text(
          t.category,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          t.note.isNotEmpty
              ? '${t.note} • ${AppData.formatDate(t.date)}'
              : AppData.formatDate(t.date),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${isExp ? '-' : '+'} ${AppData.formatCurrency(t.amount, u.currency)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isExp ? Colors.red.shade600 : Colors.green.shade600,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') _openTransactionForm(existing: t);
                if (v == 'delete') _deleteTransaction(t);
              },
              itemBuilder: (ctx) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // 3. REPORTS & PDF / EXCEL EXPORT TAB
  // ==========================================================================

  Widget _buildReports() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = todayStart.subtract(const Duration(days: 6));
    final periodItems = u.transactions.where((t) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      if (_isWeeklyReport) {
        return !d.isBefore(weekStart) && !d.isAfter(todayStart);
      }
      return t.date.year == now.year && t.date.month == now.month;
    }).toList();

    final periodInc = periodItems
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (s, t) => s + t.amount);
    final periodExp = periodItems
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (s, t) => s + t.amount);

    final Map<String, double> catMap = {};
    for (final t in periodItems) {
      if (t.type == TransactionType.expense) {
        catMap[t.category] = (catMap[t.category] ?? 0) + t.amount;
      }
    }
    final sortedCats = catMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final List<double> dailyTotals = List.filled(7, 0.0);
    final List<String> dailyLabels = [];
    for (int i = 0; i < 7; i++) {
      final d = weekStart.add(Duration(days: i));
      dailyLabels.add(AppData.formatShortDay(d));
      for (final t in u.transactions) {
        if (t.type == TransactionType.expense &&
            t.date.year == d.year &&
            t.date.month == d.month &&
            t.date.day == d.day) {
          dailyTotals[i] += t.amount;
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        // PDF & Excel Export Actions Card
        _styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Download & Share Monthly Reports',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openPdfReportPreview(
                        periodItems,
                        periodInc,
                        periodExp,
                        sortedCats,
                      ),
                      icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                      label: const Text('PDF Report'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _openExcelCsvPreview(
                        periodItems,
                        periodInc,
                        periodExp,
                        sortedCats,
                      ),
                      icon: const Icon(Icons.table_chart_rounded, size: 18),
                      label: const Text('Excel (CSV)'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Period Toggle
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Monthly')),
                selected: !_isWeeklyReport,
                onSelected: (_) => setState(() => _isWeeklyReport = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Weekly (7 Days)')),
                selected: _isWeeklyReport,
                onSelected: (_) => setState(() => _isWeeklyReport = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Totals Summary
        Row(
          children: [
            Expanded(
              child: _styledCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Income', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      AppData.formatCurrency(periodInc, u.currency),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _styledCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Expenses', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      AppData.formatCurrency(periodExp, u.currency),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.red.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Donut Chart
        _styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Category Breakdown',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 14),
              if (sortedCats.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('No expenses for this period.')),
                )
              else ...[
                Center(
                  child: SizedBox(
                    width: 165,
                    height: 165,
                    child: CustomPaint(
                      painter: DonutChartPainter(
                        values: sortedCats.map((e) => e.value).toList(),
                        colors: sortedCats
                            .map(
                              (e) => AppData.getCategoryInfo(
                                e.key,
                                TransactionType.expense,
                              ).color,
                            )
                            .toList(),
                      ),
                      child: Center(
                        child: Text(
                          AppData.formatCurrency(periodExp, u.currency),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...sortedCats.map((entry) {
                  final cat = AppData.getCategoryInfo(
                    entry.key,
                    TransactionType.expense,
                  );
                  final pct = periodExp > 0
                      ? (entry.value / periodExp) * 100
                      : 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        CircleAvatar(radius: 6, backgroundColor: cat.color),
                        const SizedBox(width: 8),
                        Expanded(child: Text(entry.key)),
                        Text(
                          '${AppData.formatCurrency(entry.value, u.currency)} (${pct.toStringAsFixed(1)}%)',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),

        // 7-Day Bar Chart
        _styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Last 7 Days Spending',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 140,
                width: double.infinity,
                child: CustomPaint(
                  painter: BarChartPainter(
                    values: dailyTotals,
                    barColor: const Color(0xFF1565C0),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: dailyLabels
                    .map((l) => Text(l, style: const TextStyle(fontSize: 12)))
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openPdfReportPreview(
    List<TransactionModel> items,
    double inc,
    double exp,
    List<MapEntry<String, double>> catBreakdown,
  ) {
    final reportText = StringBuffer()
      ..writeln('SMART EXPENSE TRACKER - MONTHLY PDF REPORT')
      ..writeln('User: ${u.name} (${u.email})')
      ..writeln('Generated: ${AppData.formatDate(DateTime.now())}')
      ..writeln('------------------------------------------')
      ..writeln('Total Income:   ${AppData.formatCurrency(inc, u.currency)}')
      ..writeln('Total Expenses: ${AppData.formatCurrency(exp, u.currency)}')
      ..writeln(
        'Net Savings:    ${AppData.formatCurrency(inc - exp, u.currency)}',
      )
      ..writeln('\nCATEGORY BREAKDOWN:');
    for (final c in catBreakdown) {
      reportText.writeln(
        '- ${c.key}: ${AppData.formatCurrency(c.value, u.currency)}',
      );
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Monthly PDF Report'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account: ${u.name}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Date: ${AppData.formatDate(DateTime.now())}',
                  style: const TextStyle(fontSize: 12),
                ),
                const Divider(),
                _pdfRow(
                  'Total Income',
                  AppData.formatCurrency(inc, u.currency),
                  Colors.green,
                ),
                _pdfRow(
                  'Total Expenses',
                  AppData.formatCurrency(exp, u.currency),
                  Colors.red,
                ),
                _pdfRow(
                  'Net Balance',
                  AppData.formatCurrency(inc - exp, u.currency),
                  Colors.blue,
                ),
                const Divider(),
                const Text(
                  'Category-wise Spending:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                if (catBreakdown.isEmpty)
                  const Text('No expense records.')
                else
                  ...catBreakdown.map(
                    (c) => _pdfRow(
                      c.key,
                      AppData.formatCurrency(c.value, u.currency),
                      null,
                    ),
                  ),
                const Divider(),
                Text(
                  'Transactions (${items.length}):',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                ...items
                    .take(8)
                    .map(
                      (t) => Text(
                        '${AppData.formatDate(t.date)} | ${t.category} | ${t.type == TransactionType.expense ? '-' : '+'}${AppData.formatCurrency(t.amount, u.currency)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: reportText.toString()));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Report copied! Ready to share via WhatsApp/Email.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Copy & Share'),
          ),
          FilledButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: reportText.toString()));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('PDF Report downloaded/copied to clipboard!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Download'),
          ),
        ],
      ),
    );
  }

  Widget _pdfRow(String label, String val, Color? valColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            val,
            style: TextStyle(fontWeight: FontWeight.bold, color: valColor),
          ),
        ],
      ),
    );
  }

  void _openExcelCsvPreview(
    List<TransactionModel> items,
    double inc,
    double exp,
    List<MapEntry<String, double>> catBreakdown,
  ) {
    final csv = StringBuffer()
      ..writeln('Date,Type,Category,Amount (${u.currency}),Note');
    for (final t in items) {
      final safeNote = t.note.replaceAll(',', ' ');
      csv.writeln(
        '${AppData.formatDate(t.date)},${t.type.name},${t.category},${t.amount},$safeNote',
      );
    }
    csv.writeln('\nSummary,Value');
    csv.writeln('Total Income,$inc');
    csv.writeln('Total Expenses,$exp');
    for (final c in catBreakdown) {
      csv.writeln('${c.key},${c.value}');
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.table_chart_rounded, color: Colors.green),
            SizedBox(width: 8),
            Text('Excel (CSV) Export'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                csv.toString(),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csv.toString()));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Excel CSV copied! Paste into Excel / Sheets.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text('Copy / Share CSV'),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 4. PLANNER TAB (BUDGETS + BILL REMINDERS + SAVINGS GOALS)
  // ==========================================================================

  Widget _buildPlanner() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Budgets')),
                  selected: _plannerSubTab == 0,
                  onSelected: (_) => setState(() => _plannerSubTab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Bills')),
                  selected: _plannerSubTab == 1,
                  onSelected: (_) => setState(() => _plannerSubTab = 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Goals')),
                  selected: _plannerSubTab == 2,
                  onSelected: (_) => setState(() => _plannerSubTab = 2),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _plannerSubTab == 0
              ? _buildCategoryBudgetsView()
              : (_plannerSubTab == 1 ? _buildBillsView() : _buildGoalsView()),
        ),
      ],
    );
  }

  Widget _buildCategoryBudgetsView() {
    final usedRatio = u.monthlyBudget > 0
        ? (_monthExpenses / u.monthlyBudget)
        : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Overall Monthly Budget',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  FilledButton.tonal(
                    onPressed: _editOverallBudgetDialog,
                    child: const Text('Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                AppData.formatCurrency(u.monthlyBudget, u.currency),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: usedRatio.clamp(0.0, 1.0),
                minHeight: 10,
                borderRadius: BorderRadius.circular(8),
                color: usedRatio >= 1 ? Colors.red : const Color(0xFF1565C0),
              ),
              const SizedBox(height: 6),
              Text(
                'Used: ${AppData.formatCurrency(_monthExpenses, u.currency)} (${(usedRatio * 100).toStringAsFixed(0)}%)',
                style: const TextStyle(fontSize: 12.5),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text(
            'Category-wise Budgets',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        ...u.categoryBudgets.entries.map((entry) {
          final cat = AppData.getCategoryInfo(
            entry.key,
            TransactionType.expense,
          );
          final spent = _monthExpenseForCategory(entry.key);
          final limit = entry.value;
          final ratio = limit > 0 ? (spent / limit) : 0.0;
          final isOver = ratio >= 1.0;
          final isWarn = ratio >= (u.alertThresholdPercent / 100);

          return _styledCard(
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: cat.color.withAlpha(35),
                      child: Icon(cat.icon, color: cat.color, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${AppData.formatCurrency(spent, u.currency)} / ${AppData.formatCurrency(limit, u.currency)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (isWarn)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: (isOver ? Colors.red : Colors.orange)
                              .withAlpha(30),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isOver
                              ? 'Over!'
                              : '${(ratio * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isOver ? Colors.red : Colors.orange.shade800,
                          ),
                        ),
                      ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () =>
                          _editCategoryBudgetDialog(entry.key, limit),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0),
                    minHeight: 8,
                    color: isOver
                        ? Colors.red
                        : (isWarn ? Colors.orange : cat.color),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBillsView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Bill Payment Reminders',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            FilledButton.icon(
              onPressed: _addBillDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Bill'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (u.bills.isEmpty)
          _styledCard(
            child: const Center(child: Text('No bill reminders added yet.')),
          )
        else
          ...u.bills.map((bill) {
            final now = DateTime.now();
            final daysLeft = bill.dueDate
                .difference(DateTime(now.year, now.month, now.day))
                .inDays;
            final isOverdue = !bill.isPaid && daysLeft < 0;
            final isDueSoon = !bill.isPaid && daysLeft >= 0 && daysLeft <= 3;

            return _styledCard(
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        (bill.isPaid
                                ? Colors.green
                                : (isOverdue ? Colors.red : Colors.orange))
                            .withAlpha(30),
                    child: Icon(
                      bill.isPaid
                          ? Icons.check_circle_rounded
                          : Icons.receipt_long_rounded,
                      color: bill.isPaid
                          ? Colors.green
                          : (isOverdue ? Colors.red : Colors.orange),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bill.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${AppData.formatCurrency(bill.amount, u.currency)} • Due: ${AppData.formatDate(bill.dueDate)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          bill.isPaid
                              ? 'Paid'
                              : (isOverdue
                                    ? 'Overdue by ${daysLeft.abs()} day(s)'
                                    : (isDueSoon
                                          ? 'Due in $daysLeft day(s)'
                                          : (bill.isRecurring
                                                ? 'Monthly Recurring'
                                                : 'One-time'))),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: bill.isPaid
                                ? Colors.green
                                : (isOverdue
                                      ? Colors.red
                                      : (isDueSoon
                                            ? Colors.orange
                                            : Colors.grey)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!bill.isPaid)
                    FilledButton.tonal(
                      onPressed: () => _markBillPaid(bill),
                      child: const Text('Pay'),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        setState(() => u.bills.remove(bill));
                        widget.onChanged();
                      },
                    ),
                ],
              ),
            );
          }),
      ],
    );
  }

  void _markBillPaid(BillReminder bill) {
    setState(() {
      // Record as expense transaction
      u.transactions.insert(
        0,
        TransactionModel(
          id: 'bill_${DateTime.now().microsecondsSinceEpoch}',
          amount: bill.amount,
          type: TransactionType.expense,
          category: bill.category,
          date: DateTime.now(),
          note: 'Paid: ${bill.title}',
        ),
      );
      if (bill.isRecurring) {
        bill.dueDate = DateTime(
          bill.dueDate.year,
          bill.dueDate.month + 1,
          bill.dueDate.day,
        );
      } else {
        bill.isPaid = true;
      }
    });
    widget.onChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          bill.isRecurring
              ? '${bill.title} recorded & moved to next month!'
              : '${bill.title} marked as paid!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildGoalsView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Savings Goals',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            FilledButton.icon(
              onPressed: _addGoalDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New Goal'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (u.goals.isEmpty)
          _styledCard(child: const Center(child: Text('No savings goals yet.')))
        else
          ...u.goals.map((goal) {
            final ratio = goal.targetAmount > 0
                ? (goal.savedAmount / goal.targetAmount)
                : 0.0;
            final completed = ratio >= 1.0;

            return _styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            (completed ? Colors.green : Colors.indigo)
                                .withAlpha(30),
                        child: Icon(
                          goal.icon,
                          color: completed ? Colors.green : Colors.indigo,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              goal.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${AppData.formatCurrency(goal.savedAmount, u.currency)} / ${AppData.formatCurrency(goal.targetAmount, u.currency)}',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () => _contributeGoalDialog(goal),
                        child: const Text('+ Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0.0, 1.0),
                      minHeight: 10,
                      color: completed ? Colors.green : Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        completed
                            ? 'Target Reached! 🎉'
                            : '${(ratio * 100).toStringAsFixed(1)}% achieved',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: completed ? Colors.green : null,
                        ),
                      ),
                      if (!completed)
                        Text(
                          'Need ${AppData.formatCurrency(goal.targetAmount - goal.savedAmount, u.currency)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  // Planner Dialogs
  void _editOverallBudgetDialog() {
    final ctrl = TextEditingController(
      text: u.monthlyBudget.toStringAsFixed(0),
    );
    final key = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Monthly Budget'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Limit (${u.currency})',
              border: const OutlineInputBorder(),
            ),
            validator: (v) {
              final p = double.tryParse(v ?? '');
              if (p == null || p <= 0) return 'Enter a valid positive number';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                setState(() => u.monthlyBudget = double.parse(ctrl.text));
                widget.onChanged();
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editCategoryBudgetDialog(String cat, double current) {
    final ctrl = TextEditingController(text: current.toStringAsFixed(0));
    final key = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$cat Budget'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Monthly Limit (${u.currency})',
              border: const OutlineInputBorder(),
            ),
            validator: (v) {
              final p = double.tryParse(v ?? '');
              if (p == null || p <= 0) return 'Enter a valid positive amount';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                setState(
                  () => u.categoryBudgets[cat] = double.parse(ctrl.text),
                );
                widget.onChanged();
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _addBillDialog() {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final key = GlobalKey<FormState>();
    bool recurring = true;
    DateTime due = DateTime.now().add(const Duration(days: 5));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('New Bill Reminder'),
          content: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Bill Name (e.g. Electricity)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: amtCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Amount (${u.currency})',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final p = double.tryParse(v ?? '');
                      if (p == null || p <= 0) return 'Enter valid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Due: ${AppData.formatDate(due)}'),
                    trailing: const Icon(Icons.calendar_today_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: due,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) setLocal(() => due = picked);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Monthly Recurring'),
                    value: recurring,
                    onChanged: (v) => setLocal(() => recurring = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (key.currentState!.validate()) {
                  setState(() {
                    u.bills.add(
                      BillReminder(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        title: titleCtrl.text.trim(),
                        amount: double.parse(amtCtrl.text),
                        dueDate: due,
                        category: 'Bills',
                        isRecurring: recurring,
                      ),
                    );
                  });
                  widget.onChanged();
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _addGoalDialog() {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final key = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Savings Goal'),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Goal Name (e.g. Laptop)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Target Amount (${u.currency})',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final p = double.tryParse(v ?? '');
                  if (p == null || p <= 0) return 'Enter valid amount';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                setState(() {
                  u.goals.add(
                    SavingsGoal(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      title: titleCtrl.text.trim(),
                      targetAmount: double.parse(targetCtrl.text),
                    ),
                  );
                });
                widget.onChanged();
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _contributeGoalDialog(SavingsGoal goal) {
    final ctrl = TextEditingController();
    final key = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add to ${goal.title}'),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Amount (${u.currency})',
              border: const OutlineInputBorder(),
            ),
            validator: (v) {
              final p = double.tryParse(v ?? '');
              if (p == null || p <= 0) return 'Enter positive amount';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                setState(() => goal.savedAmount += double.parse(ctrl.text));
                widget.onChanged();
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 5. SETTINGS & PROFILE TAB
  // ==========================================================================

  Widget _buildSettings() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _styledCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(u.email, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit Profile',
                icon: const Icon(Icons.edit_outlined),
                onPressed: _editProfileDialog,
              ),
            ],
          ),
        ),
        _styledCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_rounded),
                title: const Text('Dark Mode'),
                subtitle: const Text('Switch between Light and Dark theme'),
                value: u.isDarkMode,
                onChanged: (v) {
                  setState(() => u.isDarkMode = v);
                  widget.onChanged();
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.currency_exchange_rounded),
                title: const Text('Currency'),
                subtitle: const Text('Select display currency'),
                trailing: DropdownButton<String>(
                  value: u.currency,
                  underline: const SizedBox(),
                  items: AppData.currencies
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => u.currency = v);
                      widget.onChanged();
                    }
                  },
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.warning_amber_rounded),
                title: const Text('Budget Alert Notifications'),
                subtitle: Text(
                  'Warn when spending reaches ${u.alertThresholdPercent.toStringAsFixed(0)}%',
                ),
                value: u.budgetAlertsEnabled,
                onChanged: (v) {
                  setState(() => u.budgetAlertsEnabled = v);
                  widget.onChanged();
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_rounded),
                title: const Text('Bill Payment Reminders'),
                subtitle: const Text('Show upcoming bill alerts on Dashboard'),
                value: u.billRemindersEnabled,
                onChanged: (v) {
                  setState(() => u.billRemindersEnabled = v);
                  widget.onChanged();
                },
              ),
            ],
          ),
        ),
        _styledCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Alert Threshold',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('${u.alertThresholdPercent.toStringAsFixed(0)}%'),
                ],
              ),
              Slider(
                value: u.alertThresholdPercent,
                min: 50,
                max: 100,
                divisions: 10,
                onChanged: (v) {
                  setState(() => u.alertThresholdPercent = v);
                  widget.onChanged();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout / Switch Account'),
          ),
        ),
      ],
    );
  }

  void _editProfileDialog() {
    final ctrl = TextEditingController(text: u.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile Name'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() => u.name = ctrl.text.trim());
                widget.onChanged();
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ADD / EDIT TRANSACTION SHEET
// ============================================================================

class TransactionFormSheet extends StatefulWidget {
  final String currency;
  final TransactionModel? existing;
  final void Function(TransactionModel) onSave;

  const TransactionFormSheet({
    super.key,
    required this.currency,
    this.existing,
    required this.onSave,
  });

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  late String _category;
  late DateTime _date;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? TransactionType.expense;
    _date = e?.date ?? DateTime.now();
    _amountCtrl = TextEditingController(
      text: e != null
          ? (e.amount % 1 == 0
                ? e.amount.toStringAsFixed(0)
                : e.amount.toStringAsFixed(2))
          : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');

    final list = AppData.categories.where((c) => c.type == _type).toList();
    _category = (e != null && list.any((c) => c.name == e.category))
        ? e.category
        : list.first.name;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = AppData.categories.where((c) => c.type == _type).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null
                    ? 'Add Transaction'
                    : 'Edit Transaction',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Expense')),
                      selected: _type == TransactionType.expense,
                      onSelected: (_) => setState(() {
                        _type = TransactionType.expense;
                        _category = AppData.categories
                            .firstWhere((c) => c.type == _type)
                            .name;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Income')),
                      selected: _type == TransactionType.income,
                      onSelected: (_) => setState(() {
                        _type = TransactionType.income;
                        _category = AppData.categories
                            .firstWhere((c) => c.type == _type)
                            .name;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount (${widget.currency}) *',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final p = double.tryParse((v ?? '').trim());
                  if (p == null || p <= 0) {
                    return 'Enter a valid amount greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Category',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: cats
                    .map(
                      (c) => ChoiceChip(
                        avatar: Icon(c.icon, size: 18, color: c.color),
                        label: Text(c.name),
                        selected: _category == c.name,
                        onSelected: (_) => setState(() => _category = c.name),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (d != null) setState(() => _date = d);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today_rounded),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(AppData.formatDate(_date)),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note (Optional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      widget.onSave(
                        TransactionModel(
                          id:
                              widget.existing?.id ??
                              DateTime.now().microsecondsSinceEpoch.toString(),
                          amount: double.parse(_amountCtrl.text.trim()),
                          type: _type,
                          category: _category,
                          date: _date,
                          note: _noteCtrl.text.trim(),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    widget.existing == null
                        ? 'Save Transaction'
                        : 'Update Transaction',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// CUSTOM PAINTER CHARTS
// ============================================================================

class DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  DonutChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 26.0;
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawArc(
        rect,
        start,
        values.length > 1 ? sweep - 0.03 : sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) => true;
}

class BarChartPainter extends CustomPainter {
  final List<double> values;
  final Color barColor;

  BarChartPainter({required this.values, required this.barColor});

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = values.fold(0.0, (m, v) => v > m ? v : m);
    if (values.isEmpty) return;

    final slot = size.width / values.length;
    final barW = slot * 0.48;

    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = Colors.grey.withAlpha(80)
        ..strokeWidth = 1.5,
    );

    for (int i = 0; i < values.length; i++) {
      final ratio = maxVal > 0 ? (values[i] / maxVal) : 0.0;
      final h = ratio * (size.height - 16);
      final left = i * slot + (slot - barW) / 2;
      final rRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, size.height - h, barW, h),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(
        rRect,
        Paint()..color = values[i] > 0 ? barColor : Colors.grey.withAlpha(50),
      );
    }
  }

  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) => true;
}
