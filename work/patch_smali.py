#!/usr/bin/env python3
import os, re, subprocess, sys

SMALI_ROOT = '/Users/imac/vscode/chrome_NUGA_mobile/work/smali'
DEX_PATCHED = '/Users/imac/vscode/chrome_NUGA_mobile/work/dex_patched'
SMALI_JAR = '/Users/imac/vscode/chrome_NUGA_mobile/tools/smali.jar'

# Global regex replacements: (pattern, replacement, description)
GLOBAL_RULES = [
    # 1. Application.getProcessName() -> NugaCompat.getProcessName()
    (
        re.compile(r'invoke-static \{\}, Landroid/app/Application;->getProcessName\(\)Ljava/lang/String;'),
        'invoke-static {}, Lorg/chromium/nuga/NugaCompat;->getProcessName()Ljava/lang/String;',
        'Application.getProcessName'
    ),
    # 2. PackageInfo.getLongVersionCode() -> NugaCompat.getLongVersionCode(PackageInfo)
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/content/pm/PackageInfo;->getLongVersionCode\(\)J'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->getLongVersionCode(Landroid/content/pm/PackageInfo;)J',
        'PackageInfo.getLongVersionCode'
    ),
    # 3. Context.startForegroundService(Intent) -> NugaCompat.startForegroundService(Context, Intent)
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/content/Context;->startForegroundService\(Landroid/content/Intent;\)Landroid/content/ComponentName;'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->startForegroundService(Landroid/content/Context;Landroid/content/Intent;)Landroid/content/ComponentName;',
        'Context.startForegroundService'
    ),
    # 4. View.setDefaultFocusHighlightEnabled(Z) -> NugaCompat.setDefaultFocusHighlightEnabled(View, Z)
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/View;->setDefaultFocusHighlightEnabled\(Z\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setDefaultFocusHighlightEnabled(Landroid/view/View;Z)V',
        'View.setDefaultFocusHighlightEnabled'
    ),
    # 5. View.setTooltipText(CharSequence) -> NugaCompat.setTooltipText(View, CharSequence)
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/View;->setTooltipText\(Ljava/lang/CharSequence;\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setTooltipText(Landroid/view/View;Ljava/lang/CharSequence;)V',
        'View.setTooltipText'
    ),
    # 6. Typeface.create(Typeface, int, boolean) -> NugaCompat.createTypeface(Typeface, int, boolean)
    (
        re.compile(r'invoke-static (\{[^}]+\}), Landroid/graphics/Typeface;->create\(Landroid/graphics/Typeface;IZ\)Landroid/graphics/Typeface;'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->createTypeface(Landroid/graphics/Typeface;IZ)Landroid/graphics/Typeface;',
        'Typeface.create(tf, weight, italic)'
    ),
    # 7. StrictMode$ThreadPolicy$Builder.detectUnbufferedIo() -> NugaCompat.detectUnbufferedIo(...)
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/os/StrictMode\$ThreadPolicy\$Builder;->detectUnbufferedIo\(\)Landroid/os/StrictMode\$ThreadPolicy\$Builder;'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->detectUnbufferedIo(Landroid/os/StrictMode$ThreadPolicy$Builder;)Landroid/os/StrictMode$ThreadPolicy$Builder;',
        'StrictMode.detectUnbufferedIo'
    ),
    # 8. Notification$Builder.<init>(Context, String) -> Notification$Builder.<init>(Context)
    (
        re.compile(r'invoke-direct \{([^,}]+),\s*([^,}]+),\s*[^}]+\}, Landroid/app/Notification\$Builder;-><init>\(Landroid/content/Context;Ljava/lang/String;\)V'),
        r'invoke-direct {\1, \2}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V',
        'Notification.Builder(Context, channelId)'
    ),
    # 9. ApplicationInfo.splitNames -> NugaCompat.getSplitNames(ApplicationInfo)
    (
        re.compile(r'iget-object ([vp]\d+), ([vp]\d+), Landroid/content/pm/ApplicationInfo;->splitNames:\[Ljava/lang/String;'),
        r'invoke-static {\2}, Lorg/chromium/nuga/NugaCompat;->getSplitNames(Landroid/content/pm/ApplicationInfo;)[Ljava/lang/String;\n    move-result-object \1',
        'ApplicationInfo.splitNames'
    ),
    # 10. Display.isWideColorGamut() -> NugaCompat.isWideColorGamut(Display)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/Display;->isWideColorGamut\(\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->isWideColorGamut(Landroid/view/Display;)Z',
        'Display.isWideColorGamut'
    ),
    # 11. Configuration.isScreenWideColorGamut() -> NugaCompat.isScreenWideColorGamut(Configuration)
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/content/res/Configuration;->isScreenWideColorGamut\(\)Z'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->isScreenWideColorGamut(Landroid/content/res/Configuration;)Z',
        'Configuration.isScreenWideColorGamut'
    ),
    # 12. View.setImportantForAutofill / getImportantForAutofill
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/View;->setImportantForAutofill\(I\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setImportantForAutofill(Landroid/view/View;I)V',
        'View.setImportantForAutofill'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/View;->getImportantForAutofill\(\)I'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->getImportantForAutofill(Landroid/view/View;)I',
        'View.getImportantForAutofill'
    ),
    # 13. Window.setColorMode / setNavigationBarDividerColor / getNavigationBarDividerColor
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/Window;->setColorMode\(I\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setColorMode(Landroid/view/Window;I)V',
        'Window.setColorMode'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/Window;->setNavigationBarDividerColor\(I\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setNavigationBarDividerColor(Landroid/view/Window;I)V',
        'Window.setNavigationBarDividerColor'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/Window;->getNavigationBarDividerColor\(\)I'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->getNavigationBarDividerColor(Landroid/view/Window;)I',
        'Window.getNavigationBarDividerColor'
    ),
    # 14. WindowManager$LayoutParams.layoutInDisplayCutoutMode
    (
        re.compile(r'iput ([vp]\d+), ([vp]\d+), Landroid/view/WindowManager\$LayoutParams;->layoutInDisplayCutoutMode:I'),
        r'invoke-static {\2, \1}, Lorg/chromium/nuga/NugaCompat;->setLayoutInDisplayCutoutMode(Landroid/view/WindowManager$LayoutParams;I)V',
        'LayoutParams.layoutInDisplayCutoutMode (iput)'
    ),
    (
        re.compile(r'iget ([vp]\d+), ([vp]\d+), Landroid/view/WindowManager\$LayoutParams;->layoutInDisplayCutoutMode:I'),
        r'invoke-static {\2}, Lorg/chromium/nuga/NugaCompat;->getLayoutInDisplayCutoutMode(Landroid/view/WindowManager$LayoutParams;)I\n    move-result \1',
        'LayoutParams.layoutInDisplayCutoutMode (iget)'
    ),
    # 15. AccessibilityNodeInfo API 26-28 setters
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/accessibility/AccessibilityNodeInfo;->setTooltipText\(Ljava/lang/CharSequence;\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setA11yTooltipText(Landroid/view/accessibility/AccessibilityNodeInfo;Ljava/lang/CharSequence;)V',
        'AccessibilityNodeInfo.setTooltipText'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/accessibility/AccessibilityNodeInfo;->setHintText\(Ljava/lang/CharSequence;\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setA11yHintText(Landroid/view/accessibility/AccessibilityNodeInfo;Ljava/lang/CharSequence;)V',
        'AccessibilityNodeInfo.setHintText'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/accessibility/AccessibilityNodeInfo;->setPaneTitle\(Ljava/lang/CharSequence;\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setA11yPaneTitle(Landroid/view/accessibility/AccessibilityNodeInfo;Ljava/lang/CharSequence;)V',
        'AccessibilityNodeInfo.setPaneTitle'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/accessibility/AccessibilityNodeInfo;->setHeading\(Z\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setA11yHeading(Landroid/view/accessibility/AccessibilityNodeInfo;Z)V',
        'AccessibilityNodeInfo.setHeading'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/accessibility/AccessibilityNodeInfo;->setScreenReaderFocusable\(Z\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setA11yScreenReaderFocusable(Landroid/view/accessibility/AccessibilityNodeInfo;Z)V',
        'AccessibilityNodeInfo.setScreenReaderFocusable'
    ),
    # 16. TextView & View API 28 setters
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/widget/TextView;->setFirstBaselineToTopHeight\(I\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setFirstBaselineToTopHeight(Landroid/widget/TextView;I)V',
        'TextView.setFirstBaselineToTopHeight'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/widget/TextView;->setLastBaselineToBottomHeight\(I\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setLastBaselineToBottomHeight(Landroid/widget/TextView;I)V',
        'TextView.setLastBaselineToBottomHeight'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/View;->setOutlineAmbientShadowColor\(I\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setOutlineAmbientShadowColor(Landroid/view/View;I)V',
        'View.setOutlineAmbientShadowColor'
    ),
    (
        re.compile(r'invoke-virtual (\{[^}]+\}), Landroid/view/View;->setOutlineSpotShadowColor\(I\)V'),
        r'invoke-static \1, Lorg/chromium/nuga/NugaCompat;->setOutlineSpotShadowColor(Landroid/view/View;I)V',
        'View.setOutlineSpotShadowColor'
    ),
    # 17. PackageInfo.signingInfo (API 28) -> null
    (
        re.compile(r'iget-object ([vp]\d+), [vp]\d+, Landroid/content/pm/PackageInfo;->signingInfo:Landroid/content/pm/SigningInfo;'),
        r'const/4 \1, 0x0',
        'PackageInfo.signingInfo'
    ),
    # 18. Context.registerReceiver with flags (API 26)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/content/Context;->registerReceiver\(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I\)Landroid/content/Intent;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->registerReceiver(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;',
        'Context.registerReceiver(5-arg)'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/content/Context;->registerReceiver\(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I\)Landroid/content/Intent;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->registerReceiver(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;',
        'Context.registerReceiver(3-arg)'
    ),
    # 19. ViewConfiguration API 26-28
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/ViewConfiguration;->getScaledHorizontalScrollFactor\(\)F'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getScaledHorizontalScrollFactor(Landroid/view/ViewConfiguration;)F',
        'ViewConfiguration.getScaledHorizontalScrollFactor'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/ViewConfiguration;->getScaledVerticalScrollFactor\(\)F'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getScaledVerticalScrollFactor(Landroid/view/ViewConfiguration;)F',
        'ViewConfiguration.getScaledVerticalScrollFactor'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/ViewConfiguration;->getScaledHoverSlop\(\)I'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getScaledHoverSlop(Landroid/view/ViewConfiguration;)I',
        'ViewConfiguration.getScaledHoverSlop'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/ViewConfiguration;->shouldShowMenuShortcutsWhenKeyboardPresent\(\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->shouldShowMenuShortcutsWhenKeyboardPresent(Landroid/view/ViewConfiguration;)Z',
        'ViewConfiguration.shouldShowMenuShortcutsWhenKeyboardPresent'
    ),
    # 20. View API 26-28 a11y/focus setters
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/View;->setAccessibilityPaneTitle\(Ljava/lang/CharSequence;\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->setAccessibilityPaneTitle(Landroid/view/View;Ljava/lang/CharSequence;)V',
        'View.setAccessibilityPaneTitle'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/View;->setAccessibilityHeading\(Z\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->setAccessibilityHeading(Landroid/view/View;Z)V',
        'View.setAccessibilityHeading'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/View;->setScreenReaderFocusable\(Z\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->setScreenReaderFocusable(Landroid/view/View;Z)V',
        'View.setScreenReaderFocusable'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/View;->setFocusedByDefault\(Z\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->setFocusedByDefault(Landroid/view/View;Z)V',
        'View.setFocusedByDefault'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/View;->setKeyboardNavigationCluster\(Z\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->setKeyboardNavigationCluster(Landroid/view/View;Z)V',
        'View.setKeyboardNavigationCluster'
    ),
    # 21. Java 8 unsigned methods (API 26)
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Ljava/lang/Byte;->toUnsignedInt\(B\)I'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->toUnsignedInt(B)I',
        'Byte.toUnsignedInt'
    ),
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Ljava/lang/Short;->toUnsignedInt\(S\)I'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->toUnsignedInt(S)I',
        'Short.toUnsignedInt'
    ),
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Ljava/lang/Long;->compareUnsigned\(JJ\)I'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->compareUnsigned(JJ)I',
        'Long.compareUnsigned'
    ),
    # 22. InputDevice.isEnabled() (API 27)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/InputDevice;->isEnabled\(\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->isInputDeviceEnabled(Landroid/view/InputDevice;)Z',
        'InputDevice.isEnabled'
    ),
    # 23. LinkProperties Private DNS (API 28)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/net/LinkProperties;->isPrivateDnsActive\(\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->isPrivateDnsActive(Landroid/net/LinkProperties;)Z',
        'LinkProperties.isPrivateDnsActive'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/net/LinkProperties;->getPrivateDnsServerName\(\)Ljava/lang/String;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getPrivateDnsServerName(Landroid/net/LinkProperties;)Ljava/lang/String;',
        'LinkProperties.getPrivateDnsServerName'
    ),
    # 24. NotificationManager channels (API 26)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/app/NotificationManager;->getNotificationChannels\(\)Ljava/util/List;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getNotificationChannels(Landroid/app/NotificationManager;)Ljava/util/List;',
        'NotificationManager.getNotificationChannels'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/app/NotificationManager;->getNotificationChannelGroups\(\)Ljava/util/List;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getNotificationChannelGroups(Landroid/app/NotificationManager;)Ljava/util/List;',
        'NotificationManager.getNotificationChannelGroups'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/app/NotificationManager;->deleteNotificationChannel\(Ljava/lang/String;\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->deleteNotificationChannel(Landroid/app/NotificationManager;Ljava/lang/String;)V',
        'NotificationManager.deleteNotificationChannel'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/app/NotificationManager;->deleteNotificationChannelGroup\(Ljava/lang/String;\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->deleteNotificationChannelGroup(Landroid/app/NotificationManager;Ljava/lang/String;)V',
        'NotificationManager.deleteNotificationChannelGroup'
    ),
    # 25. java.time.* -> j$.time.* (Google desugar_jdk_libs in classes7.dex)
    (
        re.compile(r'Ljava/time/'),
        'Lj$/time/',
        'java.time -> j$.time'
    ),
    # 26. ConnectivityManager register*NetworkCallback with Handler (API 26)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/net/ConnectivityManager;->registerDefaultNetworkCallback\(Landroid/net/ConnectivityManager\$NetworkCallback;Landroid/os/Handler;\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->registerDefaultNetworkCallback(Landroid/net/ConnectivityManager;Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V',
        'ConnectivityManager.registerDefaultNetworkCallback(cb, handler)'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/net/ConnectivityManager;->registerNetworkCallback\(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager\$NetworkCallback;Landroid/os/Handler;\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->registerNetworkCallback(Landroid/net/ConnectivityManager;Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V',
        'ConnectivityManager.registerNetworkCallback(req, cb, handler)'
    ),
    # 27. ActivityManager.isBackgroundRestricted & UsageStatsManager.getAppStandbyBucket (API 28)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/app/ActivityManager;->isBackgroundRestricted\(\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->isBackgroundRestricted(Landroid/app/ActivityManager;)Z',
        'ActivityManager.isBackgroundRestricted'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/app/usage/UsageStatsManager;->getAppStandbyBucket\(\)I'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getAppStandbyBucket(Landroid/app/usage/UsageStatsManager;)I',
        'UsageStatsManager.getAppStandbyBucket'
    ),
    # 28. java.util.Base64 (API 26) -> org.chromium.nuga.Base64
    (
        re.compile(r'Ljava/util/Base64'),
        'Lorg/chromium/nuga/Base64',
        'java.util.Base64 -> nuga.Base64'
    ),
    # 29. Window.isWideColorGamut & Window.getColorMode (API 26)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/Window;->isWideColorGamut\(\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->isWindowWideColorGamut(Landroid/view/Window;)Z',
        'Window.isWideColorGamut'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/view/Window;->getColorMode\(\)I'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->getColorMode(Landroid/view/Window;)I',
        'Window.getColorMode'
    ),
    # 30. Reference.reachabilityFence(Object) (API 28)
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Ljava/lang/ref/Reference;->reachabilityFence\(Ljava/lang/Object;\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->reachabilityFence(Ljava/lang/Object;)V',
        'Reference.reachabilityFence'
    ),
    # 31. StaticLayout$Builder API 26-28
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/text/StaticLayout\$Builder;->setJustificationMode\(I\)Landroid/text/StaticLayout\$Builder;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->setJustificationMode(Landroid/text/StaticLayout$Builder;I)Landroid/text/StaticLayout$Builder;',
        'StaticLayout.Builder.setJustificationMode'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/text/StaticLayout\$Builder;->setUseLineSpacingFromFallbacks\(Z\)Landroid/text/StaticLayout\$Builder;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->setUseLineSpacingFromFallbacks(Landroid/text/StaticLayout$Builder;Z)Landroid/text/StaticLayout$Builder;',
        'StaticLayout.Builder.setUseLineSpacingFromFallbacks'
    ),
    # 32. Bitmap$Config.RGBA_F16 & HARDWARE (API 26)
    (
        re.compile(r'sget-object ([vp]\d+), Landroid/graphics/Bitmap\$Config;->RGBA_F16:Landroid/graphics/Bitmap\$Config;'),
        r'invoke-static {}, Lorg/chromium/nuga/NugaCompat;->getRgbaF16Config()Landroid/graphics/Bitmap$Config;\n    move-result-object \1',
        'Bitmap.Config.RGBA_F16'
    ),
    (
        re.compile(r'sget-object ([vp]\d+), Landroid/graphics/Bitmap\$Config;->HARDWARE:Landroid/graphics/Bitmap\$Config;'),
        r'invoke-static {}, Lorg/chromium/nuga/NugaCompat;->getHardwareConfig()Landroid/graphics/Bitmap$Config;\n    move-result-object \1',
        'Bitmap.Config.HARDWARE'
    ),
    # 33. ValueAnimator.areAnimatorsEnabled() (API 26) & ClipboardManager.clearPrimaryClip() (API 28)
    (
        re.compile(r'invoke-static \{\}, Landroid/animation/ValueAnimator;->areAnimatorsEnabled\(\)Z'),
        'invoke-static {}, Lorg/chromium/nuga/NugaCompat;->areAnimatorsEnabled()Z',
        'ValueAnimator.areAnimatorsEnabled'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/content/ClipboardManager;->clearPrimaryClip\(\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->clearPrimaryClip(Landroid/content/ClipboardManager;)V',
        'ClipboardManager.clearPrimaryClip'
    ),
    # 34. MediaDrm API 28 methods
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/media/MediaDrm;->openSession\(I\)\[B'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->openMediaDrmSession(Landroid/media/MediaDrm;I)[B',
        'MediaDrm.openSession(int)'
    ),
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Landroid/media/MediaDrm;->isCryptoSchemeSupported\(Ljava/util/UUID;Ljava/lang/String;I\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->isCryptoSchemeSupported(Ljava/util/UUID;Ljava/lang/String;I)Z',
        'MediaDrm.isCryptoSchemeSupported(uuid, mime, level)'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/media/MediaDrm;->close\(\)V'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->closeMediaDrm(Landroid/media/MediaDrm;)V',
        'MediaDrm.close()'
    ),
    # 35. Bitmap.createBitmap(int, int, Config, boolean) (public in API 26+)
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Landroid/graphics/Bitmap;->createBitmap\(IILandroid/graphics/Bitmap\$Config;Z\)Landroid/graphics/Bitmap;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->createBitmap(IILandroid/graphics/Bitmap$Config;Z)Landroid/graphics/Bitmap;',
        'Bitmap.createBitmap(w, h, cfg, hasAlpha)'
    ),
    # 36. ShortcutManager pin shortcuts (API 26)
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/content/pm/ShortcutManager;->isRequestPinShortcutSupported\(\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->isRequestPinShortcutSupported(Landroid/content/pm/ShortcutManager;)Z',
        'ShortcutManager.isRequestPinShortcutSupported'
    ),
    (
        re.compile(r'invoke-virtual(/range)? (\{[^}]+\}), Landroid/content/pm/ShortcutManager;->requestPinShortcut\(Landroid/content/pm/ShortcutInfo;Landroid/content/IntentSender;\)Z'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->requestPinShortcut(Landroid/content/pm/ShortcutManager;Landroid/content/pm/ShortcutInfo;Landroid/content/IntentSender;)Z',
        'ShortcutManager.requestPinShortcut'
    ),
    # 37. API 26+ getSystemService(Class) targets -> Void.class (returns null cleanly on API 24)
    (
        re.compile(r'const-class ([vp]\d+), Landroid/view/autofill/AutofillManager;'),
        r'const-class \1, Ljava/lang/Void;',
        'const-class AutofillManager -> Void'
    ),
    (
        re.compile(r'const-class ([vp]\d+), Landroid/view/textclassifier/TextClassificationManager;'),
        r'const-class \1, Ljava/lang/Void;',
        'const-class TextClassificationManager -> Void'
    ),
    (
        re.compile(r'const-class ([vp]\d+), Landroid/app/usage/StorageStatsManager;'),
        r'const-class \1, Ljava/lang/Void;',
        'const-class StorageStatsManager -> Void'
    ),
    # 38. Handler.createAsync (API 28)
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Landroid/os/Handler;->createAsync\(Landroid/os/Looper;\)Landroid/os/Handler;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->createAsyncHandler(Landroid/os/Looper;)Landroid/os/Handler;',
        'Handler.createAsync(Looper)'
    ),
    (
        re.compile(r'invoke-static(/range)? (\{[^}]+\}), Landroid/os/Handler;->createAsync\(Landroid/os/Looper;Landroid/os/Handler\$Callback;\)Landroid/os/Handler;'),
        r'invoke-static\1 \2, Lorg/chromium/nuga/NugaCompat;->createAsyncHandler(Landroid/os/Looper;Landroid/os/Handler$Callback;)Landroid/os/Handler;',
        'Handler.createAsync(Looper, Callback)'
    ),
]

def apply_patches():
    os.makedirs(DEX_PATCHED, exist_ok=True)
    modified_dexes = set(['classes6'])  # Always rebuild classes6 because of NugaCompat
    rule_hits = {desc: 0 for _, _, desc in GLOBAL_RULES}

    for dex in sorted(os.listdir(SMALI_ROOT)):
        dpath = os.path.join(SMALI_ROOT, dex)
        if not os.path.isdir(dpath):
            continue
        for dirpath, _, files in os.walk(dpath):
            for fn in files:
                if not fn.endswith('.smali'):
                    continue
                if fn == 'NugaCompat.smali':
                    continue
                fp = os.path.join(dirpath, fn)
                with open(fp, 'r', encoding='utf-8', errors='ignore') as f:
                    orig = f.read()
                txt = orig
                for pat, repl, desc in GLOBAL_RULES:
                    txt, n = pat.subn(repl, txt)
                    if n:
                        rule_hits[desc] += n
                if txt != orig:
                    with open(fp, 'w', encoding='utf-8') as f:
                        f.write(txt)
                    modified_dexes.add(dex)

    print("=== Smali Patch Summary ===")
    for desc, cnt in rule_hits.items():
        print(f"  {cnt:4d}x  {desc}")
    print(f"Modified DEXes: {sorted(modified_dexes)}")

    for dex in sorted(modified_dexes):
        out_dex = os.path.join(DEX_PATCHED, f'{dex}.dex')
        in_dir = os.path.join(SMALI_ROOT, dex)
        print(f"Assembling {dex}.dex ...")
        subprocess.check_call([
            'java', '-Xmx2g', '-jar', SMALI_JAR, 'a', '--api', '24', in_dir, '-o', out_dex
        ])
    print("All modified DEXes assembled successfully!")

if __name__ == '__main__':
    apply_patches()
