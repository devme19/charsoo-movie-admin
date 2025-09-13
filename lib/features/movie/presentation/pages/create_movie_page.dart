import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entity/actor_entity.dart';
import '../../domain/entity/movie.dart';
import '../controller/movie.controller.dart';
import '../widgets/actor_text_field.dart';

class CreateMoviePage extends ConsumerStatefulWidget {
  final MovieEntity? movie;

  const CreateMoviePage({super.key, this.movie});

  @override
  ConsumerState<CreateMoviePage> createState() => _CreateMoviePageState();
}

class _CreateMoviePageState extends ConsumerState<CreateMoviePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _directorController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _thumbnailController = TextEditingController();
  final TextEditingController _videoController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  final List<String> _selectedGenres = [];
  final List<ActorEntity> _selectedActors = [];
  final List<String> _selectedCountries = [];
  bool _isPremium = false;
  String? _videoFilePath;
  String? _videoFileName;
  double _uploadProgress = 0.0;
  Uint8List? _videoBytes;

  late final List<String> _allYears;
  final List<String> _allCountries = [
    'افغانستان',
    'آلبانی',
    'الجزایر',
    'آندورا',
    'آنگولا',
    'آنتیگوا و باربودا',
    'آرژانتین',
    'ارمنستان',
    'استرالیا',
    'اتریش',
    'آذربایجان',
    'باهاما',
    'بحرین',
    'بنگلادش',
    'باربادوس',
    'بلاروس',
    'بلژیک',
    'بلیز',
    'بنین',
    'بوتان',
    'بولیوی',
    'بوسنی و هرزگوین',
    'بوتسوانا',
    'برزیل',
    'برونئی',
    'بلغارستان',
    'بورکینافاسو',
    'بوروندی',
    'کامبوج',
    'کامرون',
    'کانادا',
    'کیپ ورد',
    'جمهوری آفریقای مرکزی',
    'چاد',
    'شیلی',
    'چین',
    'کلمبیا',
    'کومور',
    'کنگو',
    'کاستاریکا',
    'کرواسی',
    'کوبا',
    'قبرس',
    'چک',
    'دانمارک',
    'جیبوتی',
    'دومینیکا',
    'جمهوری دومینیکن',
    'اکوادور',
    'مصر',
    'السالوادور',
    'استونی',
    'اسواتینی',
    'اتیوپی',
    'فیجی',
    'فنلاند',
    'فرانسه',
    'گابن',
    'گامبیا',
    'گرجستان',
    'آلمان',
    'غنا',
    'یونان',
    'گرنادا',
    'گواتمالا',
    'گینه',
    'گینه بیسائو',
    'گینه استوایی',
    'گویان',
    'هائیتی',
    'هندوراس',
    'مجارستان',
    'ایسلند',
    'هند',
    'اندونزی',
    'ایران',
    'عراق',
    'ایرلند',
    'اسرائیل',
    'ایتالیا',
    'جامائیکا',
    'ژاپن',
    'اردن',
    'قزاقستان',
    'کنیا',
    'کره جنوبی',
    'کویت',
    'قرقیزستان',
    'لائوس',
    'لتونی',
    'لبنان',
    'لسوتو',
    'لیبریا',
    'لیبی',
    'لیختن‌اشتاین',
    'لیتوانی',
    'لوکزامبورگ',
    'ماداگاسکار',
    'مالاوی',
    'مالزی',
    'مالدیو',
    'مالی',
    'مالت',
    'جزایر مارشال',
    'موریتانی',
    'موریس',
    'مکزیک',
    'میکرونزی',
    'مولداوی',
    'موناکو',
    'مغولستان',
    'مونته‌نگرو',
    'مراکش',
    'موزامبیک',
    'میانمار',
    'نامیبیا',
    'نائورو',
    'نپال',
    'هلند',
    'نیوزیلند',
    'نیکاراگوئه',
    'نیجر',
    'نیجریه',
    'مقدونیه شمالی',
    'نروژ',
    'عمان',
    'پاکستان',
    'پالائو',
    'فلسطین',
    'پاناما',
    'پاپوآ گینه نو',
    'پاراگوئه',
    'پرو',
    'فیلیپین',
    'لهستان',
    'پرتغال',
    'قطر',
    'رومانی',
    'روسیه',
    'رواندا',
    'سنت کیتس و نویس',
    'سنت لوسیا',
    'سنت وینسنت و گرنادین‌ها',
    'ساموآ',
    'سان مارینو',
    'سائوتومه و پرنسیپ',
    'عربستان سعودی',
    'سنگال',
    'صربستان',
    'سیشل',
    'سیرالئون',
    'سنگاپور',
    'اسلواکی',
    'اسلوونی',
    'جزایر سلیمان',
    'سومالی',
    'آفریقای جنوبی',
    'کره شمالی',
    'اسپانیا',
    'سری‌لانکا',
    'سودان',
    'سودان جنوبی',
    'سورینام',
    'سوئد',
    'سوئیس',
    'سوریه',
    'تاجیکستان',
    'تانزانیا',
    'تایلند',
    'تیمور شرقی',
    'توگو',
    'تونگا',
    'ترینیداد و توباگو',
    'تونس',
    'ترکیه',
    'ترکمنستان',
    'تووالو',
    'اوگاندا',
    'اوکراین',
    'امارات متحده عربی',
    'بریتانیا',
    'ایالات متحده آمریکا',
    'اروگوئه',
    'ازبکستان',
    'وانواتو',
    'واتیکان',
    'ونزوئلا',
    'ویتنام',
    'یمن',
    'زامبیا',
    'زیمبابوه',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().year;
    final gregorian = List.generate(now - 1899, (i) => (1900 + i).toString());
    final jalali = List.generate(201, (i) => (1300 + i).toString());
    _allYears = [...gregorian, ...jalali];

    if (widget.movie != null) {
      final m = widget.movie!;
      _titleController.text = m.title ?? '';
      _descriptionController.text = m.description ?? '';
      _directorController.text = m.director ?? '';
      _yearController.text = m.releaseYear?.toString() ?? '';
      _thumbnailController.text = m.thumbnailUrl ?? '';
      _videoController.text = m.videoUrl ?? '';
      _durationController.text = m.durationMinutes?.toString() ?? '';
      _tagsController.text = (m.tags ?? []).join(', ');
      _selectedGenres.addAll(m.genres ?? []);
      if (m.actors != null) _selectedActors.addAll(m.actors!);
      if (m.countries != null) _selectedCountries.addAll(m.countries!);
      _isPremium = m.isPremium ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(movieControllerProvider.notifier);
    final genresMap = controller.genresMap;

    return Scaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildCard(
                  _buildTextField(_titleController, 'عنوان فیلم', Icons.movie),
                ),
                _buildCard(
                  _buildTextField(
                    _descriptionController,
                    'توضیحات',
                    Icons.description,
                    maxLines: 3,
                  ),
                ),
                _buildCard(
                  _buildTextField(
                    _directorController,
                    'کارگردان',
                    Icons.person,
                  ),
                ),
                _buildCard(_buildYearSelector()),
                _buildCard(
                  _buildTextField(
                    _thumbnailController,
                    'آدرس تصویر کاور',
                    Icons.image,
                  ),
                ),
                _buildCard(_buildVideoPicker()),
                _buildCard(_buildActorSelector()),
                _buildCard(_buildCountrySelector()), // ✅ TypeAhead + Chips
                _buildCard(
                  _buildTextField(
                    _durationController,
                    'مدت زمان (دقیقه)',
                    Icons.timer,
                    keyboardType: TextInputType.number,
                  ),
                ),
                _buildCard(
                  _buildTextField(
                    _tagsController,
                    'تگ‌ها (با , جدا شود)',
                    Icons.tag,
                  ),
                ),
                _buildCard(_buildGenres(genresMap)),
                Row(
                  children: [
                    Checkbox(
                      value: _isPremium,
                      onChanged: (v) => setState(() => _isPremium = v!),
                    ),
                    const Text('فیلم ویژه / Premium'),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.videocam),
          label: Text(
            (_videoFilePath == null && _videoBytes == null)
                ? 'انتخاب فایل ویدیو'
                : 'تغییر فایل ویدیو',
          ),
          onPressed: () async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.video,
              withData: true, // حتماً true باشه تا بایت برگرده
            );

            if (result != null && result.files.isNotEmpty) {
              final file = result.files.first;

              setState(() {
                if (kIsWeb) {
                  _videoBytes = file.bytes;
                  _videoFilePath = null; // وب مسیر نداره
                  _videoFileName = file.name; // اسم فایل وب
                } else {
                  _videoFilePath = file.path;
                  _videoBytes = null;
                  _videoFileName = null;
                }
              });
            }
          },
        ),
        const SizedBox(height: 8),
        if (_videoFilePath != null)
          Text('فایل انتخاب شده: ${_videoFilePath!.split('/').last}'),
        if (_videoBytes != null && _videoFileName != null)
          Text('فایل انتخاب شده: $_videoFileName'), // فقط وب
        if (_uploadProgress > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(value: _uploadProgress),
          ),
      ],
    );
  }

  Widget _buildCard(Widget child) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.grey.shade100,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: InputBorder.none,
      ),
      validator: (v) => (label == 'عنوان فیلم' && (v == null || v.isEmpty))
          ? 'عنوان را وارد کنید'
          : null,
    );
  }

  Widget _buildYearSelector() {
    return TypeAheadField<String>(
      controller: _yearController,
      suggestionsCallback: (pattern) {
        if (pattern.isEmpty) return _allYears.take(20).toList();
        return _allYears.where((y) => y.contains(pattern)).take(20).toList();
      },
      builder: (context, controller, focusNode) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: const InputDecoration(
            labelText: 'سال انتشار (جستجو: 1387 یا 1995)',
            prefixIcon: Icon(Icons.calendar_today),
            border: InputBorder.none,
          ),
          keyboardType: TextInputType.number,
        );
      },
      itemBuilder: (context, suggestion) =>
          ListTile(title: Text(suggestion, textAlign: TextAlign.right)),
      onSelected: (suggestion) => _yearController.text = suggestion,
    );
  }

  Widget _buildActorSelector() {
    return ActorSelector(
      selectedActors: _selectedActors,
      onActorsChanged: (actors) {
        setState(() {
          _selectedActors
            ..clear()
            ..addAll(actors);
        });
      },
    );
  }

  /// ✅ کشورها با TypeAheadField + Chip
  Widget _buildCountrySelector() {
    final TextEditingController _countryController = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('کشورها:', style: TextStyle(fontWeight: FontWeight.bold)),

        const SizedBox(height: 8),
        TypeAheadField<String>(
          builder: (context, controller, focusNode) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: const InputDecoration(
                hintText: 'جستجوی کشور و انتخاب...',
                prefixIcon: Icon(Icons.flag),
                border: InputBorder.none,
              ),
            );
          },
          controller: _countryController,
          emptyBuilder: (_) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text('موردی یافت نشد'),
          ),
          suggestionsCallback: (pattern) {
            if (pattern.isEmpty) return [];
            return _allCountries
                .where(
                  (c) => c.contains(pattern) && !_selectedCountries.contains(c),
                )
                .take(20)
                .toList();
          },
          itemBuilder: (context, suggestion) =>
              ListTile(title: Text(suggestion)),
          onSelected: (suggestion) {
            if (!_selectedCountries.contains(suggestion)) {
              setState(() {
                _selectedCountries.add(suggestion);
              });
            }
            _countryController.clear();
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _selectedCountries.map((country) {
            return Chip(
              label: Text(country),
              onDeleted: () {
                setState(() {
                  _selectedCountries.remove(country);
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGenres(Map<String, String> genresMap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ژانرها:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 12,
          children: genresMap.entries.map((entry) {
            final key = entry.key;
            final label = entry.value;
            final selected = _selectedGenres.contains(key);
            return FilterChip(
              label: Text(label),
              selected: selected,
              selectedColor: Colors.blueAccent.withOpacity(0.2),
              checkmarkColor: Colors.blue,
              onSelected: (value) {
                setState(() {
                  value
                      ? _selectedGenres.add(key)
                      : _selectedGenres.remove(key);
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton.icon(
      icon: const Icon(Icons.check, size: 22, color: Colors.white),
      label: Text(
        widget.movie == null ? 'ثبت فیلم' : 'ویرایش فیلم',
        style: TextStyle(color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
      ),
      onPressed: _submitForm,
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedGenres.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حداقل یک ژانر انتخاب کنید')),
      );
      return;
    }

    final controller = ref.read(movieControllerProvider.notifier);

    final movie = MovieEntity(
      id: widget.movie?.id ?? '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      director: _directorController.text.trim(),
      releaseYear: int.tryParse(_yearController.text.trim()),
      genres: _selectedGenres,
      actors: _selectedActors,
      thumbnailUrl: _thumbnailController.text.trim(),
      videoUrl: _videoController.text.trim(),
      countries: _selectedCountries,
      durationMinutes: int.tryParse(_durationController.text.trim()),
      tags: _tagsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      isPremium: _isPremium,
    );

    late Future<void> action;

    if (widget.movie == null) {
      // آپلود جدید
      if (kIsWeb) {
        if (_videoBytes == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('یک فایل ویدیو انتخاب کنید')),
          );
          return;
        }
        action = controller.uploadMovie(movie: movie, fileBytes: _videoBytes!);
      } else {
        if (_videoFilePath == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('یک فایل ویدیو انتخاب کنید')),
          );
          return;
        }
        action = controller.uploadMovie(
          movie: movie,
          filePath: _videoFilePath!,
        );
      }
    } else {
      // بروزرسانی
      action = controller.updateMovie(widget.movie!.id!, movie);
      action.then((_) => Navigator.pop(context, true)).catchError((err) {
        String message;
        if (err is ServerException) {
          message = err.message;
        } else if (err is AsyncError) {
          final innerError = err.error;
          message = innerError is ServerException
              ? innerError.message
              : innerError.toString();
        } else {
          message = err.toString();
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      });
    }
  }
}
