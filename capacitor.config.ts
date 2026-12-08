import type { CapacitorConfig } from '@capacitor/cli';
const config: CapacitorConfig = {
  appId: 'com.afdalboutique.app',
  appName: 'Afdal Boutique',
  webDir: 'dist',
  server: { androidScheme: 'https' },
  plugins: { SplashScreen: { launchShowDuration: 1200, backgroundColor: '#102B43' } }
};
export default config;
