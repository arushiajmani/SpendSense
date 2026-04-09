import 'package:flutter/material.dart';
import '../services/mock_ml_service.dart';
import '../services/transaction_service.dart';
import '../models/transaction.dart';
import '../models/impulse_radar.dart';
import '../widgets/positive_friction_dialog.dart';
import '../screens/budget_goals_screen.dart';
import 'manual_entry_screen.dart';
import 'upload_passbook_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final MockMLService _mlService = MockMLService();
  List<Transaction> _transactions = [];
  ImpulseRadar? _radar;
  Map<String, dynamic> _patterns = {};
  Map<String, dynamic> _budget = {};
  List<int> _monthlyTrend = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final mockTxns = await _mlService.getTransactions();
    TransactionService().init(mockTxns);
    final transactions = await _mlService.getTransactions();
    final radar = await _mlService.getImpulseRadar();
    final patterns = await _mlService.getBehavioralPatterns();
    final budget = await _mlService.getBudget();
    final trend = await _mlService.getMonthlyTrend();

    setState(() {
      _transactions = transactions;
      _radar = radar;
      _patterns = patterns;
      _budget = budget;
      _monthlyTrend = trend;
      _loading = false;
    });
  }

  void _showPauseDialog() {
    showDialog(
      context: context,
      builder: (ctx) => PositiveFrictionDialog(
        title: 'Impulse Alert!',
        message: 'You\'ve spent ₹${_patterns['late_night_impulse']?['total_last_week'] ?? '1500'} on late-night food this week.',
        goalReminder: 'Remember your saving goal: ${_budget['goal_name'] ?? 'Thailand Trip'} (${(_budget['goal_progress'] * 100).toInt()}% achieved)',
        onContinue: () {
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Proceeded with purchase. Stay mindful!')),
          );
        },
        onCancel: () => Navigator.pop(ctx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final totalSpent = _transactions.fold(0.0, (sum, t) => sum + t.amount);
    final impulseCount = _transactions.where((t) => t.isImpulse).length;
    final weekendSpike = _patterns['weekend_spike'];
    final lateNight = _patterns['late_night_impulse'];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Hello!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const Text('Here\'s your financial snapshot', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: IconButton(
                      icon: const Icon(Icons.notifications_none, color: Colors.white),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Stats Row
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard('Total Spent', '₹${totalSpent.toInt()}', Colors.white, Colors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard('Impulse Alerts', '$impulseCount', Colors.white, Colors.red),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Behavior analysis banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.psychology, color: Colors.purple),
                    const SizedBox(width: 8),
                    const Text('Behavioral Analysis', style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text('+32% vs last week', style: TextStyle(color: Colors.green.shade700)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Budget & Goal row
              Row(
                children: [
                  Expanded(child: _buildProgressCard('Monthly Budget', '₹${_budget['monthly_budget']}', 0.75, Colors.orange)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildProgressCard('Savings Goal', '₹${_budget['saved_so_far']}', 0.56, Colors.green)),
                ],
              ),
              const SizedBox(height: 16),

              // This Week's Spend header
              const Text('This Week\'s Spend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // Category spending list (top 3 recent)
              ..._transactions.take(3).map((txn) => _buildSpendingItem(txn)),
              const SizedBox(height: 16),

              // Alert cards
              if (weekendSpike != null)
                _buildAlertCard(
                  icon: Icons.weekend,
                  title: 'Weekend Spending Spike',
                  description: '${weekendSpike['percentage_increase']}% More Spent on Weekends',
                  color: Colors.orange,
                ),
              if (lateNight != null)
                _buildAlertCard(
                  icon: Icons.nightlight_round,
                  title: 'Late-Night Cravings',
                  description: '₹${lateNight['total_last_week']} Spent After 11PM',
                  color: Colors.deepPurple,
                ),
              const SizedBox(height: 16),

              // Goal Progress (Vacation Fund + New Laptop)
              Row(
                children: [
                  Expanded(child: _buildGoalCard('Vacation Fund', _budget['vacation_fund'], _budget['vacation_target'], Colors.teal)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildGoalCard('New Laptop', _budget['new_laptop_saved'], _budget['laptop_target'], Colors.indigo)),
                ],
              ),
              const SizedBox(height: 16),

              // Impulse Radar & Pause & Reflect
              _buildImpulseRadarCard(_radar!),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showPauseDialog,
                      icon: const Icon(Icons.pause_circle_outline),
                      label: const Text('Pause & Reflect'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (ctx) => const BudgetGoalsScreen()),
                        );
                      },
                      icon: const Icon(Icons.flag),
                      label: const Text('Goal Progress'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Monthly Trend chart with month labels
              const Text('Monthly Trend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(_monthlyTrend.length, (index) {
                    final value = _monthlyTrend[index];
                    final height = (value / 30000) * 100;
                    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                    final monthName = index < monthNames.length ? monthNames[index] : 'M${index+1}';
                    return Column(
                      children: [
                        Container(
                          width: 30,
                          height: height.clamp(10.0, 150.0),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(monthName, style: const TextStyle(fontSize: 10)),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('Manual Entry'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ManualEntryScreen()));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.upload_file),
                    title: const Text('Upload Passbook'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadPassbookScreen()));
                    },
                  ),
                ],
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  // ========== Helper methods ==========
  Widget _buildStatCard(String title, String value, Color bgColor, Color accent) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)]),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildProgressCard(String title, String amount, dynamic progress, Color color) {
    final prog = (progress is int) ? progress.toDouble() : (progress as double).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(amount, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: prog, backgroundColor: Colors.grey.shade200, color: color),
        ],
      ),
    );
  }

  Widget _buildSpendingItem(Transaction txn) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(txn.category.icon, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(txn.merchant, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(txn.category.displayName, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Text(txn.formattedAmount, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAlertCard({required IconData icon, required String title, required String description, required Color color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                Text(description, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8))),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 16, color: color),
        ],
      ),
    );
  }

  Widget _buildGoalCard(String name, dynamic saved, dynamic target, Color color) {
    final savedDouble = (saved is int) ? saved.toDouble() : saved;
    final targetDouble = (target is int) ? target.toDouble() : target;
    final progress = (savedDouble / targetDouble).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('₹${savedDouble.toInt()} / ₹${targetDouble.toInt()}', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: progress, backgroundColor: Colors.grey.shade200, color: color),
          const SizedBox(height: 4),
          Text('${(progress * 100).toInt()}% to $name!', style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildImpulseRadarCard(ImpulseRadar radar) {
    Color riskColor;
    if (radar.currentRiskScore > 70) riskColor = Colors.red;
    else if (radar.currentRiskScore > 40) riskColor = Colors.orange;
    else riskColor = Colors.green;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [riskColor.withOpacity(0.2), riskColor.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('Impulse Radar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text('Risk Score: ${radar.currentRiskScore}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text('Level: ${radar.riskLevel}', style: TextStyle(color: riskColor, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Top trigger: ${radar.topTrigger}', style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}