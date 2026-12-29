import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/appointment.dart';
import 'appointment_repository.dart';

/// The appointments of all pets. Must be invalidated after a change.
final appointmentsProvider = FutureProvider<List<Appointment>>(
  (ref) => ref.watch(appointmentRepositoryProvider).list(),
);
