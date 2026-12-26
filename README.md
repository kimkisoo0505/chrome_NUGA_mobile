# Chrome 160 for Android 7.0 (Nougat, API 24)

Android 10(API 29) 이상 전용으로 배포된 **Chrome 160 (`160.0.8195.60`, `arm64-v8a`)**을 Android 9(Pie) 포팅본 기반으로 **Android 7.0 (Nougat, SDK 24)** 기기에서 동작하도록 포팅한 프로젝트입니다.

- **최종 APK**: `chrome160_nougat.apk` (GitHub Releases에서 다운로드)
- **패키지명**: `com.android.chrome.pie` (기존 순정 `com.android.chrome`과 공존 가능)
- **테스트 기기**: Samsung Galaxy Tab S3 (`SM-T820`, Android 7.0 / API 24, `arm64-v8a`)

---

## 설치 및 권장 최적화 방법

### 1. 지원 기기 조건
- **CPU 아키텍처**: `arm64-v8a` (64비트 ARM 전용, 32비트 `armeabi-v7a` 미지원)
- **OS 버전**: Android 7.0+ (Nougat, API 24 이상)
- **외부 플래그 파일 불필요**: `--disable-accelerated-video-decode` 플래그가 APK 내부 `CommandLine` 초기화 단계에 자동 주입되어 있어 `/data/local/tmp/chrome-command-line` 설정 없이 단독으로 실행됩니다.

### 2. APK 설치
```bash
adb install -r chrome160_nougat.apk
```

### 3. ART AOT 네이티브 컴파일 (강력 권장)
Android 7.0은 앱 설치 직후 `interpret-only`(인터프리터 전용)로 실행되므로, 설치 후 아래 명령을 1회 실행하면 전체 DEX가 arm64 네이티브 코드로 AOT 컴파일되어 로딩 및 스크롤 속도가 크게 개선됩니다.

```bash
adb shell cmd package compile -m speed -f com.android.chrome.pie
```

---

## 적용된 Android 7.0 (API 24) 호환성 패치 내역

### 1. 네이티브 호환성 계층 (`work/nuga_compat.c`, `work/nuga_el.c`)
- **`DT_ANDROID_RELR` 런타임 재배치기 (`nuga_apply_all_relr`)**: Android 7.0 링커가 지원하지 않는 `DT_ANDROID_RELR`(`0x6fffe000`) 재배치를 `dl_iterate_phdr` + `mprotect`로 `libchrome.so`(248,273건) 및 `libelements.so`(11,854건) 생성자 실행 전에 자동 적용
- **누락된 `LIBC_O`/`LIBC_P` 및 API 26~28 NDK 심볼 구현/스텁**:
  - `__system_property_read_callback`, `__sendto_chk`, `futimes`, `mallopt`, `aligned_alloc`, `getrandom`, `posix_spawn`, `posix_spawnp`
  - `/dev/ashmem` 기반 `ASharedMemory_create` / `setProt` / `getSize`
  - `AAudio*`, `AHardwareBuffer_*`, `AImage*`, `AMediaCodec_*`, `AMEDIAFORMAT_KEY_*` 스텁
- **ELF 바이너리 패치**:
  - `libchrome.so`, `libchromium_android_linker.so`, `libelements.so`, `liboptimization_guide_internal.so`의 `.gnu.version`/`.gnu.version_r`에서 `LIBC_O`/`LIBC_P` 버전 요구 제거
  - `libchrome.so`의 `ASharedMemory` `dlopen` 대상을 `libaaudio.so`로 리다이렉트
  - `libelements.so` `.dynstr`을 `libn.so` 래퍼로 연결하여 RELR 재배치 선행 적용

### 2. Java / Smali 호환성 계층 (`work/smali/classes6/org/chromium/nuga/`, `work/patch_smali.py`, `work/patch_anim.py`)
- **L8 디슈거링 (`classes7.dex`)**: `desugar_jdk_libs 2.0.4`를 `--min-api 24`로 컴파일하여 `java.time.*` → `j$.time.*` 909건 치환
- **`AnimatorSet.end()` 무한 재귀(`StackOverflowError`) 방지**: Android 7.0 `AnimatorSet.end()`가 `onAnimationEnd` 중에도 `isRunning() == true`를 유지해 태블릿 탭 닫기 시 무한 재귀하던 버그를 `NugaCompat.animEnd/animCancel/animIsRunning/animIsStarted` 재진입 가드로 283개 호출부 전체 보호
- **GPU 영상 렌더링 수정**: Android 7.0에 없는 `AImageReader`/`AHardwareBuffer`로 인한 `output_sk_surface()->flush() failed` 및 검은 화면 문제를 `CommandLine.d()`에 `--disable-accelerated-video-decode` 자동 주입으로 해결
- **`ConnectivityManager` 콜백 래퍼 (`NugaNetworkCallback`)**: 2-arg `registerDefaultNetworkCallback(cb, handler)` 백포트 + 원본 콜백↔래퍼 매핑(`sNetCbMap`)을 통한 `unregisterNetworkCallback` 백그라운드 전환(`onStop`) 크래시 해결
- **API 26~29 백포트 및 가드**:
  - `ModernLinker` 비활성화, `SplitCompatAppComponentFactory` / `DelegateLastClassLoader` / `BundleUtils.g`(`ContextImpl.mClassLoader`) 우회
  - `NotificationCompat`(`s7i.smali`), `Notification.getChannelId`, `NotificationManager` 채널 API(`x8i.smali`, `v8i.smali`, `g91.smali`), 지연 시작 알림 통계 콜백(`nai.smali`) 가드
  - `TransitionListenerAdapter` 백포트 (`org.chromium.nuga.TransitionListenerAdapter`) — 설정 / `Chrome 정보` 화면 전환 크래시 해결
  - `View.getAccessibilityPaneTitle` / `isAccessibilityHeading` / `isScreenReaderFocusable` 백포트 — `새 탭 페이지 맞춤설정` 등 하단 시트(`BottomSheetController`) 크래시 해결
  - `String.join` (`TextUtils.join` 백포트, 25곳) 및 `LocationManager.isLocationEnabled` (`isProviderEnabled` 백포트)
  - `Application.getProcessName`, `ApplicationInfo.splitNames`, `Context.registerReceiver(flags)`, `Handler.createAsync`, `View.requireViewById` → `findViewById`, `java.util.Base64`, `AudioFocusDelegate` 레거시 오디오 포커스 전환, `AutofillManager`/`TextClassifier`/`OnUnhandledKeyEventListener` 가드 등

### 3. Manifest, 아이콘 & 빌드 파이프라인 (`work/build_apk.py`)
- `AndroidManifest.xml` 바이너리 인플레이스 패치(`minSdkVersion` `28` → `24`, `icon`/`roundIcon`을 API 26 `<adaptive-icon>` XML에서 5종 해상도 PNG 리소스 `0x7f110002`로 변경)
- Android 7.0 런처용 고해상도 원형 PNG 아이콘 5종 (`mdpi`~`xxxhdpi`, `work/icons/`) 적용
- `.so` 4096바이트 페이지 정렬 + `uber-apk-signer` v2/v3 서명
