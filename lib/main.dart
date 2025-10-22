import 'dart:io';
// Import 'dart:html' hanya saat kompilasi untuk web
import 'dart:html' as html;
import 'package:flutter/foundation.dart' show kIsWeb;

// =============================================================
// == BARIS YANG HILANG DAN SEKARANG SUDAH DITAMBAHKAN ==
import 'dart:typed_data';
// =============================================================

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';

// --- KONSTANTA WARNA ---
const Color kPrimaryGreen = Color(0xFF33D000);
const Color kBackgroundDark = Color(0xFF1A1A1A);
const Color kListItemDark = Color(0xFF2C2C2C);
const Color kExpenseRed = Colors.redAccent;

// Warna untuk Light Mode
const Color kBackgroundLight = Color(0xFFF5F5F5);
const Color kListItemLight = Colors.white;

// --- MODEL DATA ---
enum TransactionType { income, expense }

class Transaction {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
  });
}

// --- TITIK AWAL APLIKASI ---
void main() {
  runApp(const MyApp());
}

// --- WIDGET UTAMA (ROOT) ---
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    // TEMA UNTUK LIGHT MODE
    final lightTheme = ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: kBackgroundLight,
      primaryColor: kPrimaryGreen,
      fontFamily: 'Poppins',
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kListItemLight,
        hintStyle: TextStyle(color: Colors.grey.shade500),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kPrimaryGreen),
        ),
      ),
      textTheme: TextTheme(
        bodyMedium: const TextStyle(color: Colors.black87),
        headlineSmall: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(color: Colors.black.withAlpha(220)),
        bodySmall: TextStyle(color: Colors.black.withAlpha(150)),
      ),
      cardTheme: CardThemeData(
        color: kListItemLight,
        elevation: 1,
        shadowColor: Colors.grey.withOpacity(0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimaryGreen,
          foregroundColor: Colors.white, // Teks putih agar kontras
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: BorderSide(color: Colors.grey.shade300),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );

    // TEMA UNTUK DARK MODE (dari kode asli)
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: kBackgroundDark,
      primaryColor: kPrimaryGreen,
      fontFamily: 'Poppins',
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kBackgroundDark,
        hintStyle: TextStyle(color: Colors.grey.shade700),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kPrimaryGreen),
        ),
      ),
      textTheme: TextTheme(
        bodyMedium: const TextStyle(color: Colors.white),
        headlineSmall: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(color: Colors.white.withAlpha(204)),
        bodySmall: TextStyle(color: Colors.white.withAlpha(150)),
      ),
      cardTheme: CardThemeData(
        color: kListItemDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimaryGreen,
          foregroundColor: kBackgroundDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: kListItemDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );

    return MaterialApp(
      title: 'Aplikasi Keuangan',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode, // Dikelola oleh state
      home: MainNavigationScreen(
        onToggleTheme: _toggleTheme,
        currentTheme: _themeMode,
      ),
    );
  }
}

