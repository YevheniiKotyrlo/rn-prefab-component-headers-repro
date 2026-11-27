# rn-prefab-component-headers-repro

![Build](https://github.com/YevheniiKotyrlo/rn-prefab-component-headers-repro/workflows/Pre%20Merge%20Checks/badge.svg)

ReproducerApp on React Native `0.90.0-nightly-20261127-7a2d1d257` (`main` at 7a2d1d257), with one C++ file in the app's native library that includes the component descriptors of Switch, ProgressBar, SafeAreaView, Modal and VirtualView from the react-android AAR's prefab:

- `ReproducerApp/android/app/build.gradle` points `externalNativeBuild` at `src/main/jni/CMakeLists.txt`.
- `ReproducerApp/android/app/src/main/jni/CMakeLists.txt` is React Native's default app setup plus `components/ComponentDescriptorProviders.cpp`.
- `ComponentDescriptorProviders.cpp` includes `react/renderer/componentregistry/ComponentDescriptorProvider.h` and `react/renderer/components/view/ViewComponentDescriptor.h`, which resolve, then `androidswitch/AndroidSwitchComponentDescriptor.h`, `progressbar/AndroidProgressBarComponentDescriptor.h`, `safeareaview/SafeAreaViewComponentDescriptor.h`, `modal/ModalHostViewComponentDescriptor.h` and `virtualview/VirtualViewComponentDescriptor.h`, which do not.

## Reproduce

```bash
./reproduce.sh
```

It runs `yarn install` and `./gradlew :app:externalNativeBuildDebug -PreactNativeArchitectures=arm64-v8a` in `ReproducerApp`, prints the compiler's error, the folders under `react/renderer/components` in the prefab include directory the build used and whether each of the five headers is there, and exits 1 while one of them is missing, 0 once the build succeeds, 2 when another step fails.

Expected: every include resolves, as the view, image, scrollview, text and textinput headers do. Seen: `fatal error: 'react/renderer/components/androidswitch/AndroidSwitchComponentDescriptor.h' file not found`, and none of the five headers in the prefab.
