import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:simas_mobile/app/theme/app_colors.dart';
import 'package:simas_mobile/core/widgets/select_bottom_sheet_field.dart';
import 'package:simas_mobile/features/auth/presentation/widgets/field_label.dart';
import 'package:simas_mobile/features/kyc/business/entities/ktp_form_entity.dart';
import 'package:simas_mobile/features/kyc/business/entities/wilayah_entity.dart';
import 'package:simas_mobile/features/kyc/presentation/providers/kyc_provider_dependencies.dart';

class KycKtpForm extends ConsumerStatefulWidget {
  /// Data OCR untuk populate form (nullable)
  final Map<String, dynamic>? initialOcrData;

  /// Callback saat form di-submit
  final Function(KtpFormEntity) onSubmit;

  const KycKtpForm({
    super.key,
    this.initialOcrData,
    required this.onSubmit,
  });

  @override
  ConsumerState<KycKtpForm> createState() => _KycKtpFormState();
}

class _KycKtpFormState extends ConsumerState<KycKtpForm> {
  final _formKey = GlobalKey<FormState>();
  final _nikController = TextEditingController();
  final _nameController = TextEditingController();
  final _tempatLahirController = TextEditingController();
  final _tanggalLahirController = TextEditingController();
  final _alamatController = TextEditingController();
  final _rtController = TextEditingController();
  final _rwController = TextEditingController();
  final _kodePosController = TextEditingController();

  DateTime? _selectedDate;

  // Picker values - Static
  String? _selectedGender;
  String? _selectedReligion;
  String? _selectedMaritalStatus;
  String? _selectedCitizenship;
  String? _selectedOccupation;

  // Picker values - Dynamic (Wilayah)
  String? _selectedProvinceCode;
  String? _selectedRegencyCode;
  String? _selectedDistrictCode;
  String? _selectedVillageCode;

  // Lists for dynamic pickers
  List<WilayahEntity> _provinces = [];
  List<WilayahEntity> _regencies = [];
  List<WilayahEntity> _districts = [];
  List<WilayahEntity> _villages = [];

  // Loading states
  bool _isLoadingProvinces = false;
  bool _isLoadingRegencies = false;
  bool _isLoadingDistricts = false;
  bool _isLoadingVillages = false;

  /// Flag untuk mencegah OCR auto-select overwrite pilihan user
  /// Di-set false saat user berinteraksi dengan dropdown wilayah
  bool _isOcrSelectionActive = false;

