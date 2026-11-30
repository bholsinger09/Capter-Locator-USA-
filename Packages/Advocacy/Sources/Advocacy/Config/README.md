# API Configuration

This directory contains API key configuration for the Congress Tracker feature.

## Setup Instructions

### Congress.gov API Key (Optional)

The Congress Tracker feature works with or without an API key:

**Without API Key (Demo Mode):**
- Uses mock data with 5 sample bills
- No registration required
- Shows features instantly

**With API Key (Real Data):**
1. Register for a FREE API key at https://api.congress.gov
2. Copy `APIKeys.swift.example` to `APIKeys.swift`
3. Replace `"YOUR_API_KEY_HERE"` with your actual API key
4. Restart the app

## Security

**Important:** The file `APIKeys.swift` is in `.gitignore` and will never be committed to git.

- Keep your API keys private
- Do not share your keys
- Do not commit `APIKeys.swift` to version control
- Each developer should have their own copy

## File Structure

```
Config/
├── APIKeys.swift.example     (template - safe to commit)
└── APIKeys.swift             (actual keys - git-ignored)
```
