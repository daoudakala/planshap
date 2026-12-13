import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

void main() {
  const video = PresentationVideo(url: 'https://cdn.example/v.mp4', durationSeconds: 84);

  test('durée lisible', () {
    expect(video.durationLabel, '1:24');
    expect(formatVideoDuration(9), '0:09');
    expect(formatVideoDuration(90), '1:30');
  });

  test('durée lue par le navigateur : arrondie, 1 min 30 au plus', () {
    expect(acceptedVideoSeconds(84.4), 84);
    expect(acceptedVideoSeconds(90.4), 90);
    expect(acceptedVideoSeconds(90.6), isNull);
    expect(acceptedVideoSeconds(0.3), 1);
    for (final invalid in [0.0, -1.0, double.nan, double.infinity]) {
      expect(acceptedVideoSeconds(invalid), isNull, reason: '$invalid');
    }
  });

  test('champs de la fiche : vidéo complète ou absente', () {
    expect(PresentationVideo.fromFields('https://cdn.example/v.mp4', 84), video);
    expect(PresentationVideo.fromFields('https://cdn.example/v.mp4', null), isNull);
    expect(PresentationVideo.fromFields(null, 84), isNull);
    expect(PresentationVideo.fromFields('', 84), isNull);
  });

  test('saisie d’un lieu : vidéo envoyée, ou retirée avec null', () {
    final withVideo = const SpaceInput(name: 'Maquis', categoryId: 'k', cityId: 'c', video: video).toJson();
    expect((withVideo['video_url'], withVideo['video_duration_seconds']), ('https://cdn.example/v.mp4', 84));
    final without = const SpaceInput(name: 'Maquis', categoryId: 'k', cityId: 'c').toJson();
    expect(without.containsKey('video_url'), isTrue);
    expect((without['video_url'], without['video_duration_seconds']), (null, null));
  });

  test('saisie d’une annonce : vidéo en création et en modification', () {
    final input = AnnouncementInput(
      spaceId: 's',
      title: 'Soirée',
      type: AnnouncementType.values.first,
      startsAt: DateTime.utc(2026, 12, 20, 18),
      endsAt: DateTime.utc(2026, 12, 20, 23),
      video: video,
    );
    expect(input.toCreateJson()['video_duration_seconds'], 84);
    expect(input.toUpdateJson()['video_url'], 'https://cdn.example/v.mp4');
  });

  test('usages vidéo envoyés au backend', () {
    expect(MediaPurpose.spaceVideo.wire, 'space_video');
    expect(MediaPurpose.eventVideo.wire, 'event_video');
    expect(MediaPurpose.announcementVideo.wire, 'announcement_video');
  });
}