  // Static picker options
  final List<String> _genders = ['LAKI-LAKI', 'PEREMPUAN'];
  final List<String> _religions = [
    'ISLAM',
    'KRISTEN PROTESTAN',
    'KRISTEN KATOLIK',
    'HINDU',
    'BUDDHA',
    'KONGHUCU',
  ];
  final List<String> _maritalStatuses = [
    'BELUM KAWIN',
    'KAWIN',
    'CERAI HIDUP',
    'CERAI MATI',
  ];
  final List<String> _citizenships = ['WNI', 'WNA'];
  final List<String> _occupations = [
    'BELUM/TIDAK BEKERJA',
    'MENGURUS RUMAH TANGGA',
    'PELAJAR/MAHASISWA',
    'PENSIUNAN',
    'APARATUR SIPIL NEGARA (ASN)',
    'TENTARA NASIONAL INDONESIA (TNI)',
    'KEPOLISIAN RI (POLRI)',
    'PERDAGANGAN',
    'PETANI/PEKEBUN',
    'PETERNAK',
    'NELAYAN/PERIKANAN',
    'INDUSTRI',
    'KONSTRUKSI',
    'TRANSPORTASI',
    'KARYAWAN SWASTA',
    'KARYAWAN BUMN',
    'KARYAWAN BUMD',
    'KARYAWAN HONORER',
    'BURUH HARIAN LEPAS',
    'BURUH TANI/PERKEBUNAN',
    'BURUH NELAYAN/PERIKANAN',
    'BURUH PETERNAKAN',
    'PEMBANTU RUMAH TANGGA',
    'TUKANG CUKUR',
    'TUKANG LISTRIK',
    'TUKANG BATU',
    'TUKANG KAYU',
    'TUKANG SOL SEPATU',
    'TUKANG LAS/PANDAI BESI',
    'TUKANG JAHIT',
    'TUKANG GIGI',
    'PENATA RIAS',
    'PENATA BUSANA',
    'PENATA RAMBUT',
    'MEKANIK',
    'SENIMAN',
    'TABIB',
    'PARAJI',
    'PERANCANG BUSANA',
    'PENERJEMAH',
    'IMAM MASJID',
    'PENDETA',
    'PASTOR',
    'WARTAWAN',
    'USTADZ/MUBALIGH',
    'JURU MASAK',
    'PROMOTOR ACARA',
    'ANGGOTA DPR-RI',
    'ANGGOTA DPD',
    'ANGGOTA BPK',
    'PRESIDEN',
    'WAKIL PRESIDEN',
    'ANGGOTA MAHKAMAH KONSTITUSI',
    'ANGGOTA KABINET/KEMENTERIAN',
    'DUTA BESAR/KEPALA PERWAKILAN',
    'GUBERNUR',
    'WAKIL GUBERNUR',
    'BUPATI',
    'WAKIL BUPATI',
    'WALIKOTA',
    'WAKIL WALIKOTA',
    'ANGGOTA DPRD PROVINSI',
    'ANGGOTA DPRD KAB/KOTA',
    'DOSEN',
    'GURU',
    'PILOT',
    'PENGACARA',
    'NOTARIS',
    'ARSITEK',
    'AKUNTAN',
    'KONSULTAN',
    'DOKTER',
    'BIDAN',
    'PERAWAT',
    'APOTEKER',
    'PSIKIATER/PSIKOLOG',
    'PENYIAR TELEVISI',
    'PENYIAR RADIO',
    'PELAUT',
    'PENELITI',
    'SOPIR',
    'PIALANG',
    'PARANORMAL',
    'PEDAGANG',
    'PERANGKAT DESA',
    'KEPALA DESA',
    'BIARAWATI',
    'WIRASWASTA',
    'ANGGOTA LEMBAGA TINGGI LAINNYA',
    'ARTIS',
    'ATLET',
    'CHEF',
    'MANAJER',
    'TENAGA TATA USAHA',
    'OPERATOR',
    'PEKERJA PENGOLAHAN, KERAJINAN',
    'TEKNISI',
    'ASISTEN AHLI',
    'LAINNYA',
    'GEMBALA',
    'USKUP',
    'BIARAWAN',
    'PANDITA',
    'PINANDITA',
    'BHIKKHU',
    'XUESHI',
    'WENSHI',
    'JIAOSHENG',
  ];

  @override
  void initState() {
    super.initState();
    // Aktifkan OCR selection hanya jika ada data OCR
    _isOcrSelectionActive = widget.initialOcrData != null;
    // Populate from OCR data if available
    _populateFromOcr();
    // Load provinces
    _loadProvinces();
  }

  @override
  void didUpdateWidget(covariant KycKtpForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Handle when initialOcrData changes (e.g., after OCR result is received)
    if (widget.initialOcrData != oldWidget.initialOcrData) {
      // Reset OCR selection state saat data OCR baru masuk
      _isOcrSelectionActive = widget.initialOcrData != null;
      _populateFromOcr();
      // Reload provinces to trigger auto-selection
      _loadProvinces();
    }
  }

  @override
  void dispose() {
    _nikController.dispose();
    _nameController.dispose();
    _tempatLahirController.dispose();
    _tanggalLahirController.dispose();
    _alamatController.dispose();
    _rtController.dispose();
    _rwController.dispose();
    _kodePosController.dispose();
    super.dispose();
  }

