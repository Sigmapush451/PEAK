/// PEAK core: pure Dart domain types and calculations.
///
/// This library must stay free of Flutter, I/O and network access so it can
/// be tested in isolation and reused on any platform.
library;

export 'package:peak_core/src/calc/bmi.dart'
    show AdultBmiCategory, BmiAssessment, assessBmi;
export 'package:peak_core/src/calc/pace_speed.dart'
    show
        PaceUnit,
        calculateDistance,
        calculatePace,
        calculateSpeed,
        calculateTime;
export 'package:peak_core/src/calc/resting_energy.dart'
    show MifflinSexVariable, estimateRestingEnergyExpenditure;
export 'package:peak_core/src/calc/waist_to_height.dart'
    show WhtrAssessment, WhtrCategory, assessWaistToHeight;
export 'package:peak_core/src/clock.dart';
export 'package:peak_core/src/format/duration_display.dart'
    show formatDurationForDisplay;
export 'package:peak_core/src/result.dart';
export 'package:peak_core/src/units/energy.dart';
export 'package:peak_core/src/units/length.dart';
export 'package:peak_core/src/units/mass.dart';
export 'package:peak_core/src/units/speed.dart';
export 'package:peak_core/src/validation.dart';
