# The datey specification v2

## Introduction

The **datey** system provides a standard mapping of dates onto an annual
grid.

This matters in contexts where the primary unit is years but input data
uses dates (i.e. days)[^1].

The goal of **datey** is to provide precise date and duration-related
arithmetic for intervals between input dates.

The following are non goals and should be handled outside the **datey**
system:

- Real-world date arithmetic[^2], including calculating dates for
  output.
- Parsing and formatting dates.

## Definitions

`double` means IEEE 754 binary64, i.e. 64-bit binary floating-point.

`integer` means 32 bit two’s complement signed integer.

Literal dates in this specification are written using [`YYYY-MM-DD`
notation](https://xkcd.com/1179/), where `YYYY` is a four-digit year,
`MM` is a two-digit month of the year, 01 to 12, and `DD` is the
two-digit day of the month, 01 to 31.

Banker’s rounding[^3] means round a `double` to the nearest integer
unless the fractional part is ±0.5, in which case round it to the
nearest even integer. In the algorithms below, it also entails
conversion to `integer`, which is safe because, in all cases, the
algorithms guarantee that the value to convert lies within the range of
`integer`.

## The fixed precision annual grid

The **datey** system assumes the following:

- All calendar years have the same duration and the same layout of days.

- Every day other than 29 February (‘an ordinary day’) has the same
  duration, 1 / 365.25 of a year.

- 29 February lasts a quarter of a day and exists in *every* year, i.e.
  including non-leap years.

- Time is granular, with the smallest indivisible unit being a *click*,
  which is 1 / 350 640 of a year.

It follows that an ordinary day is 960 clicks and 29 February is
240 clicks. Counting clicks from the start of a year,

- 1 January to 28 February start at 960 × the number of preceding days
  in the year,
- 29 February occupies \[56 640, 56 880), and
- 1 March starts at 56 880.

Because every year has the same layout, adding a whole number of years
to a date gives the same month and day in the later year, at the same
point within the day, including 29 February. Ages, policy anniversaries
and year-on-year comparisons of periods are therefore exact.

In a non-leap year the 240 clicks of 29 February do not correspond to a
real calendar day. Instead they all represent the same instant: midnight
between 28 February and 1 March. They are nevertheless valid `datey`s.
They cannot be created from a calendar date but they can arise from
arithmetic (for example 2024‑02‑29 plus 1 year) and from their own text
representation. They are never adjusted to a neighbouring day and they
map back to 29 February of that year. This is what allows 2024‑02‑29
plus 1 year plus 3 years to land back on 2028‑02‑29.

The number of clicks in a year, 350 640 = 2⁴ × 3² × 5 × 487, ensures
that

- a year divides exactly into 1, 1 / 4, 1 / 12, 1 / 60, 1 / 180 and
  1 / 360 parts and each of those parts has an exact midpoint, and
- the sum of any two valid `datey`s fits in an `integer`.

Any other variation arising from, for instance, time zones, daylight
saving time or leap seconds is out of scope – allowance for these must
be done *outside* the **datey** system.

## Types

The **datey** system defines two types:

1.  A `datey` represents a date.

2.  A `durationy` represents the difference between two dates.

Both of these types are represented using clicks stored as `integer`.

### Dates

Dates are mapped to `datey`s as the number of clicks since the start of
the notional year 0000 on the proleptic[^4] Gregorian calendar.

A `datey` that would otherwise represent a date before calendar year
1000 or after the start of calendar year 3000 should be treated as
invalid[^5] when mapping dates to or from a `datey`.

### Durations

A `durationy` represents a duration using clicks.

A `durationy` that would otherwise represent a duration of magnitude
more than 2000 years should be treated as invalid when mapping durations
to or from a `durationy`.

### Mapping *years* to a `datey` or `durationy`

A `datey` can be defined direct as the *duration in years* from the
start of the notional year 0000 and a `durationy` can be defined direct
from a *duration in years* as follows:

1.  If the *duration in years* is represented by a numerical type with
    lower precision than `double` then it must first be converted to
    `double`.

2.  The result is invalid if any of the following apply:

    - The *duration in years* is not a number (NaN).
    - For a `datey`, if the *duration in years* is less than 1000 or
      greater than 3000.
    - For a `durationy`, if the absolute value of the *duration in
      years* is greater than 2000.

3.  Otherwise the resulting number of clicks is the *duration in years*
    multiplied by 350 640, then rounded using banker’s rounding and
    finally converted to `integer` .

Worked examples:

| Target type | Duration in years |        Clicks | Calculation       |
|:------------|:-----------------:|--------------:|:------------------|
| `datey`     |      999.99       |       Invalid |                   |
| `datey`     |       1000        |   350 640 000 | 1000 × 350 640    |
| `datey`     |      1999.75      |   701 192 340 | 1999.75 × 350 640 |
| `datey`     |       3000        | 1 051 920 000 | 3000 × 350 640    |
| `datey`     |      3000.01      |       Invalid |                   |
| `durationy` |        +1         |      +350 640 |                   |
| `durationy` |       −2.75       |      −964 260 | −2.75 × 350 640   |
| `durationy` |  ±0.5 / 350 640   |             0 | round(±0.5)       |
| `durationy` |  +1.5 / 350 640   |            +2 | round(+1.5)       |
| `durationy` |  −1.5 / 350 640   |            −2 | round(−1.5)       |
| `durationy` |     ±2000.01      |       Invalid |                   |

### Mapping a date to a `datey`

When mapping a date specified by calendar year, month and day to a
`datey` the point within the day also needs to be specified. In typical
use, it is expected that only the start, middle and end of a day will be
specified, but a mapping including the day-fraction is specified for
full generality.

The mapping as a function of `integer` *year*, *month* and *day*, and
`double` *day_fraction* is as follows:

1.  Valid inputs are

    - *year*: `integer` from 1000 to 2999 inclusive
    - *month*: `integer` from 1 to 12 inclusive
    - *day*: `integer` from 1 to the number of days in the month
      specified by *year* and *month*
    - *day_fraction*: `double` from 0 to 1 inclusive

    The special cases (a) 0999-12-31 with *day_fraction* = 1 and
    (b) 3000-01-01 with *day_fraction* = 0 should also be treated as
    valid (and where equality is precise equality, i.e. not after
    rounding).

    Other than the above special cases, if any of *year*, *month*, *day*
    or *day_fraction* are invalid then the result is invalid.

    The number of days in February depends on whether *year* is a leap
    year using the proleptic Gregorian calendar, so 29 February is
    invalid in a non-leap year.

2.  Define the `integer` *grid_day* as the number of days from the start
    of a *leap* year to the start of *month*, plus *day* − 1. Leap year
    month lengths are used whatever *year* is because every year has the
    same layout on the grid. *grid_day* is 59 for 29 February and 60 for
    1 March.

3.  Define the `integer` *clicks_to_start_of_day* as *grid_day* × 960 if
    *grid_day* ≤ 59, and otherwise as 56 880 + (*grid_day* − 60) × 960.

4.  Define *clicks_in_day* as 240 if *grid_day* is 59 (29 February) and
    960 otherwise.

5.  Define the `integer` *fraction_clicks* as *day_fraction* ×
    *clicks_in_day* rounded to `integer` using banker’s rounding.

6.  If *year* is not a leap year, the date is 28 February and
    *fraction_clicks* is 960, then add 240 to *fraction_clicks*. This
    makes the end of 28 February the same as the start of 1 March in a
    non-leap year.

7.  The resulting number of clicks is defined as the `integer`
    calculation

    *year* × 350 640 + *clicks_to_start_of_day* + *fraction_clicks*

For convenience, a **datey** implementation should also provide a
mapping to a `datey` from the *start*, *middle* and *end* of a date
defined as:

- *start_day*(*year*, *month*, *day*) := *datey_from_YMDF*(*year*,
  *month*, *day*, 0.0)
- *mid_day*(*year*, *month*, *day*) := *datey_from_YMDF*(*year*,
  *month*, *day*, 0.5)
- *end_day*(*year*, *month*, *day*) := *datey_from_YMDF*(*year*,
  *month*, *day*, 1.0)

where *datey_from_YMDF* is the above algorithm as a function of *year*,
*month*, *day* and *day_fraction*.

With these definitions, the end of any day is the same `datey` as the
start of the following calendar day, so the intervals for consecutive
calendar days are contiguous.

Worked examples:

| Point in time | Clicks | Calculation |
|:---|---:|:---|
| Start of 2000 | 701 280 000 | 2000 × 350 640 |
| Middle of 2000‑01‑01 | 701 280 480 | The middle of 2000‑01‑01 is half a day into the year 2000 and therefore the number of clicks is 2000 × 350 640 + 960 / 2. |
| Middle of 2024‑02‑29 | 709 752 120 | 29 February starts 56 640 clicks into the year and lasts 240 clicks. Hence the number of clicks is 2024 × 350 640 + 56 640 + 240 / 2. |
| End of 2021‑03‑15 | 708 714 720 | 1 March starts 56 880 clicks into every year, including non-leap years such as 2021. The end of 2021‑03‑15 is 15 days after that. Hence the number of clicks is 2021 × 350 640 + 56 880 + 15 × 960. |
| End of 2025‑02‑28 | 710 102 880 | 2025 is not a leap year, so *fraction_clicks* of 960 becomes 960 + 240 and the result is the start of 2025‑03‑01: 2025 × 350 640 + 58 × 960 + 1200. |

### Mapping a `datey` to a date and day-fraction

A `datey` is mapped from *clicks* to *year*, *month*, *day* and
*day_fraction* as follows:

1.  If *clicks* \< 1000 × 350 640 or *clicks* \> 3000 × 350 640 then the
    `datey` is invalid and therefore the result is also invalid.

2.  *year* is *clicks* div 350 640, where div means `integer` division
    rounded down to the nearest integer.

3.  Define *clicks_remaining* as *clicks* − *year* × 350 640.

4.  Determine *grid_day*, *day_fraction_clicks* and *clicks_in_day* as
    follows:

    - If *clicks_remaining* \< 56 640 then *grid_day* is
      *clicks_remaining* div 960, *day_fraction_clicks* is
      *clicks_remaining* − *grid_day* × 960 and *clicks_in_day* is 960.
    - Otherwise, if *clicks_remaining* \< 56 880 then *grid_day* is 59,
      *day_fraction_clicks* is *clicks_remaining* − 56 640 and
      *clicks_in_day* is 240.
    - Otherwise *grid_day* is 60 + (*clicks_remaining* − 56 880) div
      960, *day_fraction_clicks* is *clicks_remaining* − 56 880 −
      (*grid_day* − 60) × 960 and *clicks_in_day* is 960.

5.  Use *grid_day* to determine *month* and *day*, using leap year month
    lengths whatever *year* is. In a non-leap year, a *grid_day* of 59
    gives 29 February even though that year has no such calendar day.

6.  *day_fraction* is *day_fraction_clicks* / *clicks_in_day* using
    `double` division.

## Arithmetic and comparative operations

### Pure `datey` and `duration` operations

The following arithmetic operations are defined by applying the
specified operators to the underlying argument clicks using 32-bit two’s
complement arithmetic.

| Operation | Left | Operators | Right | Result type |
|:---|:--:|:--:|:--:|:---|
| Order relation for dates | `datey` | = ≠ \< \> ≤ ≥ | `datey` | Boolean |
| Date subtraction | `datey` | − | `datey` | `durationy` |
| Date offset by a duration | `datey` | \+ − | `durationy` | `datey` |
| Date offset by a duration | `durationy` | `+` | `datey` | `datey` |
| Order relation for durations | `durationy` | = ≠ \< \> ≤ ≥ | `durationy` | Boolean |
| Duration addition and subtraction | `durationy` | \+ − | `durationy` | `durationy` |
| Ratio of durations | `durationy` | ÷ | `durationy` | `double` |

The unary plus (+) and minus (negation or −) operators are defined for a
`durationy`:

- The + operator returns its argument unchanged.
- The − operator changes the sign of the clicks.

It is *not* required or expected that the above operations will be
checked for `integer` overflow in *intermediate* calculations on the
basis that

- overflows are unlikely to occur within the domain of operation,
  i.e. times periods between date inputs that have already been checked
  for validity, and
- a key rationale for **datey** is to facilitate *performant*
  calculations.

### Mixed `datey` / `durationy` and numeric operations

For convenience, binary operations are also defined when one of the
operands is a `datey` or `duration` and the other is numeric. The first
step is to convert the `datey` or `duration` operand to years as
follows:

1.  If the `datey` or `durationy` is invalid then the result is not a
    number (NaN).
2.  Otherwise the result is clicks converted to `double` and then
    divided by 350 640.

If required the numeric operand should be converted to `double`. If this
entails a loss in precision then this is an error.

The following standard operations are legal

[TABLE]

## Text representations

The **datey** system provides a simple, standardised text input and
output format. For more complicated scenarios, dates should be parsed or
formatted *outside* the **datey** system.

### `datey` text format

A valid `datey` is represented in text in the format
`YYYY&#x2011;MM&#x2011;DD[.FFF]` where

- `YYYY` is a four-digit year,
- `MM` is a two-digit month of the year (starting at “01” for January)
- `DD` is the two-digit day of the month (with the first day of a month
  being “01”), and
- `[.F...]` is an optional day fraction (but if ‘.’ is present then at
  least 1 digit must also be provided).

For text *outputs*:

- The fraction contains no more than 4 decimal places (because this is
  sufficient to distinguish all possible day fractions at **datey**
  precision).
- The preferred (but not required) behaviour when there is a non-zero
  fraction is for trailing zeros to be omitted (e.g. prefer
  ‘2000-01-01.5’ to ‘2000-01-01.5000’).
- It is a user option as to whether a zero day fraction is stated
  explicitly (e.g. ‘2000-01-01.0’). The default is to include ‘.0’ (to
  avoid the ambiguity as to whether this is a normal date as opposed to
  a **datey** date).

For text *inputs*:

- Blank fractions should be treated as zero.
- 29 February should be accepted in every year, including non-leap
  years, so that the text output of every valid `datey` maps back to the
  same `datey`[^6]. For example, ‘2025-02-29.5’ is the middle of the
  29 February slot of 2025.
- Arbitrarily long inputs e.g. more than 100 UTF-8 bytes should be
  rejected.
- Subject to this overall limit, the fractional part can contain an
  arbitrary number of digits.

### `durationy` text format

Unless `durationy` itself is being serialised, it is recommended that
durations are parsed and formatted using conventional means applied to
the duration measured in years.

A valid `durationy` is represented in text in the format
`[S]...Y[.F...][ U...]` where

- `[S]` is an optional plus or a minus sign, i.e. one of ‘+’ (U+002B),
  true minus ‘−’ (U+2212) or ASCII hyphen-minus ‘-’ (U+002D).
- `...Y` is number of whole years (leading zeros allowed).
- `[.F...]` is an optional fractional part of year, including ‘.’ to
  represent the decimal point.
- `[ U...]` is the unit name for one year preceded by a space if the
  unit name is not blank. The unit name cannot be longer than 20 UTF-8
  bytes or contain control characters.

For text *outputs*:

- It is optional whether ‘+’ (U+002B) plus sign is included for positive
  durations. (Default is omit ‘+’).
- It is optional whether to use the true minus sign ‘−’ (U+2212) or the
  ASCII ‘-’ (U+002D) hyphen-minus character. (Default is use true minus
  sign.)
- The fraction contains no more than 6 decimal places (because this is
  sufficient to distinguish all possible duration fractions at **datey**
  precision).
- The preferred (but not required) behaviour is for trailing zeros to be
  omitted and, when the fraction is zero, for there to be no decimal
  point or fraction.
- The unit name is user-specifiable. (Default is ‘yr’.)

For text *inputs*:

- All plus or minus signs included above are parsed (including for zero
  durations).
- The limit of 2000 years applies to the duration as written,
  i.e. before it is rounded to clicks. For example, ‘2000.000001 yr’ is
  invalid even though the fraction is less than half a click.
- The unit is user-specifiable. If non-blank then the unit text must be
  present and preceded by a space. (The default unit text is ‘yr’.)
- Arbitrarily long inputs e.g. more than 100 UTF-8 bytes should be
  rejected.
- Subject to this overall limit, the fractional part can contain an
  arbitrary number of digits.

## Versioning

This is version 2 of the **datey** specification. It uses a date mapping
that is incompatible with version 1.

[^1]: Classic examples are actuarial mortality experience analysis or
    valuation of life assurance and annuities. Mortality rates are
    defined per year but experience and valuation data use dates.

[^2]: Even simple-sounding calculations involving dates and durations
    can be problematic. Consider, for example, what ‘add 1 year’ should
    mean. The duration from 2000-02-01 to 2001-02-01 is 366 days but
    from 2000-03-01 to 2001-03-01 is 365 days, which means that there is
    no simple definition of duration that accords with this standard
    calculation. And that’s before we ask what 2000-02-29 plus 1 year
    should be! Corralling this ambiguity is **datey**’s raison d’être.

[^3]: Banker’s rounding is also known as ‘round to nearest, ties to
    even’ or ‘round half to even’. It is the default rounding mode for
    IEEE 754 binary floating-point.

[^4]: The proleptic Gregorian calendar is the Gregorian calendar
    extended *backwards* from its introduction in 1582 in accordance
    with the same rules that it is projected.

[^5]: This means that both 0 (the default in many languages) and −2³¹
    (used by R to indicate missing data or `NA`) are invalid `datey`s.

[^6]: This is the one place where text input is more permissive than the
    mapping from *year*, *month*, *day* and *day_fraction*. In the R
    package it applies only when the day fraction comes from the text
    itself, not from a separate `day_fraction` argument.
