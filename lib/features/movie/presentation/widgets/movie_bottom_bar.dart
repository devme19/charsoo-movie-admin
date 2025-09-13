import 'package:flutter/material.dart';

class MovieBottomBar extends StatelessWidget {
  final int selectedLimit;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onLimitChanged;

  const MovieBottomBar({
    super.key,
    required this.selectedLimit,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    required this.onLimitChanged,
  });

  List<int> _visiblePages() {
    const int maxVisible = 5; // تعداد صفحات اطراف صفحه فعلی
    List<int> pages = [];

    if (totalPages <= maxVisible + 2) {
      // همه صفحات رو نشون بده
      pages = List.generate(totalPages, (i) => i + 1);
    } else {
      // همیشه اول و آخر رو نشون بده
      pages.add(1);

      int start = (currentPage - 2).clamp(2, totalPages - 3);
      int end = (currentPage + 2).clamp(4, totalPages - 1);

      if (start > 2) pages.add(-1); // ellipsis
      pages.addAll(List.generate(end - start + 1, (i) => start + i));
      if (end < totalPages - 1) pages.add(-1); // ellipsis

      pages.add(totalPages);
    }

    return pages;
  }

  @override
  Widget build(BuildContext context) {
    List<int> pages = _visiblePages();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // تعداد رکورد
          DropdownButton<int>(
            value: selectedLimit,
            items: [5, 10, 20, 50]
                .map((e) => DropdownMenuItem(value: e, child: Text('نمایش $e')))
                .toList(),
            onChanged: (value) {
              if (value != null) onLimitChanged(value);
            },
          ),

          // شماره صفحات
          Row(
            children: pages.map((page) {
              if (page == -1) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text("..."),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: page == currentPage
                        ? Colors.deepPurple
                        : Colors.grey.shade300,
                    minimumSize: const Size(36, 36),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => onPageChanged(page),
                  child: Text(
                    page.toString(),
                    style: TextStyle(
                      color: page == currentPage ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // افزودن فیلم
        ],
      ),
    );
  }
}
