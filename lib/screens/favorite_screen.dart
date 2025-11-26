import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/amiibo_model.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => FavoriteScreenState();
}

class FavoriteScreenState extends State<FavoriteScreen> {
  List<Amiibo> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> favList = prefs.getStringList('favorites') ?? [];
    
    setState(() {
      _favorites = favList.map((item) => Amiibo.fromJson(jsonDecode(item))).toList();
    });
  }

  void refresh() {
    _loadFavorites();
  }

  void _removeFavorite(int index) async {
    final deletedItem = _favorites[index];
    
    setState(() {
      _favorites.removeAt(index);
    });

    final prefs = await SharedPreferences.getInstance();
    List<String> newFavList = _favorites.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('favorites', newFavList);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${deletedItem.name} dihapus dari favorit')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorite Amiibo"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: _favorites.isEmpty
          ? const Center(child: Text("Belum ada favorit"))
          : ListView.builder(
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final amiibo = _favorites[index];
                return Dismissible(
                  key: Key(amiibo.head + amiibo.tail),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    _removeFavorite(index);
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: ListTile(
                      leading: Image.network(
                        amiibo.image, 
                        width: 50,
                        errorBuilder: (ctx, _, __) => const Icon(Icons.broken_image),
                      ),
                      title: Text(amiibo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(amiibo.gameSeries),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => DetailScreen(amiibo: amiibo)),
                        );
                        _loadFavorites();
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}