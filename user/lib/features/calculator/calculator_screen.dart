import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../core/utils/currency_formatter.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Semen
  final _panjangCtrl = TextEditingController();
  final _lebarCtrl = TextEditingController();
  final _tinggiCtrl = TextEditingController();
  String _selectedWork = 'Pondasi';
  double? _semenResult;
  double? _pasirResult;
  double? _biayaSemenResult;

  // Keramik
  final _panjangRuangCtrl = TextEditingController();
  final _lebarRuangCtrl = TextEditingController();
  String _ukuranKeramik = '60x60';
  double? _keramikResult;
  double? _biayaKeramikResult;

  // Cat
  final _luasDindingCtrl = TextEditingController();
  String _lapisanCat = '2';
  double? _catResult;

  // Besi
  final _panjangBesiCtrl = TextEditingController();
  final _jumlahBesiCtrl = TextEditingController();
  String _diameterBesi = '10mm';
  double? _besiBatangResult;
  double? _besiBeratResult;
  double? _biayaBesiResult;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _panjangCtrl.dispose();
    _lebarCtrl.dispose();
    _tinggiCtrl.dispose();
    _panjangRuangCtrl.dispose();
    _lebarRuangCtrl.dispose();
    _luasDindingCtrl.dispose();
    _panjangBesiCtrl.dispose();
    _jumlahBesiCtrl.dispose();
    super.dispose();
  }

  void _hitungSemen() {
    final p = double.tryParse(_panjangCtrl.text) ?? 0;
    final l = double.tryParse(_lebarCtrl.text) ?? 0;
    final t = double.tryParse(_tinggiCtrl.text) ?? 0;
    final volume = p * l * t;
    setState(() {
      _semenResult = volume * 6; // ~6 sak per m³
      _pasirResult = volume * 0.8; // ~0.8 m³ pasir
      _biayaSemenResult = _semenResult! * 78000;
    });
  }

  void _hitungKeramik() {
    final p = double.tryParse(_panjangRuangCtrl.text) ?? 0;
    final l = double.tryParse(_lebarRuangCtrl.text) ?? 0;
    final luasRuang = p * l;
    final sizeMap = {
      '30x30': 0.09,
      '40x40': 0.16,
      '60x60': 0.36,
      '80x80': 0.64,
    };
    final luasPerTile = sizeMap[_ukuranKeramik] ?? 0.36;
    final pcsPerDus = _ukuranKeramik == '60x60'
        ? 4
        : _ukuranKeramik == '40x40'
        ? 6
        : 9;
    final luasPerDus = luasPerTile * pcsPerDus;
    setState(() {
      _keramikResult = luasPerDus > 0 ? (luasRuang / luasPerDus * 1.1).ceil().toDouble() : 0;
      _biayaKeramikResult = _keramikResult! * 165000;
    });
  }

  void _hitungCat() {
    final luas = double.tryParse(_luasDindingCtrl.text) ?? 0;
    final lapis = int.tryParse(_lapisanCat) ?? 2;
    setState(() {
      _catResult = (luas * lapis) / 10; // ~10m² per liter
    });
  }

  void _hitungBesi() {
    final panjang = double.tryParse(_panjangBesiCtrl.text) ?? 0;
    final jumlah = double.tryParse(_jumlahBesiCtrl.text) ?? 1;
    final totalMeter = panjang * jumlah;
    const stdLength = 12.0; // 1 batang = 12 meter

    final beratPerMeterMap = {
      '8mm': 0.395,
      '10mm': 0.617,
      '12mm': 0.888,
      '16mm': 1.58,
    };
    final hargaPerBatangMap = {
      '8mm': 48000.0,
      '10mm': 75000.0,
      '12mm': 108000.0,
      '16mm': 190000.0,
    };

    final beratRate = beratPerMeterMap[_diameterBesi] ?? 0.617;
    final hargaRate = hargaPerBatangMap[_diameterBesi] ?? 75000.0;

    setState(() {
      _besiBatangResult = (totalMeter / stdLength).ceil().toDouble();
      if (_besiBatangResult! <= 0 && totalMeter > 0) _besiBatangResult = 1;
      _besiBeratResult = totalMeter * beratRate;
      _biayaBesiResult = (_besiBatangResult ?? 0) * hargaRate;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Kalkulator Material'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Semen'),
            Tab(text: 'Keramik'),
            Tab(text: 'Cat'),
            Tab(text: 'Besi'),
          ],
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSemenCalc(),
          _buildKeramikCalc(),
          _buildCatCalc(),
          _buildBesiCalc(),
        ],
      ),
    );
  }  Widget _buildSemenCalc() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _calcHeader(
            '🏗️',
            'Kalkulator Semen & Pasir',
            'Hitung kebutuhan semen dan pasir',
          ),
          const SizedBox(height: 20),
          _inputField('Panjang (meter)', _panjangCtrl, 'm'),
          const SizedBox(height: 12),
          _inputField('Lebar (meter)', _lebarCtrl, 'm'),
          const SizedBox(height: 12),
          _inputField('Tinggi (meter)', _tinggiCtrl, 'm'),
          const SizedBox(height: 16),
          Text('Jenis Pekerjaan', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Pondasi', 'Kolom', 'Plester Dinding', 'Lantai'].map((
              opt,
            ) {
              return ChoiceChip(
                label: Text(opt),
                selected: _selectedWork == opt,
                onSelected: (_) => setState(() => _selectedWork = opt),
                selectedColor: AppColors.primarySurface,
                labelStyle: AppTextStyles.bodySmall.copyWith(
                  color: _selectedWork == opt
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          MKButton(label: 'Hitung Kebutuhan', onPressed: _hitungSemen),
          if (_semenResult != null) ...[
            const SizedBox(height: 20),
            _resultCard([
              _resultRow(
                'Kebutuhan Semen',
                '${_semenResult!.ceil()} sak',
                AppColors.primary,
              ),
              _resultRow(
                'Kebutuhan Pasir',
                '${_pasirResult!.toStringAsFixed(1)} m³',
                AppColors.info,
              ),
              _resultRow(
                'Estimasi Biaya Semen',
                CurrencyFormatter.format(_biayaSemenResult!),
                AppColors.secondary,
              ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildKeramikCalc() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _calcHeader(
            '🧱',
            'Kalkulator Keramik',
            'Hitung jumlah keramik yang dibutuhkan',
          ),
          const SizedBox(height: 20),
          _inputField('Panjang Ruangan (m)', _panjangRuangCtrl, 'm'),
          const SizedBox(height: 12),
          _inputField('Lebar Ruangan (m)', _lebarRuangCtrl, 'm'),
          const SizedBox(height: 16),
          Text('Ukuran Keramik', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['30x30', '40x40', '60x60', '80x80'].map((opt) {
              return ChoiceChip(
                label: Text('${opt}cm'),
                selected: _ukuranKeramik == opt,
                onSelected: (_) => setState(() => _ukuranKeramik = opt),
                selectedColor: AppColors.primarySurface,
                labelStyle: AppTextStyles.bodySmall.copyWith(
                  color: _ukuranKeramik == opt
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          MKButton(label: 'Hitung Keramik', onPressed: _hitungKeramik),
          if (_keramikResult != null) ...[
            const SizedBox(height: 20),
            _resultCard([
              _resultRow(
                'Jumlah Keramik',
                '${_keramikResult!.ceil()} dus',
                AppColors.primary,
              ),
              _resultRow(
                'Termasuk Cadangan 10%',
                '${(_keramikResult! * 0.1).ceil()} dus extra',
                AppColors.info,
              ),
              _resultRow(
                'Estimasi Biaya',
                CurrencyFormatter.format(_biayaKeramikResult!),
                AppColors.secondary,
              ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildCatCalc() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _calcHeader('🎨', 'Kalkulator Cat', 'Hitung kebutuhan cat dinding'),
          const SizedBox(height: 20),
          _inputField('Luas Dinding (m²)', _luasDindingCtrl, 'm²'),
          const SizedBox(height: 16),
          Text('Jumlah Lapisan', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['1', '2', '3'].map((opt) {
              return ChoiceChip(
                label: Text('$opt lapis'),
                selected: _lapisanCat == opt,
                onSelected: (_) => setState(() => _lapisanCat = opt),
                selectedColor: AppColors.primarySurface,
                labelStyle: AppTextStyles.bodySmall.copyWith(
                  color: _lapisanCat == opt
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          MKButton(label: 'Hitung Cat', onPressed: _hitungCat),
          if (_catResult != null) ...[
            const SizedBox(height: 20),
            _resultCard([
              _resultRow(
                'Kebutuhan Cat',
                '${_catResult!.ceil()} liter',
                AppColors.primary,
              ),
              _resultRow(
                'Kaleng 5kg',
                '${(_catResult! / 5).ceil()} kaleng',
                AppColors.info,
              ),
              _resultRow(
                'Estimasi Biaya',
                CurrencyFormatter.format(_catResult!.ceil() * 29000),
                AppColors.secondary,
              ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _buildBesiCalc() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _calcHeader('🔨', 'Kalkulator Besi', 'Hitung kebutuhan besi beton'),
          const SizedBox(height: 20),
          _inputField('Panjang Tiap Batang (meter)', _panjangBesiCtrl, 'm'),
          const SizedBox(height: 12),
          _inputField('Jumlah Titik / Balok', _jumlahBesiCtrl, 'titik'),
          const SizedBox(height: 16),
          Text('Diameter Besi', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['8mm', '10mm', '12mm', '16mm'].map((opt) {
              return ChoiceChip(
                label: Text(opt),
                selected: _diameterBesi == opt,
                onSelected: (_) => setState(() => _diameterBesi = opt),
                selectedColor: AppColors.primarySurface,
                labelStyle: AppTextStyles.bodySmall.copyWith(
                  color: _diameterBesi == opt
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          MKButton(label: 'Hitung Besi', onPressed: _hitungBesi),
          if (_besiBatangResult != null) ...[
            const SizedBox(height: 20),
            _resultCard([
              _resultRow(
                'Total Batang (12m/btg)',
                '${_besiBatangResult!.ceil()} batang',
                AppColors.primary,
              ),
              _resultRow(
                'Perkiraan Berat Total',
                '${_besiBeratResult!.toStringAsFixed(1)} kg',
                AppColors.info,
              ),
              _resultRow(
                'Estimasi Biaya Besi',
                CurrencyFormatter.format(_biayaBesiResult!),
                AppColors.secondary,
              ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _calcHeader(String emoji, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h4),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl, String suffix) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            suffixText: suffix,
            suffixStyle: AppTextStyles.labelMedium.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultCard(List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: AppColors.primarySurface, blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calculate_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Hasil Perhitungan',
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          Text(
            value,
            style: AppTextStyles.labelLarge.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
