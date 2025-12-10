import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  String _result = 'Tap button to test API';
  bool _isLoading = false;

  Future<void> _testSearchAPI() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing search API...';
    });

    try {
      final url = 'https://omdbapi.com/?s=harry&apikey=35882e11';
      print('Testing URL: $url');

      final response = await http.get(Uri.parse(url));

      print('Status Code: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['Response'] == 'True') {
          setState(() {
            _result =
                ' SUCCESS!\n\nFound ${data['totalResults']} movies\n\nFirst movie: ${data['Search'][0]['Title']}';
          });
        } else {
          setState(() {
            _result = 'API Error: ${data['Error']}';
          });
        }
      } else {
        setState(() {
          _result = 'HTTP Error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _result = ' Exception: $e';
      });
      print('Exception: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _testDetailAPI() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing detail API...';
    });

    try {
      final url = 'https://omdbapi.com/?i=tt1201607&apikey=35882e11';
      print('Testing URL: $url');

      final response = await http.get(Uri.parse(url));

      print('Status Code: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['Response'] == 'True') {
          setState(() {
            _result =
                'SUCCESS!\n\nTitle: ${data['Title']}\nYear: ${data['Year']}\nRating: ${data['imdbRating']}\nPlot: ${data['Plot']}';
          });
        } else {
          setState(() {
            _result = 'API Error: ${data['Error']}';
          });
        }
      } else {
        setState(() {
          _result = 'HTTP Error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _result = 'Exception: $e';
      });
      print('Exception: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Test'),
        backgroundColor: const Color(0xFFE50914),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _testSearchAPI,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                padding: const EdgeInsets.all(16),
              ),
              child: const Text(
                'Test Search API',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _testDetailAPI,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.all(16),
              ),
              child: const Text(
                'Test Detail API',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 32),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      _result,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
