# Inklings App — Design Brief for Design System Implementation

**App Overview:** Inklings is a voice/text note-capture app with AI classification into user-created projects and a mind map visualization of note connections.

**Design System:** Apple HIG + Material 3 hybrid. Use existing tokens: AppColors, AppTypography (largeTitle/title/body/caption), InklingsCard shadow/radius, CategoryChip, AiStatusBadge.

---

## 1. CAPTURE SCREEN (Home / Route: /)

**Header:**
- `SliverAppBar.large` with title "Inklings" (largeTitle, label color)
- Trailing action: Gear icon (`Icons.settings_rounded`) → `/settings`

**Bottom Nav** (persistent across all screens):
- 3 items: `home_rounded` / "Capture", `folder_rounded` / "Projects", `bubble_chart_rounded` / "Mind Map"
- Current index: 0
- Selected color: accent, unselected: secondaryLabel

**Body (CustomScrollView):**

**If no notes:**
- Center icon: `Icons.lightbulb_outline` (52px, secondaryLabel)
- Heading: "Your ideas live here" (title style, labelColor)
- Subtext: "Tap + to capture your first inkling" (body, secondaryLabel)

**If notes exist:**
- SliverList of NoteCard widgets
- 10px bottom padding before bottom nav

**Floating Action Button:**
- Icon: `Icons.add_rounded` (28px)
- Background: accent color
- Onpress: `showCaptureModal(context)`
- Elevation: 4

---

### 1.1 CAPTURE MODAL (Bottom Sheet)

**Sheet Layout:** DraggableScrollableSheet style (status bar + drag handle at top)

**Drag Handle:**
- 36×4px container, secondaryLabel color at 30% opacity, radius 2px, centered, 8px top margin

**Header Row (16px horizontal padding):**
- Left: Mic icon button (44×44, toggleable: gray idle → accent active with `Icons.mic` or `Icons.mic_none_rounded`)
- Right: "Save" button (filled, accent background, 80px wide, 44px tall, disabled until text non-empty)

**Main Input (16px horizontal padding, 4px min, maxLines null):**
- TextField
- Placeholder: "What's on your mind?"
- Font: body 17px, labelColor

**While Listening:**
- Below input: Animated waveform (5 bars, 24px height, accent color, pulsing)

**Post-Save Flow:**
- Modal dismisses
- Note saved with `aiSuggestionPending = true` if API key configured
- Badge shows "Classifying…" (blue pulsing)
- Classifier runs in background

---

## 2. PROJECTS SCREEN (Route: /projects)

**Header:**
- `SliverAppBar.large`, title "Projects", left-aligned

**Bottom Nav:**
- Index: 1

**Body (CustomScrollView):**

**Filter Row (height 44px, horizontal scroll):**
- Chips: "All" (default selected), "Strong" (if connections exist), "Medium" (if connections exist), project chips by name
- Selected: accent fill, white text
- Unselected: secondaryBackground fill, labelColor text, separator border 1px

**If no projects:**
- Center icon: `Icons.folder_open_rounded` (52px, secondaryLabel)
- Heading: "No projects yet" (title, labelColor)
- Subtext: "Create a project to start organizing your inklings" (body, secondaryLabel, centered, max 260px)
- Button: "Create your first project" (text button, accent color)
- Onpress: Opens create project sheet

**If projects exist:**
- SliverGrid (2 columns, crossAxisSpacing 12, mainAxisSpacing 12, childAspectRatio 1.45)
- ProjectCard widgets

**Floating Action Button:**
- Icon: `Icons.create_new_folder_rounded` (28px)
- Onpress: Opens create project sheet

---

### 2.1 PROJECT CARD

**Layout:** InklingsCard with `padding: EdgeInsets.zero`

**Left Border:** 4px colored stripe (project color)

**Content (14px padding):**
- **Top Row:**
  - Left: emoji (20px) + project name (truncated 1 line, semibold, labelColor)
  - 3px accent bar below name (project color)
- **Bottom Row:**
  - Left: note count text ("N notes" / "1 note", caption, secondaryLabel)
  - Right: CategoryChip (emoji + category label, 28px height)

**Interaction:**
- Tap → `context.push('/projects/${project.id}')`

---

### 2.2 CREATE PROJECT SHEET

