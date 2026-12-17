# ADR 0006: Milestone 2 health and fitness calculations

- Status: Accepted (specification revision 6)
- Date: 2026-12-17

## Context

Milestone 2 adds health and fitness calculations to the pure Dart core,
`packages/peak_core`. The specification went through six review revisions.
This record keeps the approved decisions, limits and references in the
repository, so later work does not reopen settled points or turn estimates
into medical claims.

## Decision

### Scope

- Pure Dart in `packages/peak_core`. No UI, storage, encryption, state
  management, new dependencies or `Clock` use in M2 calculations.
- Calculation only: numbers and categories with neutral names. No diet,
  exercise programme, diagnosis, treatment, warnings, disclaimers or
  coaching. Those belong to later milestones and must follow the limitation
  notes below.
- In M2: BMI, estimated resting energy expenditure (REE), waist-to-height
  ratio, and pace, speed, distance and duration, plus the units they need.
- Deferred: estimated total daily energy expenditure (TDEE) and activity
  factors; calorie targets. Neither is implemented, and there is no
  placeholder code.

### Errors and results

- Unit types (`Mass`, `Length`, `Energy`, `Speed`) throw `ArgumentError` for
  negative, NaN or infinite values, and allow zero.
- Public calculations return `Result<T>`. No exception may escape them. Each
  one validates its inputs, calculates in `double`, checks that the result can
  be represented before building a unit type, and only then returns it.
- Failure messages never contain the user's values.
- Failure codes (`FailureCodes` in `lib/src/validation.dart`):

| Code | Meaning |
|------|---------|
| `validation.missing_input` | A required input was not supplied |
| `validation.out_of_bounds` | Outside a technical sanity limit |
| `validation.unsupported_age` | REE age outside 18–120 |
| `validation.negative_duration` | A `Duration` below zero |
| `validation.invalid_value` | An internal classification received a value that is not finite or is not greater than zero |
| `calculation.undefined` | Division by zero, including 0/0 |
| `calculation.unrepresentable` | The result is not finite, is negative where the output type cannot be negative, or does not fit the output type |

- Classification functions are internal (in `lib/src/calc/`, not exported).
  They return `Result<Category>` and never throw or return a category for
  invalid input. Tests import them through `package:peak_core/src/...`.
- Categories use the unrounded value, with half-open intervals: an exact
  boundary value belongs to the higher category.

### Input limits

| Tier | Meaning |
|------|---------|
| T1: mathematical | Finite and not negative; greater than zero wherever divided by |
| T2: technical sanity limits | Broad, product-defined limits (`InputLimits`). They reject clearly invalid or implausible inputs, such as metres typed into a centimetre field. They are not medically validated, do not guarantee realistic adult measurements and do not catch all unit-entry mistakes (154 lb typed as 154 kg passes). |
| T2-UI | Narrower "please check your units" prompts: warnings in a later UI milestone |
| T3: clinical thresholds | WHO and NICE categories, used only for classification |

T2 limits: height 30–300 cm, mass 1–1000 kg, waist 10–400 cm. There are no
limits on the waist-to-height ratio or on activity inputs.

### BMI

- `kg / m²`, from mass and height only. No age input; PEAK's adult-only scope
  is enforced later by the profile and eligibility layer.
- WHO standard adult categories: underweight < 18.5; normal [18.5, 25);
  overweight [25, 30); obese class I [30, 35); obese class II [35, 40);
  obese class III ≥ 40.
- Obese classes I–III: WHO TRS 894 (2000), Table 2.1, printed page 8 (PDF
  page 20). Verified against the original WHO report during the
  specification review on 17 December 2026. The report gives class I as
  30.00–34.99, class II as 35.00–39.99 and class III as ≥ 40.00, and
  describes the 35.0–39.9 subdivision as an additional subdivision in the
  table.
- Standard WHO categories only, by design. NICE NG246 (recommendation 1.9.11)
  recommends lower thresholds (overweight 23–27.4, obesity ≥ 27.5) for people
  of South Asian, Chinese, other Asian, Middle Eastern, Black African or
  African-Caribbean family background. PEAK does not apply them in M2, so its
  categories may not reflect all population-specific risk thresholds.
- Separately, the 2004 WHO expert consultation on Asian populations kept the
  standard cut-offs and proposed public-health action points (23, 27.5, 32.5,
  37.5). These are background information, not a replacement classification.

### Estimated resting energy expenditure

- Mifflin–St Jeor: `10·kg + 6.25·cm − 5·age + s`, where `s = +5` (male
  variant) or `−161` (female variant). Returned as an estimate in kcal/day.
  The term "BMR" is not used.
- The sex variable is the one used in the original equation. It is nullable
  with no default; if missing, the result is `validation.missing_input`. It
  is never inferred from gender identity, name, appearance or any other
  profile field.
