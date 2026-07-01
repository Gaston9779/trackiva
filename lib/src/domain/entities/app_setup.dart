import 'package:trackiva/src/domain/entities/vehicle.dart';

enum ProfessionalRole {
  salesAgent,
  vatProfessional,
  accountant,
  driver,
}

enum TaxRegime {
  ordinary,
  flatRate,
  employeeReimbursement,
  companyTeam,
  unknown,
}

class UserProfileSetup {
  const UserProfileSetup({
    required this.fullName,
    required this.email,
    required this.role,
    required this.taxRegime,
    this.vatNumber,
    this.fiscalCode,
    this.accountantEmail,
  });

  final String fullName;
  final String email;
  final ProfessionalRole role;
  final TaxRegime taxRegime;
  final String? vatNumber;
  final String? fiscalCode;
  final String? accountantEmail;
}

class AppSetup {
  const AppSetup({
    required this.isLoading,
    required this.isCompleted,
    this.profile,
    this.vehicle,
  });

  factory AppSetup.loading() {
    return const AppSetup(isLoading: true, isCompleted: false);
  }

  factory AppSetup.empty() {
    return const AppSetup(isLoading: false, isCompleted: false);
  }

  final bool isLoading;
  final bool isCompleted;
  final UserProfileSetup? profile;
  final Vehicle? vehicle;

  AppSetup copyWith({
    bool? isLoading,
    bool? isCompleted,
    UserProfileSetup? profile,
    Vehicle? vehicle,
  }) {
    return AppSetup(
      isLoading: isLoading ?? this.isLoading,
      isCompleted: isCompleted ?? this.isCompleted,
      profile: profile ?? this.profile,
      vehicle: vehicle ?? this.vehicle,
    );
  }
}

extension ProfessionalRoleLabel on ProfessionalRole {
  String get label {
    return switch (this) {
      ProfessionalRole.salesAgent => 'Agente di commercio',
      ProfessionalRole.vatProfessional => 'Partita IVA',
      ProfessionalRole.accountant => 'Commercialista',
      ProfessionalRole.driver => 'Driver autonomo',
    };
  }

  String get description {
    return switch (this) {
      ProfessionalRole.salesAgent => 'Gestisci viaggi e spese di lavoro',
      ProfessionalRole.vatProfessional => 'Monitora viaggi, costi e rimborsi',
      ProfessionalRole.accountant => 'Assisti i clienti nella gestione IVA',
      ProfessionalRole.driver => 'Traccia i tuoi viaggi e ottimizza i costi',
    };
  }
}

extension TaxRegimeLabel on TaxRegime {
  String get label {
    return switch (this) {
      TaxRegime.ordinary => 'Ordinario',
      TaxRegime.flatRate => 'Forfettario',
      TaxRegime.employeeReimbursement => 'Dipendente con rimborso',
      TaxRegime.companyTeam => 'Azienda / team',
      TaxRegime.unknown => 'Da definire',
    };
  }
}

extension FuelTypeLabel on FuelType {
  String get label {
    return switch (this) {
      FuelType.petrol => 'Benzina',
      FuelType.diesel => 'Diesel',
      FuelType.lpg => 'GPL',
      FuelType.methane => 'Metano',
      FuelType.hybrid => 'Ibrida',
      FuelType.electric => 'Elettrica',
    };
  }
}
