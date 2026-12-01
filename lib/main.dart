
import 'package:flutter/material.dart';

void main() {
  runApp(const SmartLoanCalculator());
}

class SmartLoanCalculator extends StatelessWidget {
  const SmartLoanCalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Loan Calculator',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B87),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
      ),
      home: const LoanCalculatorPage(),
    );
  }
}

class LoanCalculatorPage extends StatefulWidget {
  const LoanCalculatorPage({super.key});

  @override
  State<LoanCalculatorPage> createState() =>
      _LoanCalculatorPageState();
}

class _LoanCalculatorPageState extends State<LoanCalculatorPage> {
  final loanController = TextEditingController();
  final rateController = TextEditingController();
  final yearsController = TextEditingController();

  double monthlyPayment = 0;
  double totalPayment = 0;
  double totalInterest = 0;
  bool calculated = false;

  void calculateLoan() {
    final principal = double.tryParse(loanController.text);
    final annualRate = double.tryParse(rateController.text);
    final years = int.tryParse(yearsController.text);

    if (principal == null ||
        annualRate == null ||
        years == null ||
        principal <= 0 ||
        annualRate < 0 ||
        years <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid loan details.'),
        ),
      );
      return;
    }

    final months = years * 12;
    final monthlyRate = annualRate / 100 / 12;

    double payment;

    if (monthlyRate == 0) {
      payment = principal / months;
    } else {
      final factor = powValue(1 + monthlyRate, months);
      payment =
          principal * monthlyRate * factor / (factor - 1);
    }

    setState(() {
      monthlyPayment = payment;
      totalPayment = payment * months;
      totalInterest = totalPayment - principal;
      calculated = true;
    });
  }

  double powValue(double base, int exponent) {
    double result = 1;
    for (int i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }

  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  String money(double value) {
    return '\$${value.toStringAsFixed(2)}';
  }

  @override
  void dispose() {
    loanController.dispose();
    rateController.dispose();
    yearsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Loan Calculator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF176B87),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Calculate Your Loan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter your loan details to estimate your monthly payment.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 25),

            inputField(
              label: 'Loan Amount',
              hint: 'e.g. 100000',
              controller: loanController,
              icon: Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(height: 18),

            inputField(
              label: 'Annual Interest Rate (%)',
              hint: 'e.g. 5.5',
              controller: rateController,
              icon: Icons.percent,
            ),
            const SizedBox(height: 18),

            inputField(
              label: 'Loan Term (Years)',
              hint: 'e.g. 20',
              controller: yearsController,
              icon: Icons.calendar_month_outlined,
            ),
            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: calculateLoan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176B87),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Calculate Loan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            if (calculated) ...[
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF176B87),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Monthly Payment',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      money(monthlyPayment),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              resultCard('Total Payment', money(totalPayment)),
              resultCard('Total Interest', money(totalInterest)),
            ],
          ],
        ),
      ),
    );
  }

  Widget resultCard(String title, String value) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
