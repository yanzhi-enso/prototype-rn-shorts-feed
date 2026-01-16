import { useState } from 'react';
import { StyleSheet, View, Text, Pressable, Platform } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { VideoFeed } from '@/components/VideoFeed';
import videos from '@/videos.json';

export default function HomeScreen() {
  const [showFeed, setShowFeed] = useState(false);

  if (!showFeed) {
    return (
      <View style={styles.startContainer}>
        <StatusBar style="light" />
        <Text style={styles.title}>Video Feed</Text>
        <Text style={styles.subtitle}>
          {videos.length} videos ready{'\n'}
          Platform: {Platform.OS}{'\n'}
          Format: {Platform.OS === 'ios' ? 'HLS' : 'DASH'}
        </Text>
        <Pressable style={styles.button} onPress={() => setShowFeed(true)}>
          <Text style={styles.buttonText}>Start</Text>
        </Pressable>
      </View>
    );
  }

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
  startContainer: {
    flex: 1,
    backgroundColor: '#000',
    justifyContent: 'center',
    alignItems: 'center',
  },
  title: {
    fontSize: 32,
    fontWeight: 'bold',
    color: '#fff',
    marginBottom: 16,
  },
  subtitle: {
    fontSize: 16,
    color: '#888',
    textAlign: 'center',
    marginBottom: 40,
    lineHeight: 24,
  },
  button: {
    backgroundColor: '#4a90d9',
    paddingHorizontal: 48,
    paddingVertical: 16,
    borderRadius: 12,
  },
  buttonText: {
    fontSize: 18,
    fontWeight: '600',
    color: '#fff',
  },
});
