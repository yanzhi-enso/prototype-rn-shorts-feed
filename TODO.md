# Project TODO

## Completed

- [x] Initialize Expo project
- [x] Configure EAS Build for Android
- [x] Install expo-video and @shopify/flash-list
- [x] Create VideoItem component with play/pause control
- [x] Create VideoFeed component with FlashList
- [x] Switch from FlashList to react-native-pager-view (fixed crashes and mid-scroll stops)
- [x] Add loading indicator while video buffers
- [x] Implement sliding window pre-buffering (BUFFER_SIZE = 5)
- [x] Switch from raw MP4 to DASH streaming for faster loading
- [x] Hide tab bar for full-screen video experience

## In Progress

- [ ] Test and tune buffer size for optimal performance vs memory usage
- [ ] Monitor for ExoPlayer decoder crashes on lower-end devices

## Future / Nice to Have

- [ ] Add HLS streaming support for iOS (.m3u8)
- [ ] Enable disk caching for viewed segments (`useCaching: true`)
- [ ] Add video thumbnails as placeholders while loading
- [ ] Implement tap-to-pause overlay UI
- [ ] Add like/comment buttons overlay
- [ ] Infinite scroll / pagination for more videos
- [ ] Error handling for failed video loads
- [ ] Analytics for video view duration
