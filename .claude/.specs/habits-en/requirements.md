# Habits App — Requirements

## Introduction

A mobile app where users create daily, weekly, or monthly goals/habits (e.g., take medication, study for 2 h, lose weight). The app records completions and visualises progress in a calendar and statistics views.

---

## Domain Model

### Habit

| Field | Type | Constraints |
|---|---|---|
| `id` | string | UUID, immutable |
| `emoji` | string | Single emoji character |
| `name` | string | 2–40 chars, required |
| `description` | string? | 0–100 chars, optional |
| `color` | Color | One of the predefined palette |
| `group` | string? | 0–40 chars, optional; shared across habits |
| `type` | `must` \| `silent` | `must` = must reach goal; `silent` = doing nothing = complete, exceeding goal = failure |
| `goalPeriod` | `dayLong` \| `weekLong` \| `monthLong` | — |
| `goalValue` | number | Target quantity or duration |
| `goalUnit` | enum (see below) | — |
| `taskDays` | DayOfWeek[] | All 7 = whole week; subset = specific days |
| `timeRange` | `anytime` \| `morning` \| `afternoon` \| `evening` | — |
| `completionGoal` | int? | 1–999 999 or null (no limit) |
| `remindersEnabled` | bool | Default false |
| `reminders` | Reminder[] | Empty when disabled |
| `showMemoAfterCompletion` | bool | Default false |
| `startDate` | date | Default: today |
| `endDate` | date? | Default: null (no end) |
| `logs` | HabitLog[] | Append-only |

**Goal units:** `count`, `steps`, `meters`, `kilometers`, `miles`, `milliliters`, `ounces`, `calories`, `grams`, `milligrams`, `drink`, `custom`, `time` (stored as minutes)

> **Implementation note:** `must` maps to `HabitType.build` and `silent` maps to `HabitType.quit` in the Dart enum.

### HabitLog

| Field | Type | Description |
|---|---|---|
| `id` | string | UUID |
| `habitId` | string | Parent habit reference |
| `loggedAt` | datetime | Timestamp of logging |
| `value` | number | Amount logged |

### Reminder

| Field | Type | Constraints |
|---|---|---|
| `id` | string | UUID |
| `time` | TimeOfDay | 0–23:59 |
| `description` | string | 0–30 chars; default "You can do it!" |
| `ringtone` | string? | Deferred to a later release |

---

## Navigation

- The app shall have a persistent **bottom navigation bar** with tabs: **Today** and **Overall**.
- A **FAB (+)** in the bottom bar shall open the New Habit wizard.
- Tab state shall be preserved when switching between Today and Overall.

---

## New Habit Wizard

The wizard is split into **4 steps**, navigated with Back / Next / Save buttons.

| Step | Fields |
|---|---|
| 1 — Basic Info | emoji, name, description, color, group |
| 2 — Goal | type (must/silent), goal period, goal value + unit, task days, completion goal |
| 3 — Schedule & Reminders | time range, reminder toggle + reminder list |
| 4 — Behavior | show memo after completion, gesture defaults, habit term (start/end date) |

- **R1:** When a user transitions between wizard steps or backgrounds the app, the wizard shall auto-save the current draft. When the wizard is re-opened, it shall restore the last draft.
- **R2:** When a user navigates back within the wizard, the system shall preserve all values entered in the previous step.
- **R3:** While name is invalid (length < 2 or > 40), the Save button on step 4 shall be disabled.
- **R4:** When a user leaves the name field with an invalid value, the wizard shall display an inline validation error.
- **R5:** The completion goal field shall accept integers 1–999 999 or null (no goal).
- **R6:** When goal unit is set to Count, the unit selector shall offer: count, steps, meters, km, miles, ml, oz, Cal, g, mg, drink, custom, or Time.
- **R7:** When reminders are enabled, the user shall be able to add or remove individual reminders inline; each reminder shall have a time picker, a description field (0–30 chars, default "You can do it!"), and a ringtone selector (deferred).
- **R8:** The habit term start date shall default to today; the end date shall default to no end (null).