**Sheet:** DraggableScrollableSheet (initialChildSize: 0.7, min: 0.6, max: 0.9)

**Header (16px padding):**
- Left button: "Cancel" (text, secondaryLabel)
- Center heading: "Create Project" (body semibold, labelColor)
- Right button: "Create Project" (text, accent color, disabled until name non-empty)

**Divider:** 1px, separatorColor

**Content (ListView with 16px padding):**

1. **Emoji + Name Row:**
   - Emoji button (44×44, secondaryBackground fill with 15% color overlay, centered emoji 22px)
   - Onpress: toggles emoji suggestions below
   - 12px gap
   - Name TextField (expanded)
     - Placeholder: "Project name"
     - Autofocus: true
     - Font: body 17px, labelColor

2. **Emoji Suggestions (conditional, horizontal scroll):**
   - If emoji button tapped: 44px height ListView
   - 12 emojis: 💡 🙏 ✍️ 💼 🎨 📖 🧠 ⚡ 🌱 ❤️ 🔥 ⭐
   - Each: 44×44 container, 10px radius, color overlay 20%, selected shows 2px accent border
   - Onpress: selects emoji, hides suggestions

3. **Divider + "Color" label** (caption, secondaryLabel, uppercase)

4. **Color Swatches (8 total):**
   - 36×36 circles, `BoxShape.circle`
   - Colors: #007AFF, #34C759, #FF9500, #FF3B30, #AF52DE, #FF2D55, #5AC8FA, #FFCC00
   - Selected: 2.5px accent-color border + `Icons.check_rounded` (white, 18px) centered
   - Unselected: 1px separatorColor border

5. **Divider + "Category" label** (caption, secondaryLabel)

6. **Category Chips (horizontal scroll):**
   - 8 chips: Idea, Prayer, Work, Writing, Imagination, Task, Thought, Custom
   - Selected: accent fill 30% opacity, accent border 1.5px
   - Unselected: transparent, separatorColor border 0.5px
   - Each chip 12px hPadding, 6px vPadding, 18px radius

7. **Divider + "Description (optional)" label**

8. **Description TextField:**
   - maxLines: 3, placeholder: "What is this project about?"

---

## 3. PROJECT DETAIL SCREEN (Route: /projects/:id)

**Header:**
- `SliverAppBar` (not large), title: "[emoji] [project.name]" (title style)
- Background: project color at 12% opacity
- Trailing action: `Icons.more_vert_rounded` → shows action sheet

**Bottom Nav:**
- NOT present (this is a pushed route)

**Body (CustomScrollView):**

1. **Project Info Card (16px padding):**
   - Container with secondaryBackground
   - Row: CategoryChip (emoji + category label) | 12px gap | note count ("N notes" / "1 note", caption, secondaryLabel)
   - If description exists:
     - Divider (1px, separatorColor), 10px gap top/bottom
     - Description text (body, labelColor)

2. **"Notes" Section Header** (title, labelColor, 16px leading)

3. **Notes List:**
   - If empty:
     - Icon: `Icons.note_add_rounded` (52px, secondaryLabel)
     - Heading: "No notes yet" (title, labelColor)
     - Subtext: "Add notes in Capture to see them here" (body, secondaryLabel)
   - If notes exist:
     - SliverList of NoteCard widgets, 10px spacing

---

### 3.1 PROJECT ACTION SHEET (on more_vert tap)

**Bottom sheet (showModalBottomSheet):**

**Header (16px padding):**
- Heading: "Added to [emoji] [project.name]" (body semibold, labelColor)
- Subtext: "AI was N% confident" (caption, secondaryLabel) — only if note.aiConfidence exists

**Divider**

**ListTile 1:**
- Icon: `Icons.drive_file_move_rounded` (labelColor)
- Text: "Move to a different project" (body, labelColor)
- Onpress: Opens sort note sheet (no AI suggestions)

**Divider**

**ListTile 2:**
- Icon: `Icons.folder_off_rounded` (destructiveColor)
- Text: "Remove from project" (body, destructiveColor)
- Onpress: Shows SnackBar "Removed from [Project]" with "Undo" action

---

## 4. MIND MAP SCREEN (Route: /mindmap)

**Header:**
- Standard `AppBar`, title "Mind Map" (title, labelColor), left-aligned

