# TorqueSpecs - iOS Torque Specifications App

A native iOS app designed for quick and convenient access to vehicle torque specifications while working in the garage.

## Features

- **Fast Access**: Maximum 3 taps to reach any torque specification
- **Shop-Optimized UI**: Large 32pt torque values, easily readable from arm's length
- **Three-Tab Navigation**:
  - Vehicles: Browse by vehicle → component → specs
  - Favorites: One-tap access to frequently-used specs
  - Search: Global search across all specs
- **Favorites System**: Star vehicles, components, and individual specs
- **Rich Metadata**: Sequence instructions, notes, tags, and additional info
- **Offline-First**: All data stored locally in JSON format
- **Manual Editing**: JSON files can be edited directly for bulk updates

## Project Structure

```
TorqueSpecs/
├── Models/
│   ├── Vehicle.swift          # Data models (Vehicle, Component, TorqueSpec)
│   └── DataManager.swift      # Data loading/saving logic
├── ViewModels/
├── Views/
│   ├── Components/
│   │   └── TorqueSpecRow.swift
│   ├── VehicleListView.swift
│   ├── VehicleDetailView.swift
│   ├── ComponentDetailView.swift
│   ├── FavoritesView.swift
│   ├── SearchView.swift
│   ├── SpecDetailSheet.swift
│   └── ContentView.swift
├── Utilities/
│   └── Constants.swift
├── Data/
│   └── vehicles_sample.json   # Sample data
└── TorqueSpecsApp.swift       # App entry point
```

## Setup Instructions

### Step 1: Create Xcode Project

1. Open Xcode
2. Select "Create a new Xcode project"
3. Choose "iOS" → "App"
4. Configure project:
   - **Product Name**: TorqueSpecs
   - **Team**: (Your team)
   - **Organization Identifier**: com.yourname
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None
   - **Include Tests**: Optional
5. Save to: `~/dev/TorqueSpecs`

**IMPORTANT**: When saving, make sure to save in the existing `~/dev/TorqueSpecs` directory (not inside it). Xcode will merge with the existing files.

### Step 2: Add Files to Project

The source files are already created. You need to add them to the Xcode project:

1. In Xcode, delete the default `ContentView.swift` and `TorqueSpecsApp.swift` (they already exist)
2. Right-click on the TorqueSpecs folder in Xcode
3. Select "Add Files to TorqueSpecs..."
4. Navigate to `~/dev/TorqueSpecs`
5. Select all folders (Models, Views, Utilities, Data)
6. Make sure "Copy items if needed" is **UNCHECKED** (files are already in place)
7. Make sure "Create groups" is selected
8. Click "Add"

### Step 3: Configure Project Settings

1. Select the TorqueSpecs project in the navigator
2. Select the TorqueSpecs target
3. Go to "General" tab:
   - **Deployment Target**: iOS 15.0 or later
   - **Supported Destinations**: iPhone only
   - **Orientation**: Portrait (recommended)
4. Go to "Signing & Capabilities":
   - Enable "Automatically manage signing"
   - Select your team

### Step 4: Build and Run

1. Select an iPhone simulator or device
2. Press Cmd+R to build and run
3. The app will launch with sample data

## Data Management

### JSON Data Location

When running in simulator:
```
~/Library/Developer/CoreSimulator/Devices/{DEVICE_ID}/data/Containers/Data/Application/{APP_ID}/Documents/vehicles.json
```

To find the exact path:
1. Add this to your code temporarily:
   ```swift
   print("📁 Data file: \(fileURL.path)")
   ```
2. Check the Xcode console when the app launches

### On Physical Device

1. Connect your device
2. In Xcode, go to Window → Devices and Simulators
3. Select your device
4. Select TorqueSpecs app
5. Click the gear icon → "Download Container..."
6. Navigate to `AppData/Documents/vehicles.json`

### JSON Schema

```json
{
  "vehicles": [
    {
      "id": "UUID",
      "make": "Toyota",
      "model": "4Runner",
      "year": 2015,
      "nickname": "Daily Driver",
      "isFavorite": true,
      "lastAccessed": "2026-02-14T10:30:00Z",
      "components": [
        {
          "id": "UUID",
          "name": "Engine",
          "category": "Engine",
          "icon": "engine.combustion",
          "specs": [
            {
              "id": "UUID",
              "description": "Oil drain plug",
              "torqueValue": 30,
              "unit": "ft-lb",
              "additionalInfo": "Use new crush washer",
              "sequence": "Tightening pattern",
              "notes": "Additional notes",
              "tags": ["maintenance"],
              "isFavorite": false
            }
          ]
        }
      ]
    }
  ],
  "metadata": {
    "version": "1.0",
    "lastModified": "2026-02-14T10:30:00Z"
  }
}
```

### Manual Editing Workflow

1. Locate the `vehicles.json` file (see above)
2. Edit with any text editor
3. Make sure to maintain valid JSON syntax
4. Generate UUIDs: `uuidgen` command in terminal
5. Save the file
6. Relaunch the app to see changes

## Adding Your Vehicles

### Option 1: Use the App UI

1. Launch the app
2. Tap the "+" button on the Vehicles tab
3. Add your vehicle information
4. Tap each vehicle to add components
5. Tap each component to add torque specs

### Option 2: Edit JSON Directly

1. Copy `Data/vehicles_sample.json` as a template
2. Replace with your vehicle data
3. Use `uuidgen` to generate new UUIDs for each item
4. Save as `vehicles.json` in the Documents directory
5. Relaunch the app

## Component Categories

- Engine
- Transmission
- Suspension
- Brakes
- Wheels
- Drivetrain
- Electrical
- Body
- Other

## Torque Units Supported

- `ft-lb` (foot-pounds)
- `in-lb` (inch-pounds)
- `Nm` (Newton-meters)

## Tags

Use tags to categorize specs for easier searching:
- `critical` - Critical torque specs (heads, mains, etc.)
- `maintenance` - Regular maintenance items
- `oil change` - Oil change related
- `wheels` - Wheel-related specs
- `brakes` - Brake-related specs
- `suspension` - Suspension specs
- `head` - Cylinder head related

## Design Philosophy

### Quick Access
- Multi-level favorites (vehicles, components, specs)
- Tab-based navigation for core functions
- Global search for any spec
- Smart sorting (favorites and recently used first)
- Minimal navigation depth

### Shop-Friendly
- 32pt torque values (visible at arm's length)
- High contrast, bold fonts
- 44pt minimum tap targets
- Offline-first (instant load times)
- Full-screen detail sheets

### Data Flexibility
- Rich metadata support
- Multiple units (ft-lb, in-lb, Nm)
- Manual JSON editing
- Version control friendly
- Extensible schema

## Development Tips

### Testing

1. **Add test data**: Use the sample JSON or create via UI
2. **Test search**: Add specs with various keywords
3. **Test favorites**: Star items and verify Favorites tab
4. **Test readability**: View at arm's length in bright light
5. **Test persistence**: Close and reopen app

### Common Issues

**Build errors**: Make sure all files are added to the target
**Data not loading**: Check console for file path and verify JSON syntax
**Layout issues**: Test on different iPhone sizes

## Roadmap

Future enhancements to consider:
- [ ] iCloud sync between devices
- [ ] Photo attachments for components
- [ ] Home screen widget for favorite specs
- [ ] Dark mode optimization
- [ ] Export/import functionality
- [ ] Backup to iCloud Drive
- [ ] Unit conversion toggle
- [ ] Maintenance schedule tracking

## License

Personal project - all rights reserved.

## Author

Built with SwiftUI for iOS 15+
