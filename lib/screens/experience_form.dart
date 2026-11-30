import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  static const Color _navy = Color(0xFF33415C);

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  String _position = '';
  String _company = '';
  String _category = 'full-time';
  String _description = '';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  // Tampilan di form: dd/MM/yyyy.
  String _displayDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  // Format yang dikirim ke API: yyyy-MM-dd.
  String _apiDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        _startDateController.text = _displayDate(picked);
      } else {
        _endDate = picked;
        _endDateController.text = _displayDate(picked);
      }
    });
  }

  String? _validateText(
    String? value, {
    required String label,
    required int min,
    required int max,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label tidak boleh kosong!';
    if (text.length < min) return '$label minimal $min karakter';
    if (text.length > max) return '$label maksimal $max karakter';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final start = _startDate;
    final end = _endDate;
    if (start == null || end == null) return;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final authState = context.read<AuthState>();
    final apiClient = context.read<ApiClient>();
    final token = authState.token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await apiClient.createExperience(
        Experience(
          // Backend tidak punya field perusahaan, jadi digabung ke judul.
          title: '${_position.trim()} di ${_company.trim()}',
          description: _description.trim(),
          category: _category,
          startedAt: _apiDate(start),
          endedAt: _apiDate(end),
        ),
        token: token,
      );
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pengalaman berhasil ditambahkan!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (!mounted) return;

      // Buka ulang daftar agar entri baru langsung muncul.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ExperienceListScreen()),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        // Token dicabut atau kedaluwarsa: hapus sesi, lalu minta login lagi.
        await authState.logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi habis. Silakan login ulang lalu simpan lagi.'),
          ),
        );
        await ensureLoggedIn(context);
      } else if (error.statusCode == 403) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hanya pemilik portofolio yang dapat menambah pengalaman.'),
          ),
        );
      } else if (error.statusCode == 400) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data pengalaman tidak valid. Periksa isian.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan pengalaman (${error.statusCode}).'),
          ),
        );
      }
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat terhubung ke server.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _textField({
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          alignLabelWithHint: maxLines > 1,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
        ),
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  Widget _dateField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Experience Form',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _navy,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _textField(
                label: 'Posisi / Jabatan',
                hint: 'Backend Developer',
                onChanged: (value) => _position = value,
                validator: (value) => _validateText(
                  value,
                  label: 'Posisi',
                  min: 3,
                  max: 60,
                ),
              ),
              _textField(
                label: 'Nama Perusahaan',
                hint: 'PT Burhanpedia',
                onChanged: (value) => _company = value,
                validator: (value) => _validateText(
                  value,
                  label: 'Nama perusahaan',
                  min: 2,
                  max: 80,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: 'Jenis Pekerjaan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  items: experienceCategoryLabels.entries
                      .map(
                        (entry) => DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _category = value ?? _category;
                    });
                  },
                ),
              ),
              _dateField(
                controller: _startDateController,
                label: 'Tanggal Mulai',
                hint: 'Pilih tanggal mulai',
                onTap: () => _pickDate(isStart: true),
                validator: (_) =>
                    _startDate == null ? 'Tanggal mulai harus dipilih!' : null,
              ),
              _dateField(
                controller: _endDateController,
                label: 'Tanggal Selesai',
                hint: 'Pilih tanggal selesai',
                onTap: () => _pickDate(isStart: false),
                validator: (_) {
                  if (_endDate == null) {
                    return 'Tanggal selesai harus dipilih!';
                  }
                  if (_startDate != null && _endDate!.isBefore(_startDate!)) {
                    return 'Tanggal selesai tidak boleh sebelum tanggal mulai!';
                  }
                  return null;
                },
              ),
              _textField(
                label: 'Deskripsi Pekerjaan',
                hint: 'Deskripsi Pekerjaan',
                maxLines: 5,
                onChanged: (value) => _description = value,
                validator: (value) => _validateText(
                  value,
                  label: 'Deskripsi',
                  min: 20,
                  max: 300,
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _navy,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Simpan'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}