// --- WIDGET NAVIGASI UTAMA ---
class MainNavigationScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode currentTheme;

  const MainNavigationScreen({
    super.key,
    required this.onToggleTheme,
    required this.currentTheme,
  });

  @override
  MainNavigationScreenState createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late List<Widget> _pages;
  late PageController _pageController;

  final GlobalKey<_HomeScreenState> _homeKey = GlobalKey<_HomeScreenState>();

  void _resetData() {
    _homeKey.currentState?.resetAllTransactions();
    _onTap(0);
  }

  void _exportData() {
    _homeKey.currentState?.exportTransactionsToPdf();
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pages = [
      HomeScreen(
        key: _homeKey,
        onToggleTheme: widget.onToggleTheme,
        currentTheme: widget.currentTheme,
      ),
      SettingsScreen(onResetData: _resetData, onExportData: _exportData),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _showAddTransaction() {
    if (_homeKey.currentState != null) {
      _homeKey.currentState!.showAddTransactionModal();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _pages,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTransaction,
        backgroundColor: kPrimaryGreen,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Theme.of(context).cardTheme.color,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              MaterialButton(
                minWidth: 40,
                onPressed: () => _onTap(0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.home_filled,
                      color: _currentIndex == 0 ? kPrimaryGreen : Colors.grey,
                    ),
                    Text(
                      'Home',
                      style: TextStyle(
                        color: _currentIndex == 0 ? kPrimaryGreen : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              MaterialButton(
                minWidth: 40,
                onPressed: () => _onTap(1),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.settings,
                      color: _currentIndex == 1 ? kPrimaryGreen : Colors.grey,
                    ),
                    Text(
                      'Settings',
                      style: TextStyle(
                        color: _currentIndex == 1 ? kPrimaryGreen : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- HALAMAN HOME ---
class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode currentTheme;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.currentTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaction> _transactions = [];
  String _selectedFilter = 'All';

  // --- GETTERS ---
  double get _totalIncome => _transactions
      .where((tx) => tx.type == TransactionType.income)
      .fold(0.0, (sum, item) => sum + item.amount);
  double get _totalExpense => _transactions
      .where((tx) => tx.type == TransactionType.expense)
      .fold(0.0, (sum, item) => sum + item.amount);
  double get _netWorth => _totalIncome - _totalExpense;
  int get _incomeTransactions =>
      _transactions.where((tx) => tx.type == TransactionType.income).length;
  int get _expenseTransactions =>
      _transactions.where((tx) => tx.type == TransactionType.expense).length;

  List<Transaction> get _filteredTransactions {
    List<Transaction> filteredList;
    if (_selectedFilter == 'Income') {
      filteredList = _transactions
          .where((tx) => tx.type == TransactionType.income)
          .toList();
    } else if (_selectedFilter == 'Expense') {
      filteredList = _transactions
          .where((tx) => tx.type == TransactionType.expense)
          .toList();
    } else {
      filteredList = List<Transaction>.from(_transactions);
    }
    filteredList.sort((a, b) => b.date.compareTo(a.date));
    return filteredList;
  }

  // --- FUNGSI-FUNGSI ---

  void _showTopBanner(String message, Color backgroundColor) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentMaterialBanner();

    final banner = MaterialBanner(
      content: Text(message,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: backgroundColor,
      padding: const EdgeInsets.all(16),
      leading: Icon(
          backgroundColor == kExpenseRed
              ? Icons.error_outline
              : Icons.check_circle_outline,
          color: Colors.white),
      actions: [
        TextButton(
          onPressed: () =>
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
          child: const Text('DISMISS', style: TextStyle(color: Colors.white)),
        ),
      ],
    );

    ScaffoldMessenger.of(context).showMaterialBanner(banner);

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
      }
    });
  }

  void showAddTransactionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              top: 20,
              left: 20,
              right: 20),
          child: AddTransactionForm(onAdd: _addTransaction),
        );
      },
    );
  }

  void _addTransaction(String title, double amount, TransactionType type) {
    if (title.isEmpty || amount <= 0) return;

    final newTx = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      date: DateTime.now(),
      type: type,
    );
    setState(() {
      _transactions.insert(0, newTx);
    });
    if (mounted) Navigator.of(context).pop();
  }

  void resetAllTransactions() {
    if (_transactions.isEmpty) return;
    setState(() {
      _transactions.clear();
    });
    _showTopBanner('All data has been reset.', kExpenseRed);
  }

  Future<void> exportTransactionsToPdf() async {
    if (!mounted) return;
    _showTopBanner('Generating PDF...', Colors.orange.shade800);

    try {
      final pdfService = PdfExportService(
          transactions: _transactions,
          totalIncome: _totalIncome,
          totalExpense: _totalExpense,
          netWorth: _netWorth);
      await pdfService.createAndOpenFile();
    } catch (e) {
      if (!mounted) return;
      _showTopBanner('Failed to export PDF: ${e.toString()}', kExpenseRed);
    }
  }

  // --- BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildBalanceCards(context),
              const SizedBox(height: 20),
              _buildNetWorthCard(context),
              const SizedBox(height: 24),
              Text('Expense Chart (Last 7 Days)',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              _buildChart(context),
              const SizedBox(height: 24),
              _buildFilterButtons(context),
              const SizedBox(height: 16),
              _buildAnimatedTransactionList(),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS ---
  Widget _buildHeader(BuildContext context) {
    final isDarkMode = widget.currentTheme == ThemeMode.dark;
    return Row(children: [
      const CircleAvatar(
          radius: 25, backgroundImage: AssetImage('assets/images/profile.png')),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('GOOD MORNING!', style: Theme.of(context).textTheme.bodySmall),
        Text('Daffa Ahmad Al Attas',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      ]),
      const Spacer(),
      IconButton(
        onPressed: widget.onToggleTheme,
        icon: Icon(
          isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          color: isDarkMode ? Colors.yellow.shade700 : Colors.blue.shade900,
        ),
      ),
    ]);
  }

  Widget _buildBalanceCards(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Row(children: [
      Expanded(
          child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.arrow_downward, color: kExpenseRed, size: 20),
            SizedBox(width: 8),
            Text('Expense', style: TextStyle(fontSize: 16))
          ]),
          const SizedBox(height: 8),
          Text(formatCurrency.format(_totalExpense),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text('$_expenseTransactions Transactions',
              style: Theme.of(context).textTheme.bodySmall),
        ]),
      )),
      const SizedBox(width: 16),
      Expanded(
          child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.arrow_upward, color: kPrimaryGreen, size: 20),
            SizedBox(width: 8),
            Text('Income', style: TextStyle(fontSize: 16))
          ]),
          const SizedBox(height: 8),
          Text(formatCurrency.format(_totalIncome),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text('$_incomeTransactions Transactions',
              style: Theme.of(context).textTheme.bodySmall),
        ]),
      )),
    ]);
  }

  Widget _buildNetWorthCard(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: kPrimaryGreen, borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Text('Net Worth',
            style: TextStyle(
                color: Theme.of(context)
                    .elevatedButtonTheme
                    .style
                    ?.foregroundColor
                    ?.resolve({}),
                fontSize: 18)),
        Text(formatCurrency.format(_netWorth),
            style: TextStyle(
                color: Theme.of(context)
                    .elevatedButtonTheme
                    .style
                    ?.foregroundColor
                    ?.resolve({}),
                fontSize: 24,
                fontWeight: FontWeight.bold)),
      ]),
    );
  }

  List<BarChartGroupData> _generateChartData() {
    final Map<int, double> dailyTotals = {for (var i = 0; i < 7; i++) i: 0.0};
    final today = DateTime.now();
    final sevenDaysAgo = today.subtract(const Duration(days: 6));
    final recentExpenses = _transactions.where((tx) {
      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      final startDate =
          DateTime(sevenDaysAgo.year, sevenDaysAgo.month, sevenDaysAgo.day);
      final endDate = DateTime(today.year, today.month, today.day);
      return tx.type == TransactionType.expense &&
          !txDate.isBefore(startDate) &&
          !txDate.isAfter(endDate);
    }).toList();
    for (var tx in recentExpenses) {
      final dayIndex = tx.date.weekday - 1;
      dailyTotals[dayIndex] = (dailyTotals[dayIndex] ?? 0) + tx.amount;
    }
    return List.generate(
        7, (index) => _buildBarGroup(index, dailyTotals[index] ?? 0.0));
  }

  Widget _buildChart(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const style = TextStyle(color: Colors.grey, fontSize: 12);
                      String text;
                      switch (value.toInt()) {
                        case 0:
                          text = 'Mon';
                          break;
                        case 1:
                          text = 'Tue';
                          break;
                        case 2:
                          text = 'Wed';
                          break;
                        case 3:
                          text = 'Thu';
                          break;
                        case 4:
                          text = 'Fri';
                          break;
                        case 5:
                          text = 'Sat';
                          break;
                        case 6:
                          text = 'Sun';
                          break;
                        default:
                          text = '';
                          break;
                      }
                      return Text(text, style: style);
                    },
                    reservedSize: 30)),
          ),
          barGroups: _generateChartData(),
        ),
        swapAnimationDuration: const Duration(milliseconds: 750),
        swapAnimationCurve: Curves.easeOutQuint,
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y) =>
      BarChartGroupData(x: x, barRods: [
        BarChartRodData(
          toY: y,
          color: kPrimaryGreen,
          width: 12,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(4),
          ),
        ),
      ]);

  Widget _buildFilterButtons(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _buildFilterButton('All'),
      _buildFilterButton('Expense'),
      _buildFilterButton('Income'),
    ]);
  }

  Widget _buildFilterButton(String title) {
    final isSelected = _selectedFilter == title;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: isSelected ? 1.05 : 1.0,
      child: ElevatedButton(
        onPressed: () => setState(() => _selectedFilter = title),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isSelected ? kPrimaryGreen : Theme.of(context).cardTheme.color,
          foregroundColor: isSelected
              ? (isDarkMode ? kBackgroundDark : Colors.white)
              : Theme.of(context).textTheme.bodyMedium?.color,
        ),
        child: Text(title),
      ),
    );
  }

  Widget _buildEmptyState() => const Center(
        heightFactor: 5,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.wallet, size: 60, color: Colors.grey),
          SizedBox(height: 16),
          Text('No transactions yet',
              style: TextStyle(color: Colors.grey, fontSize: 18)),
          Text('Press the + button to add one',
              style: TextStyle(color: Colors.grey, fontSize: 14)),
        ]),
      );

  Widget _buildAnimatedTransactionList() {
    final displayedTransactions = _filteredTransactions;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: Container(
        key: ValueKey<String>(_selectedFilter),
        child: displayedTransactions.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayedTransactions.length,
                itemBuilder: (ctx, index) {
                  return TransactionListItem(
                      transaction: displayedTransactions[index]);
                },
              ),
      ),
    );
  }
}

