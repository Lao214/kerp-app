import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // 图表库
import '../utils/http_client.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // 定义数据模型 (简单 Map 即可，严格点应该写个 Class)
  Map<String, dynamic> _data = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final res = await HttpClient.instance.get('/report/dashboard');
      setState(() {
        _data = res.data['data'];
        _loading = false;
      });
    } catch (e) {
      print(e); // 实际可以弹窗提示
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("企业经营看板"),
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _fetchData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. 顶部数据卡片网格
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: [
                _buildCard("今日销售", "¥${_data['todaySales']}", Colors.redAccent, Icons.trending_up),
                _buildCard("今日采购", "¥${_data['todayPurchase']}", Colors.orange, Icons.shopping_cart),
                _buildCard("库存总数", "${_data['totalStock']}", Colors.blue, Icons.inventory_2),
                _buildCard("累计销售", "¥${_data['totalSales']}", Colors.green, Icons.attach_money),
                _buildCard("今日毛利", "¥${_data['todayProfit']}", Colors.amber, Icons.monetization_on), // 在 _buildCard 列表里增加
              ],
            ),
            const SizedBox(height: 20),

            // 2. 趋势图容器
            const Text("近7天采销趋势", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              height: 300,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
              ),
              child: _buildChart(),
            ),
          ],
        ),
      ),
    );
  }

  // 构建小卡片 Widget
  Widget _buildCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: TextStyle(color: Colors.grey[700], fontSize: 12)),
        ],
      ),
    );
  }

  // 构建折线图 Widget (使用 fl_chart)
  Widget _buildChart() {
    List<dynamic> sales = _data['salesTrend'] ?? [];
    List<dynamic> purchase = _data['purchaseTrend'] ?? [];

    // 把数据转成 FlSpot
    List<FlSpot> salesSpots = sales.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.toDouble())).toList();
    List<FlSpot> purchaseSpots = purchase.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.toDouble())).toList();

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false), // 偷懒不写坐标轴文字了
        borderData: FlBorderData(show: true, border: Border.all(color: const Color(0xff37434d), width: 1)),
        lineBarsData: [
          LineChartBarData(spots: salesSpots, isCurved: true, color: Colors.redAccent, barWidth: 3),
          LineChartBarData(spots: purchaseSpots, isCurved: true, color: Colors.blueAccent, barWidth: 3),
        ],
      ),
    );
  }
}