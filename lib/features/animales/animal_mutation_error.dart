import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../l10n/app_localizations.dart';
import 'group_meat_admission.dart';

/// Presentation-only mapping: neither SQL text nor private detail JSON is UI copy.
String animalMutationError(Object error, AppLocalizations l10n) {
  if (error is GroupMeatBaselineRequired) return l10n.groupMeatBaselineRequired;
  if (error is PostgrestException) {
    if (error.code == '42501' ||
        error.code == 'PGRST301' ||
        error.code == '401' ||
        error.code == '403') {
      return l10n.animalMutationAccessDenied;
    }
    if (error.details is String) {
      Object? detail;
      try {
        detail = jsonDecode(error.details as String);
      } on FormatException {
        detail = null;
      }
      if (detail is Map &&
          detail['contract_version'] == 'group-economics.forward.v3') {
        if (detail['code'] == 'baseline_required') {
          return l10n.groupMeatBaselineRequired;
        }
        if (detail['code'] == 'closed_period_immutable') {
          return l10n.animalMutationClosed;
        }
        if (const [
          'invalid_request',
          'incomplete_acquisition_basis',
          'ambiguous_acquisition_basis',
          'operation_payload_conflict',
        ].contains(detail['code'])) {
          return l10n.animalMutationInvalid;
        }
      }
    }
    if (error.code == '23514') return l10n.animalMutationCapturedRefusal;
    if (['22023', '23503', '23505', '40001'].contains(error.code)) {
      return l10n.animalMutationInvalid;
    }
  }
  return l10n.groupMeatMutationError;
}
