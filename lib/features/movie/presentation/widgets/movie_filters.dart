import 'package:flutter/material.dart';
import '../controller/movie.controller.dart';

import 'package:flutter/material.dart';
import '../controller/movie.controller.dart';

class MovieFilters extends StatelessWidget {
  final bool isMobile;
  final MovieController controller;
  final VoidCallback applyFilters;

  final String? titleFilter;
  final String? yearFilter;
  final String? directorFilter;
  final String? actorFilter;
  final String? genreFilter;

  final ValueChanged<String?> onTitleChanged;
  final ValueChanged<String?> onYearChanged;
  final ValueChanged<String?> onDirectorChanged;
  final ValueChanged<String?> onActorChanged;
  final ValueChanged<String?> onGenreChanged;

  const MovieFilters({
    super.key,
    required this.isMobile,
    required this.controller,
    required this.applyFilters,
    required this.titleFilter,
    required this.yearFilter,
    required this.directorFilter,
    required this.actorFilter,
    required this.genreFilter,
    required this.onTitleChanged,
    required this.onYearChanged,
    required this.onDirectorChanged,
    required this.onActorChanged,
    required this.onGenreChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      _buildTextField('عنوان', titleFilter, onTitleChanged, Icons.search),
      _buildTextField(
        'سال',
        yearFilter,
        onYearChanged,
        Icons.calendar_today,
        keyboard: TextInputType.number,
      ),
      _buildTextField(
        'کارگردان',
        directorFilter,
        onDirectorChanged,
        Icons.person,
      ),
      _buildTextField(
        'بازیگر',
        actorFilter,
        onActorChanged,
        Icons.person_outline,
      ),
      _buildGenreDropdown(),
      SizedBox(
        width: isMobile ? double.infinity : 180,
        child: ElevatedButton.icon(
          onPressed: applyFilters,
          icon: const Icon(Icons.filter_alt, color: Colors.white),
          label: const Text(
            'اعمال فیلتر',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    ];

    return isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: filters
                .map(
                  (widget) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: widget,
                  ),
                )
                .toList(),
          )
        : Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: filters,
          );
  }

  Widget _buildTextField(
    String label,
    String? value,
    ValueChanged<String?> onChanged,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return SizedBox(
      width: 200,
      child: TextFormField(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
        keyboardType: keyboard,
        onFieldSubmitted: (text) =>
            onChanged(text.trim().isEmpty ? null : text.trim()),
        onChanged: (text) =>
            onChanged(text.trim().isEmpty ? null : text.trim()),
      ),
    );
  }

  Widget _buildGenreDropdown() {
    return SizedBox(
      width: isMobile ? double.infinity : 200,
      child: DropdownButtonFormField<String>(
        value: genreFilter,
        decoration: const InputDecoration(
          labelText: 'ژانر',
          border: OutlineInputBorder(),
        ),
        items: [
          const DropdownMenuItem(value: null, child: Text('همه ژانرها')),
          ...controller.genresMap.entries
              .map(
                (entry) => DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              )
              .toList(),
        ],
        onChanged: onGenreChanged,
      ),
    );
  }
}
