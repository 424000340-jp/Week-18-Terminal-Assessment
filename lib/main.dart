import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const NtcPortalApp());
}

const navy = Color(0xFF14264D);
const royalBlue = Color(0xFF1746B8);
const brightBlue = Color(0xFF1472ED);
const pageBg = Color(0xFFF0F3F9);

class NtcPortalApp extends StatelessWidget {
  const NtcPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NTC Equipment Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: royalBlue),
        scaffoldBackgroundColor: pageBg,
        fontFamily: 'Arial',
      ),
      home: const SignInScreen(),
    );
  }
}

// Shared demo account and equipment data.
// Replace this in-memory demo with your institution's approved backend for production.
class PortalStore {
  static const String adminUsername = 'admin';
  static const String adminPassword = 'admin1234';

  static final Map<String, String> users = {};
  static final List<Equipment> equipment = [
    Equipment(name: 'Dell Latitude 3420 Laptop', category: 'Computing', stock: 4, totalStock: 4),
    Equipment(name: 'Digital Multimeter Fluke', category: 'Laboratory', stock: 8, totalStock: 8),
    Equipment(name: 'Epson Projector', category: 'Electronics', stock: 3, totalStock: 3),
    Equipment(name: 'Wireless Lapel Microphone', category: 'Audio-Visual', stock: 4, totalStock: 4),
  ];
  static final List<BorrowRequest> requests = [];
  static String? signedInUser;
}

class Equipment {
  Equipment({
    required this.name,
    required this.category,
    required this.stock,
    int? totalStock,
    this.condition = 'Good',
  }) : totalStock = totalStock ?? stock;

  final String name;
  final String category;
  String condition;
  int stock;
  int totalStock;
}

class BorrowRequest {
  BorrowRequest({
    required this.itemName,
    required this.quantity,
    required this.returnDate,
    required this.username,
  });

  final String itemName;
  final int quantity;
  final DateTime returnDate;
  final String username;
  String status = 'Submitted';
}

class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key, required this.registration});

  final bool registration;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1748C9), Color(0xFF102B67)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD5C46D), width: 2),
                ),
                child: const Icon(Icons.school, color: royalBlue, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NATIONAL TEACHERS COLLEGE',
                      style: TextStyle(
                        color: Color(0xFFFFD54F),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '♜  TANGLAW Accountability System',
                      style: TextStyle(color: Color(0xFFB9C7E8), fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            registration
                ? 'Student & Faculty Registration'
                : 'Equipment Borrowing Portal',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            registration
                ? 'Create an institutional borrower account to reserve school laboratory tools and devices.'
                : 'Official property custodian and academic resource management system for students and faculty.',
            style: const TextStyle(
              color: Color(0xFFD5DEF5),
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // A gradient backdrop is used here. Add an authorized NTC campus photo
    // as an asset if you have permission to use the original background image.
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF667085), Color(0xFF1B2945), Color(0xFF101827)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: child,
          ),
        ),
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  String? error;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void signIn() {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username == PortalStore.adminUsername && password == PortalStore.adminPassword) {
      PortalStore.signedInUser = username;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboard()),
      );
      return;
    }

    if (PortalStore.users.containsKey(username) && PortalStore.users[username] == password) {
      PortalStore.signedInUser = username;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EquipmentDashboard()),
      );
    } else {
      setState(() => error = 'Account not found. Register first or check your details.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 28)],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandPanel(registration: false),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Welcome back',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    const Text('Sign in with your NTC account to continue.',
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 20),
                    const _FieldLabel('Username'),
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter username',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Password'),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Enter password',
                        isDense: true,
                      ),
                      onSubmitted: (_) => signIn(),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(error!, style: const TextStyle(color: Colors.red, fontSize: 11)),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton(
                        onPressed: signIn,
                        style: FilledButton.styleFrom(
                          backgroundColor: brightBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Sign In to Portal'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text("Don't have an account? ", style: TextStyle(fontSize: 11)),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            ),
                            child: const Text('Register here',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: brightBlue,
                                  fontWeight: FontWeight.w600,
                                )),
                          ),
                        ],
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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  String? error;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void register() {
    final username = usernameController.text.trim();
    final password = passwordController.text;
    if (username.isEmpty || password.isEmpty || confirmController.text.isEmpty) {
      setState(() => error = 'Please complete all fields.');
      return;
    }
    if (username.toLowerCase() == PortalStore.adminUsername) {
      setState(() => error = 'Username already exists.');
      return;
    }
    if (password.length < 8) {
      setState(() => error = 'Password must contain at least 8 characters.');
      return;
    }
    if (password != confirmController.text) {
      setState(() => error = 'Passwords do not match.');
      return;
    }
    if (PortalStore.users.containsKey(username)) {
      setState(() => error = 'Username already exists.');
      return;
    }
    PortalStore.users[username] = password;
    PortalStore.signedInUser = username;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const EquipmentDashboard()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 28)],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandPanel(registration: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Create Account',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    const Text('Fill in your details below to register.',
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 18),
                    const _FieldLabel('Username (e.g., Student ID)'),
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter username',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _FieldLabel('Password'),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Minimum 8 characters',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _FieldLabel('Confirm Password'),
                    TextField(
                      controller: confirmController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Re-enter password',
                        isDense: true,
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(error!, style: const TextStyle(color: Colors.red, fontSize: 11)),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton(
                        onPressed: register,
                        style: FilledButton.styleFrom(
                          backgroundColor: brightBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Register & Sign In'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text('Already have an account? ', style: TextStyle(fontSize: 11)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text('Sign In here',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: brightBlue,
                                  fontWeight: FontWeight.w600,
                                )),
                          ),
                        ],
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      );
}