**Bottom Nav:**
- Index: 2

**Body:**

**Notes-Only Banner (if no connections):**
- Height 40px, accent color at 8% opacity
- Content: `Icons.auto_awesome` (14px, accent) + text "Connections will appear after AI analysis." (13px, accent)

**Filter Row (height 44px):**
- Horizontal scroll, SingleChildScrollView
- Chips: "All" (default), "Strong" (>=0.7, if connections exist), "Medium" (>=0.4, if connections exist), project chips
- Height 28px, 14px hPadding, 14px radius, caption text
- Selected: accent fill, white text; Unselected: secondaryBackground fill, labelColor text, separator border

**Canvas (InteractiveViewer):**
- Min scale 0.3, max scale 3.0, boundary margin 200px
- 2000×2000 virtual SizedBox
- Pan/zoom enabled

**Zoom Buttons (macOS only, Positioned bottom:16 right:16):**
- 3 buttons, 32×32 each, 8px spacing
- Icons: `Icons.add` (zoom in), `Icons.remove` (zoom out), `Icons.filter_center_focus` (reset)
- Style: secondaryBackground fill, separator border 1px, 8px radius

**If no notes:**
- Center empty state
- Icon: `Icons.account_tree` (48px, secondaryLabel)
- Heading: "No notes yet" (title, labelColor)
- Subtext: "Add notes in Capture to see them appear here." (body, secondaryLabel)
- Button: "Go to Capture" (filled, accent, onpress: `context.go('/')`)

---

### 4.1 NODE WIDGET (on Canvas)

**Size:** 72×72 default, 84×84 selected (AnimatedContainer, 150ms)

**Circle shape:**
- Fill: if selected → accent at 12% opacity; else if has project → project color at 15% opacity; else → secondaryBackground
- Border: if selected → 2.5px accent; else if has project → 1.5px project color; else → 1px separatorColor
- Shadow: black 8% opacity, blur 8, offset (0,2)

**Content (centered):**
- Text: first ~20 chars of note.content (11px, 2 lines max, centered)

**Interaction:**
- Tap: state selects node, shows bottom sheet with connected notes + option to navigate to connected notes

---

### 4.2 NODE DETAIL SHEET (on Node Tap)

**Sheet:** DraggableScrollableSheet (initialChildSize: 0.35, min: 0.2, max: 0.7)

**Drag Handle:** 36×4px, secondaryLabel at 30% opacity

**Content (ListView):**

1. **Note Content:**
   - Full text (body 17px, labelColor, maxLines: 6, overflow ellipsis)

2. **"Connected to" section (if connections exist):**
   - Caption heading (secondaryLabel, uppercase)
   - ListTile per connected note (max 3):
     - Leading: CircleAvatar 20px, initial letter
     - Title: connected note content (1 line, caption, labelColor)
     - Subtitle: "N% match" (caption 12px, secondaryLabel)
     - Onpress: dismisses sheet, animates canvas to center that node

3. **"Open Note" button:**
   - TextButton (body, accent), right-aligned
   - Onpress: dismisses sheet

---

## 5. SETTINGS SCREEN (Route: /settings)

**Header:**
- Standard `AppBar`, title "Settings" (title, labelColor)

**Body (ListView):**

**Section: AI CLASSIFICATION**

1. **SwitchListTile:**
   - Title: "AI Classification" (body, labelColor)
   - Subtitle: "Sort notes automatically" (caption, secondaryLabel)
   - Toggle: on/off (accent color when on)

2. **ListTile:**
   - Title: "Anthropic API Key" (body, labelColor)
   - Subtitle: "sk-ant-••••••••[last4]" or "Not configured" (caption, if missing → warning orange)
   - Trailing: `Icons.chevron_right_rounded`
   - Onpress: → `/settings/api-key`

3. **ListTile:**
   - Title: "Confidence Threshold" (body, labelColor)
   - Subtitle: "Auto-sort above N%" (caption, secondaryLabel)
   - Trailing: `Icons.chevron_right_rounded`
   - Onpress: → `/settings/threshold`

**Section: ABOUT**

1. **ListTile:**
   - Title: "Version" (body, labelColor)
   - Trailing: "1.0.0" (body, secondaryLabel)
   - No tap

