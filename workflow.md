
📚 AI-Powered University & Career Recommendation App
Platform: Mobile (Android/iOS)
Frontend: Flutter
Backend: Express.js (Node.js)
Database: MongoDB

1. Project Overview
This application helps students who have passed the GCE Advanced Level or Baccalauréat choose suitable university programs and career paths.
The system uses AI recommendations to match a student’s marks with available fields of study, universities, and projected job market trends.

2. Core Objectives
Guide students toward programs they are eligible for based on marks.

Recommend fields with high future career demand.

Help students find universities that match their goals.

Provide career outlook including salaries, growth rate, and required skills.

Offer a smooth onboarding and authentication flow.

3. App Workflow
Onboarding & Authentication
Splash Screen

Displays logo and branding.

Checks internet connectivity and authentication token.

Redirects to Home Page (if logged in) or Intro Slider (if first-time user).

Intro Slider (First-Time Presentation)

Slide 1: Welcome & Purpose.

Slide 2: AI Career Recommendations.

Slide 3: University Finder.

Slide 4: Future Career Insights.

Buttons: “Skip” → Authentication, “Get Started” → Authentication.

Authentication

Sign Up: Name, email, password.

Login: Email, password.

Forgot Password: Reset via email.

JWT-based authentication.

Secure token storage (flutter_secure_storage).

Main Application Flow
Home Page

Welcome message.

Quick access to:

Enter Marks

Recommendations Preview

Top Universities

Career Highlights

Bottom navigation:

Home

Recommendations

Universities

Saved

Profile

Marks Entry

Form for entering subject-wise marks.

Data sent to backend AI module.

AI returns:

Recommended fields of study.

Admission likelihood.

Recommendations

List of AI-suggested fields ranked by relevance.

Shows:

Field name

Match percentage

Future demand level

“View Universities” button

Universities Page

Displays matching universities for selected programs.

Shows:

Name, location, tuition, scholarships, deadlines.

Filters:

Location

Tuition range

Program type

Career Outlook

Shows:

Projected job growth

Average salary

In-demand skills

Relevant industries

Saved Programs

User can bookmark fields or universities.

Data stored in backend under user profile.

Profile & Settings

Edit personal details.

Manage saved programs.

Logout.

4. Technical Architecture
Frontend (Flutter)
State management: Riverpod or Provider

Screens:

SplashScreen

IntroSlider

Login / SignUp / ForgotPassword

Home

MarksEntry

Recommendations

Universities

CareerOutlook

SavedPrograms

Profile

API communication: Dio or http package.

Backend (Express.js)
Authentication routes:

POST /auth/register

POST /auth/login

POST /auth/reset-password

Marks processing:

POST /marks/analyze → returns recommendations.

University data:

GET /universities

GET /universities/:id

Career data:

GET /careers/:field

Saved programs:

POST /saved

GET /saved

DELETE /saved/:id

Admin routes for managing universities/programs.

Database (MongoDB)
Collections:

users → name, email, passwordHash, savedPrograms.

universities → name, location, tuition, requirements, scholarships, deadlines.

programs → fieldName, minMarks, relatedUniversities.

careerTrends → fieldName, demandLevel, salaryRange, growthRate.

5. Development Roadmap
Phase 1 — Setup & Authentication

Initialize Flutter project with splash, intro slider, auth screens.

Setup Express.js backend & MongoDB connection.

Implement JWT authentication.

Phase 2 — Core Features
4. Marks entry form (frontend).
5. AI module (backend) for recommendations.
6. Display recommendations in Flutter.
7. University listing & filtering.

Phase 3 — Career Insights & Saved Items
8. Career outlook page.
9. Saved programs feature.

Phase 4 — Admin Management
10. University/program management dashboard (backend-only for now).

Phase 5 — Optimization
11. UI polish, API error handling, push notifications.

6. AI Recommendation Logic (Using OpenRouter)
Process Flow
Student submits marks from the Flutter app.

Backend (/marks/analyze endpoint) receives marks and sends a prompt to OpenRouter AI model.

Prompt includes:

Student’s marks (per subject)

Available programs & requirements from MongoDB

Career trends data from database

AI model returns:

Recommended fields of study

Admission likelihood

Career demand prediction

Backend merges AI output with real university data from MongoDB.

API response sent back to Flutter app.

7. Future Enhancements
OCR to read marks from uploaded result slips.

ML model to improve recommendation accuracy.

Push notifications for admission deadlines.

Offline mode with local caching.