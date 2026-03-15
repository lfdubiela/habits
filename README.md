# Flutter App to track habits and daily goals


# Tecnologies
- Flutter
- Firebase
- Backend Golang

## Features:

### Add habits
A habit has: 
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

### Today page:
A page where we can see the all the habits we must do:
  - this page shows:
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



    


      
     



 
