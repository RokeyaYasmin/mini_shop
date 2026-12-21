import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/core/utils/debouncer.dart';

void main() {
  test('runs the action once after the duration elapses', () {
    fakeAsync((FakeAsync async) {
      final Debouncer debouncer = Debouncer(
        duration: const Duration(milliseconds: 400),
      );
      int callCount = 0;

      debouncer.run(() => callCount++);
      async.elapse(const Duration(milliseconds: 399));
      expect(callCount, 0);

      async.elapse(const Duration(milliseconds: 1));
      expect(callCount, 1);

      debouncer.dispose();
    });
  });

  test(
    'cancels the previous call when run again before the duration elapses',
    () {
      fakeAsync((FakeAsync async) {
        final Debouncer debouncer = Debouncer(
          duration: const Duration(milliseconds: 400),
        );
        int callCount = 0;

        debouncer.run(() => callCount++);
        async.elapse(const Duration(milliseconds: 200));
        debouncer.run(() => callCount++);
        async.elapse(const Duration(milliseconds: 400));

        expect(callCount, 1);

        debouncer.dispose();
      });
    },
  );

  test('dispose cancels a pending call', () {
    fakeAsync((FakeAsync async) {
      final Debouncer debouncer = Debouncer(
        duration: const Duration(milliseconds: 400),
      );
      int callCount = 0;

      debouncer.run(() => callCount++);
      debouncer.dispose();
      async.elapse(const Duration(milliseconds: 400));

      expect(callCount, 0);
    });
  });
}
