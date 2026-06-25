import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rxdart/rxdart.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../main.dart';

class YandexScreen extends StatelessWidget {
  const YandexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        centerTitle: true,
        leading: Icon(CupertinoIcons.search, color: Colors.white, size: 24),
        title: Text(
          "Now playing:\n    My vibe",
          style: GoogleFonts.workSans(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          Icon(Icons.settings, color: Colors.white, size: 28),
          SizedBox(width: 15),
          Icon(CupertinoIcons.tv, color: Colors.white, size: 24),
          SizedBox(width: 10),
        ],
      ),
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StreamBuilder(
                stream: audioHandler.mediaItem,
                builder: (context, snapShot) {
                  if (snapShot.hasData) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: StreamBuilder(
                              stream: audioHandler.playbackState
                                  .map((status) => status.processingState)
                                  .distinct(),
                              builder: (context, snap) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Stack(
                                    children: [
                                      Image.network(
                                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRWgiMD_v-E6dMp8l4rSQKvIw8S8K3tWL1iOA&s',
                                        height:
                                            MediaQuery.of(context).size.height *
                                            0.5,
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.85,
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 0,
                                        top: 0,
                                        child: Visibility(
                                          visible:
                                              snap.data ==
                                                  AudioProcessingState
                                                      .buffering ||
                                              snap.data ==
                                                  AudioProcessingState.loading,
                                          child: CupertinoActivityIndicator(),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    return SizedBox();
                  }
                },
              ),
              SizedBox(height: 10),
              StreamBuilder<MediaItem?>(
                stream: audioHandler.mediaItem,
                builder: (context, snapshot) {
                  final mediaItem = snapshot.data;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Row(
                        children: [
                          Text(
                            mediaItem?.title ?? '',
                            style: GoogleFonts.workSans(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                          Spacer(),
                          IconButton(
                            onPressed: () async {
                              final mediaItem =
                                  await audioHandler.mediaItem.first;
                              if (mediaItem != null) {
                                await Share.share(
                                  '🎵 ${mediaItem.title}\n'
                                  '👤 ${mediaItem.artist}\n\n'
                                  '🔗 ${mediaItem.id}',
                                  subject: "Check out this song!",
                                );
                              }
                            },
                            icon: Icon(
                              CupertinoIcons.share,
                              size: 28,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          IconButton(
                            onPressed: () {},
                            icon: Icon(
                              Icons.more_horiz_outlined,
                              size: 28,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                        ],
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 10),
              StreamBuilder<MediaItem?>(
                stream: audioHandler.mediaItem,
                builder: (context, snapshot) {
                  final mediaItem = snapshot.data;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        mediaItem?.artist ?? '',
                        style: GoogleFonts.workSans(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
              StreamBuilder(
                stream: _mediaStateStream,
                builder: (context, snapshot) {
                  final mediaState = snapshot.data;
                  if (mediaState != null) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Slider.adaptive(
                        min: 0.0,
                        value: mediaState.position.inSeconds.toDouble(),
                        max: mediaState.mediaItem!.duration!.inSeconds
                            .toDouble(),
                        onChanged: (value) {
                          print(value);
                          audioHandler.seek(Duration(seconds: value.toInt()));
                        },
                      ),
                    );
                  } else {
                    return SizedBox();
                  }
                },
              ),
              SizedBox(height: 50),
              // Play/pause/stop buttons.
              StreamBuilder<bool>(
                stream: audioHandler.playbackState
                    .map((state) => state.playing)
                    .distinct(),
                builder: (context, snapshot) {
                  final playing = snapshot.data ?? false;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 25),
                      Icon(
                        CupertinoIcons.heart_slash,
                        size: 28,
                        color: Colors.white,
                      ),
                      Spacer(),
                      _button(
                        CupertinoIcons.chevron_left_2,
                        audioHandler.rewind,
                      ),
                      SizedBox(width: 5),
                      if (playing)
                        _buttonPlayStop(Icons.pause, audioHandler.pause)
                      else
                        _buttonPlayStop(Icons.play_arrow, audioHandler.play),
                      SizedBox(width: 5),
                      _button(
                        CupertinoIcons.chevron_right_2,
                        audioHandler.fastForward,
                      ),
                      Spacer(),
                      Icon(CupertinoIcons.heart, size: 28, color: Colors.white),
                      SizedBox(width: 25),
                    ],
                  );
                },
              ),
              // A seek bar.
              // StreamBuilder<MediaState>(
              //   stream: _mediaStateStream,
              //   builder: (context, snapshot) {
              //     final mediaState = snapshot.data;
              //     return SeekBar(
              //       duration: mediaState?.mediaItem?.duration ?? Duration.zero,
              //       position: mediaState?.position ?? Duration.zero,
              //       onChangeEnd: (newPosition) {
              //         audioHandler.seek(newPosition);
              //       },
              //     );
              //   },
              // ),
              // Display the processing state.
              StreamBuilder<AudioProcessingState>(
                stream: audioHandler.playbackState
                    .map((state) => state.processingState)
                    .distinct(),
                builder: (context, snapshot) {
                  final processingState =
                      snapshot.data ?? AudioProcessingState.idle;
                  return Text(
                    "Processing state: ${describeEnum(processingState)}",
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Stream<MediaState> get _mediaStateStream =>
      Rx.combineLatest2<MediaItem?, Duration, MediaState>(
        audioHandler.mediaItem,
        AudioService.position,
        (mediaItem, position) => MediaState(mediaItem, position),
      );

  IconButton _buttonPlayStop(IconData iconData, VoidCallback onPressed) =>
      IconButton.filled(
        icon: Icon(iconData),
        iconSize: 54.0,
        onPressed: onPressed,
        color: Colors.black,
      );
}

IconButton _button(IconData iconData, VoidCallback onPressed) => IconButton(
  icon: Icon(iconData),
  iconSize: 44,
  onPressed: onPressed,
  color: Colors.white,
);

class MediaState {
  final MediaItem? mediaItem;
  final Duration position;

  MediaState(this.mediaItem, this.position);
}