2. **ListTile:**
   - Title: "Privacy Policy" (body, labelColor)
   - Trailing: `Icons.chevron_right_rounded`
   - Onpress: placeholder (no-op)

---

### 5.1 API KEY SCREEN (Route: /settings/api-key)

**Header:**
- Standard `AppBar`, title "API Key" (title, labelColor)

**Body (ListView, 16px padding):**

**If current key exists:**
- Heading: "Current key" (caption, secondaryLabel)
- 8px gap
- Container (secondaryBackground, 10px radius, 14px padding):
  - Masked key: "sk-ant-••••••••••••[last4]" (body, labelColor)
  - Trailing icons: `Icons.copy_rounded` (18px, accent) + `Icons.delete_outline_rounded` (18px, destructiveColor)
  - Copy onpress: copies full key to clipboard
  - Delete onpress: shows confirmation dialog → clears key + disables AI

**New Key Entry:**
- Heading: "New key" (caption, secondaryLabel)
- 8px gap
- Container (secondaryBackground, 10px radius, border separator 0.5px or destructiveColor if error):
  - TextField (obscureText: true, placeholder: "sk-ant-...")
  - Trailing paste icon: `Icons.content_paste_rounded` (18px, accent)
  - Paste onpress: reads clipboard, populates field
- If validation error: "Doesn't look like an Anthropic key. Check and try again." (caption, destructiveColor)
- 16px gap
- FilledButton "Save New Key" (accent, full width, 52px height, disabled if field empty)
- Onpress: validates prefix "sk-ant-", saves to secure storage, shows SnackBar "API key saved"

**Footer (32px gap):**
- Text: "Your key is stored securely on this device and never shared." (caption, secondaryLabel, centered)
- Link: "console.anthropic.com" (caption, accent, tappable)

---

### 5.2 CONFIDENCE THRESHOLD SCREEN (Route: /settings/threshold)

**Header:**
- Standard `AppBar`, title "Confidence Threshold" (title, labelColor)

**Body (Column, 24px padding):**

1. **Large Display:**
   - Text: "N%" (largeTitle, accent, centered)
   - Subtext: "Auto-sort above this confidence" (caption, secondaryLabel)

2. **Slider (24px top gap):**
   - Min: 50%, Max: 95%, divisions: 9 (steps: 5%)
   - Active track: accent
   - Thumb: accent
   - Inactive track: accent at 20% opacity
   - onChange: updates display
   - onChangeEnd: saves to settings

3. **Helper Text (24px top gap):**
   - "Below this threshold, notes show 'Help me sort this' for your review." (body, secondaryLabel, centered)

4. **TextButton (centered, 24px top gap):**
   - "Reset to Default (80%)" (body, secondaryLabel)
   - Onpress: sets to 0.80, saves immediately

---

## 6. BOTTOM SHEETS & MODALS

### 6.1 SORT NOTE SHEET (Route: not routed, shown from NoteCard)

**Sheet:** DraggableScrollableSheet (initialChildSize: 0.55, min: 0.4, max: 0.85)

**Drag Handle:** 36×4px, secondaryLabel at 30% opacity

**Header:**
- Heading: "Sort this note" (title, labelColor)
- Subtext: first 80 chars of note.content in italics (15px, secondaryLabel, 2 lines max)
- 16px gap, divider

**If showAiSuggestions:**
- Caption: "AI SUGGESTIONS" (13px, secondaryLabel, uppercase, tracking 0.5)
- 12px gap
- If loading: CircularProgressIndicator
- If no suggestions: "No suggestions available." (body, secondaryLabel)
- If suggestions: up to 3 cards (InklingsCard style)
  - Content: [emoji] name (left) | [N]% (right)
  - Top match: 3px left border in project color + "Top match" caption in accent
  - Onpress: closes sheet, selects project
- Divider, 16px gap

**Always show:**
- Caption: "OR CHOOSE A PROJECT" (13px, secondaryLabel, uppercase)
- 8px gap
- ListTile per project: emoji (20px) + name (expanded), onpress: closes sheet, selects project
- Divider
- 8px gap
- TextButton: "Leave unclassified" (body, secondaryLabel, centered)

---

### 6.2 CLASSIFIED ACTION SHEET (on green badge tap)

