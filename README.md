# NextStep - AI-Powered University & Career Recommendation App 🎓✨

[![Flutter](https://img.shields.io/badge/Flutter-3.8.1+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-Express.js-339933?logo=nodedotjs&logoColor=white)](https://nodejs.org)
[![MongoDB](https://img.shields.io/badge/MongoDB-47A248?logo=mongodb&logoColor=white)](https://mongodb.com)

> **NextStep** is an intelligent mobile application that helps students who have completed their GCE Advanced Level or Baccalauréat examinations choose suitable university programs and career paths through AI-powered recommendations.

## 🌟 Overview

This application bridges the gap between academic performance and future career opportunities by leveraging artificial intelligence to:

- **Match students with eligible university programs** based on their examination marks
- **Recommend career fields** with high future demand and growth potential
- **Provide comprehensive career insights** including salary projections, job growth rates, and required skills
- **Connect students with universities** that offer their recommended programs
- **Offer personalized guidance** throughout the decision-making process

## 🚀 Key Features

### 🎯 Smart Recommendations
- **AI-powered analysis** of student marks and academic performance
- **Personalized field recommendations** ranked by relevance and career potential
- **Admission likelihood predictions** based on program requirements

### 🏫 University Discovery
- **Comprehensive university database** with program offerings
- **Advanced filtering options** by location, tuition, and program type
- **Detailed university profiles** with admission requirements and deadlines

### 💼 Career Insights
- **Future job market trends** and demand forecasting
- **Salary projections** and growth rate analysis
- **In-demand skills identification** for recommended career fields

### 🔐 Secure Authentication
- **JWT-based authentication** with secure token management
- **Multiple sign-in options** including email and Google Sign-In
- **Secure data storage** with Firebase integration

## 🛠️ Tech Stack

### Frontend (Mobile App)
- **Framework**: Flutter 3.8.1+
- **Language**: Dart
- **State Management**: Provider
- **UI Components**: Material Design, Custom Animations
- **Local Storage**: SharedPreferences
- **Authentication**: Firebase Auth, Google Sign-In
- **HTTP Client**: Dio with interceptors

### Backend (API Server)
- **Runtime**: Node.js with Express.js
- **Database**: MongoDB
- **Authentication**: JWT with access & refresh tokens
- **AI Integration**: OpenRouter API for intelligent recommendations
- **Validation**: Zod/Joi input validation
- **Security**: CORS, Rate limiting, Helmet.js

### Services & APIs
- **Firebase**: Auth, Firestore, Storage, Messaging, Analytics
- **Google Generative AI**: Advanced recommendation algorithms
- **External APIs**: University data and career trend information

## 📱 Platform Support

- **Android**: API Level 21+ (Android 5.0+)
- **iOS**: iOS 12.0+
- **Web**: Progressive Web App (PWA) support

## 🏗️ Project Structure

```
nextstep/
├── lib/                    # Flutter application source
│   ├── models/            # Data models and DTOs
│   ├── providers/         # State management providers
│   ├── screens/           # UI screens and widgets
│   ├── services/          # API services and utilities
│   └── utils/             # Helper functions and constants
├── android/               # Android platform code
├── ios/                   # iOS platform code
├── web/                   # Web platform code
├── test/                  # Widget and unit tests
└── workflow.md            # Detailed project workflow
```

## 🚧 Development Status

**Current Phase: Phase 1 - Setup & Authentication**

- ✅ **Phase 0**: Project initialization and health endpoints
- 🔄 **Phase 1**: Authentication system and MongoDB integration *(In Progress)*
- ⏳ **Phase 2**: Core features (marks entry, recommendations, universities)
- ⏳ **Phase 3**: Career insights and saved programs
- ⏳ **Phase 4**: Admin management system
- ⏳ **Phase 5**: Security enhancements and observability
- ⏳ **Phase 6**: CI/CD pipeline and data seeding
- ⏳ **Phase 7**: Performance optimization and advanced features

*See [DEVELOPMENT_PHASES.md](./DEVELOPMENT_PHASES.md) for detailed progress tracking.*

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK**: 3.8.1 or higher
- **Dart SDK**: 2.19.0 or higher
- **Node.js**: 16.0.0 or higher
- **MongoDB**: 4.4 or higher
- **Firebase Account**: For authentication and backend services
- **Android Studio** (for Android development) or **Xcode** (for iOS development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd nextstep
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Install Node.js dependencies** (for backend development)
   ```bash
   cd backend
   npm install
   ```

4. **Configure environment variables**
   - Copy `.env.example` to `.env`
   - Configure your Firebase project settings
   - Set up MongoDB connection string
   - Configure OpenRouter API credentials

5. **Run the application**
   ```bash
   flutter run
   ```

### Development Commands

```bash
# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
flutter format .

# Backend tests (if backend is set up)
cd backend && npm test

# Backend development server
cd backend && npm run dev
```

## 📖 Usage Guide

### For Students

1. **Create Account**: Sign up with your email or Google account
2. **Enter Marks**: Input your GCE A-Level or Baccalauréat examination results
3. **Get Recommendations**: Receive AI-powered field and career recommendations
4. **Explore Universities**: Browse universities offering your recommended programs
5. **Review Career Insights**: Check salary projections and job market trends
6. **Save Preferences**: Bookmark interesting programs and universities

### For Developers

- **Authentication Flow**: JWT-based with refresh token rotation
- **State Management**: Provider pattern with reactive data streams
- **API Integration**: RESTful endpoints with Dio HTTP client
- **Error Handling**: Centralized error management and user feedback

## 🤝 Contributing

We welcome contributions from the community! Here's how you can help:

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/amazing-feature`
3. **Make your changes** and add tests if applicable
4. **Run the test suite**: `flutter test`
5. **Commit your changes**: `git commit -m 'Add amazing feature'`
6. **Push to the branch**: `git push origin feature/amazing-feature`
7. **Open a Pull Request**

### Development Guidelines

- Follow the existing code style and conventions
- Write tests for new features and bug fixes
- Update documentation for API changes
- Ensure all tests pass before submitting PRs
- Use meaningful commit messages

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Flutter Team** for the excellent cross-platform framework
- **Firebase** for comprehensive backend services
- **OpenRouter** for AI recommendation capabilities
- **Dart Team** for the powerful programming language

## 📞 Support

If you have questions or need help:

- 📧 **Email**: support@nextstep.com
- 💬 **Discord**: [Join our community](https://discord.gg/nextstep)
- 🐛 **Issues**: [Report bugs](https://github.com/yourusername/nextstep/issues)
- 📖 **Documentation**: [Full documentation](./docs/)

---

**Made with ❤️ for students worldwide** 🌍

*NextStep - Your AI companion for academic and career success!*