  /// Populate form fields from OCR data
  void _populateFromOcr() {
    final data = widget.initialOcrData;
    if (data == null) return;

    // Text fields
    final nikRaw = data['nik']?.toString() ?? '';
    _nikController.text = nikRaw.replaceAll(' (Review)', '').trim();
    _nameController.text = data['nama'] ?? '';
    _tempatLahirController.text = data['tempat_lahir'] ?? '';
    _alamatController.text = data['alamat'] ?? '';
    _rtController.text = data['rt'] ?? '';
    _rwController.text = data['rw'] ?? '';

    // Parse tanggal lahir (format: "30-10-2002")
    final tglLahir = data['tanggal_lahir']?.toString();
    if (tglLahir != null && tglLahir.isNotEmpty) {
      final parts = tglLahir.split('-');
      if (parts.length == 3) {
        try {
          final parsedDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
          
          _tanggalLahirController.text = tglLahir;
          _selectedDate = parsedDate;
        } catch (_) {
          // Ignore parsing errors
        }
      }
    }

    // Static dropdowns
    _selectedGender = _normalizeOption(data['jenis_kelamin'], _genders);
    _selectedReligion = _normalizeOption(data['agama'], _religions);
    _selectedMaritalStatus = _normalizeOption(data['status_perkawinan'], _maritalStatuses);
    _selectedCitizenship = _normalizeOption(data['kewarganegaraan'], _citizenships);
    // Exact match only: a partial match would guess, e.g. OCR "BURUH" would
    // pick "BURUH HARIAN LEPAS". Leave it empty for the user instead.
    _selectedOccupation = _matchExactOption(data['pekerjaan'], _occupations);

    // Trigger rebuild to show dropdown values
    setState(() {});
  }

  /// Normalize OCR value to match dropdown option
  String? _normalizeOption(String? value, List<String> options) {
    if (value == null || value.isEmpty) return null;

    // Direct match (case-insensitive)
    for (final option in options) {
      if (option.toUpperCase() == value.toUpperCase()) {
        return option;
      }
    }

    // Partial match
    for (final option in options) {
      if (option.toUpperCase().contains(value.toUpperCase()) ||
          value.toUpperCase().contains(option.toUpperCase())) {
        return option;
      }
    }

    return null;
  }

  /// Returns the option equal to [value] after trimming and uppercasing it,
  /// or null when there is no exact match.
  String? _matchExactOption(Object? value, List<String> options) {
    final normalized = value?.toString().trim().toUpperCase();
    if (normalized == null || normalized.isEmpty) return null;
    return options.contains(normalized) ? normalized : null;
  }

  /// Options for a fixed list where the stored value is the label itself.
  List<SelectOption> _toOptions(List<String> values) => [
    for (final value in values) SelectOption(value: value, label: value),
  ];

  /// Options for a wilayah list, storing the code and showing the name.
  List<SelectOption> _wilayahOptions(List<WilayahEntity> items) => [
    for (final item in items) SelectOption(value: item.code, label: item.name),
  ];

