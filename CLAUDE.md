# Video Feed Prototype

A TikTok-style vertical video feed built with Expo and React Native for testing continuous video playback performance.

## Purpose

This prototype tests smooth, seamless video scrolling with:
- DASH streaming (.mpd) for fast initial load on Android
- Pre-buffering strategy to minimize loading spinners
- ViewPager-based navigation for guaranteed single-page snapping

## Tech Stack

- **Framework**: Expo (Managed Workflow)
- **Video**: `expo-video` with ExoPlayer (Android)
- **Navigation**: `react-native-pager-view` for vertical swipe
- **Data**: Local `videos.json` with video URLs

## Key Components

- `components/VideoFeed.tsx` - PagerView container with preload logic
- `components/VideoItem.tsx` - Memoized video player with play/pause control
- `app/(tabs)/index.tsx` - Home screen rendering the feed

## Configuration

In `VideoFeed.tsx`:
- `BUFFER_SIZE = 5` - Number of videos to preload ahead/behind
- `offscreenPageLimit={5}` - Pages kept in memory by PagerView

In `app/(tabs)/index.tsx`:
- `useStreaming={true}` - Use DASH manifests (fast) vs raw MP4 (slow)

## Video Sources

Videos are defined in `videos.json` with two URL options per video:
- `video_manifest_url` - DASH streaming (.mpd) for Android
- `video_url` - Raw MP4 file (80-120MB each, 720p, 30s-1min)

## Running

```bash
# Install dependencies
npm install

# Build for Android
eas build --platform android --profile preview

# Install APK on device and test
```
