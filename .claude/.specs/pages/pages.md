[prompt]
Open docs/pages and check all the pages and descriptions to implement the flutter app.

# New habit page
    emoji 
    name (string, length: 2 - 40)
    description (string length: null - 100)
    color (pré defined colors)
    group (manage and add group) (string length: 40)
    habit type: must, silent (silent: you must not exceed your goal to complete a habit. if u don't do anything to a habit, it is complete)

    goal period: Day-Long, Week-Long, Month-Long
    goal value: 1 count / Day 
        Day (When Day is selected)
        Count: can be Quantity (count, steps, m, km, mile, ml, oz, Cal, g, mg, drink or custom) or Time
    task days (Whole week or selected days of week)
    completation goal number: (integer: null - 999999)

    time range: anytime, morning afternoon, evening
    reminder (boolean) when enabled (more than one can be added)
        time: 0-24h, for the days selected
        ringtone: (can be done latter)
        description (string, length 0 - 30, default: You can do it!)

    show memo after completion (boolean)
    habit Gesture: 
        Swipe right quickly:
            Mark as done, Pop up keypad, Add value (Default: 1)
        Drag right slowly (optional)
            Add Value (Default: 1)
    habit term: Start Date (Default: Today) ~ End Date (default: No End)

# Today page
A page where we can see the all the habits we must do:
- A panel on the top of the page with Days of the week (mark which day we are)
- Every Habit for the day
- filters based on groups
- filters of the page based on: 
    Status: All, Unmet, Met
    Time: All, Now, Anytime, Morning, Afternoon, Evening.

### Overall page:
A page where we can see all days of the month
  - Monthly Rate (100% - habit must completed successfully)
  - Best Streaks (In days: On first day and 100% completed = 1 Day)
  - Habits Done: counter of habits done
  - Daily Average: avg of habits done
  - Perfect Days: counter of how many perfect days (habits must done)
  - Done Today (List of habits with the counter)

[task]
Use the AskUserQuestion to interview me, your human engineer, about the prompt above. At least 5 questions and no more than 12 questions.
Then, you write these requirements below [requirements].

[requirements]

## Navigation

- The app has a persistent **bottom navigation bar** with two tabs: **Today** and **Overall**.
- A **FAB (+)** in the bottom bar opens the New Habit wizard.
- Tab state is preserved when switching between Today and Overall.

---

## New Habit Page — Multi-step Wizard

### Structure

The wizard is split into 4 steps, navigated with Back / Next / Save buttons:

| Step | Fields |
|---|---|
| 1 — Basic Info | emoji, name (2–40 chars), description (0–100 chars), color, group |
| 2 — Goal | habit type (must/silent), goal period, goal value + unit, task days, completion goal number |
| 3 — Schedule & Reminders | time range, reminder toggle + list of reminders (time, description, ringtone) |
| 4 — Behavior | show memo after completion, gesture config (swipe/drag defaults), habit term (start/end date) |

### Rules

- **R1:** The wizard auto-saves progress as a draft on every step transition and on app background. When the user re-opens the wizard, it restores the last draft.
- **R2:** Navigating back within the wizard does not destroy data; previous step values are preserved.
- **R3:** The Save button is only enabled on step 4 when step 1 mandatory fields (name) are valid.
- **R4:** Name field validation: length 2–40 chars, enforced with inline error on blur.
- **R5:** Completion goal number accepts integers 1–999 999 or null (no goal).
- **R6:** When goal period is "Day-Long" and goal value unit is "Count", the unit selector shows: count, steps, m, km, mile, ml, oz, Cal, g, mg, drink, custom, or Time.
- **R7:** Reminders are addable/removable inline in step 3; each reminder has a time picker, a description field (0–30 chars, default "You can do it!"), and a ringtone selector (deferred to later).
- **R8:** The habit term start date defaults to today; end date defaults to "No End" (null).

---

## Today Page

### Layout

- **Week strip** at the top shows all 7 days of the current week; today is highlighted.
- Tapping a **past day** shows that day's habits in read-only mode with retroactive logging enabled.
- Tapping a **future day** shows a preview of scheduled habits; logging is disabled.
- Below the strip: filter chips for **group**, **status** (All / Unmet / Met), and **time** (All / Now / Anytime / Morning / Afternoon / Evening).
- The main list shows **compact habit rows**: `[emoji]  [name]  [progress bar]  [value/total]  [check]`.

### Habit Card Interactions

- **R9:** Swiping right quickly on any habit shows a **numeric keypad pop-up** to enter the logged value; confirming adds the value and updates progress.
- **R10:** Dragging right slowly (optional gesture) adds the configured default value (default 1) immediately without a keypad.
- **R11:** For `silent` habits, long-pressing a habit row opens a detail screen where the user can view and delete individual log entries.
- **R12:** Habits for the selected day are sorted by time range (Morning → Afternoon → Evening → Anytime), then alphabetically within each group.

### Filters

- **R13:** The group filter shows only groups that have at least one habit scheduled for the selected day.
- **R14:** The "Now" time filter shows habits whose time range matches the current time of day.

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

### Rules

- **R15:** The page defaults to a rolling 30-day view; no month-boundary reset.
- **R16:** The calendar at the top marks each day as: perfect (all must done), partial, or missed.
- **R17:** Tapping a day on the calendar scrolls the "Done Today" list to show that day's completions.
- **R18:** `silent` habits that are not logged (i.e. complete by default) count as completed for rate and streak calculations.
