import 'package:flutter_test/flutter_test.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/events/event_form_logic.dart';
import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/models.dart';

import 'event_fixtures.dart';

void main() {
  group('ics', () {
    test('one VEVENT, escaped and in UTC; an hour when there is no end', () {
      final ics = buildEventIcs(
        id: 9,
        title: 'Spisning; med venner, og mad',
        description: 'Linje 1\nLinje 2',
        location: 'Folkets Hus',
        startsAt: DateTime.utc(2027, 3, 5, 17),
        url: 'https://app.theta.dk/begivenheder/9',
        seeEvent: 'Se begivenheden',
        now: DateTime.utc(2026, 12, 1, 8),
      );
      expect(ics, startsWith('BEGIN:VCALENDAR\r\n'));
      expect(ics, endsWith('END:VCALENDAR\r\n'));
      expect(ics, contains('UID:event-9@theta.dk'));
      expect(ics, contains('DTSTART:20270305T170000Z'));
      expect(ics, contains('DTEND:20270305T180000Z'));
      expect(ics, contains('DTSTAMP:20261201T080000Z'));
      expect(ics, contains(r'SUMMARY:Spisning\; med venner\, og mad'));
      expect(ics, contains(r'DESCRIPTION:Linje 1\nLinje 2\n\nSe begivenheden'));
      expect(ics, contains('LOCATION:Folkets Hus'));
    });

    test('long lines fold at 75 octets', () {
      final ics = buildEventIcs(
        id: 1,
        title: 'æ' * 80,
        startsAt: DateTime.utc(2027),
        url: 'u',
        seeEvent: 's',
      );
      final summary = ics
          .split('\r\n')
          .skipWhile((l) => !l.startsWith('SUMMARY:'))
          .first;
      expect(summary.length, lessThan(80));
      expect(ics, contains('\r\n æ'));
    });

    test('file names are slugs', () {
      expect(
        icsFilename('Fællesspisning på Ø!', 'begivenhed'),
        'faellesspisning-paa-oe.ics',
      );
      expect(icsFilename('???', 'begivenhed'), 'begivenhed.ics');
    });
  });

  test('locationHref takes web links only', () {
    expect(locationHref('theta.dk/x'), 'https://theta.dk/x');
    expect(locationHref('https://zoom.us/j/1'), 'https://zoom.us/j/1');
    expect(locationHref('javascript:alert(1)'), isNull);
    expect(locationHref('https://a:b@evil.dk'), isNull);
    expect(locationHref('  '), isNull);
    expect(locationHref(null), isNull);
  });

  test('share path: the sign-up page while open sign-up runs', () {
    final open = ThetaEvent.fromJson(
      eventJson(
        9,
        openSignup: true,
        startsAt: '2027-03-05T17:00:00.000Z',
        endsAt: null,
      ),
    );
    expect(
      eventSharePath(open, now: DateTime.utc(2027)),
      '/begivenheder/9/tilmeld',
    );
    expect(eventSharePath(open, now: DateTime.utc(2028)), '/begivenheder/9');
    final closed = ThetaEvent.fromJson(eventJson(9));
    expect(eventSharePath(closed, now: DateTime.utc(2027)), '/begivenheder/9');
    expect(thetaUrl('/begivenheder/9'), '$kThetaUrl/begivenheder/9');
    expect(
      routeHref(const EventPoint(56.1, 10.2)),
      'https://www.openstreetmap.org/directions?to=56.1,10.2',
    );
  });

  group('series', () {
    test('weekly and fortnightly counts', () {
      final start = DateTime(2027, 1, 4);
      expect(seriesDateCount(start, 'weekly', DateTime(2027, 1, 25)), 4);
      expect(seriesDateCount(start, 'biweekly', DateTime(2027, 1, 25)), 2);
      expect(seriesDateCount(start, 'triweekly', DateTime(2027, 1, 4)), 1);
    });

    test('monthly: the same weekday of the same week', () {
      // 2027-01-05 is the first Tuesday of January.
      final start = DateTime(2027, 1, 5);
      expect(seriesDateCount(start, 'monthly', DateTime(2027, 4, 30)), 4);
      // A fifth Friday is skipped in months that have none.
      final fifth = DateTime(2027, 1, 29);
      expect(seriesDateCount(fifth, 'monthly', DateTime(2027, 6, 30)), 2);
    });

    test('the end must be after the start, within a year, two dates', () {
      final start = DateTime(2027, 1, 4, 17);
      expect(repeatUntilProblem(start, 'weekly', null), 'range');
      expect(
        repeatUntilProblem(start, 'weekly', DateTime(2027, 1, 4)),
        'range',
      );
      expect(
        repeatUntilProblem(start, 'weekly', DateTime(2028, 2, 1)),
        'range',
      );
      expect(
        repeatUntilProblem(start, 'weekly', DateTime(2027, 1, 8)),
        'oneDate',
      );
      expect(repeatUntilProblem(start, 'weekly', DateTime(2027, 2, 1)), isNull);
    });
  });

  test('invite list: separators, names, duplicates, invalid', () {
    final p = parseInviteEmails(
      'Anna <Anna@Example.org>, bo@example.org\nikke-en-adresse; bo@example.org',
    );
    expect(p.valid, ['anna@example.org', 'bo@example.org']);
    expect(p.invalid.single.$1, 2);
    expect(p.invalid.single.$2, ['ikke-en-adresse']);
    expect(p.duplicates.single.$1, 'bo@example.org');
    expect(inviteListProblem(p), 'invalid');
    expect(inviteListProblem(parseInviteEmails('a@b.dk')), isNull);
  });
}
