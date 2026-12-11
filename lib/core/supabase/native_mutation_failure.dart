import 'package:supabase_flutter/supabase_flutter.dart';

/// Only confirmed transaction rejections allow replacing a pending operation.
/// Gateway failures (including 503) do not prove that a write rolled back.
bool isConfirmedNativeRejection(Object error) =>
    error is PostgrestException &&
    const {
      '40001',
      '42501',
      '22023',
      '23503',
      '23505',
      '23514',
    }.contains(error.code);
