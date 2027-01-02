import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
// import 'package:fetch_client/fetch_client.dart';

void main() => runApp(PaymentListApp());

final GoogleSignIn _googleSignIn = GoogleSignIn(
  clientId:
      "386741301576-u6cobasvgsii4bu3io0fgdunq0iapumd.apps.googleusercontent.com",
  scopes: ['email'],
);

String? idToken = "";

final paymentListAppUrl =
    "https://script.google.com/macros/s/AKfycbxzUhl8hOF0yOei7ZaZ--ffORz_aNLeVoFwgBhDsQpMyJAyYiX261IgWCKdUddsdGvhXg/exec"; // Replace with deployed script URL

// final groupWiseAppUrl =
//     "https://script.google.com/macros/s/AKfycbyCsHgCa7j8LMC8ZChmLX__xZCzzkcByNHS2UkrvxAHhWwaGnLfteu7snDijVhCr0oI/exec";

final areaList = [
  "GN",
  "RRN",
  "NTN",
  "ANG",
  "SBN",
  "BG",
  "MKN",
  "BLGA",
  "KRN",
  "BLGB",
  "INDN",
  "SKRN",
  "PUP",
  "MRGN",
  "All",
];
final agentList = ["RV", "AV", "MM", "All"];
final msoList = ["ANR-118", "CBE-661", "All"];
final packageList = ["BA-Pack", "BR-Pack", "S-Pack", "HD-Pack", "All"];
final boxStatusList = ["Active", "InActive", "InBox", "All"];
final payStatusList = ["Paid", "Unpaid", "All"];

class PaymentListApp extends StatelessWidget {
  const PaymentListApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sri Vignesh Cables',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF145DA0),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF145DA0),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F9FC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE4EF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE4EF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF145DA0), width: 1.6),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const SearchPage(),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<List<dynamic>> results = [];

  final tokenController = TextEditingController();
  // Dropdown selections are stored as state, not TextEditingControllers.
  String selectedArea = "All";
  String selectedAgent = "All";
  final cblIdController = TextEditingController();
  final nameController = TextEditingController();
  String selectedMso = "All";
  final stbNoController = TextEditingController();
  String selectedPackage = "All";
  final phoneController = TextEditingController();
  String selectedBoxStatus = "All";
  String selectedPayStatus = "All";

  bool isLoading = false;

