# Inklings

**A voice-powered note capture app with AI-driven organization and mind map visualization.**

Inklings helps you capture fleeting thoughts, ideas, and insights through voice or text, then intelligently organizes them into projects you create. With Claude AI integration, notes are automatically sorted and classified while you remain fully in control. Visualize your ideas as an interactive mind map to discover connections between your thoughts.

## ✨ Features

### 📝 **Capture Screen**
- **Voice & Text Input**: Record voice notes with speech-to-text or type directly
- **Quick Capture**: One-tap recording with waveform animation feedback
- **Real-time Status**: AI classification badges show note status (Classifying, Classified, Needs Help, Unclassified)
- **Today's View**: Chronological display of today's notes with swipe-to-delete support
- **Interactive Badges**: Tap status badges to classify notes manually or review AI suggestions

### 📂 **Projects**
- **Create Custom Buckets**: Define your own projects with name, emoji, color, category, and optional description
- **8 Categories**: Idea, Prayer, Work, Writing, Imagination, Task, Thought, Custom
- **Color-Coded Grid**: Visual 2-column grid with project stats (note count, category)
- **Full CRUD**: Create, edit, view details, and delete projects
- **Project Detail View**: See all notes in a project with edit/delete actions

### 🤖 **AI Classification**
- **Claude Haiku Integration**: Automatic note classification using Anthropic's Claude API
- **Confidence Thresholds**: 
  - High confidence (≥80% by default): Auto-assign to project
  - Medium confidence (50-80%): "Needs Help" - review AI suggestion
  - Low confidence (<50%): Left unclassified for manual sorting
- **Manual Override**: Review AI suggestions and move notes to different projects or remove them
- **Undo Support**: Recently removed classifications can be undone via snackbar

### 🧠 **Mind Map**
- **Interactive Canvas**: Pan, zoom, and explore your notes visually
- **Force-Directed Layout**: Notes arrange in concentric rings with automatic positioning
- **Connection Strength**: Edge thickness and style indicate how strongly notes relate
- **Filter by Strength**: View all connections or filter by weak/medium/strong
- **Project Filter**: Highlight notes from specific projects
- **Quick Node Actions**: Tap nodes to see connected notes and relationship strength

### ⚙️ **Settings**
- **API Key Management**: Securely store and manage your Anthropic API key (encrypted on-device)
- **AI Toggle**: Enable/disable automatic classification
- **Confidence Threshold**: Adjust auto-assign threshold (50-95%)
- **Privacy First**: All settings stored locally; no data sent to external servers

## 🏗️ Architecture

### Layered Structure
```
lib/
├── core/              # Theme, routing, constants
├── data/              # Database (Drift ORM)
├── features/          # Feature modules (screens, providers, logic)
├── services/          # Business logic (AI, settings)
├── shared/            # Reusable widgets and utilities
└── main.dart          # App entry point
```

### Key Technologies
- **State Management**: Riverpod 2.5.1 (StreamProvider, StateProvider, FutureProvider)
- **Database**: Drift ORM with part-of DAOs (Note, Project, Connection tables)
- **Navigation**: go_router with deep linking support
- **Voice Input**: speech_to_text for iOS/Android/macOS
- **Secure Storage**: flutter_secure_storage for API keys
- **Settings**: shared_preferences for user preferences
- **UI Animations**: flutter_animate for smooth transitions
- **Design System**: Apple HIG + Material 3 hybrid

### Data Model
- **Note**: Content, timestamp, project assignment, AI confidence, classification status
- **Project**: Name, emoji, color (hex), category, description, creation date
- **Connection**: Relationship strength between notes (weak/medium/strong)

## 🚀 Getting Started

