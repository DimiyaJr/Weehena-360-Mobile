import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../utils/constants.dart';
import '../../utils/csv_export.dart';
import '../../utils/formatters.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/common/stock_indicator.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  DateTimeRange _range = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTab(0));
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
        _loadTab(_tabController.index);
      }
    });
  }

  Future<void> _loadTab(int index) async {
    final report = context.read<ReportProvider>();
    switch (index) {
      case 0:
        await report.loadSalesReport(_range.start, _range.end);
      case 1:
        await report.loadTopProducts();
      case 2:
        await report.loadLowStock();
      case 3:
        await report.loadDayEndReport();
    }
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() => _range = picked);
      await _loadTab(_tabController.index);
    }
  }

  Future<void> _exportSales() async {
    final rows = context.read<ReportProvider>().salesReport;
    await CsvExport.shareCsv(
      fileName: 'sales_report.csv',
      headers: ['Date', 'Orders', 'Revenue', 'Items Sold'],
      rows: rows
          .map((r) => [
                AppFormatters.date(r.date),
                '${r.orderCount}',
                r.revenue.toStringAsFixed(2),
                r.itemsSold.toStringAsFixed(2),
              ])
          .toList(),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final report = context.watch<ReportProvider>();
    final role = context.watch<AuthProvider>().user?.role ?? '';
    final canExport = RolePermissions.canExportReports(role);
    final isSalesRep = role == UserRoles.salesRep;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            const Tab(text: 'Sales'),
            const Tab(text: 'Top Products'),
            const Tab(text: 'Low Stock'),
            Tab(text: isSalesRep ? 'Day End' : 'Day End'),
          ],
        ),
        actions: [
          if (_tabController.index == 0)
            IconButton(
              icon: const Icon(Icons.date_range),
              onPressed: _pickDateRange,
            ),
          if (canExport && _tabController.index == 0)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _exportSales,
            ),
        ],
      ),
      body: report.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _SalesTab(report: report),
                _TopProductsTab(report: report),
                _LowStockTab(report: report),
                _DayEndTab(report: report),
              ],
            ),
    );
  }
}

class _SalesTab extends StatelessWidget {
  const _SalesTab({required this.report});
  final ReportProvider report;

  @override
  Widget build(BuildContext context) {
    if (report.salesReport.isEmpty) {
      return const Center(child: Text('No sales data for selected range'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: report.salesReport.length,
      itemBuilder: (_, i) {
        final row = report.salesReport[i];
        return Card(
          child: ListTile(
            title: Text(AppFormatters.date(row.date)),
            subtitle: Text('${row.orderCount} orders'),
            trailing: Text(
              AppFormatters.currency(row.revenue),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }
}

class _TopProductsTab extends StatelessWidget {
  const _TopProductsTab({required this.report});
  final ReportProvider report;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: report.topProducts.length,
      itemBuilder: (_, i) {
        final p = report.topProducts[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(p.productName),
            subtitle: Text('Sold: ${p.quantitySold.toStringAsFixed(0)}'),
            trailing: Text(AppFormatters.currency(p.revenue)),
          ),
        );
      },
    );
  }
}

class _LowStockTab extends StatelessWidget {
  const _LowStockTab({required this.report});
  final ReportProvider report;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: report.lowStock.length,
      itemBuilder: (_, i) {
        final p = report.lowStock[i];
        return Card(
          child: ListTile(
            title: Text(p.name),
            subtitle: Text('${p.stockQuantity} ${p.unit} remaining'),
            trailing: StockIndicator(level: p.stockLevel),
          ),
        );
      },
    );
  }
}

class _DayEndTab extends StatelessWidget {
  const _DayEndTab({required this.report});
  final ReportProvider report;

  @override
  Widget build(BuildContext context) {
    final d = report.dayEndReport;
    if (d == null) return const Center(child: Text('No day-end data'));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StatCard('Date', AppFormatters.date(d.date)),
        _StatCard('Orders Completed', '${d.ordersCompleted}'),
        _StatCard('Total Revenue', AppFormatters.currency(d.totalRevenue)),
        _StatCard('Cash Collected', AppFormatters.currency(d.cashCollected)),
        _StatCard(
          'Pending Collections',
          AppFormatters.currency(d.pendingCollections),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