- Age is passed as whole years, 18–120. The derivation sample was aged
  19–78. Age 18 is included because of PEAK's adult product scope; ages
  79–120 are extrapolations; 120 is a product-defined software limit, not a
  medically validated one.
- A negative result is `calculation.unrepresentable` (it cannot be
  represented by the non-negative `Energy` type). Zero is accepted. A
  non-finite result is `calculation.unrepresentable`.

### Waist-to-height ratio

- `waist / height`. NICE NG246 (recommendation 1.9.14) categories:
  below classified range < 0.40; healthy [0.40, 0.50); increased
  [0.50, 0.60); high ≥ 0.60. The same for both sexes and all ethnicities.
- These are categories of central adiposity, not diagnoses or individual
  predictions of disease. "Below classified range" is neutral and does not
  imply that a ratio below 0.40 is unhealthy.
- NICE recommends using it together with BMI for adults with a BMI below 35
  (recommendation 1.9.8). This is documented, not enforced.

### Pace, speed, distance and duration

- `speed = distance / time`, `pace = time / distance`,
  `distance = speed × time`, `time = distance / speed`.
- Division by zero is `calculation.undefined`. Zero values that are
  mathematically valid are accepted (for example zero distance gives zero
  speed). A negative `Duration` is `validation.negative_duration`.
- Calculations use `double`. A `Duration` result is converted to
  microseconds, checked to be finite and below 2⁶³ in magnitude (otherwise
  `calculation.unrepresentable`), then rounded to the nearest microsecond.
  Display rounding is a separate helper and is never used inside
  calculations.
- Precision: every whole number of microseconds up to 2⁵³ (about 285
  years) can be represented exactly as a double, so converting an input
  `Duration` in that range is exact. This does not make the arithmetic
  exact: division and multiplication can introduce rounding at any
  magnitude (the pace of 2 µs over 5 km is computed as
  0.39999999999999997 µs, not 0.4 µs). A result is rounded to the nearest
  microsecond based on the double value actually computed, so it can differ
  from the mathematically exact answer, most visibly near a
  half-microsecond. Above 2⁵³ µs neighbouring doubles are more than 1 µs
  apart (up to 1024 µs just below 2⁶³), so values there are approximated
  more coarsely; for example, the pace of the largest possible `Duration`
  over exactly one pace unit is `calculation.unrepresentable`.

### Units

- Exact constants: 1 lb = 0.45359237 kg; 1 in = 0.0254 m; 1 ft = 0.3048 m;
  1 mile = 1609.344 m (1760 international yards of 0.9144 m); 1 stone =
  14 lb; 1 kcal = 4.184 kJ.
- Compound inputs (feet + inches, stone + pounds) accept any non-negative
  values and add them, so 5 ft 14 in equals 6 ft 2 in.

## Limitation notes for later UI work

- Energy figures are population estimates, and REE can be 0 at extreme
  inputs.
- Categories are screening classifications, not diagnoses.
- Interpret BMI with caution in adults with high muscle mass and in people
  aged 65 and over (NICE NG246 1.9.12, 1.9.13). Adult categories are not for
  children or adolescents.
- PEAK does not apply NICE's ethnicity-specific BMI thresholds.
- Use waist-to-height ratio together with BMI for adults with a BMI below 35.
- The Mifflin–St Jeor sex variable is not gender identity.
- REE at age 18 and at ages 79–120 is extrapolated.
- T2 limits are technical sanity limits, not medical ranges.

## References

- Mifflin MD, St Jeor ST, Hill LA, Scott BJ, Daugherty SA, Koh YO. A new
  predictive equation for resting energy expenditure in healthy individuals.
  Am J Clin Nutr. 1990;51(2):241–247.
- Frankenfield D, et al. Validation of several established equations for
  resting metabolic rate in obese and nonobese people. J Am Diet Assoc.
  2003. PubMed 12963943.
- World Health Organization. Obesity: preventing and managing the global
  epidemic. Report of a WHO consultation. WHO Technical Report Series 894.
  Geneva: WHO; 2000. Table 2.1.
- WHO Expert Consultation. Appropriate body-mass index for Asian populations
  and its implications for policy and intervention strategies. Lancet.
  2004;363(9403):157–163.
- National Institute for Health and Care Excellence. Overweight and obesity
  management (NG246). Recommendations 1.9.8 and 1.9.11–1.9.14.
- Ashwell M, Gunn P, Gibson S. Waist-to-height ratio is a better screening
  tool than waist circumference and BMI for adult cardiometabolic risk
  factors: systematic review and meta-analysis. Obes Rev.
  2012;13(3):275–286.

Not yet verified, and deferred with their features: the common 1.2–1.9
activity factors (no primary source found) and the 7700 kcal/kg rule.

## Consequences

- Calculations are predictable, testable and free of hidden defaults.
- Some users may receive categories that do not reflect population-specific
  thresholds; this is documented and can be revisited in a later milestone.
- UI work must use the limitation notes above and must not present estimates
  or categories as diagnoses.
