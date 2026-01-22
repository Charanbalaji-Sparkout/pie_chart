import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pie_chart/api/api_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

List<pieData> chartData = [];
bool isLoading = true;

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Piechart')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  height: 300,
                  child: SfCircularChart(
                    title: ChartTitle(text: 'User Stats'),
                    palette: [
                      Colors.red,
                      Colors.blue,
                      Colors.green,
                      Colors.yellow,
                      Colors.black,
                    ],
                    legend: Legend(isVisible: true),
                    series: [
                      PieSeries<pieData, String>(
                        dataSource: chartData,
                        xValueMapper: (pieData data, _) => data.xData,
                        yValueMapper: (pieData data, _) => data.yData,
                        dataLabelSettings: DataLabelSettings(isVisible: true),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 350,
                  child: SfCartesianChart(
                    title: ChartTitle(text: 'Age Stats'),
                    primaryXAxis: const CategoryAxis(),
                    legend: Legend(isVisible: true),
                    palette: [
                      Colors.black,
                    ],
                    series: [
                      LineSeries<pieData, int>(
                        legendItemText: 'Age',
                        dataSource: chartData,
                        xValueMapper: (pieData data, int index) => index,
                        yValueMapper: (pieData data, _) => data.yData,
                        dataLabelSettings: DataLabelSettings(isVisible: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void fetchUsers() async {
    try {
      setState(() => isLoading = true);

      const url = 'https://dummyjson.com/users?limit=5';
      final uri = Uri.parse(url);
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final body = response.body;
        final json = jsonDecode(body);
        final users = json['users'] as List<dynamic>;

        final transformed = users.map((e) {
          final user = User.fromJson(e as Map<String, dynamic>);
          return pieData(xData: user.firstname, yData: user.age);
        }).toList();

        setState(() {
          chartData = transformed;
        });
      }
    } catch (e) {
      debugPrint('Error fetching users: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}

class pieData {
  final String xData;
  final num yData;

  pieData({required this.xData, required this.yData});
}
