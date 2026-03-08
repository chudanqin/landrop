import 'package:flutter/material.dart';
import 'package:landrop/send_page.dart';

class PersonalPage extends StatefulWidget {
  const PersonalPage({super.key});

  @override
  State<PersonalPage> createState() => _PersonalPageState();
}

class _PersonalPageState extends State<PersonalPage> {
  final List<_PersonalPageItem> _items = [
    _PersonalPageItem(
      title: 'Share Files',
      action: (context) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const SendPage(initialPath: null), // 目标页面
          ),
        );
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Me')),
      body: ListView.separated(
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(child: Text('$index')),
            title: Text(_items[index].title),
            isThreeLine: true,
            subtitle: Text('123'),
            onTap: () {
              // ScaffoldMessenger.of(context).showSnackBar(
              //   SnackBar(content: Text('点击了 ${_items[index]}')),
              // );
              _items[index].action(context);
            },
          );
        },
      ),
    );
  }
}

class _PersonalPageItem {
  final String title;

  final void Function(BuildContext) action;

  _PersonalPageItem({required this.title, required this.action});
}