// =======================================================================
// WIDGET BARU UNTUK DIALOG "OUR TEAM"
// =======================================================================
class OurTeamDialog extends StatelessWidget {
  const OurTeamDialog({super.key});

  @override
  Widget build(BuildContext context) {
    // Data tim untuk ditampilkan
    final List<Map<String, String>> teamMembers = [
      {
        'name': 'Daffa Ahmad Al Attas',
        'role': 'Project Manager & Flutter Developer',
      },
      {
        'name': 'Novita Amelia',
        'role': 'UI/UX Specialist',
      },
      {
        'name': 'Muhammad Ilyas',
        'role': 'Lead Flutter Developer',
      },
      {
        'name': 'Akbar Salahuddin',
        'role': 'Backend & Database Engineer',
      },
    ];

    return AlertDialog(
      backgroundColor: Theme.of(context).cardTheme.color,
      title: const Row(
        children: [
          SizedBox(width: 10),
          Text('Our Team'),
        ],
      ),
      // Gunakan Container dan ListView agar bisa di-scroll jika kontennya panjang
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true, // Penting agar ListView tidak error di dalam dialog
          itemCount: teamMembers.length,
          itemBuilder: (context, index) {
            final member = teamMembers[index];
            return ListTile(
              leading: const Icon(
                Icons.account_circle,
                size: 40,
                color: Colors.grey,
              ),
              title: Text(
                member['name']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(member['role']!),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Close'),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// --- HALAMAN SETTINGS ---
class SettingsScreen extends StatelessWidget {
  final VoidCallback onResetData;
  final VoidCallback onExportData;
  const SettingsScreen(
      {super.key, required this.onResetData, required this.onExportData});

  // FUNGSI UNTUK MENAMPILKAN DIALOG ABOUT US
  void _showAboutUsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const OurTeamDialog(), // Memanggil widget dialog baru
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Text('Settings',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 32),
                    const CircleAvatar(
                        radius: 50,
                        backgroundImage:
                            AssetImage('assets/images/profile.png')),
                    const SizedBox(height: 16),
                    Text('Daffa Ahmad Al Attas',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontSize: 24)),
                    const SizedBox(height: 48),
                    SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: onExportData,
                          child: const Text('Export Summary (PDF)',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        )),
                    const SizedBox(height: 20),
                    SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                      backgroundColor:
                                          Theme.of(context).cardTheme.color,
                                      title: const Text('Confirm Reset'),
                                      content: const Text(
                                          'Are you sure you want to delete all transaction data? This action cannot be undone.'),
                                      actions: [
                                        TextButton(
                                            child: const Text('Cancel',
                                                style: TextStyle(
                                                    color: Colors.grey)),
                                            onPressed: () =>
                                                Navigator.of(ctx).pop()),
                                        TextButton(
                                            child: const Text('Reset',
                                                style: TextStyle(
                                                    color: kExpenseRed)),
                                            onPressed: () {
                                              Navigator.of(ctx).pop();
                                              onResetData();
                                            }),
                                      ],
                                    ));
                          },
                          child: const Text('Reset Data',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        )),
                    const Spacer(),
                    TextButton(
                        // Panggil fungsi dialog saat tombol ditekan
                        onPressed: () => _showAboutUsDialog(context),
                        child: const Text('About Us',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 16))),
                    const SizedBox(height: 16),
                  ]))),
    );
  }
}