---

## Today Page

### Layout

- A **week strip** at the top shall show all 7 days of the current week with today highlighted.
- Tapping a **past day** shall show that day's habits with retroactive logging enabled.
- Tapping a **future day** shall show scheduled habits in preview mode with logging disabled.
- Below the strip, filter chips shall allow filtering by **group**, **status** (All / Unmet / Met), and **time** (All / Now / Anytime / Morning / Afternoon / Evening).
- The main list shall show compact habit rows: `[emoji]  [name]  [progress]  [value/total]  [check]`.

### Interactions

- **R9:** When a user swipes right quickly on a habit, the system shall show a numeric keypad; confirming shall add the entered value and update the habit's progress.
- **R10:** When a user drags right slowly on a habit, the system shall immediately add the configured default value (default 1) without showing a keypad.
- **R11:** When a user long-presses a habit row, the system shall open a detail sheet showing that day's individual log entries with the option to delete any entry.
- **R12:** Habits for the selected day shall be sorted by time range (Morning → Afternoon → Evening → Anytime), then alphabetically within each group.

### Filters

- **R13:** The group filter shall show only groups that have at least one habit scheduled for the selected day.
- **R14:** The "Now" time filter shall show only habits whose time range matches the current time of day.

---

## Overall Page

### Statistics (rolling 30 days from today)

| Metric | Definition |
|---|---|
| Monthly Rate | % of `must` habits completed successfully across the 30-day window |
| Best Streak | Longest consecutive run of days where all `must` habits were 100% completed; first day at 100% = 1 day |
| Habits Done | Total count of habit completions in the window |
| Daily Average | Habits Done ÷ number of days in the window |
| Perfect Days | Count of days where every scheduled `must` habit was completed |
| Done Today | Per-habit list with completion counter for the current day |

- **R15:** The Overall page shall default to a rolling 30-day view with no month-boundary reset.
- **R16:** The calendar shall mark each day as: perfect (all must done), partial, or missed.
- **R17:** When a user taps a day on the calendar, the system shall scroll the Done list to show that day's completions.
- **R18:** `silent` habits that have no logs (complete by default) shall count as completed for rate and streak calculations.

---

## Habit Detail Page

A per-habit analytics page opened by tapping a habit from any list.

### Calendar and Heat Map

- **R19:** When a user opens the Habit Detail page, the system shall display a monthly calendar marking each scheduled day as: done, missed, or not scheduled.
- **R20:** The Habit Detail page shall display a 365-day heat-map grid (one small square per day, ordered chronologically) where colour intensity indicates the logged value relative to the goal.

### Metrics

- **R21:** The Habit Detail page shall display **Success this Month**: number of days the habit was completed in the current calendar month ÷ scheduled days in the month, as a percentage.
- **R22:** The Habit Detail page shall display **Total Success**: all-time completion count (number of days completed).
- **R23:** The Habit Detail page shall display **Current Streak**: consecutive days the habit has been completed up to and including today.
- **R24:** The Habit Detail page shall display **Best Streak**: longest consecutive run of completed days in the habit's history.
- **R25:** The Habit Detail page shall display **Volume this Month**: sum of all logged values in the current calendar month, with unit label.
- **R26:** The Habit Detail page shall display **Total Volume**: all-time sum of logged values, with unit label.
- **R27 (implied from R21/R25):** The Habit Detail page shall display **Daily Average**: Total Volume ÷ number of days since start date.
- **R28 (implied from R21):** The Habit Detail page shall display **Overall Rate**: all-time completion rate (days completed ÷ total scheduled days), as a percentage.

### Charts

- **R29:** The Habit Detail page shall display a **Trending chart** showing logged value over time, with a filter selector: 1 Week / 1 Month / 1 Year.
- **R30:** When a user selects a filter on the Trending chart, the system shall update the chart to show only the selected period.
- **R31:** The Habit Detail page shall display a **Comparison chart** that compares the current period's volume or completion rate against the prior equivalent period, with a filter selector: Week / Month / Year.
