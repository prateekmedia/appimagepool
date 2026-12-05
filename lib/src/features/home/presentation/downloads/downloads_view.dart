import 'dart:io';

import 'package:appimagepool/src/features/download/data/download_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:libadwaita/libadwaita.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:appimagepool/src/utils/utils.dart';
import 'package:appimagepool/translations/translations.dart';

class DownloadsView extends HookConsumerWidget {
  final ValueNotifier<String> searchedTerm;

  const DownloadsView({super.key, required this.searchedTerm});

  @override
  Widget build(context, ref) {
    final listDownloads = ref
        .watch(downloadProvider)
        .downloadList
        .where(
          (element) => element.name.toLowerCase().contains(
            searchedTerm.value.toLowerCase(),
          ),
        )
        .toList();
    return listDownloads.isNotEmpty
        ? AdwClamp.scrollable(
            controller: ScrollController(),
            child: AdwPreferencesGroup(
              children: [
                ListView.builder(
                  primary: false,
                  shrinkWrap: true,
                  itemBuilder: (ctx, index) {
                    final i = listDownloads[index];

                    void removeItem() async {
                      if (!i.cancelToken.isCancelled) {
                        final file = File(i.downloadLocation + i.name);
                        if (file.existsSync()) {
                          file.deleteSync();
                        }
                      }
                      ref.read(downloadProvider).downloadList.remove(i);
                      ref.read(downloadProvider).refresh();
                    }

                    return ListTile(
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Text(
                            i.name,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyLarge,
                          ),
                          LinearProgressIndicator(
                            value: i.totalBytes != 0
                                ? i.actualBytes / i.totalBytes
                                : 0,
                            minHeight: 10,
                          ),
                          const SizedBox.shrink(),
                        ],
                      ),
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      subtitle: Text(
                        i.cancelToken.isCancelled
                            ? AppLocalizations.of(context)!.cancelled
                            : i.actualBytes == 0
                            ? AppLocalizations.of(context)!.startingDownload
                            : i.actualBytes == i.totalBytes
                            ? AppLocalizations.of(context)!.downloadCompleted
                            : "${i.actualBytes.getFileSize()}/${i.totalBytes.getFileSize()}",
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          if (i.cancelToken.isCancelled ||
                              (i.actualBytes == i.totalBytes &&
                                  i.actualBytes != 0)) {
                            removeItem();
                          } else if (i.actualBytes != i.totalBytes ||
                              i.actualBytes == 0) {
                            i.cancelToken.cancel("cancelled");
                            ref.read(downloadProvider).refresh();
                          }
                        },
                        icon: Icon(
                          i.cancelToken.isCancelled
                              ? LucideIcons.ban
                              : (i.actualBytes != i.totalBytes ||
                                    i.actualBytes == 0)
                              ? LucideIcons.x
                              : LucideIcons.trash,
                        ),
                      ),
                      onTap:
                          (i.actualBytes == i.totalBytes && i.totalBytes != 0)
                          ? () => ref
                                .read(programUtilsProvider)
                                .runProgram(
                                  location: ref.watch(downloadPathProvider),
                                  program: i.name,
                                )
                          : () {},
                    );
                  },
                  itemCount: listDownloads.length,
                ),
              ],
            ),
          )
        : const Center(child: Text('No Downloads found'));
  }
}