// --- WIDGET FORM INPUT DENGAN TAB SELECTOR ---
class AddTransactionForm extends StatefulWidget {
  final void Function(String title, double amount, TransactionType type) onAdd;
  const AddTransactionForm({super.key, required this.onAdd});

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  TransactionType _selectedType = TransactionType.expense;

  void _submitData() {
    final enteredTitle = _titleController.text;
    final enteredAmount = double.tryParse(_amountController.text) ?? 0.0;
    widget.onAdd(enteredTitle, enteredAmount, _selectedType);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Widget _buildTypeSelector() {
    return Container(
      decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade800)),
      child: Row(children: [
        Expanded(
            child: GestureDetector(
          onTap: () => setState(() => _selectedType = TransactionType.expense),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: _selectedType == TransactionType.expense
                    ? kExpenseRed
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10)),
            child: Center(
                child: Text('Expense',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _selectedType == TransactionType.expense
                            ? Colors.white
                            : Colors.grey))),
          ),
        )),
        Expanded(
            child: GestureDetector(
          onTap: () => setState(() => _selectedType = TransactionType.income),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: _selectedType == TransactionType.income
                    ? kPrimaryGreen
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10)),
            child: Center(
                child: Text('Income',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _selectedType == TransactionType.income
                            ? (Theme.of(context).brightness == Brightness.dark
                                ? kBackgroundDark
                                : Colors.white)
                            : Colors.grey))),
          ),
        )),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
              child: Text('Add Transaction',
                  style: Theme.of(context).textTheme.headlineSmall)),
          const SizedBox(height: 24),
          _buildTypeSelector(),
          const SizedBox(height: 24),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(hintText: 'Title (e.g. Coffee)'),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            decoration: const InputDecoration(hintText: 'Amount (e.g. 25000)'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _submitData,
              child: const Text('Save Transaction',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 20),
        ]);
  }
}

