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
    "https://script.google.com/macros/s/AKfycbxVQXKpy1aJmLhj3SovHoExCQ7HGqZgWUzmE1b4DREfUKeXbep7QFdIGgKO6nb-7jYjVg/exec"; // Replace with deployed script URL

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
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SearchPage(),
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
    return Scaffold(
      appBar: AppBar(title: Text("Cable Customer Search")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Search form
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(
                    controller: tokenController,
                    decoration: InputDecoration(labelText: "Token"),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    key: ValueKey('area-$selectedArea'),
                    initialValue: selectedArea,
                    items: areaList.toSet().map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue == null) return;
                      setState(() => selectedArea = newValue);
                      debugPrint("Selected filter: $selectedArea");
                    },
                    decoration: InputDecoration(
                      labelText: "Area",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    key: ValueKey('agent-$selectedAgent'),
                    initialValue: selectedAgent,
                    items: agentList.toSet().map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue == null) return;
                      setState(() => selectedAgent = newValue);
                      debugPrint("Selected filter: $selectedAgent");
                    },
                    decoration: InputDecoration(
                      labelText: "Agent",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  SizedBox(height: 5),
                  TextField(
                    controller: cblIdController,
                    decoration: InputDecoration(labelText: "Cbl Id"),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(labelText: "Name"),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    key: ValueKey('mso-$selectedMso'),
                    initialValue: selectedMso,
                    items: msoList.toSet().map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue == null) return;
                      setState(() => selectedMso = newValue);
                      debugPrint("Selected filter: $selectedMso");
                    },
                    decoration: InputDecoration(
                      labelText: "MSO",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 5),
                  TextField(
                    controller: stbNoController,
                    decoration: InputDecoration(labelText: "STB No"),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    key: ValueKey('package-$selectedPackage'),
                    initialValue: selectedPackage,
                    items: packageList.toSet().map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue == null) return;
                      setState(() => selectedPackage = newValue);
                      debugPrint("Selected filter: $selectedPackage");
                    },
                    decoration: InputDecoration(
                      labelText: "Package",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 5),
                  TextField(
                    controller: phoneController,
                    decoration: InputDecoration(labelText: "Phone"),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    key: ValueKey('boxStatus-$selectedBoxStatus'),
                    initialValue: selectedBoxStatus,
                    items: boxStatusList.toSet().map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue == null) return;
                      setState(() => selectedBoxStatus = newValue);
                      debugPrint("Selected filter: $selectedBoxStatus");
                    },
                    decoration: InputDecoration(
                      labelText: "Box Status",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    key: ValueKey('payStatus-$selectedPayStatus'),
                    initialValue: selectedPayStatus,
                    items: payStatusList.toSet().map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue == null) return;
                      setState(() => selectedPayStatus = newValue);
                      debugPrint("Selected filter: $selectedPayStatus");
                    },
                    decoration: InputDecoration(
                      labelText: "Payment Status",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  // Add spacing before buttons
                  SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: clearFields,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: Text("Clear"),
                      ),
                      SizedBox(width: 16), // spacing between buttons
                      ElevatedButton(onPressed: search, child: Text("Search")),
                      ElevatedButton(
                        onPressed: getIdToken,
                        child: const Text("Sign in with Google"),
                      ),
                    ],
                  ),

                  // Loading indicator
                  if (isLoading)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                ],
              ),
            ),
            // Results
            results.isEmpty
                ? Text("No results")
                : ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: results.length - 1,
                    itemBuilder: (context, index) {
                      final row = results[index + 1]; // skip header
                      return Card(
                        child: ListTile(
                          title: Text("${row[1]} - ${row[3]}"),
                          subtitle: Text(
                            "Prev Bal : ${row[13]}, Final Amt: ${row[14]}, Status: ${row[18]}",
                          ),
                          trailing: Text("Balance: ${row[17]}"),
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
                        ),
                      );
                    },
                  ),
          ],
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
  List<dynamic> get row => widget.row;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _paymentUpdated);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("Details"),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _paymentUpdated),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Other fields table
              Table(
                columnWidths: const {
                  0: IntrinsicColumnWidth(),
                  1: FlexColumnWidth(),
                },
                border: TableBorder.all(color: Colors.grey),
                children: [
                  _buildRow("Cbl Id", row[1]),
                  _buildRow("Name", row[3]),
                  _buildRow("MSO", row[4]),
                  _buildRow("STB No.", row[5]),
                  _buildRow("Pack", row[6]),
                  _buildRow("Phone No.", row[7]),
                  _buildRow("Extra Pack", row[8]),
                  _buildRow("EC Amt", row[9]),
                  _buildRow("Pack Amt", row[10]),
                  _buildRow("Extra Pack Amt", row[11]),
                  _buildRow("Disc", row[12]),
                  _buildRow("Prev Bal", row[13]),
                  _buildRow("Final Amt", row[14]),
                  _buildRow("Cash Collected Amt", row[15]),
                  _buildRow("Onine Collected Amt", row[16]),
                  _buildRow("Balance", row[17]),
                  _buildRow("Status", row[18]),
                ],
              ),

              SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isPaymentFlowActive
                          ? null
                          : () => startPayment("Pay Cash"),
                      child: const Text("Pay Cash"),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isPaymentFlowActive
                          ? null
                          : () => startPayment("Pay Online"),
                      child: const Text("Pay Online"),
                    ),
                  ),
                ],
              ),
            ],
          ),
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

  TableRow _buildRow(String field, dynamic value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(field, style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(value?.toString() ?? "", softWrap: true),
        ),
      ],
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
      title: Text(widget.paymentType),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Balance: ₹${widget.balance.toStringAsFixed(2)}"),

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
          child: const Text("Update"),
        ),
      ],
    );
  }
}
