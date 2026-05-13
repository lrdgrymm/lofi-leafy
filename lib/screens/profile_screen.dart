import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  const ProfileScreen({Key? key, required this.userName}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> _history = [];
  List<String> _customQuotes = [];
  final TextEditingController _quoteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final history = await StorageService.getFocusHistory();
    final quotes = await StorageService.getCustomQuotes();
    setState(() {
      _history = history.reversed.toList(); // newest first
      _customQuotes = quotes;
    });
  }

  void _addQuote() async {
    final quote = _quoteController.text.trim();
    if (quote.isNotEmpty) {
      await StorageService.addCustomQuote(quote);
      _quoteController.clear();
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quote added!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, ${widget.userName}!', style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            
            // Custom Quotes Section
            Text('Your Custom Quotes', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _quoteController,
                    decoration: const InputDecoration(
                      hintText: "Add a quote...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.green, size: 40),
                  onPressed: _addQuote,
                )
              ],
            ),
            const SizedBox(height: 10),
            if (_customQuotes.isEmpty)
              const Text("No custom quotes yet.", style: TextStyle(color: Colors.grey))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _customQuotes.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.format_quote, color: Colors.green),
                      title: Text(_customQuotes[index], style: GoogleFonts.playfairDisplay(fontSize: 16)),
                    ),
                  );
                },
              ),
              
            const SizedBox(height: 40),
            
            // History Section
            Text('Focus History', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (_history.isEmpty)
              const Text("No focus sessions yet.", style: TextStyle(color: Colors.grey))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  final session = _history[index];
                  final date = DateTime.parse(session['date']);
                  final formattedDate = DateFormat('MMM d, yyyy - h:mm a').format(date);
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.timer, color: Colors.orange),
                      title: Text('${session['duration']} minutes'),
                      subtitle: Text(formattedDate),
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