// --- WIDGET UNTUK TIAP ITEM DI LIST ---
class TransactionListItem extends StatelessWidget {
  final Transaction transaction;
  const TransactionListItem({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.type == TransactionType.expense;
    final amountColor = isExpense ? kExpenseRed : kPrimaryGreen;
    final amountSign = isExpense ? '-' : '+';
    final formattedDate =
        DateFormat('d MMMM yyyy, HH:mm').format(transaction.date);
    final formatCurrency = NumberFormat.currency(
        locale: 'id_ID', symbol: '$amountSign Rp ', decimalDigits: 0);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: amountColor.withAlpha(26),
          child: Icon(isExpense ? Icons.arrow_downward : Icons.arrow_upward,
              color: amountColor),
        ),
        title: Text(transaction.title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle:
            Text(formattedDate, style: Theme.of(context).textTheme.bodySmall),
        trailing: Text(
          formatCurrency.format(transaction.amount),
          style: TextStyle(
              color: amountColor, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}

// =======================================================================
// KELAS SERVICE UNTUK EKSPOR PDF (DENGAN PERBAIKAN ERROR)
// =======================================================================
class PdfExportService {
  final List<Transaction> transactions;
  final double totalIncome;
  final double totalExpense;
  final double netWorth;
  PdfExportService(
      {required this.transactions,
      required this.totalIncome,
      required this.totalExpense,
      required this.netWorth});

  String _formatCurrency(double amount) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(amount);

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();
    final sortedTransactions = List<Transaction>.from(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
              pw.Header(
                  level: 0,
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Transaction Summary',
                            style: pw.TextStyle(
                                fontSize: 24,
                                // PERBAIKAN: Gunakan pw.FontWeight
                                fontWeight: pw.FontWeight.bold)),
                        pw.Text(
                            DateFormat('d MMMM yyyy').format(DateTime.now())),
                      ])),
              pw.Divider(),
              pw.SizedBox(height: 20),
              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryBox('Total Income',
                        _formatCurrency(totalIncome), PdfColors.green),
                    _buildSummaryBox('Total Expense',
                        _formatCurrency(totalExpense), PdfColors.red),
                    _buildSummaryBox(
                        'Net Worth', _formatCurrency(netWorth), PdfColors.blue),
                  ]),
              pw.SizedBox(height: 30),
              _buildTableHead(),
              ...sortedTransactions.map((tx) {
                final isExpense = tx.type == TransactionType.expense;
                return pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                      border: pw.Border(
                          bottom: pw.BorderSide(color: PdfColors.grey300))),
                  child: pw.Row(children: [
                    pw.Expanded(
                        flex: 2,
                        child: pw.Text(DateFormat('dd/MM/yy').format(tx.date))),
                    pw.Expanded(flex: 4, child: pw.Text(tx.title)),
                    pw.Expanded(
                        flex: 3,
                        child: pw.Text(_formatCurrency(tx.amount),
                            style: pw.TextStyle(
                                color: isExpense
                                    ? PdfColors.red
                                    : PdfColors.green),
                            textAlign: pw.TextAlign.right)),
                  ]),
                );
              }),
            ]));

    return pdf.save();
  }

  pw.Widget _buildSummaryBox(String title, String value, PdfColor color) {
    return pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
            border: pw.Border.all(color: color, width: 2),
            borderRadius: pw.BorderRadius.circular(5)),
        child: pw.Column(children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 5),
          pw.Text(value,
              style: pw.TextStyle(
                  // PERBAIKAN: Gunakan pw.FontWeight
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 16)),
        ]));
  }

  pw.Widget _buildTableHead() {
    return pw.Container(
      color: PdfColors.grey200,
      padding: const pw.EdgeInsets.all(8),
      child: pw.Row(children: [
        pw.Expanded(
            flex: 2,
            child: pw.Text('Date',
                // PERBAIKAN: Gunakan pw.FontWeight
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
        pw.Expanded(
            flex: 4,
            child: pw.Text('Title',
                // PERBAIKAN: Gunakan pw.FontWeight
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
        pw.Expanded(
            flex: 3,
            child: pw.Text('Amount',
                // PERBAIKAN: Gunakan pw.FontWeight
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                textAlign: pw.TextAlign.right)),
      ]),
    );
  }

  Future<void> createAndOpenFile() async {
    final bytes = await _generatePdf();

    if (kIsWeb) {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..style.display = 'none'
        ..download = 'transaction_summary.pdf';
      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    } else {
      final output = await getTemporaryDirectory();
      final file = File("${output.path}/transaction_summary.pdf");
      await file.writeAsBytes(bytes);
      await OpenFile.open(file.path);
    }
  }
}
