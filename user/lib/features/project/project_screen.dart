import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../core/utils/currency_formatter.dart';

class ProjectScreen extends StatefulWidget {
  const ProjectScreen({super.key});

  @override
  State<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends State<ProjectScreen> {
  final List<Map<String, dynamic>> _projects = [
    {
      'name': 'Renovasi Rumah',
      'location': 'Jl. Merdeka No. 45, Malang',
      'budget': 50000000.0,
      'spent': 22500000.0,
      'progress': 0.45,
      'emoji': '🏠',
      'color': 0xFF0D6B47,
      'materials': 8,
      'bought': 3,
    },
    {
      'name': 'Pembangunan Ruko',
      'location': 'Jl. Raya Diponegoro No. 12',
      'budget': 150000000.0,
      'spent': 90000000.0,
      'progress': 0.6,
      'emoji': '🏢',
      'color': 0xFF1A4A8A,
      'materials': 15,
      'bought': 9,
    },
  ];

  static const List<int> _palette = [
    0xFF0D6B47,
    0xFF1A4A8A,
    0xFFB25D00,
    0xFF7A3FD1,
    0xFFB82626,
  ];
  static const List<String> _emojis = ['🏠', '🏢', '🏗️', '🧱', '🔧'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Proyek Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _showAddProjectDialog(context),
          ),
        ],
      ),
      body: _projects.isEmpty
          ? _buildEmpty(context)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _projects.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) =>
                  _projectCard(context, _projects[index]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddProjectDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Proyek Baru',
          style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _projectCard(BuildContext context, Map<String, dynamic> project) {
    final progress = (project['progress'] as double).clamp(0.0, 1.0);
    final budget = (project['budget'] as num).toDouble();
    final spent = (project['spent'] as num).toDouble();
    final color = Color(project['color'] as int);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    project['emoji'] as String,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project['name'] as String, style: AppTextStyles.h4),
                    Text(
                      project['location'] as String,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textHint,
                ),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearPercentIndicator(
            lineHeight: 10,
            percent: progress,
            backgroundColor: AppColors.border,
            progressColor: color,
            barRadius: const Radius.circular(5),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress: ${(progress * 100).toInt()}%',
                style: AppTextStyles.labelMedium.copyWith(color: color),
              ),
              Text(
                '${project['bought']}/${project['materials']} material dibeli',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Budget', style: AppTextStyles.caption),
                      Text(
                        CurrencyFormatter.format(budget),
                        style: AppTextStyles.labelMedium,
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 32, color: AppColors.border),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Terpakai', style: AppTextStyles.caption),
                        Text(
                          CurrencyFormatter.format(spent),
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          MKButton(
            label: 'Lihat Detail',
            type: MKButtonType.ghost,
            size: MKButtonSize.medium,
            onPressed: () => _showProjectDetail(context, project),
          ),
        ],
      ),
    );
  }

  void _showProjectDetail(BuildContext context, Map<String, dynamic> project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        final budget = (project['budget'] as num).toDouble();
        final spent = (project['spent'] as num).toDouble();
        final remaining = budget - spent;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Color(project['color'] as int),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        project['emoji'] as String,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project['name'] as String,
                          style: AppTextStyles.h3,
                        ),
                        Text(
                          project['location'] as String,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _detailRow('Budget', CurrencyFormatter.format(budget)),
              _detailRow('Terpakai', CurrencyFormatter.format(spent)),
              _detailRow(
                'Sisa Anggaran',
                CurrencyFormatter.format(remaining > 0 ? remaining : 0),
              ),
              _detailRow(
                'Material dibeli',
                '${project['bought']}/${project['materials']}',
              ),
              const SizedBox(height: 20),
              MKButton(
                label: 'Tutup',
                type: MKButtonType.primary,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.labelMedium),
          Text(
            value,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddProjectDialog(BuildContext context) {
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final budgetController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: StatefulBuilder(
          builder: (_, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Buat Proyek Baru', style: AppTextStyles.h3),
                const SizedBox(height: 16),
                _formField(
                  'Nama Proyek',
                  'contoh: Renovasi Rumah',
                  controller: nameController,
                ),
                const SizedBox(height: 12),
                _formField(
                  'Lokasi',
                  'Alamat proyek',
                  controller: locationController,
                ),
                const SizedBox(height: 12),
                _formField(
                  'Budget',
                  'Rp 0',
                  controller: budgetController,
                  isNumber: true,
                ),
                const SizedBox(height: 20),
                MKButton(
                  label: 'Buat Proyek',
                  onPressed: () {
                    final name = nameController.text.trim();
                    final location = locationController.text.trim();
                    final value =
                        double.tryParse(
                          budgetController.text.replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          ),
                        ) ??
                        0;

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nama proyek tidak boleh kosong'),
                        ),
                      );
                      return;
                    }

                    if (value <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Budget harus lebih dari 0'),
                        ),
                      );
                      return;
                    }

                    // Proyek baru: spent=0, progress=0, materials dari angka yg masuk akal
                    const double initialSpent = 0;
                    const double initialProgress = 0.0;
                    final int materials = 5 + (_projects.length % 5);
                    const int bought = 0;

                    final project = {
                      'name': name,
                      'location': location.isEmpty
                          ? 'Lokasi belum ditentukan'
                          : location,
                      'budget': value,
                      'spent': initialSpent,
                      'progress': initialProgress,
                      'emoji': _emojis[_projects.length % _emojis.length],
                      'color': _palette[_projects.length % _palette.length],
                      'materials': materials,
                      'bought': bought,
                    };

                    setState(() {
                      _projects.insert(0, project);
                    });
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Proyek "$name" berhasil dibuat')),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _formField(
    String label,
    String hint, {
    required TextEditingController controller,
    bool isNumber = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🏗️', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text('Belum ada proyek', style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            'Buat proyek bangunan dan kelola\nkebutuhan material Anda',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
