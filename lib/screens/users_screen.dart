import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/user_repository.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _client = http.Client();
  late final _repository = UserRepository(_client);
  late Future<UsersResult> _future;

  @override
  void initState() {
    super.initState();
    // Future створюється тут, а не в build, щоб запит не повторювався.
    _future = _repository.getUsers();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = _repository.getUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Користувачі'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
        ],
      ),
      body: FutureBuilder<UsersResult>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _reload,
                    child: const Text('Повторити'),
                  ),
                ],
              ),
            );
          }
          final result = snapshot.requireData;
          if (result.users.isEmpty) {
            return const Center(child: Text('Список порожній'));
          }
          return Column(
            children: [
              if (result.fromCache)
                const ListTile(
                  leading: Icon(Icons.cloud_off),
                  title: Text('Офлайн: показано збережені дані'),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: result.users.length,
                  itemBuilder: (context, i) {
                    final user = result.users[i];
                    return ListTile(
                      title: Text(user.name),
                      subtitle: Text(
                        '${user.email}\n'
                        '${user.address.city}, ${user.address.street}',
                      ),
                      isThreeLine: true,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
