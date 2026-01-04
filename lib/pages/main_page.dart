import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'home_page.dart'; // 稍后创建
import 'dashboard_page.dart'; // 之前写的
import 'profile_page.dart'; // 稍后创建

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // 获取权限
    final userProvider = Provider.of<UserProvider>(context);
    final canSeeReport = userProvider.hasPerm('report:dashboard'); // 假设报表权限码

    // 动态构建页面列表
    final List<Widget> _pages = [
      const HomePage(), // 0: 工作台 (所有人可见)
    ];

    // 如果有报表权限，才显示报表页
    if (canSeeReport) {
      _pages.add(const DashboardPage());
    }

    _pages.add(const ProfilePage()); // 最后: 个人中心 (所有人可见)

    // 重新计算索引，防止数组越界
    // 逻辑：如果只有 2 个页面(Home, Profile)，但 current 是 1(原本是Dashboard)，则需要修正
    // 这里为了简单，我们用 BottomNavigationBarItem 的显隐来控制

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: canSeeReport
            ? [const HomePage(), const DashboardPage(), const ProfilePage()]
            : [const HomePage(), const ProfilePage()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: '工作台'),

          if (canSeeReport)
            const BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: '报表'),

          const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: '我的'),
        ],
      ),
    );
  }
}