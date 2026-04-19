# 🚀 PathwayIQ: AI Career Career Guide & Academic Advisor

PathwayIQ is a state-of-the-art, AI-driven mobile application designed to navigate Indian students through the complexities of career selection, academic planning, and professional preparation. Built with a "Brilliant Older Sibling" persona, it combines psychological profiling (MBTI) with advanced academic analysis to generate personalized, data-backed career roadmaps.

---

## 🧠 The PathwayIQ Engine (Core AI Logic)

The heart of the application is the **PathwayIQ Engine**, a sophisticated state machine that manages the student's journey from initial curiosity to professional mock interviews.

### 🔄 Multi-Phase Intelligence
1.  **Onboarding Phase**: Context-aware collection of student class, favorite subjects, and raw curiosity.
2.  **Recommendation Phase**: Generates 3 parallel career tracks using deep-domain knowledge.
3.  **Skill Gap Phase**: Analyzes the difference between current knowledge and industry requirements.
4.  **Simulation Phase (Alternate You🔮)**: High-fidelity future simulations of "A Day at Age 28" for different paths.
5.  **Roadmap Phase**: Generates granular 6-month action plans with milestones.
6.  **Interview Mode**: Switches to a "Senior Recruiter" persona for interactive mock interviews.

### 🎯 Key AI Capabilities
- **Persona Switching**: Seamlessly transitions between an encouraging advisor and a sharp technical recruiter.
- **Hinglish Support**: Native detection and response in Hindi/English mix for a natural conversational experience.
- **Memory Extraction**: Automatically identifies and remembers student names, specific goals, and hidden interest tags.
- **Frustration Detection**: An escalation protocol that detects student confusion and automatically suggests booking a session with a human counselor.

---

## ✨ High-Impact Features

### 🎓 Smart Student Onboarding
- **6-Step Animated Journey**: A premium, interactive flow to build a comprehensive student profile.
- **Dynamic Quick Replies**: Contextual suggestions to make input effortless.

### 🔮 Future Simulation (Alternate You)
- Compare two career paths side-by-side.
- Read immersive narratives of your potential future workday to help make emotional and logical decisions.

### 🤖 AI Interview Studio
- Interactive mock interviews for 20+ career tracks.
- Professional feedback after every response.
- Senior Recruiter persona for realistic preparation.

### 📅 Realtime Counselor Hub
- **Streaming Appointments**: Status updates (Pending/Approved/Resolved) appear instantly via Supabase Realtime.
- **Expert Directory**: Browse certified counselors with specialized ratings and experience.

---

## 🛠️ Technical Architecture

### 📱 Frontend (Flutter)
- **State Management**: `Flutter Riverpod` for robust, reactive data flow.
- **Navigation**: `GoRouter` with advanced redirection logic for auth-state-aware routing.
- **UI System**:
    - **Custom Glassmorphism**: For a premium, modern aesthetic.
    - **Lottie & Animations**: For engaging transitions.
    - **Shimmer Effects**: Advanced loading states for a polished feel.

### ☁️ Backend (Supabase & Firebase)
- **Database**: PostgreSQL with Row Level Security (RLS).
- **Realtime**: Live PostgreSQL streams for appointment tracking.
- **Auth**: Hybrid Supabase/Firebase Auth for legacy migration support.
- **Storage**: Highly available bucket storage for user profiles and counselor assets.

### 🤖 Intelligence Layer
- **OpenRouter API**: Integration with Gemini/GPT models for conversation.
- **Context Management**: Custom session engine with state import/export capabilities.

---

## 📂 Project Structure

```text
lib/
├── core/             # Router, Theme, Services (Supabase, Firebase)
├── features/
│   ├── auth/         # Login, Register, User Model, Supabase Repos
│   ├── bot/          # PathwayIQ AI Engine, Chat Logic, Repos
│   ├── counselor/    # Realtime Appointment Hub, Counselor Dashboard
│   ├── onboarding/   # 6-Step Personalization Journey
│   └── roadmap/      # Milestone & Progress Tracking
└── main.dart         # App Entry Point
```

---

## 🚀 Setup & Deployment

### Database Initialization
Run the following SQL in your Supabase Editor to align your schema with the PathwayIQ Engine:
```sql
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS marks TEXT,
ADD COLUMN IF NOT EXISTS curiosity_field TEXT,
ADD COLUMN IF NOT EXISTS grade TEXT,
ADD COLUMN IF NOT EXISTS school_name TEXT,
ADD COLUMN IF NOT EXISTS interest_field TEXT,
ADD COLUMN IF NOT EXISTS mbti_profile TEXT,
ADD COLUMN IF NOT EXISTS parent_email TEXT,
ADD COLUMN IF NOT EXISTS city TEXT,
ADD COLUMN IF NOT EXISTS has_completed_onboarding BOOLEAN DEFAULT false;
```

### Local Run
1. Ensure Flutter is installed.
2. `flutter pub get`
3. Connect an Android/iOS device.
4. `flutter run`

---

## 📜 License & Acknowledgments
- **License**: MIT
- **Voice**: Built with a "Brilliant Older Sibling" voice to inspire the next generation of Indian students.
