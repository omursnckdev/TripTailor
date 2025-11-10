# TripTailor - AI Travel Itinerary Planner 🧭

An intelligent iOS application that creates personalized travel itineraries using AI, with features for group collaboration, expense tracking, and offline access.

## Features ✨

### Core Features
- **AI-Powered Itineraries**: Generate personalized day-by-day travel plans using Google Gemini AI
- **Smart Place Recommendations**: Discover restaurants, museums, photo spots, and attractions via Google Places API
- **Interactive Maps**: View your itinerary on MapKit with route visualization
- **Multi-City Planning**: Create trips spanning multiple destinations
- **Custom Interests**: Tailor recommendations based on your preferences (food, art, history, adventure, etc.)

### Collaboration Features
- **Group Planning**: Invite friends and family to collaborate on trips
- **Expense Tracking**: Track shared expenses with automatic debt calculation
- **Real-time Sync**: Changes sync instantly across all participants via Firebase

### Smart Features
- **Route Optimization**: AI-powered route optimization for efficient daily plans
- **Drag & Drop**: Reorder places and move them between days
- **Budget Calculator**: Track estimated costs and actual expenses
- **Offline PDF Export**: Save your itinerary as a PDF for offline access
- **Push Notifications**: Get reminders for upcoming activities

### Premium Features (RevenueCat)
- Unlimited trips
- Advanced route optimization
- Priority support
- Ad-free experience
- Early access to new features

## Tech Stack 🛠

### Frontend
- **SwiftUI** - Modern iOS UI framework
- **MapKit** - Native map integration
- **Combine** - Reactive programming

### Backend & Services
- **Firebase**
  - Authentication (Email/Password)
  - Firestore (Database)
  - Cloud Storage
  - Cloud Messaging (Push Notifications)

- **Google Cloud APIs**
  - Google Places API - Location data and recommendations
  - Google Gemini AI - Itinerary generation
  - Google Maps SDK - Map visualization

- **RevenueCat** - Subscription management

### Architecture
- **MVVM** (Model-View-ViewModel)
- **Repository Pattern**
- **Dependency Injection**

## Project Structure 📁

```
TripTailor/
├── TripTailor/
│   ├── Models/              # Data models
│   │   ├── User.swift
│   │   ├── Trip.swift
│   │   ├── Expense.swift
│   │   └── Interest.swift
│   │
│   ├── ViewModels/          # Business logic
│   │   ├── AuthenticationViewModel.swift
│   │   ├── TripViewModel.swift
│   │   └── ExpenseViewModel.swift
│   │
│   ├── Views/               # UI components
│   │   ├── Authentication/
│   │   ├── Trips/
│   │   ├── Places/
│   │   ├── Expenses/
│   │   ├── Map/
│   │   ├── Profile/
│   │   ├── Explore/
│   │   ├── Share/
│   │   └── Export/
│   │
│   ├── Services/            # API & external services
│   │   ├── FirebaseService.swift
│   │   ├── GooglePlacesService.swift
│   │   ├── GeminiService.swift
│   │   ├── NotificationService.swift
│   │   └── RevenueCatService.swift
│   │
│   ├── Utils/               # Utilities
│   └── Resources/           # Assets, configs
│
├── Package.swift            # Swift Package Manager dependencies
└── README.md
```

## Setup Instructions 🚀

### Prerequisites
- Xcode 15.0+
- iOS 16.0+
- Active Apple Developer Account
- Firebase Project
- Google Cloud Project with billing enabled
- RevenueCat Account

### 1. Clone the Repository

```bash
git clone https://github.com/omursnckdev/TripTailor.git
cd TripTailor
```

### 2. Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project (or use existing)
3. Add an iOS app:
   - Bundle ID: `com.triptailor.app` (or your custom bundle ID)
   - Download `GoogleService-Info.plist`
   - Place it in `TripTailor/TripTailor/Resources/`

4. Enable Authentication:
   - Go to Authentication > Sign-in method
   - Enable "Email/Password"

