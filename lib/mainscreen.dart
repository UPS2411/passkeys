import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final storage = const FlutterSecureStorage();
  List<Map<String, String>> entries = [];
  Set<String> visiblePasswords = {};
  String? selectedEntryId;

  @override
  void initState() {
    super.initState();
    _loadPasswords();
  }

  Future<void> _loadPasswords() async {
    Map<String, String> all = await storage.readAll();
    all.remove("app_pin");
    setState(() {
      entries = all.entries.map((e) {
        final parts = e.value.split("||");
        return {
          "id": e.key,
          "username": parts.isNotEmpty ? parts[0] : "",
          "password": parts.length > 1 ? parts[1] : "",
          "notes": parts.length > 2 ? parts[2] : "",
        };
      }).toList();
    });
  }

  Future<void> _addOrEditEntryDialog({Map<String, String>? entry}) async {
    final notesController = TextEditingController(text: entry?["notes"] ?? "");
    final usernameController =
    TextEditingController(text: entry?["username"] ?? "");
    final passwordController =
    TextEditingController(text: entry?["password"] ?? "");

    await showDialog(
      context: context,
      builder: (context) {
        bool _showPassword = false;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            backgroundColor: Colors.white.withOpacity(0.85),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              entry == null ? "🔑 Add Password" : "✏️ Edit Password",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: notesController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.note),
                      labelText: "Notes",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person),
                      labelText: "ID", // 👈 Displayed as ID
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: !_showPassword,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock),
                      labelText: "Password",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _showPassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () {
                          setState(() {
                            _showPassword = !_showPassword;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.save, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.withOpacity(0.85),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  String id = entry?["id"] ??
                      DateTime.now().millisecondsSinceEpoch.toString();
                  String data =
                      "${usernameController.text}||${passwordController.text}||${notesController.text}";
                  await storage.write(key: id, value: data);
                  Navigator.pop(context);
                  _loadPasswords();
                },
                label: const Text("Save"),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _copyToClipboard(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$label copied")),
    );
  }

  Future<void> _selectEntryDialog({required bool forEdit}) async {
    setState(() => selectedEntryId = null);

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(forEdit ? "Select Entry to Edit" : "Select Entry to Delete"),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final isSelected = selectedEntryId == entry["id"];
                return GestureDetector(
                  onTap: () {
                    setDialogState(() {
                      selectedEntryId = entry["id"];
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: Colors.teal, width: 3)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Notes: ${entry["notes"]}"),
                        Text("ID: ${entry["username"]}"), // 👈 Username shown as ID
                        Text("Password: ${entry["password"]}"),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            if (selectedEntryId != null)
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: forEdit ? Colors.teal : Colors.red),
                  onPressed: () async {
                    final entry = entries
                        .firstWhere((element) => element["id"] == selectedEntryId);
                    Navigator.pop(context);
                    if (forEdit) {
                      _addOrEditEntryDialog(entry: entry);
                    } else {
                      _deleteEntry(entry);
                    }
                  },
                  child: Text(forEdit ? "Edit" : "Delete")),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEntry(Map<String, String> entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Notes: ${entry["notes"]}"),
            Text("ID: ${entry["username"]}"), // 👈 Username shown as ID
            Text("Password: ${entry["password"]}"),
            const SizedBox(height: 12),
            const Text("Are you sure you want to delete this entry?"),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete")),
        ],
      ),
    );

    if (confirmed ?? false) {
      await storage.delete(key: entry["id"]!);
      _loadPasswords();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Entry deleted")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text("Passkeys"),
        actions: [
          IconButton(
            onPressed: () => _selectEntryDialog(forEdit: true),
            icon: const Icon(Icons.edit, color: Colors.white),
            tooltip: "Edit Entry",
          ),
          IconButton(
            onPressed: () => _selectEntryDialog(forEdit: false),
            icon: const Icon(Icons.delete, color: Colors.white),
            tooltip: "Delete Entry",
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: const Icon(Icons.settings, color: Colors.white),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/bg.jpg",
              fit: BoxFit.cover,
            ),
          ),
          entries.isEmpty
              ? const Center(
              child: Text(
                "No passwords saved yet",
                style: TextStyle(color: Colors.white),
              ))
              : ReorderableListView.builder(
            padding: const EdgeInsets.only(top: 90),
            itemCount: entries.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex -= 1;
                final item = entries.removeAt(oldIndex);
                entries.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              final entry = entries[index];
              final isVisible = visiblePasswords.contains(entry["id"]);

              return Card(
                key: ValueKey(entry["id"]),
                color: Colors.white.withOpacity(0.85),
                margin: const EdgeInsets.all(10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((entry["notes"] ?? "").isNotEmpty)
                        Text(
                          entry["notes"]!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        "ID: ${entry["username"]}", // 👈 Username displayed as ID
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        isVisible
                            ? "Password: ${entry["password"]}"
                            : "Password: ${'*' * (entry["password"]?.length ?? 0)}",
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  trailing: Wrap(
                    spacing: 1,
                    children: [
                      IconButton(
                        icon: Icon(isVisible ? Icons.lock_open : Icons.lock),
                        onPressed: () {
                          setState(() {
                            if (isVisible) {
                              visiblePasswords.remove(entry["id"]);
                            } else {
                              visiblePasswords.add(entry["id"]!);
                            }
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.person),
                        onPressed: () => _copyToClipboard(
                            entry["username"] ?? "", "ID"), // 👈 Copies username as ID
                      ),
                      IconButton(
                        icon: const Icon(Icons.key),
                        onPressed: () => _copyToClipboard(
                            entry["password"] ?? "", "Password"),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal.withOpacity(0.7),
        onPressed: () => _addOrEditEntryDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
