import 'package:flutter/material.dart';
import '../utils/http_client.dart';

// 定义一个回调：每行长什么样？
typedef ItemBuilder<T> = Widget Function(BuildContext context, T item);

class BaseListPage<T> extends StatefulWidget {
  final String title;
  final String apiUrl; // 接口地址
  final ItemBuilder<T> itemBuilder; // 列表项渲染器
  final Map<String, dynamic>? extraParams; // 额外参数

  const BaseListPage({
    super.key,
    required this.title,
    required this.apiUrl,
    required this.itemBuilder,
    this.extraParams,
  });

  @override
  State<BaseListPage> createState() => _BaseListPageState<T>();
}

class _BaseListPageState<T> extends State<BaseListPage<T>> {
  List<T> _dataList = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // 加载数据
  Future<void> _loadData() async {
    try {
      // 组装参数
      Map<String, dynamic> params = {
        'page': 1,
        'size': 100, // 移动端偷懒先不做分页加载，一次拉100条
        'keyword': _searchController.text, // 假设后端通用搜索参叫 keyword 或 orderNo
        ...?widget.extraParams, // 合并额外参数
      };

      // 针对不同接口稍微适配一下参数名 (根据实际后端逻辑调整)
      if (widget.apiUrl.contains('sales') || widget.apiUrl.contains('purchase')) {
        params['orderNo'] = _searchController.text; // 单据接口用 orderNo 搜
      }

      final res = await HttpClient.instance.get(widget.apiUrl, queryParameters: params);

      // 兼容后端返回结构：有的返回 list，有的返回 { records: [] }
      List rawList = [];
      if (res.data['data'] is List) {
        rawList = res.data['data'];
      } else if (res.data['data']['records'] is List) {
        rawList = res.data['data']['records'];
      }

      setState(() {
        _dataList = List<T>.from(rawList);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      print("加载失败: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // 1. 搜索栏
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '请输入关键词搜索...',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    setState(() => _loading = true);
                    _loadData();
                  },
                ),
              ),
              onSubmitted: (_) {
                setState(() => _loading = true);
                _loadData();
              },
            ),
          ),

          // 2. 列表区域
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _dataList.isEmpty
                ? const Center(child: Text("暂无数据", style: TextStyle(color: Colors.grey)))
                : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.separated(
                padding: const EdgeInsets.all(10),
                itemCount: _dataList.length,
                separatorBuilder: (c, i) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  return widget.itemBuilder(context, _dataList[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}