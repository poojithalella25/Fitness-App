# 💪 Fitness App - Your Smart Fitness Tracker 🏋️‍♂️

Welcome to **Fitness App**, a gamified Flutter-based fitness tracking app designed to help you **set goals**, **track workouts**, and **stay consistent** — all with a modern, smooth UI and motivational features. 🌟

---

## 🚀 Features

✅ **Goal-Based Fitness Setup** – Choose your fitness goal:
- Lose Weight 🏃‍♀️
- Gain Muscle 💪
- Stay Fit & Active 🌈
- Build Stamina ⛰️

✅ **BMI Auto Recommendation** – Based on your height and weight, the app automatically recommends the right fitness goal.

✅ **Workout Progress Tracking** – Each category has 10 structured exercises with a built-in 30-second timer.

✅ **Daily Progress Tracking** – Once all exercises are completed, your calendar instantly turns 🟢 **green** for that day!

✅ **Smart Calendar View** – Track which days you worked out; green = completed, gray = not done.

✅ **Profile & Theme Settings** –
- Edit your height, weight, and gender anytime.
- Recalculate BMI and get updated recommendations instantly.
- Choose Light 🌞 / Dark 🌙 / System themes.

✅ **Sound Feedback 🔊** – Timer plays subtle ticking sounds for a real workout experience.

✅ **Offline Friendly** – All data is saved locally using `SharedPreferences`.

---

## 📁 Folder Structure

|─ assets/
├── images/
│ └── app_icon.png # 📱 Custom app logo
└── sounds/
└── tick_tock.wav # ⏰ Countdown tick sound

lib/
├── main.dart # 🧩 App entry point
├── home_screen.dart # 🏠 Main dashboard & navigation
├── goal_setup_screen.dart # 🎯 Goal selection + BMI-based recommendation
├── category_screen.dart # 🧘 Exercise list for selected goal
├── exercise_session_screen.dart # ⏱️ 30-sec timer + exercise flow
├── calendar_screen.dart # 📅 Calendar tracking of workout days
├── settings_screen.dart # ⚙️ Profile editing + theme switching
│
├── utils/
│ ├── progress_reset_service.dart # 🔁 Auto-resets daily progress each new day
│ └── theme_service.dart # 🎨 Handles light/dark/system theme storage
│
├── widgets/
│ ├── exercise_card.dart # 🏋️ Reusable card UI for exercises
│ └── goal_quote.dart # 💬 Motivational quote widget for goals


---

## 🧩 Description of Each File

| File | Purpose |
|------|----------|
| **main.dart** | Initializes the app, theme, and starts onboarding or home screen depending on user data. |
| **goal_setup_screen.dart** | Displays fitness goals and saves the user’s selection in preferences. Recommends based on BMI. |
| **home_screen.dart** | The main page that shows user BMI, protein recommendation, and exercise categories. Also handles navigation. |
| **category_screen.dart** | Lists the 10 exercises for the selected category and tracks progress. |
| **exercise_session_screen.dart** | Handles timer functionality, sounds, progress saving, and instant calendar update when all exercises are done. |
| **calendar_screen.dart** | Visualizes your progress by marking workout days 🟢 or missed days ⚪. |
| **settings_screen.dart** | Allows editing of profile (height, weight, gender) and updates BMI + goal recommendation dynamically. Also handles logout. |
| **progress_reset_service.dart** | Resets daily progress at the start of each new day automatically. |
| **theme_service.dart** | Saves and restores the selected app theme using `SharedPreferences`. |
| **exercise_card.dart** | Beautiful, reusable exercise card widget with “Start” button. |
| **goal_quote.dart** | Shows motivational quote based on the chosen goal. |

---

## 🧮 How It Works (Flow)

1. **Onboarding ➡️ Goal Selection**
   - User inputs name, height, weight, and gender.
   - BMI is calculated, and a goal (like *Gain Muscle* or *Lose Weight*) is suggested.

2. **Goal Confirmation ➡️ Home Screen**
   - User confirms or changes goal.
   - Home screen shows BMI, protein intake suggestion 🍳, and exercise categories.

3. **Workout Flow ⏱️**
   - Each goal has 10 exercises.
   - Each exercise runs for **30 seconds** with a progress indicator and ticking sound.
   - After completing all 10, the app:
      - Marks day as complete in the calendar 🟢
      - Shows a “Workout Complete” success message 🎉

4. **Calendar Tracking 📅**
   - Automatically marks completed days as green.
   - Resets daily exercises each new day via `ProgressResetService`.

5. **Settings ⚙️**
   - User can edit height/weight → instantly recalculates BMI and suggested goal.
   - Theme selection persists across app restarts.

---

## 🎨 Tech Stack

| Technology | Usage |
|-------------|-------|
| **Flutter (Dart)** | App development framework |
| **SharedPreferences** | Local data storage (profile, progress, theme) |
| **TableCalendar** | Calendar UI component |
| **AudioPlayers** | Playing tick sound during timer |
| **Google Fonts** | Modern, clean typography |
| **Flutter Launcher Icons** | Custom app logo generation |

---

## 🧠 Example Scenarios

| Scenario | Result |
|-----------|--------|
| You complete all 10 exercises | Calendar for today turns 🟢 green |
| You only do some exercises | Calendar stays 🟣 (incomplete) |
| You edit height/weight | BMI recalculates and suggested goal updates |
| You reopen next day | All exercises reset automatically |

---

## 🛠️ How to Run the App

1. Clone or download this project
   ```bash
   git clone https://github.com/yourusername/fitness_app.git
   cd fitness_app

2.Get dependencies

   flutter pub get

3.Run the app

   flutter run

📱 App Preview (Example)
Screen	Description
🎯 Goal Setup	Select or auto-get goal based on BMI
🏠 Home	View BMI, protein info, workout list
⏱️ Exercise	30s timer with sound feedback
📅 Calendar	Green days = completed workouts
⚙️ Settings	Profile, theme, logout
❤️ Developer Notes

Built completely using Flutter & Dart, no backend.

Data persistence handled locally, optimized for performance.

Designed for simplicity and motivation 💫

Ideal for beginners learning Flutter projects or fitness enthusiasts tracking routines.