import '../../source/main_roads/main_roads_association_diagnostics.dart';
import '../../source/main_roads/tandem_drive_network.dart';

/// Observational diagnostics, never routing constraints.
sealed class AssociationDiagnosticsState {
  const AssociationDiagnosticsState();
}

class AssociationDiagnosticsIdle extends AssociationDiagnosticsState {
  const AssociationDiagnosticsIdle();
}

class AssociationDiagnosticsLoading extends AssociationDiagnosticsState {
  const AssociationDiagnosticsLoading(this.network);

  final TandemDriveNetwork network;
}

class AssociationDiagnosticsReady extends AssociationDiagnosticsState {
  const AssociationDiagnosticsReady(this.report);

  final MainRoadsAssociationReport report;
}

/// A report with explicit source, provenance, or interpretation limitations.
class AssociationDiagnosticsLimited extends AssociationDiagnosticsState {
  const AssociationDiagnosticsLimited(this.report);

  final MainRoadsAssociationReport report;
}

class AssociationDiagnosticsFailure extends AssociationDiagnosticsState {
  const AssociationDiagnosticsFailure(
      this.network, this.error, this.stackTrace);

  final TandemDriveNetwork network;
  final Object error;
  final StackTrace stackTrace;
}

/// The application selection is not a supported Tandem Drive network.
class AssociationDiagnosticsUnsupported extends AssociationDiagnosticsState {
  const AssociationDiagnosticsUnsupported(this.selection);

  final String selection;
}