  /// Load provinces from API
  Future<void> _loadProvinces() async {
    setState(() => _isLoadingProvinces = true);

    try {
      final result = await ref.read(getProvincesUsecaseProvider)();
      result.fold(
        (failure) {
          // Ignore failure, provinces will be empty
          if (mounted) {
            setState(() => _isLoadingProvinces = false);
          }
        },
        (data) {
          if (mounted) {
            setState(() {
              _provinces = data;
              _isLoadingProvinces = false;
            });

            // Try to auto-select province from OCR
            _trySelectProvinceFromOcr(data);
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingProvinces = false);
      }
    }
  }

  /// Try to auto-select province from OCR data
  void _trySelectProvinceFromOcr(List<WilayahEntity> provinces) {
    // Hanya jalankan jika OCR selection masih aktif
    if (!_isOcrSelectionActive) return;

    final data = widget.initialOcrData;
    if (data == null) return;

    final ocrProvince = data['provinsi']?.toString().toUpperCase();
    if (ocrProvince == null || ocrProvince.isEmpty) return;

    // Find matching province
    for (final province in provinces) {
      if (province.name.toUpperCase() == ocrProvince) {
        setState(() {
          _selectedProvinceCode = province.code;
        });
        // Load regencies for this province
        _loadRegencies(province.code);
        return;
      }
    }
  }

  /// Load regencies for selected province
  Future<void> _loadRegencies(String provinceCode) async {
    setState(() => _isLoadingRegencies = true);

    try {
      final result = await ref.read(getRegenciesUsecaseProvider)(provinceCode);
      result.fold(
        (failure) {
          if (mounted) {
            setState(() => _isLoadingRegencies = false);
          }
        },
        (data) {
          if (mounted) {
            setState(() {
              _regencies = data;
              _isLoadingRegencies = false;
            });

            // Try to auto-select regency from OCR
            _trySelectRegencyFromOcr(data);
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingRegencies = false);
      }
    }
  }

  /// Try to auto-select regency from OCR data
  void _trySelectRegencyFromOcr(List<WilayahEntity> regencies) {
    // Hanya jalankan jika OCR selection masih aktif
    if (!_isOcrSelectionActive) return;

    final data = widget.initialOcrData;
    if (data == null) return;

    final ocrRegency = data['kabupaten']?.toString().toUpperCase();
    if (ocrRegency == null || ocrRegency.isEmpty) return;

    // Find matching regency
    for (final regency in regencies) {
      if (regency.name.toUpperCase() == ocrRegency ||
          regency.name.toUpperCase().contains(ocrRegency) ||
          ocrRegency.contains(regency.name.toUpperCase())) {
        setState(() {
          _selectedRegencyCode = regency.code;
        });
        // Load districts for this regency
        _loadDistricts(regency.code);
        return;
      }
    }
  }

  /// Load districts for selected regency
  Future<void> _loadDistricts(String regencyCode) async {
    setState(() => _isLoadingDistricts = true);

    try {
      final result = await ref.read(getDistrictsUsecaseProvider)(regencyCode);
      result.fold(
        (failure) {
          if (mounted) {
            setState(() => _isLoadingDistricts = false);
          }
        },
        (data) {
          if (mounted) {
            setState(() {
              _districts = data;
              _isLoadingDistricts = false;
            });

            // Try to auto-select district from OCR
            _trySelectDistrictFromOcr(data);
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingDistricts = false);
      }
    }
  }

  /// Try to auto-select district from OCR data
  void _trySelectDistrictFromOcr(List<WilayahEntity> districts) {
    // Hanya jalankan jika OCR selection masih aktif
    if (!_isOcrSelectionActive) return;

    final data = widget.initialOcrData;
    if (data == null) return;

    final ocrDistrict = data['kecamatan']?.toString().toUpperCase();
    if (ocrDistrict == null || ocrDistrict.isEmpty) return;

    // Find matching district
    for (final district in districts) {
      if (district.name.toUpperCase() == ocrDistrict ||
          district.name.toUpperCase().contains(ocrDistrict) ||
          ocrDistrict.contains(district.name.toUpperCase())) {
        setState(() {
          _selectedDistrictCode = district.code;
        });
        // Load villages for this district
        _loadVillages(district.code);
        return;
      }
    }
  }

  /// Load villages for selected district
  Future<void> _loadVillages(String districtCode) async {
    setState(() => _isLoadingVillages = true);

    try {
      final result = await ref.read(getVillagesUsecaseProvider)(districtCode);
      result.fold(
        (failure) {
          if (mounted) {
            setState(() => _isLoadingVillages = false);
          }
        },
        (data) {
          if (mounted) {
            setState(() {
              _villages = data;
              _isLoadingVillages = false;
            });

            // Try to auto-select village from OCR
            _trySelectVillageFromOcr(data);
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingVillages = false);
      }
    }
  }

  /// Try to auto-select village from OCR data
  void _trySelectVillageFromOcr(List<WilayahEntity> villages) {
    // Hanya jalankan jika OCR selection masih aktif
    if (!_isOcrSelectionActive) return;

    final data = widget.initialOcrData;
    if (data == null) return;

    final ocrVillage = data['kelurahan']?.toString().toUpperCase();
    if (ocrVillage == null || ocrVillage.isEmpty) return;

    // Find matching village
    for (final village in villages) {
      if (village.name.toUpperCase() == ocrVillage ||
          village.name.toUpperCase().contains(ocrVillage) ||
          ocrVillage.contains(village.name.toUpperCase())) {
        setState(() {
          _selectedVillageCode = village.code;
        });
        return;
      }
    }
  }

  /// Handle province dropdown change
  void _onProvinceChanged(String? code) {
    // User berinteraksi, nonaktifkan OCR auto-selection
    _isOcrSelectionActive = false;

    setState(() {
      _selectedProvinceCode = code;
      // Reset cascade
      _selectedRegencyCode = null;
      _selectedDistrictCode = null;
      _selectedVillageCode = null;
      _regencies = [];
      _districts = [];
      _villages = [];
    });

    if (code != null) {
      _loadRegencies(code);
    }
  }

  /// Handle regency dropdown change
  void _onRegencyChanged(String? code) {
    // User berinteraksi, nonaktifkan OCR auto-selection
    _isOcrSelectionActive = false;

    setState(() {
      _selectedRegencyCode = code;
      // Reset cascade
      _selectedDistrictCode = null;
      _selectedVillageCode = null;
      _districts = [];
      _villages = [];
    });

    if (code != null) {
      _loadDistricts(code);
    }
  }

  /// Handle district dropdown change
  void _onDistrictChanged(String? code) {
    // User berinteraksi, nonaktifkan OCR auto-selection
    _isOcrSelectionActive = false;

    setState(() {
      _selectedDistrictCode = code;
      // Reset village
      _selectedVillageCode = null;
      _villages = [];
    });

    if (code != null) {
      _loadVillages(code);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tanggalLahirController.text = _formatDate(picked);
      });
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  /// Get selected province name
  String? get _selectedProvinceName {
    if (_selectedProvinceCode == null) return null;
    final province = _provinces.where((p) => p.code == _selectedProvinceCode).firstOrNull;
    return province?.name;
  }

  /// Get selected regency name
  String? get _selectedRegencyName {
    if (_selectedRegencyCode == null) return null;
    final regency = _regencies.where((r) => r.code == _selectedRegencyCode).firstOrNull;
    return regency?.name;
  }

  /// Get selected district name
  String? get _selectedDistrictName {
    if (_selectedDistrictCode == null) return null;
    final district = _districts.where((d) => d.code == _selectedDistrictCode).firstOrNull;
    return district?.name;
  }

  /// Get selected village name
  String? get _selectedVillageName {
    if (_selectedVillageCode == null) return null;
    final village = _villages.where((v) => v.code == _selectedVillageCode).firstOrNull;
    return village?.name;
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      // Validasi tambahan untuk field dropdown yang nullable
      if (_selectedGender == null ||
          _selectedReligion == null ||
          _selectedMaritalStatus == null ||
          _selectedCitizenship == null ||
          _selectedOccupation == null ||
          _selectedProvinceCode == null ||
          _selectedRegencyCode == null ||
          _selectedDistrictCode == null ||
          _selectedVillageCode == null ||
          _selectedDate == null) {
        return;
      }

      final formData = KtpFormEntity(
        nik: _nikController.text,
        nama: _nameController.text,
        tempatLahir: _tempatLahirController.text,
        tanggalLahir: _selectedDate!,
        jenisKelamin: _selectedGender!,
        agama: _selectedReligion!,
        statusPerkawinan: _selectedMaritalStatus!,
        pekerjaan: _selectedOccupation!,
        kewarganegaraan: _selectedCitizenship!,
        alamat: _alamatController.text,
        rt: _rtController.text,
        rw: _rwController.text,
        kodePos: _kodePosController.text,
        provinsiCode: _selectedProvinceCode!,
        provinsiName: _selectedProvinceName!,
        kotaCode: _selectedRegencyCode!,
        kotaName: _selectedRegencyName!,
        kecamatanCode: _selectedDistrictCode!,
        kecamatanName: _selectedDistrictName!,
        kelurahanCode: _selectedVillageCode!,
        kelurahanName: _selectedVillageName!,
      );

      widget.onSubmit(formData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NIK
          FieldLabel(label: 'NIK', required: true),
          const SizedBox(height: 4),
          TextFormField(
            controller: _nikController,
            keyboardType: TextInputType.number,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(hintText: 'Isi NIK...'),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
              FormBuilderValidators.equalLength(16),
            ]),
          ),

          const SizedBox(height: 8),

          // Nama Lengkap
          FieldLabel(label: 'Nama Lengkap', required: true),
          const SizedBox(height: 4),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.characters,
            keyboardType: TextInputType.name,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(hintText: 'Isi Nama Lengkap...'),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(3),
            ]),
          ),

          const SizedBox(height: 8),

          // Tempat Lahir
          FieldLabel(label: 'Tempat Lahir', required: true),
          const SizedBox(height: 4),
          TextFormField(
            controller: _tempatLahirController,
            textCapitalization: TextCapitalization.characters,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(hintText: 'Isi Tempat Lahir...'),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Tanggal Lahir
          FieldLabel(label: 'Tanggal Lahir', required: true),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => _selectDate(context),
            child: AbsorbPointer(
              child: TextFormField(
                controller: _tanggalLahirController,
                readOnly: true,
                decoration: InputDecoration(
                  hintText: 'DD-MM-YYYY',
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textGray,
                  ),
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                ]),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Jenis Kelamin
          FieldLabel(label: 'Jenis Kelamin', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Jenis Kelamin',
            hintText: 'Pilih Jenis Kelamin',
            value: _selectedGender,
            options: _toOptions(_genders),
            onChanged: (value) => setState(() => _selectedGender = value),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Agama
          FieldLabel(label: 'Agama', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Agama',
            hintText: 'Pilih Agama',
            value: _selectedReligion,
            options: _toOptions(_religions),
            onChanged: (value) => setState(() => _selectedReligion = value),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Status Perkawinan
          FieldLabel(label: 'Status Perkawinan', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Status Perkawinan',
            hintText: 'Pilih Status Perkawinan',
            value: _selectedMaritalStatus,
            options: _toOptions(_maritalStatuses),
            onChanged: (value) => setState(() => _selectedMaritalStatus = value),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Pekerjaan
          FieldLabel(label: 'Pekerjaan', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Pekerjaan',
            hintText: 'Pilih Pekerjaan',
            value: _selectedOccupation,
            options: _toOptions(_occupations),
            onChanged: (value) => setState(() => _selectedOccupation = value),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Kewarganegaraan
          FieldLabel(label: 'Kewarganegaraan', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Kewarganegaraan',
            hintText: 'Pilih Kewarganegaraan',
            value: _selectedCitizenship,
            options: _toOptions(_citizenships),
            onChanged: (value) => setState(() => _selectedCitizenship = value),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Alamat
          FieldLabel(label: 'Alamat', required: true),
          const SizedBox(height: 4),
          TextFormField(
            controller: _alamatController,
            textCapitalization: TextCapitalization.characters,
            keyboardType: TextInputType.streetAddress,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(hintText: 'Isi Alamat...'),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // RT and RW Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(label: 'RT', required: true),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _rtController,
                      keyboardType: TextInputType.number,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: const InputDecoration(
                        hintText: '000',
                        errorMaxLines: 2,
                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.numeric(),
                        FormBuilderValidators.equalLength(3),
                      ]),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(label: 'RW', required: true),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _rwController,
                      keyboardType: TextInputType.number,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: const InputDecoration(
                        hintText: '000',
                        errorMaxLines: 2,
                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.numeric(),
                        FormBuilderValidators.equalLength(3),
                      ]),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Provinsi
          FieldLabel(label: 'Provinsi', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Provinsi',
            hintText: _isLoadingProvinces ? 'Memuat...' : 'Pilih Provinsi',
            value: _selectedProvinceCode,
            enabled: !_isLoadingProvinces,
            options: _wilayahOptions(_provinces),
            onChanged: _onProvinceChanged,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Kota/Kabupaten
          FieldLabel(label: 'Kota/Kabupaten', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Kota/Kabupaten',
            hintText: _isLoadingRegencies ? 'Memuat...' : 'Pilih Kota/Kabupaten',
            value: _selectedRegencyCode,
            enabled: _selectedProvinceCode != null && !_isLoadingRegencies,
            options: _wilayahOptions(_regencies),
            onChanged: _onRegencyChanged,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Kecamatan
          FieldLabel(label: 'Kecamatan', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Kecamatan',
            hintText: _isLoadingDistricts ? 'Memuat...' : 'Pilih Kecamatan',
            value: _selectedDistrictCode,
            enabled: _selectedRegencyCode != null && !_isLoadingDistricts,
            options: _wilayahOptions(_districts),
            onChanged: _onDistrictChanged,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Kelurahan
          FieldLabel(label: 'Kelurahan', required: true),
          const SizedBox(height: 4),
          SelectBottomSheetField(
            title: 'Kelurahan',
            hintText: _isLoadingVillages ? 'Memuat...' : 'Pilih Kelurahan',
            value: _selectedVillageCode,
            enabled: _selectedDistrictCode != null && !_isLoadingVillages,
            options: _wilayahOptions(_villages),
            onChanged: (value) => setState(() => _selectedVillageCode = value),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ]),
          ),

          const SizedBox(height: 8),

          // Kode Pos
          FieldLabel(label: 'Kode Pos', required: true),
          const SizedBox(height: 4),
          TextFormField(
            controller: _kodePosController,
            keyboardType: TextInputType.number,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(hintText: '00000'),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
              FormBuilderValidators.equalLength(5),
            ]),
          ),

          const SizedBox(height: 40),

          // Submit Button
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Lanjutkan'),
            ),
          ),
        ],
      ),
    );
  }
}
