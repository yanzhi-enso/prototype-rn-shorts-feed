import { useCallback, useState } from 'react';
import { StyleSheet, Dimensions, View, Platform } from 'react-native';
import PagerView from 'react-native-pager-view';
import { VideoItem } from './VideoItem';

const { height: SCREEN_HEIGHT } = Dimensions.get('window');

// Buffer window: preload videos within this range of active index
const BUFFER_SIZE = 5;

interface VideoData {
  video_manifest_url: string; // DASH (.mpd) - best for Android
  video_hls_url: string;      // HLS (.m3u8) - best for iOS
  video_url: string;          // Raw MP4 fallback
}

interface VideoFeedProps {
  videos: VideoData[];
  useStreaming?: boolean;
}

export function VideoFeed({ videos, useStreaming = false }: VideoFeedProps) {
  const [activeIndex, setActiveIndex] = useState(0);

  const onPageSelected = useCallback(
    (e: { nativeEvent: { position: number } }) => {
      setActiveIndex(e.nativeEvent.position);
    },
    []
  );

  const getVideoUrl = useCallback(
    (item: VideoData) => {
      if (!useStreaming) {
        return item.video_url;
      }
      // iOS: use HLS, Android: use DASH
      return Platform.OS === 'ios' ? item.video_hls_url : item.video_manifest_url;
    },
    [useStreaming]
  );

  return (
    <View style={styles.container}>
      <PagerView
        style={styles.pager}
        initialPage={0}
        orientation="vertical"
        onPageSelected={onPageSelected}
        offscreenPageLimit={5}
      >
        {videos.map((video, index) => {
          const isActive = index === activeIndex;
          const shouldPreload =
            index >= activeIndex - BUFFER_SIZE && index <= activeIndex + BUFFER_SIZE;

          return (
            <View key={`video-${index}`} style={styles.page}>
              <VideoItem
                videoUrl={getVideoUrl(video)}
                isActive={isActive}
                shouldPreload={shouldPreload}
              />
            </View>
          );
        })}
      </PagerView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#000',
  },
  pager: {
    flex: 1,
  },
  page: {
    width: '100%',
    height: SCREEN_HEIGHT,
  },
});
