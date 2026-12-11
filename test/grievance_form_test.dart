import 'package:flutter_test/flutter_test.dart';
import 'package:strelema/core/utils/mobile_number_formatter.dart';
import 'package:strelema/core/utils/validators.dart';
import 'package:strelema/features/new_entry/models/grievance_model.dart';

void main() {
  group('mobile', () {
    test('requires a number', () {
      expect(Validators.mobile(''), 'Mobile number is required');
    });

    test('must start with 6, 7, 8 or 9', () {
      expect(
        Validators.mobile('12345 678'),
        'Must be 10 digits and start with 6, 7, 8 or 9',
      );
    });

    test('reports how many digits were entered', () {
      expect(
        Validators.mobile('98765 4321'),
        'Enter a valid 10-digit mobile number (9 entered)',
      );
    });

    test('accepts a formatted 10-digit number', () {
      expect(Validators.mobile('98765 43210'), isNull);
    });
  });

  group('citizen name', () {
    test('needs at least 3 letters', () {
      expect(Validators.citizenName(''), isNotNull);
      expect(Validators.citizenName('A 1'), isNotNull);
      expect(Validators.citizenName('Sunita Ramesh Pawar'), isNull);
      expect(Validators.citizenName('सुनीता'), isNull);
    });
  });

  test('mobile formatter groups digits and caps at 10', () {
    expect(MobileNumberFormatter.format('987654321099'), '98765 43210');
    expect(MobileNumberFormatter.format('98a76'), '9876');
  });

  group('priority suggestion', () {
    test('follows sentiment', () {
      expect(
        suggestPriority(GrievanceCategory.garbage, Sentiment.negative),
        GrievancePriority.high,
      );
      expect(
        suggestPriority(GrievanceCategory.garbage, Sentiment.positive),
        GrievancePriority.low,
      );
      expect(
        suggestPriority(GrievanceCategory.garbage, Sentiment.neutral),
        GrievancePriority.medium,
      );
    });

    test('raises essential services to high', () {
      expect(
        suggestPriority(GrievanceCategory.waterSupply, Sentiment.neutral),
        GrievancePriority.high,
      );
      expect(
        suggestPriority(GrievanceCategory.electricity, null),
        GrievancePriority.high,
      );
    });
  });

  test('local id uses client initials, date and a padded sequence', () {
    expect(
      GrievanceModel.buildLocalId('ss', DateTime(2026, 12, 10), 8),
      'GRV-SS-1210-0008',
    );
  });

  test('draft survives a round trip', () {
    final draft = GrievanceDraft(
      localId: 'GRV-SS-1210-0008',
      clientId: 'siddharth-shirole',
      wardId: 'w1',
      citizenName: 'Sunita Ramesh Pawar',
      mobile: '9876543210',
      category: GrievanceCategory.waterSupply,
      sentiment: Sentiment.negative,
      priority: GrievancePriority.high,
      priorityManual: false,
      photos: const [GrievancePhoto(path: '/tmp/a.jpg', bytes: 2048)],
      notes: 'No water for 4 days',
      savedAt: DateTime(2026, 12, 10, 10, 41),
    );

    final restored = GrievanceDraft.fromMap(draft.toMap());

    expect(restored.category, GrievanceCategory.waterSupply);
    expect(restored.sentiment, Sentiment.negative);
    expect(restored.photos.single.bytes, 2048);
    expect(restored.savedAt, draft.savedAt);
  });
}