### Prerequisites
- Flutter 3.7.2+ ([install Flutter](https://flutter.dev/docs/get-started/install))
- Xcode 14+ (for iOS/macOS development)
- Android Studio/SDK (for Android development)
- An Anthropic API key (get one at [console.anthropic.com](https://console.anthropic.com))

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/trashthejay/inklings.git
   cd inklings
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate Drift database code:**
   ```bash
   dart run build_runner build
   ```
   (If you modify database tables, regenerate with `--delete-conflicting-outputs`)

4. **Run the app:**
   ```bash
   flutter run
   ```

### First Run
1. Navigate to **Settings** (⚙️ icon in Capture screen)
2. Tap **API Key** and paste your Anthropic API key
3. Start capturing notes! 🎤

## 📱 Platform Support

| Platform | Status | Notes |
|----------|--------|-------|
| iOS | ✅ Full | Requires iOS 14.0+, speech recognition permissions |
| macOS | ✅ Full | Requires macOS 10.15+, supports retina displays |
| Android | ✅ Full | Requires API 21+, speech recognition requires Google Play Services |
| Web | ⚠️ Partial | No speech-to-text; text input only |
| Linux | ✅ Partial | UI only; no speech-to-text |
| Windows | ✅ Partial | UI only; no speech-to-text |

## 🎮 Usage Guide

### Capturing Notes

**Voice Note:**
1. Tap the microphone button 🎤 in the Capture Modal
2. Speak your note clearly
3. Tap **Save** when finished
4. Wait for AI to classify (you'll see the status badge update)

**Text Note:**
1. Tap in the text field and type
2. Tap **Save** when finished
3. AI will auto-classify if enabled

### Organizing with Projects

1. Tap **Projects** in the bottom nav
2. Tap **+ Create your first project** (or the FAB)
3. Enter project details:
   - **Name** (required): e.g., "Ideas", "Work", "Books to Read"
   - **Emoji**: Tap to choose from suggestions
   - **Color**: Pick from 8 professional swatches
   - **Category**: Select from 8 predefined types
   - **Description** (optional): Add context
4. Tap **Create Project**

### Using the Mind Map

1. Tap **Mind Map** in the bottom nav
2. **Pan**: Click and drag to move around
3. **Zoom**: Scroll to zoom; buttons in the corner for quick actions
4. **Filter**: Tap filter chips to show specific projects or connection strengths
5. **Inspect Nodes**: Click a note node to see its connections and relationship strengths

### AI Classification Settings

**Enable/Disable AI:**
- Settings → Toggle "AI Classification" on/off

**Adjust Auto-Assign Threshold:**
- Settings → Confidence Threshold
- Move slider to set when notes are auto-assigned (default: 80%)
- Notes with confidence below the threshold marked "Needs Help"

**Review AI Suggestions:**
- Tap a "Classifying" or "Needs Help" badge
- Review AI's suggested project and confidence %
- Accept the suggestion or choose a different project
- Undo recent removals via snackbar

## 🔧 Development

### Project Structure
- **capture/**: Note input and display logic
- **projects/**: Project CRUD and grid display
- **mindmap/**: Interactive visualization
- **classification/**: AI-driven sorting flows
- **settings/**: User preferences and configuration
- **services/**: Background tasks (AI, storage, settings)

### Key Providers (Riverpod)

| Provider | Type | Purpose |
|----------|------|---------|
| `allNotesProvider` | StreamProvider | Real-time all notes |
| `todayNotesProvider` | Provider<AsyncValue> | Today's notes only |
| `projectsWithCountProvider` | StreamProvider | Projects + note counts |
| `aiEnabledProvider` | StateProvider | AI on/off toggle |
| `confidenceThresholdProvider` | StateProvider | Classification threshold |

### Database Queries
```dart
// Get all notes for today
ref.read(todayNotesProvider).whenData((notes) { ... })

// Get a project with its notes
ref.read(projectByIdProvider(projectId)).whenData((project) { ... })

// Trigger AI classification
await triggerClassification(ref, note);
```

### Common Tasks

**Add a new feature:**
1. Create feature folder in `lib/features/`
2. Add providers in `{feature}_providers.dart`
3. Add screens/widgets in separate files
4. Update `app_router.dart` for navigation

**Modify the database:**
1. Edit table definition in `lib/data/database/tables/`
2. Update corresponding DAO in `lib/data/database/daos/`
3. Run `dart run build_runner build` to regenerate
4. Update providers to reflect new queries

**Customize the theme:**
- Edit `lib/core/theme/app_colors.dart` for colors
- Edit `lib/core/theme/app_typography.dart` for fonts
- Edit `lib/core/theme/app_theme.dart` for theme extensions

## 🔐 Privacy & Security

- **API Keys**: Stored securely using `flutter_secure_storage` (iOS Keychain, Android Keystore, macOS Keychain)
- **Local-Only Database**: Drift SQLite database stored locally; no cloud sync
- **No Tracking**: No analytics, no telemetry, no user tracking
- **Open Source**: Code is transparent; security by design

## 📄 License

[MIT License](LICENSE) — Feel free to use, modify, and distribute.

## 🤝 Contributing

We welcome contributions! Here's how to help:

1. **Fork the repo** on GitHub
2. **Create a feature branch**: `git checkout -b feature/your-feature`
3. **Follow code style**: Match existing patterns; run `flutter analyze`
4. **Write tests**: Add unit/widget tests for new logic
5. **Keep commits clean**: One feature per PR with clear commit messages
6. **Submit a PR** with a clear description

### Development Workflow
```bash
# Install dependencies
flutter pub get

# Regenerate Drift code if you modify the database
dart run build_runner build

# Run the app in debug mode
flutter run

# Run tests
flutter test

# Check code quality
flutter analyze

# Build for release
flutter build ios / flutter build apk
```

## 📚 Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Docs](https://riverpod.dev)
- [Drift ORM Docs](https://drift.simonbinder.eu)
- [go_router Docs](https://pub.dev/packages/go_router)
- [Anthropic API Docs](https://docs.anthropic.com)

## 🐛 Issues & Support

Found a bug or have a suggestion? [Open an issue](https://github.com/trashthejay/inklings/issues) on GitHub.

---

**Made with ❤️ by [Jae Ho Chung](https://github.com/trashthejay)**
