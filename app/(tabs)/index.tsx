import { StyleSheet, View } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { VideoFeed } from '@/components/VideoFeed';
import videos from '@/videos.json';

export default function HomeScreen() {
  return (
    <View style={styles.container}>
      <StatusBar hidden />
      <VideoFeed videos={videos} useStreaming={true} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#000',
  },
});
