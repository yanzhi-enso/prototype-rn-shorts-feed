import { memo, useEffect, useCallback, useState } from 'react';
import { StyleSheet, Dimensions, View, Pressable, ActivityIndicator } from 'react-native';
import { useVideoPlayer, VideoView } from 'expo-video';

const { width: SCREEN_WIDTH, height: SCREEN_HEIGHT } = Dimensions.get('window');

interface VideoItemProps {
  videoUrl: string;
  isActive: boolean;
  shouldPreload: boolean;
}

function VideoItemComponent({ videoUrl, isActive, shouldPreload }: VideoItemProps) {
  const [isBuffering, setIsBuffering] = useState(true);

  // Only create player when should preload
  const player = useVideoPlayer(
    shouldPreload ? { uri: videoUrl } : null,
    (player) => {
      if (player) {
        player.loop = true;
        player.muted = false;
      }
    }
  );

  // Listen to player status
  useEffect(() => {
    if (!player) return;

    const subscription = player.addListener('statusChange', (event) => {
      // 'readyToPlay' means video is buffered enough to play
      setIsBuffering(event.status !== 'readyToPlay');
    });

    return () => {
      subscription.remove();
    };
  }, [player]);

  // Handle play/pause based on isActive
  useEffect(() => {
    if (!player) return;

    if (isActive) {
      player.play();
    } else {
      player.pause();
    }
  }, [isActive, player]);

  // Handle tap to toggle play/pause
  const handlePress = useCallback(() => {
    if (!player) return;

    if (player.playing) {
      player.pause();
    } else {
      player.play();
    }
  }, [player]);

  if (!shouldPreload) {
    return <View style={styles.container} />;
  }

  return (
    <Pressable style={styles.container} onPress={handlePress}>
      <VideoView
        player={player}
        style={styles.video}
        contentFit="cover"
        nativeControls={false}
      />
      {isBuffering && isActive && (
        <View style={styles.loadingOverlay}>
          <ActivityIndicator size="large" color="#fff" />
        </View>
      )}
    </Pressable>
  );
}

export const VideoItem = memo(VideoItemComponent);

const styles = StyleSheet.create({
  container: {
    width: SCREEN_WIDTH,
    height: SCREEN_HEIGHT,
    backgroundColor: '#000',
  },
  video: {
    width: '100%',
    height: '100%',
  },
  loadingOverlay: {
    ...StyleSheet.absoluteFillObject,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: 'rgba(0, 0, 0, 0.3)',
  },
});
