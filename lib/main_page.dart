import 'package:flutter/material.dart';
import 'package:landrop/personal_page.dart';

class MainPage extends StatefulWidget {

  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();

}

class _MainPageState extends State<MainPage> {

  int _currentIndex = 0;

  // 注意：这里直接放 Widget，如果是复杂页面建议用 PageStorage 或 Key 保持状态
  final List<Widget> _pages = [
    const Center(child: Text('首页内容')), // 第2页：占位
    const PersonalPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // body: _pages[_currentIndex],
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      
      // 底部导航栏
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          // 点击时更新索引，触发 rebuild
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed, // 固定模式，适合3-5个项
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }

}