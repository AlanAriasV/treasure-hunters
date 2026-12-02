import 'package:flutter/widgets.dart';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:treasure_hunters/game/game.dart';

class SettingsPanel extends ConsumerWidget {
  const SettingsPanel({
    this.title = 'options',
    this.padding = const EdgeInsets.all(32),
    this.footer,
    super.key,
  });

  final String? title;
  final EdgeInsetsGeometry padding;
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Settings settingsNotifier = ref.read(settingsProvider.notifier);
    final int musicVolume = ref.watch(musicVolumeProvider);
    final int sfxVolume = ref.watch(sfxVolumeProvider);

    return PixelPanel.yellowPaper(
      padding: padding,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double buttonsWidth =
              (UiSliderGrids.leftButton.sourceSize.width + UiSliderGrids.rightButton.sourceSize.width) * 4.0 + 16.0;
          final double railWidth = (constraints.maxWidth - buttonsWidth).clamp(80.0, 250.0);

          return Column(
            spacing: 32,
            children: <Widget>[
              if (title != null) PixelText(title!, scale: 4.0),
              Column(
                spacing: 16,
                children: <Widget>[
                  Row(
                    spacing: 16,
                    children: <Widget>[
                      PixelIcon(musicVolume > 0 ? UiIcon.volumeOn : UiIcon.volumeOff, scale: 4.0),
                      const PixelText('music', scale: 4.0),
                      const Spacer(),
                      PixelText('$musicVolume%', scale: 4.0),
                    ],
                  ),
                  PixelSlider(
                    onLeftTap: () => settingsNotifier.decreaseMusicVolume(1),
                    onRightTap: () => settingsNotifier.increaseMusicVolume(1),
                    onChanged: (int value) => settingsNotifier.musicVolume = value,
                    railWidth: railWidth,
                    value: musicVolume,
                  ),
                ],
              ),
              Column(
                spacing: 16,
                children: <Widget>[
                  Row(
                    spacing: 16,
                    children: <Widget>[
                      PixelIcon(sfxVolume > 0 ? UiIcon.volumeOn : UiIcon.volumeOff, scale: 4.0),
                      const PixelText('sfx', scale: 4.0),
                      const Spacer(),
                      PixelText('$sfxVolume%', scale: 4.0),
                    ],
                  ),
                  PixelSlider(
                    onLeftTap: () => settingsNotifier.decreaseSfxVolume(1),
                    onRightTap: () => settingsNotifier.increaseSfxVolume(1),
                    onChanged: (int value) => settingsNotifier.sfxVolume = value,
                    railWidth: railWidth,
                    value: sfxVolume,
                  ),
                ],
              ),
              if (footer != null) ...<Widget>[const Spacer(), footer!],
            ],
          );
        },
      ),
    );
  }
}
