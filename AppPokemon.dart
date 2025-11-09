import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http; 

const String pokeApiUrl = 'https://pokeapi.co/api/v2/pokemon/?offset=0&limit=5000';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Lista de Pokémon Simples',
      debugShowCheckedModeBanner: false,
      home: PokemonListScreen(),
    );
  }
}

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  List<String> _pokemonNames = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPokemon();
  }

  Future<void> _fetchPokemon() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(Uri.parse(pokeApiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> results = data['results'];

        setState(() {
          _pokemonNames = results.map<String>((item) {
            String name = item['name'] as String;
            if (name.isNotEmpty) {
                return name.substring(0, 1).toUpperCase() + name.substring(1);
            }
            return 'Desconhecido';
          }).toList();
        });
      } else {
        throw Exception('Falha ao carregar Pokémon. Código: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = 'Erro: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista Simples de Pokémon'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPokemon,
            tooltip: 'Recarregar',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Text(
          'Ocorreu um erro: $_error',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    return ListView.builder(
      itemCount: _pokemonNames.length,
      itemBuilder: (context, index) {
        final pokemonName = _pokemonNames[index];
        final pokemonNumber = index + 1;

        return ListTile(
          leading: Text('$pokemonNumber.'), 
          title: Text(pokemonName),
        );
      },
    );
  }
}