5. Create Firestore Database:
   - Go to Firestore Database
   - Create database in production mode
   - Set up security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    match /trips/{tripId} {
      allow read: if request.auth != null &&
                     request.auth.uid in resource.data.participants;
      allow write: if request.auth != null &&
                      request.auth.uid in resource.data.participants;
    }

    match /expenses/{expenseId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

6. Enable Cloud Messaging:
   - Go to Cloud Messaging
   - Upload APNs certificate

### 3. Google Cloud APIs Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Enable the following APIs:
   - Places API
   - Maps SDK for iOS
   - Gemini API (Google AI)

3. Create API credentials:
   - Go to Credentials > Create Credentials > API Key
   - Restrict the key to iOS apps
   - Add your bundle identifier

4. Set environment variables (or use Xcode schemes):

```bash
export GOOGLE_PLACES_API_KEY="your_places_api_key"
export GEMINI_API_KEY="your_gemini_api_key"
```

Or add to your Xcode scheme:
- Edit Scheme > Run > Arguments > Environment Variables
  - `GOOGLE_PLACES_API_KEY`: your_places_api_key
  - `GEMINI_API_KEY`: your_gemini_api_key

### 4. RevenueCat Setup

1. Go to [RevenueCat Dashboard](https://app.revenuecat.com/)
2. Create a new project
3. Add an iOS app
4. Copy the public SDK key
5. Set environment variable:

```bash
export REVENUECAT_API_KEY="your_revenuecat_key"
```

6. Create products in App Store Connect
7. Configure products in RevenueCat dashboard

### 5. Install Dependencies

Open the project in Xcode, and SPM will automatically resolve dependencies:

```bash
open TripTailor.xcodeproj
```

Dependencies will be fetched automatically:
- Firebase iOS SDK
- Google Maps SDK for iOS
- RevenueCat

### 6. Configure Info.plist

Update `TripTailor/Info.plist` with your details:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>TripTailor needs your location to suggest nearby places</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>TripTailor needs your location for travel recommendations</string>
```

### 7. Build and Run

1. Select a simulator or device
2. Press `Cmd + R` to build and run

## Environment Variables 🔐

Create a `.env` file (never commit this):

```env
# Firebase (automatically loaded from GoogleService-Info.plist)

# Google Cloud
GOOGLE_PLACES_API_KEY=your_places_api_key_here
GEMINI_API_KEY=your_gemini_api_key_here

# RevenueCat
REVENUECAT_API_KEY=your_revenuecat_key_here
```

## API Keys Security 🔒

**NEVER commit API keys to Git!**

The project uses:
- Environment variables for API keys
- `.gitignore` to exclude sensitive files
- GoogleService-Info.plist is git-ignored

For production, use:
- Xcode Build Configurations
- Environment-specific schemes
- CI/CD secret management

## Firebase Cloud Functions (Optional)

For advanced features like push notifications to specific users:

```bash
cd functions
npm install
firebase deploy --only functions
```

Example function structure:

```javascript
// functions/index.js
const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

exports.sendTripInvitation = functions.firestore
  .document('trips/{tripId}')
  .onUpdate(async (change, context) => {
    // Send push notifications to newly added participants
  });
```

## Testing 🧪

Run tests:
```bash
# Unit tests
Cmd + U

# UI tests
Cmd + Option + U
```

## Deployment 📦

### App Store Submission

1. Update version and build number
2. Archive the app: `Product > Archive`
3. Upload to App Store Connect
4. Submit for review

### TestFlight

1. Archive the app
2. Upload to App Store Connect
3. Add internal/external testers
4. Distribute

## Usage Guide 📱

### Creating Your First Trip

1. **Sign Up/Login**: Create an account or sign in
2. **Tap "+"**: On the Trips tab
3. **Enter Details**:
   - Trip name
   - Start and end dates
   - Budget (optional)
4. **Add Destinations**: Search and add cities
5. **Select Interests**: Choose your preferences
6. **Generate**: Let AI create your itinerary
7. **Customize**: Drag & drop to reorder, add/remove places

### Collaborating with Friends

1. Open a trip
2. Tap the menu (•••)
3. Select "Share Trip"
4. Invite via email or share link
5. Collaborators can edit and add expenses

### Tracking Expenses

1. Open a trip
2. Tap "Expenses"
3. Add expenses with categories
4. Split between participants
5. View debt summary and settle up

### Exporting for Offline Use

1. Open a trip
2. Tap menu > "Export PDF"
3. Generate and save
4. Access anytime without internet

## Contributing 🤝

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## Roadmap 🗺

- [ ] Multi-language support
- [ ] Apple Watch companion app
- [ ] Shared photo albums
- [ ] Travel insurance integration
- [ ] Hotel/flight booking integration
- [ ] Social features (share trips publicly)
- [ ] AR navigation
- [ ] Apple Pay for expense settlements

## License 📄

This project is licensed under the MIT License - see the LICENSE file for details.

## Support 💬

For issues and questions:
- Open an issue on GitHub
- Email: support@triptailor.app
- Twitter: [@TripTailorApp](https://twitter.com/TripTailorApp)

## Acknowledgments 🙏

- Google Gemini AI for intelligent itinerary generation
- Google Places API for location data
- Firebase for backend infrastructure
- RevenueCat for subscription management
- BagPackr for inspiration and reference

## Screenshots 📸

(Add screenshots of the app here)

---

Made with ❤️ by [omursnckdev](https://github.com/omursnckdev)
