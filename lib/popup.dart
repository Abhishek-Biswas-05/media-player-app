import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'global.dart';

class VideoOptionsMenu extends StatelessWidget {
  final VideoModel video;

  const VideoOptionsMenu({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == "properties") {
          _showPropertiesDialog(context, video);
        } else if (value == "library") {
          _showLibraryDialog(context, video);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: "properties",
          child: Text("Properties"),
        ),
        const PopupMenuItem(
          value: "library",
          child: Text("Add to Library"),
        ),
      ],
    );
  }
}

/// Properties dialog
void _showPropertiesDialog(BuildContext context, VideoModel video) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Properties"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Name: ${video.name}"),
          const SizedBox(height: 8),
          Text("Path: ${video.path}"),
          const SizedBox(height: 8),
          Text("Length: ${_formatDuration(video.length)}"),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Done"),
        )
      ],
    ),
  );
}

/// Library dialog (Checklist)
void _showLibraryDialog(BuildContext context, VideoModel video) {
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final sections = sectionBox.values.toList();

          return AlertDialog(
            title: const Text("Add to Library"),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final section in sections)
                    CheckboxListTile(
                      title: Text(section.name),
                      value: section.videos.contains(video),
                      onChanged: (checked) async {
                        if (checked == true) {
                          await addVideoToSection(section.key as int, video);
                        } else {
                          await removeVideoFromSection(section.key as int, video);
                        }
                        setState(() {}); // refresh checkboxes
                      },
                    ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.edit),
                    title: const Text("Edit Libraries"),
                    onTap: () {
                      Navigator.pop(context);
                      _showEditLibrariesDialog(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text("Add New Library"),
                    onTap: () {
                      Navigator.pop(context);
                      _showAddLibraryDialog(context, video: video);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Edit libraries dialog
void _showEditLibrariesDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Edit Libraries"),
        content: SizedBox(
          width: double.maxFinite,
          child: ValueListenableBuilder(
            valueListenable: sectionBox.listenable(),
            builder: (context, Box<Section> box, _) {
              final sections = box.values.toList();

              return ListView.builder(
                shrinkWrap: true,
                itemCount: sections.length,
                itemBuilder: (context, index) {
                  final section = sections[index];
                  return ListTile(
                    title: Text(section.name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        /// Rename button
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            final renameController =
                            TextEditingController(text: section.name);
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Rename Library"),
                                content: TextField(
                                  controller: renameController,
                                  decoration: const InputDecoration(
                                    labelText: "New name",
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text("Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final newName =
                                      renameController.text.trim();
                                      if (newName.isNotEmpty) {
                                        section.name = newName;
                                        await section.save();
                                      }
                                      Navigator.pop(ctx);
                                    },
                                    child: const Text("Save"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        /// Delete button
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Confirm"),
                                content:
                                Text("Delete library '${section.name}'?"),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: const Text("Cancel"),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, true),
                                    child: const Text("Yes"),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await removeSection(section.key as int);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      );
    },
  );
}

/// Add new library dialog
void _showAddLibraryDialog(BuildContext context, {VideoModel? video}) {
  final controller = TextEditingController();
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Add New Library"),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          labelText: "Library name",
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () async {
            if (controller.text.trim().isNotEmpty) {
              final sectionKey = await addSection(controller.text.trim());
              if (video != null) {
                await addVideoToSection(sectionKey, video);
              }
            }
            Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    ),
  );
}

/// Duration formatting helper
String _formatDuration(Duration d) {
  String twoDigits(int n) => n.toString().padLeft(2, "0");
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60);
  final seconds = d.inSeconds.remainder(60);

  if (hours > 0) {
    return "${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}";
  } else {
    return "${twoDigits(minutes)}:${twoDigits(seconds)}";
  }
}
