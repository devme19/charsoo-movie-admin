import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../domain/entity/actor_entity.dart';
import '../controller/movie.controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActorSelector extends ConsumerWidget {
  final List<ActorEntity> selectedActors;
  final Function(List<ActorEntity>) onActorsChanged;

  const ActorSelector({
    super.key,
    required this.selectedActors,
    required this.onActorsChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movieController = ref.read(movieControllerProvider.notifier);
    final TextEditingController textEditingController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TypeAheadField<ActorEntity>(
          controller: textEditingController,
          suggestionsCallback: (pattern) async {
            if (pattern.isEmpty) return [];
            return await movieController.getActors(filter: pattern);
          },
          builder: (context, controller, focusNode) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: const InputDecoration(
                labelText: 'بازیگران',
                hintText: 'نام بازیگر را جستجو کنید...',
                border: InputBorder.none,
              ),
              textAlign: TextAlign.right,
            );
          },
          itemBuilder: (context, suggestion) {
            return ListTile(title: Text(suggestion.name ?? ''));
          },
          onSelected: (suggestion) {
            if (!selectedActors.any((a) => a.name == suggestion.name)) {
              final updatedList = List<ActorEntity>.from(selectedActors)
                ..add(suggestion);
              onActorsChanged(updatedList);
            }
            textEditingController.clear();
          },
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              child: const Icon(Icons.add),
              onTap: () async {
                final newActorName = textEditingController.text;
                if (newActorName.isNotEmpty) {
                  // نمایش دیالوگ برای دریافت PhotoUrl (اختیاری)
                  final photoUrl = await _showAddPhotoDialog(
                    context,
                    newActorName,
                  );
                  final updatedList = List<ActorEntity>.from(selectedActors)
                    ..add(ActorEntity(name: newActorName, photoUrl: photoUrl));
                  onActorsChanged(updatedList);
                  textEditingController.clear();
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (selectedActors.isNotEmpty)
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: selectedActors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final actor = selectedActors[index];
                return Chip(
                  label: Text(actor.name ?? ''),
                  avatar: actor.photoUrl != null && actor.photoUrl!.isNotEmpty
                      ? CircleAvatar(
                          backgroundImage: NetworkImage(actor.photoUrl!),
                        )
                      : const CircleAvatar(
                          child: Icon(Icons.person, size: 16.0),
                        ),
                  deleteIcon: const Icon(Icons.close),
                  onDeleted: () {
                    final updatedList = List<ActorEntity>.from(selectedActors)
                      ..removeWhere((a) => a.name == actor.name);
                    onActorsChanged(updatedList);
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  // تابع برای نمایش دیالوگ
  Future<String?> _showAddPhotoDialog(
    BuildContext context,
    String actorName,
  ) async {
    String? photoUrl;
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('افزودن عکس برای $actorName (اختیاری)'),
          content: TextField(
            onChanged: (value) {
              photoUrl = value;
            },
            decoration: const InputDecoration(
              hintText: 'لینک عکس را وارد کنید...',
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('لغو'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('افزودن'),
              onPressed: () {
                Navigator.of(context).pop(photoUrl);
              },
            ),
          ],
        );
      },
    );
  }
}
