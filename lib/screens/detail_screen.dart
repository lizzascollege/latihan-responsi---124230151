import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/amiibo_model.dart';

class DetailScreen extends StatefulWidget {
  final Amiibo amiibo;

  const DetailScreen({super.key, required this.amiibo});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  void _checkFavoriteStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> favorites = prefs.getStringList('favorites') ?? [];
    
    bool found = false;
    for (var item in favorites) {
      Map<String, dynamic> jsonMap = jsonDecode(item);
      if (jsonMap['head'] == widget.amiibo.head && jsonMap['tail'] == widget.amiibo.tail) {
        found = true;
        break;
      }
    }
    
    if (mounted) {
      setState(() {
        isFavorite = found;
      });
    }
  }

  void _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> favorites = prefs.getStringList('favorites') ?? [];
    
    if (isFavorite) {
      favorites.removeWhere((item) {
        Map<String, dynamic> jsonMap = jsonDecode(item);
        return jsonMap['head'] == widget.amiibo.head && jsonMap['tail'] == widget.amiibo.tail;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Dihapus dari favorit")),
      );
    } else {
      String amiiboJson = jsonEncode(widget.amiibo.toJson());
      favorites.add(amiiboJson);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ditambahkan ke favorit")),
      );
    }

    await prefs.setStringList('favorites', favorites);
    
    if (mounted) {
      setState(() {
        isFavorite = !isFavorite;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.amiibo.name),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            color: Colors.white,
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 300,
              padding: const EdgeInsets.all(20),
              color: Colors.grey[100],
              child: Image.network(
                widget.amiibo.image,
                fit: BoxFit.contain,
                errorBuilder: (ctx, error, _) => const Icon(Icons.broken_image, size: 80),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.amiibo.character,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _buildDetailRow("Game Series", widget.amiibo.gameSeries),
                  _buildDetailRow("Amiibo Series", widget.amiibo.amiiboSeries),
                  _buildDetailRow("Type", widget.amiibo.type),
                  const Divider(height: 30),
                  _buildDetailRow("Head ID", widget.amiibo.head),
                  _buildDetailRow("Tail ID", widget.amiibo.tail),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}