**Header (20px padding):**
- Heading: "Added to [emoji] [name]" (body semibold, labelColor)
- Subtext: "AI was N% confident" (caption, secondaryLabel)

**Divider**

**ListTile 1:**
- Icon: `Icons.drive_file_move_rounded`, text: "Move to a different project" (body, labelColor)
- Onpress: opens sort sheet (no AI suggestions)

**Divider**

**ListTile 2:**
- Icon: `Icons.folder_off_rounded`, text: "Remove from project" (body, destructiveColor)
- Onpress: shows SnackBar with undo

**Divider**

**TextButton: "Cancel"** (body, secondaryLabel)

---

## 7. NOTE CARD (Reusable, on Capture & Project Detail)

**Layout:** InklingsCard (rounded 10px, shadow, tap scale 0.97)

**Content:**
- Note text (body 17px, labelColor, maxLines: 3, overflow ellipsis)
- 8px gap
- Row:
  - Left: AiStatusBadge (status: classifying/classified/needsHelp/unclassified, projectName for classified)
  - Right: time text (caption, secondaryLabel)

**Interaction:**
- **Classifying badge:** no tap
- **Classified badge (green):** tap → shows classified action sheet
- **NeedsHelp badge (orange):** tap → shows sort note sheet with AI suggestions
- **Unclassified badge (gray):** tap → shows sort note sheet or "no projects yet" sheet
- **Swipe end-to-start:** dismiss animation (destructiveColor background) → deletes note on dismiss

---

## 8. REUSABLE COMPONENTS

### CategoryChip
- Height: 28px
- Padding: 10px horizontal, 6px vertical
- Radius: 14px
- Content: [emoji] [category label] (caption style)
- Background: category color at 15% opacity
- Used in: ProjectCard, ProjectDetailScreen info card, sort sheet

### AiStatusBadge
- Height: 20px
- Padding: 8px horizontal
- Radius: 10px
- States:
  - **Classifying:** blue bg, "Classifying…" text, pulsing fade animation
  - **Classified:** green bg at 20% opacity, green text, "Added to [Name] ✓"
  - **NeedsHelp:** orange bg at 20% opacity, orange text, "Help me sort this"
  - **Unclassified:** gray bg, gray text, "Unclassified"
- Used in: NoteCard

### InklingsCard
- Radius: 10px
- Shadow: light 8% black blur 8 offset(0,2), dark 20% black blur 12 offset(0,4)
- Padding: 14px (or 0 for ProjectCard)
- Tap scale: 0.97 animation (200ms)

---

## 9. DESIGN TOKENS REFERENCE

**Colors:**
- Accent: #007AFF (light) / #0A84FF (dark)
- Success: #34C759 (light) / #30D158 (dark)
- Warning: #FF9500 (light) / #FF9F0A (dark)
- Destructive: #FF3B30 (light) / #FF453A (dark)
- Background: #F2F2F7 (light) / #1C1C1E (dark)
- SecondaryBackground: #FFF (light) / #2C2C2E (dark)
- Label: #000 (light) / #FFF (dark) [assumed]
- SecondaryLabel: #8E8E93
- Separator: #C6C6C8 (light) / #38383A (dark)

**Typography:**
- largeTitle: 34px, bold, family: .AppleSystemUIFont
- title: 22px, semibold
- body: 17px, regular
- caption: 13px, regular

**Border Radius:**
- Cards/Chips: 10px
- Sheets: 14px (top only)
- Buttons: 8-22px (varies)

---

## 10. BOTTOM NAVIGATION CONSISTENCY

All screens with bottom nav (Capture, Projects, Mind Map):
- 3 items: home_rounded / Projects, folder_rounded / Projects, bubble_chart_rounded / Mind Map
- Height: auto
- Selected: accent color, unselected: secondaryLabel
- No elevation
- Background: secondaryBackground
- Top border: 1px separator

---

## Summary for Design System

Build these screens/components in this order:
1. **Core components:** InklingsCard, CategoryChip, AiStatusBadge
2. **Screens:** Capture, Projects, Project Detail, Mind Map, Settings (3 subscreens)
3. **Sheets/Modals:** Capture Modal, Create Project, Sort Note, Classified Action
4. **NoteCard** (reusable across Capture & Project Detail)

Use the existing design system tokens. All measurements, colors, and typography are specified above.