  Future<void> search() async {
    setState(() => isLoading = true);

    try {
      final uri = Uri.parse(paymentListAppUrl).replace(
        queryParameters: {
          'idToken': tokenController.text, //idToken,
          if (selectedArea != "All") 'area': selectedArea,
          if (selectedAgent != "All") 'agent': selectedAgent,
          if (cblIdController.text.isNotEmpty) 'cblId': cblIdController.text,
          if (nameController.text.isNotEmpty) 'name': nameController.text,
          if (selectedMso != "All") 'mso': selectedMso,
          if (stbNoController.text.isNotEmpty) 'stbNo': stbNoController.text,
          if (selectedPackage != "All") 'pack': selectedPackage,
          if (phoneController.text.isNotEmpty) 'phoneNo': phoneController.text,
          if (selectedBoxStatus != "All") 'boxStatus': selectedBoxStatus,
          if (selectedPayStatus != "All") 'payStatus': selectedPayStatus,
        },
      );

      // Initialize the Fetch API architecture

      final response = await http.get(uri);

      print("response.statusCode: ${response.statusCode}");
      if (response.statusCode == 200) {
        setState(() {
          results = List<List<dynamic>>.from(json.decode(response.body));
          isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            results = [];
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  void clearFields() {
    cblIdController.clear();
    nameController.clear();
    stbNoController.clear();
    phoneController.clear();

    setState(() {
      // Reset all dropdown selections. Their keys below recreate the fields
      // with these new initial values.
      selectedArea = "All";
      selectedAgent = "All";
      selectedMso = "All";
      selectedPackage = "All";
      selectedBoxStatus = "All";
      selectedPayStatus = "All";
      results = [];
    });
  }

  void getIdToken() async {
    var account = await _googleSignIn.signInSilently();
    if (!(account != null)) {
      // If not signed in, prompt with Google button
      account = await _googleSignIn.signIn();
    }
    final auth = await account?.authentication;
    idToken = auth?.idToken;

    if (idToken != null) {
      print("Got ID Token: $idToken");
      // Send to backend
    } else {
      print("No ID Token received");
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Phone: one full-width filter per row for easier tapping and reading.
    // Tablet/desktop: use a two-column filter layout.
    final fieldWidth = screenWidth < 600
        ? screenWidth - 64
        : (screenWidth > 1000 ? 250.0 : (screenWidth - 56) / 2);

    Widget textFilter(
      String label,
      TextEditingController controller, {
      IconData? icon,
    }) {
      return SizedBox(
        width: fieldWidth,
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: icon == null ? null : Icon(icon, size: 19),
          ),
        ),
      );
    }

    Widget dropdownFilter(
      String label,
      String value,
      List<String> values,
      ValueChanged<String?> onChanged,
      String keyName,
    ) {
      return SizedBox(
        width: fieldWidth,
        child: DropdownButtonFormField<String>(
          key: ValueKey('$keyName-$value'),
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: values.toSet().map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sri Vignesh Cables',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            Text(
              'Customer payment management',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sign in with Google',
            onPressed: getIdToken,
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            screenWidth < 600 ? 12 : 20,
            screenWidth < 600 ? 12 : 20,
            screenWidth < 600 ? 12 : 20,
            28,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Find a customer',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (results.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F0FA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${results.length - 1} results',
                        style: const TextStyle(
                          color: Color(0xFF145DA0),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Search by customer details or use the filters below.',
                style: TextStyle(color: Colors.blueGrey.shade600),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.tune_rounded, color: Color(0xFF145DA0)),
                          SizedBox(width: 8),
                          Text(
                            'Search filters',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      textFilter(
                        'Access token',
                        tokenController,
                        icon: Icons.key_outlined,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          dropdownFilter(
                            'Area',
                            selectedArea,
                            areaList,
                            (v) => setState(() => selectedArea = v!),
                            'area',
                          ),
                          dropdownFilter(
                            'Agent',
                            selectedAgent,
                            agentList,
                            (v) => setState(() => selectedAgent = v!),
                            'agent',
                          ),
                          textFilter(
                            'Cable ID',
                            cblIdController,
                            icon: Icons.badge_outlined,
                          ),
                          textFilter(
                            'Customer name',
                            nameController,
                            icon: Icons.person_outline,
                          ),
                          dropdownFilter(
                            'MSO',
                            selectedMso,
                            msoList,
                            (v) => setState(() => selectedMso = v!),
                            'mso',
                          ),
                          textFilter(
                            'STB number',
                            stbNoController,
                            icon: Icons.tv_outlined,
                          ),
                          dropdownFilter(
                            'Package',
                            selectedPackage,
                            packageList,
                            (v) => setState(() => selectedPackage = v!),
                            'package',
                          ),
                          textFilter(
                            'Phone number',
                            phoneController,
                            icon: Icons.phone_outlined,
                          ),
                          dropdownFilter(
                            'Box status',
                            selectedBoxStatus,
                            boxStatusList,
                            (v) => setState(() => selectedBoxStatus = v!),
                            'boxStatus',
                          ),
                          dropdownFilter(
                            'Payment status',
                            selectedPayStatus,
                            payStatusList,
                            (v) => setState(() => selectedPayStatus = v!),
                            'payStatus',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: clearFields,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Clear'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: isLoading ? null : search,
                              icon: const Icon(Icons.search_rounded),
                              label: const Text('Search customers'),
                            ),
                          ),
                        ],
                      ),
                      if (isLoading) ...[
                        const SizedBox(height: 16),
                        const LinearProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Customer results',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (!isLoading && results.length <= 1)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5EAF1)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_alt_outlined,
                        size: 38,
                        color: Colors.blueGrey.shade300,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No customers to display',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter your filters and tap Search customers.',
                        style: TextStyle(color: Colors.blueGrey.shade500),
                      ),
                    ],
                  ),
                ),
              if (results.length > 1)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: results.length - 1,
                  itemBuilder: (context, index) {
                    final row = results[index + 1];
                    final balance = double.tryParse(row[17].toString()) ?? 0.0;
                    final status = row[18]?.toString() ?? '';
                    final isPaid =
                        balance <= 0; //status.toLowerCase() == 'paid';
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          final updated = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailPage(row: row),
                            ),
                          );
                          if (updated == true && mounted) {
                            await search();
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF2FB),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(
                                  Icons.person_outline_rounded,
                                  color: Color(0xFF145DA0),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${row[3]}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'ID: ${row[1]}  •  ${row[7]}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blueGrey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isPaid
                                            ? const Color(0xFFE7F6ED)
                                            : const Color(0xFFFFF3E3),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        status.isEmpty ? 'Unknown' : status,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              status.toLowerCase() == "active"
                                              ? const Color(0xFF21834A)
                                              : status.toLowerCase() ==
                                                    "inactive"
                                              ? const Color(0xFFAD6500)
                                              : const Color.fromARGB(
                                                  255,
                                                  252,
                                                  3,
                                                  3,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'BALANCE',
                                    style: TextStyle(
                                      fontSize: 9,
                                      letterSpacing: .7,
                                      color: Colors.blueGrey.shade500,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '₹$balance',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: balance > 0
                                          ? const Color(0xFFB45309)
                                          : const Color(0xFF21834A),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.blueGrey,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailPage extends StatefulWidget {
  final List<dynamic> row;
  const DetailPage({super.key, required this.row});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isPaymentFlowActive = false;
  bool _paymentUpdated = false;
  bool _isStatusUpdating = false;
  List<dynamic> get row => widget.row;

  @override
  Widget build(BuildContext context) {
    final balance = double.tryParse(row[17].toString()) ?? 0.0;
    final cash = double.tryParse(row[15].toString()) ?? 0.0;
    final online = double.tryParse(row[16].toString()) ?? 0.0;
    final status = row[18]?.toString().trim() ?? '';
    final statusColor = status.toLowerCase() == 'active'
        ? const Color(0xFF21834A)
        : status.toLowerCase() == 'inactive'
        ? const Color(0xFFAD6500)
        : const Color(0xFFB91C1C);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, _paymentUpdated);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Customer details',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context, _paymentUpdated),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(
            MediaQuery.of(context).size.width < 600 ? 12 : 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF145DA0), Color(0xFF0B3C70)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.15),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: Colors.white,
                            size: 27,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${row[3]}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Customer ID: ${row[1]}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'STATUS',
                              style: TextStyle(
                                color: Colors.white.withOpacity(.78),
                                fontSize: 11,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status.isEmpty ? 'Unknown' : status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'OUTSTANDING BALANCE',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.78),
                                  fontSize: 11,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '₹${balance.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        if ([
                          'active',
                          'inactive',
                          'inbox',
                        ].contains(status.toLowerCase()))
                          Flexible(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed:
                                    _isStatusUpdating || _isPaymentFlowActive
                                    ? null
                                    : () => changeStatus(status),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      status.toLowerCase() == 'active'
                                      ? const Color(0xFFB91C1C)
                                      : const Color(0xFF16834A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14,
                                  ),
                                ),
                                child: Text(
                                  _isStatusUpdating
                                      ? 'Updating…'
                                      : status.toLowerCase() == 'active'
                                      ? 'Deactivate'
                                      : 'Activate',
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      'Cash collected',
                      cash,
                      Icons.payments_outlined,
                      const Color(0xFF16834A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _summaryCard(
                      'Online collected',
                      online,
                      Icons.account_balance_wallet_outlined,
                      const Color(0xFF1769AA),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Payment actions',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              if (MediaQuery.of(context).size.width < 380) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isPaymentFlowActive || _isStatusUpdating
                        ? null
                        : () => startPayment('Pay Cash'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16834A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('Pay Cash'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isPaymentFlowActive || _isStatusUpdating
                        ? null
                        : () => startPayment('Pay Online'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF145DA0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.phone_android_rounded),
                    label: const Text('Pay Online'),
                  ),
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isPaymentFlowActive || _isStatusUpdating
                            ? null
                            : () => startPayment('Pay Cash'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16834A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('Pay Cash'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isPaymentFlowActive || _isStatusUpdating
                            ? null
                            : () => startPayment('Pay Online'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF145DA0),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.phone_android_rounded),
                        label: const Text('Pay Online'),
                      ),
                    ),
                  ],
                ),
              if (_isPaymentFlowActive) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
              const SizedBox(height: 22),
              const Text(
                'Customer information',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      _buildRow('MSO', row[4]),
                      _buildRow('STB No.', row[5]),
                      _buildRow('Package', row[6]),
                      _buildRow('Phone No.', row[7]),
                      _buildRow('Extra Pack', row[8]),
                      _buildRow('EC Amt', row[9]),
                      _buildRow('Pack Amt', row[10]),
                      _buildRow('Extra Pack Amt', row[11]),
                      _buildRow('Discount', row[12]),
                      _buildRow('Previous Balance', row[13]),
                      _buildRow('Final Amount', row[14]),
                      _buildRow('Cash Collected', row[15]),
                      _buildRow('Online Collected', row[16]),
                      _buildRow('Balance', row[17]),
                      _buildRow('Status', row[18]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(String label, double amount, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(
          MediaQuery.of(context).size.width < 600 ? 11 : 15,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 9),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.blueGrey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '₹${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<double?> showPaymentDialog(BuildContext context, String paymentType) {
    final double balance = double.tryParse(row[17].toString()) ?? 0.0;

    return showDialog<double>(
      context: context,
      builder: (context) =>
          PaymentDialog(paymentType: paymentType, balance: balance),
    );
  }

  Widget _buildRow(String field, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              field,
              style: TextStyle(
                color: Colors.blueGrey.shade600,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value?.toString() ?? "",
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> startPayment(String paymentType) async {
    if (_isPaymentFlowActive) return;

    setState(() {
      _isPaymentFlowActive = true;
    });

    try {
      // Open payment popup
      final amount = await showPaymentDialog(context, paymentType);

      // User cancelled the popup
      if (!mounted || amount == null) return;

      // Get existing collected amount
      final int columnIndex = paymentType == "Pay Cash" ? 15 : 16;

      final existingAmount = double.tryParse(row[columnIndex].toString()) ?? 0;

      // Add new payment to existing collected amount
      final totalAmount = existingAmount + amount;

      // Update Google Sheet
      final result = await updatePayment(
        customerId: row[1].toString(),
        paymentType: paymentType == "Pay Cash" ? "cash" : "online",
        amount: totalAmount,
        sheetName: row[19].toString(),
        rowNumber: int.parse(row[20].toString()),
      );

      if (!mounted) return;

      // Refresh displayed values
      setState(() {
        _paymentUpdated = true;
        row[columnIndex] = totalAmount;

        if (result['updatedBalance'] != null) {
          row[17] = result['updatedBalance'];
        }
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Payment updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Payment update failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isPaymentFlowActive = false;
        });
      }
    }

    // Navigator.pop(context, true);
  }

  Future<void> changeStatus(String currentStatus) async {
    if (_isStatusUpdating || _isPaymentFlowActive) return;
    final newStatus = currentStatus.toLowerCase() == 'active'
        ? 'InActive'
        : 'Active';
    setState(() => _isStatusUpdating = true);
    try {
      final response = await http.post(
        Uri.parse(paymentListAppUrl),
        body: {
          'idToken': 'viju',
          'action': 'updateStatus',
          'customerId': row[1].toString(),
          'sheetName': row[19].toString(),
          'rowNumber': row[20].toString(),
          'newStatus': newStatus,
          'currentStatus': currentStatus,
        },
      );
      if (response.statusCode != 200)
        throw Exception('HTTP ${response.statusCode}');
      final result = jsonDecode(response.body);
      if (result['status'] != 'Success') {
        throw Exception(result['message'] ?? 'Status update failed');
      }
      if (!mounted) return;
      setState(() {
        row[18] = newStatus;
        _paymentUpdated = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to $newStatus'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status update failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isStatusUpdating = false);
    }
  }

  Future<Map<String, dynamic>> updatePayment({
    required String customerId,
    required String paymentType,
    required double amount,
    required String sheetName,
    required int rowNumber,
  }) async {
    final response = await http.post(
      Uri.parse(paymentListAppUrl),
      body: {
        'idToken': 'viju',
        'action': 'updatePayment',
        'customerId': customerId,
        'paymentType': paymentType,
        'amount': amount.toString(),
        'sheetName': sheetName,
        'rowNumber': rowNumber.toString(),
      },
    );

    final result = jsonDecode(response.body);

    if (result['status'] != 'Success') {
      throw Exception(result['message'] ?? 'Payment update failed');
    }

    return result;
  }
}

class PaymentDialog extends StatefulWidget {
  final String paymentType;
  final double balance;

  const PaymentDialog({
    super.key,
    required this.paymentType,
    required this.balance,
  });

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  late TextEditingController controller;
  bool isValid = true;
  bool grtVal = false;

  @override
  void initState() {
    super.initState();

    controller = TextEditingController(text: widget.balance.toString());

    //  isValid = widget.balance > 0;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.paymentType,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Available balance: ₹${widget.balance.toStringAsFixed(2)}",
              style: const TextStyle(
                color: Color(0xFF145DA0),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 15),

          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: "Enter Amount",
              prefixText: "₹ ",
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              final amount = double.tryParse(value) ?? 0;

              setState(() {
                isValid = amount > 0;
                grtVal = amount > widget.balance;
              });
            },
          ),

          if (!isValid)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                "Enter an amount greater than 0 ",
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          if (grtVal)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                "Warn : You are entring an amount greater than balance ",
                style: TextStyle(
                  color: Color.fromARGB(255, 250, 134, 2),
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),

        ElevatedButton(
          onPressed: isValid
              ? () {
                  final amount = double.parse(controller.text);

                  Navigator.pop(context, amount);
                  // await handlePaymentUpdate(paymentType, enteredAmount);
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF145DA0),
            foregroundColor: Colors.white,
          ),
          child: const Text("Confirm payment"),
        ),
      ],
    );
  }
}
