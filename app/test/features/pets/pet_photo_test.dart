import 'dart:typed_data';

import 'package:fellakte/features/pets/data/photo_picker.dart';
import 'package:fellakte/features/pets/model/pet.dart';
import 'package:fellakte/features/pets/model/species.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes.dart';

void main() {
  late TestApp app;

  setUp(() {
    app = TestApp();
    app.pets.pets = [
      const Pet(
        id: '1',
        details: PetDetails(name: 'Peppy', species: Species.dog),
      ),
    ];
  });

  String? photoId() => app.pets.pets.single.photoId;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openPhotoMenu(WidgetTester tester) async {
    await app.pump(tester);
    await tap(tester, find.text('Peppy'));
    await tap(tester, find.bySemanticsLabel('Foto ändern'));
  }

  testWidgets('takes a photo and replaces the track', (tester) async {
    app.photoPicker.photo = Uint8List(3);
    await openPhotoMenu(tester);
    expect(find.text('Foto entfernen'), findsNothing);

    await tap(tester, find.text('Foto aufnehmen'));

    expect(app.photoPicker.lastSource, PhotoSource.camera);
    expect(photoId(), 'photo-3');
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as NetworkImage).url, 'http://test/photo-3');
  });

  testWidgets('removes a photo', (tester) async {
    app.photoPicker.photo = Uint8List(3);
    await openPhotoMenu(tester);
    await tap(tester, find.text('Aus der Mediathek wählen'));
    expect(app.photoPicker.lastSource, PhotoSource.library);

    await tap(tester, find.bySemanticsLabel('Foto ändern'));
    await tap(tester, find.text('Foto entfernen'));

    expect(photoId(), isNull);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('changes nothing if the user cancels', (tester) async {
    await openPhotoMenu(tester);
    await tap(tester, find.text('Foto aufnehmen'));

    expect(photoId(), isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('explains that the upload failed', (tester) async {
    app.photoPicker.photo = Uint8List(3);
    await openPhotoMenu(tester);
    app.pets.isOffline = true;
    await tap(tester, find.text('Foto aufnehmen'));

    expect(find.textContaining('Das hat mit dem Foto nicht'), findsOneWidget);
  });
}