// ============================================================================
// USER SIDE (UNCHANGED)
// ============================================================================
class EquipmentDashboard extends StatefulWidget {
  const EquipmentDashboard({super.key});

  @override
  State<EquipmentDashboard> createState() => _EquipmentDashboardState();
}

class _EquipmentDashboardState extends State<EquipmentDashboard> {
  final searchController = TextEditingController();
  String searchText = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> submitRequest() async {
    final available = PortalStore.equipment.where((e) => e.stock > 0).toList();
    if (available.isEmpty) return;
    final result = await showDialog<BorrowRequest>(
      context: context,
      builder: (_) => BorrowRequestDialog(equipment: available),
    );
    if (result == null) return;
    setState(() {
      final item = PortalStore.equipment.firstWhere((e) => e.name == result.itemName);
      item.stock -= result.quantity;
      PortalStore.requests.add(result);
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Borrow request submitted successfully.')),
    );
  }

  void logout() {
    PortalStore.signedInUser = null;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final equipment = PortalStore.equipment
        .where((e) => ('${e.name} ${e.category}').toLowerCase().contains(searchText.toLowerCase()))
        .toList();
    final availableTypes = PortalStore.equipment.where((e) => e.stock > 0).length;
    final myRequests = PortalStore.requests
        .where((r) => r.username == PortalStore.signedInUser)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        titleSpacing: 12,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white,
              child: Icon(Icons.school, size: 17, color: royalBlue),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'NTC Equipment Portal',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  if ((PortalStore.signedInUser ?? '').isNotEmpty)
                    Text(
                      PortalStore.signedInUser!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: Color(0xFFB9C7E8)),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout, size: 14),
              label: const Text('Logout', style: TextStyle(fontSize: 11)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Available Types',
                    value: '$availableTypes',
                    icon: Icons.inventory_2_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    title: 'Total Requests',
                    value: '${PortalStore.requests.length}',
                    icon: Icons.fact_check_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const _StatCard(
              title: 'System Status',
              value: '● Portal Online',
              icon: Icons.bolt,
              online: true,
            ),
            const SizedBox(height: 12),
            _Panel(
              title: '✚  New Borrow Request',
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Submit a request to borrow available school equipment.',
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 42,
                      child: FilledButton.icon(
                        onPressed: submitRequest,
                        icon: const Icon(Icons.send, size: 16),
                        label: const Text('Submit Borrow Request'),
                        style: FilledButton.styleFrom(
                          backgroundColor: brightBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Panel(
              title: '▦  Available School Equipment',
              subHeader: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: TextField(
                  controller: searchController,
                  onChanged: (v) => setState(() => searchText = v),
                  decoration: InputDecoration(
                    hintText: 'Search item or category...',
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search, size: 18),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 18,
                  horizontalMargin: 14,
                  headingTextStyle: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                  dataTextStyle: const TextStyle(fontSize: 11, color: Color(0xFF454B55)),
                  columns: const [
                    DataColumn(label: Text('ITEM NAME')),
                    DataColumn(label: Text('CATEGORY')),
                    DataColumn(label: Text('CONDITION')),
                    DataColumn(label: Text('AVAILABLE STOCK')),
                  ],
                  rows: equipment
                      .map((e) => DataRow(cells: [
                            DataCell(Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(e.category)),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5F5FB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                e.condition,
                                style: const TextStyle(fontSize: 9, color: Color(0xFF28718A)),
                              ),
                            )),
                            DataCell(Text('${e.stock} / ${e.totalStock}')),
                          ]))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Panel(
              title: 'My Borrow Requests',
              child: myRequests.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(15),
                      child: Text(
                        'No borrow requests submitted yet.',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    )
                  : Column(
                      children: myRequests
                          .map((r) => ListTile(
                                dense: true,
                                title: Text(r.itemName,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  'Quantity: ${r.quantity} • Return: ${_date(r.returnDate)}',
                                  style: const TextStyle(fontSize: 10),
                                ),
                                trailing: Text(
                                  r.status,
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.green, fontWeight: FontWeight.w600),
                                ),
                              ))
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _date(DateTime d) => '${d.month}/${d.day}/${d.year}';
}

// ============================================================================
// ADMIN SIDE (2 PAGES: BORROW REQUESTS & INVENTORY)
// ============================================================================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _tabIndex = 0;

  void logout() {
    PortalStore.signedInUser = null;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
      (_) => false,
    );
  }

  void _updateRequestStatus(BorrowRequest req, String newStatus) {
    setState(() {
      final item = PortalStore.equipment.where((e) => e.name == req.itemName).firstOrNull;
      if ((newStatus == 'Declined' || newStatus == 'Returned') &&
          (req.status == 'Submitted' || req.status == 'Approved') &&
          item != null) {
        item.stock = (item.stock + req.quantity).clamp(0, item.totalStock);
      }
      req.status = newStatus;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Request marked as $newStatus.')),
    );
  }

  Future<void> _showAddEquipmentDialog() async {
    final nameCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '1');
    String condition = 'Good';
    String? dialogError;

    final created = await showDialog<Equipment>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: const Text('Add New Equipment', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Equipment Name', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g., Canon DSLR Camera',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Category', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: categoryCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g., Audio-Visual',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Initial Stock Quantity', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Condition', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: condition,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(10),
                    ),
                    items: ['Good', 'Fair', 'Needs Maintenance']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12))))
                        .toList(),
                    onChanged: (v) => setDialogState(() => condition = v ?? 'Good'),
                  ),
                  if (dialogError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(dialogError!, style: const TextStyle(color: Colors.red, fontSize: 11)),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final category = categoryCtrl.text.trim();
                final qty = int.tryParse(stockCtrl.text.trim()) ?? 0;
                if (name.isEmpty || category.isEmpty || qty <= 0) {
                  setDialogState(() => dialogError = 'Enter valid name, category, and stock (> 0).');
                  return;
                }
                Navigator.pop(
                  ctx,
                  Equipment(
                    name: name,
                    category: category,
                    stock: qty,
                    totalStock: qty,
                    condition: condition,
                  ),
                );
              },
              child: const Text('Add Item'),
            ),
          ],
        ),
      ),
    );

    if (created != null) {
      setState(() => PortalStore.equipment.add(created));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${created.name} added to inventory.')),
      );
    }
  }

  String _date(DateTime d) => '${d.month}/${d.day}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final pendingCount = PortalStore.requests.where((r) => r.status == 'Submitted').length;
    final activeLoansCount = PortalStore.requests.where((r) => r.status == 'Approved').length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        titleSpacing: 12,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFFFD54F),
              child: Icon(Icons.admin_panel_settings, size: 17, color: navy),
            ),
            SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Custodian Portal',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Property & Inventory Control',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: Color(0xFFB9C7E8)),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout, size: 14),
              label: const Text('Logout', style: TextStyle(fontSize: 11)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Pending Approval',
                    value: '$pendingCount',
                    icon: Icons.pending_actions,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    title: 'Active Borrowed',
                    value: '$activeLoansCount',
                    icon: Icons.assignment_turned_in_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _StatCard(
              title: 'Registered Borrowers',
              value: '${PortalStore.users.length} Account(s)',
              icon: Icons.people_outline,
              online: true,
            ),
            const SizedBox(height: 12),
            if (_tabIndex == 0) _buildRequestsPage() else _buildInventoryPage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Borrow Requests',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
        ],
      ),
    );
  }

  // Page 1: Borrow Requests Management
  Widget _buildRequestsPage() {
    return _Panel(
      title: 'All Borrower Requests (${PortalStore.requests.length})',
      child: PortalStore.requests.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No borrower requests have been submitted yet.',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            )
          : Column(
              children: PortalStore.requests.map((req) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              req.itemName,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF3FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              req.status,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: royalBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Borrower: ${req.username}  •  Qty: ${req.quantity}  •  Return: ${_date(req.returnDate)}',
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      if (req.status == 'Submitted') ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _updateRequestStatus(req, 'Approved'),
                                icon: const Icon(Icons.check, size: 15),
                                label: const Text('Approve', style: TextStyle(fontSize: 11)),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _updateRequestStatus(req, 'Declined'),
                                icon: const Icon(Icons.close, size: 15),
                                label: const Text('Decline', style: TextStyle(fontSize: 11)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red.shade700,
                                  side: BorderSide(color: Colors.red.shade300),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else if (req.status == 'Approved') ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _updateRequestStatus(req, 'Returned'),
                            icon: const Icon(Icons.assignment_return, size: 15),
                            label: const Text('Mark as Returned (Restore Stock)',
                                style: TextStyle(fontSize: 11)),
                            style: FilledButton.styleFrom(
                              backgroundColor: brightBlue,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  // Page 2: Inventory Management
  Widget _buildInventoryPage() {
    return _Panel(
      title: 'School Equipment Inventory',
      subHeader: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: SizedBox(
          width: double.infinity,
          height: 40,
          child: FilledButton.icon(
            onPressed: _showAddEquipmentDialog,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add New Equipment'),
            style: FilledButton.styleFrom(
              backgroundColor: brightBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ),
      child: Column(
        children: PortalStore.equipment.map((item) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        '${item.category} • Condition: ${item.condition}',
                        style: const TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Decrease Stock',
                  onPressed: item.stock > 0
                      ? () => setState(() {
                            item.stock--;
                            if (item.totalStock > item.stock) item.totalStock--;
                          })
                      : null,
                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                ),
                Text(
                  '${item.stock}/${item.totalStock}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  tooltip: 'Increase Stock',
                  onPressed: () => setState(() {
                    item.stock++;
                    item.totalStock++;
                  }),
                  icon: const Icon(Icons.add_circle_outline, size: 20, color: brightBlue),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.online = false,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        height: 74,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: online ? 14 : 20,
                        fontWeight: FontWeight.bold,
                        color: online ? const Color(0xFF20835B) : const Color(0xFF242A32),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: online ? const Color(0xFFFFF8E4) : const Color(0xFFEDF3FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: online ? Colors.amber : royalBlue, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.subHeader});

  final String title;
  final Widget child;
  final Widget? subHeader;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          if (subHeader != null) subHeader!,
          const Divider(height: 1),
          child,
        ],
      ),
    );
  }
}

class BorrowRequestDialog extends StatefulWidget {
  const BorrowRequestDialog({super.key, required this.equipment});
  final List<Equipment> equipment;

  @override
  State<BorrowRequestDialog> createState() => _BorrowRequestDialogState();
}

class _BorrowRequestDialogState extends State<BorrowRequestDialog> {
  String? selected;
  int quantity = 1;
  DateTime? returnDate;
  String? error;

  Future<void> chooseDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => returnDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final selectedItem = widget.equipment.where((e) => e.name == selected).firstOrNull;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('New Borrow Request', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Select Equipment', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: selected,
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.all(10)),
                hint: const Text('Choose available item...', style: TextStyle(fontSize: 12)),
                items: widget.equipment
                    .map((e) => DropdownMenuItem(
                          value: e.name,
                          child: Text(
                            '${e.name} (${e.stock} available)',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() {
                  selected = v;
                  quantity = 1;
                }),
              ),
              const SizedBox(height: 12),
              const Text('Quantity', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: quantity,
                decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.all(10)),
                items: List.generate(selectedItem?.stock ?? 1, (i) => i + 1)
                    .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                    .toList(),
                onChanged: (v) => setState(() => quantity = v ?? 1),
              ),
              const SizedBox(height: 12),
              const Text('Target Return Date', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: chooseDate,
                icon: const Icon(Icons.calendar_month, size: 17),
                label: Text(
                  returnDate == null
                      ? 'Select return date'
                      : '${returnDate!.month}/${returnDate!.day}/${returnDate!.year}',
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: const TextStyle(color: Colors.red, fontSize: 11)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (selected == null || returnDate == null) {
              setState(() => error = 'Please select equipment and a return date.');
              return;
            }
            Navigator.pop(
              context,
              BorrowRequest(
                itemName: selected!,
                quantity: quantity,
                returnDate: returnDate!,
                username: PortalStore.signedInUser ?? '',
              ),
            );
          },
          child: const Text('Submit Request'),
        ),
      ],
    );
  }
}