.class public Lorg/chromium/nuga/NugaCompat;
.super Ljava/lang/Object;

# Android 7.0 (API 24) compatibility helpers for Chrome 160

.field private static sAnimEnding:Ljava/util/Set;

.method public static getProcessName()Ljava/lang/String;
    .locals 5

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-static {}, Landroid/app/Application;->getProcessName()Ljava/lang/String;
    move-result-object v0
    return-object v0

    :cond_legacy
    :try_start_at
    const-string v0, "android.app.ActivityThread"
    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;
    move-result-object v0

    const-string v1, "currentProcessName"
    const/4 v2, 0x0
    new-array v3, v2, [Ljava/lang/Class;
    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v0

    const/4 v1, 0x1
    invoke-virtual {v0, v1}, Ljava/lang/reflect/Method;->setAccessible(Z)V

    const/4 v1, 0x0
    new-array v2, v2, [Ljava/lang/Object;
    invoke-virtual {v0, v1, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Ljava/lang/String;

    if-eqz v0, :cond_proc
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z
    move-result v1
    if-nez v1, :cond_proc
    return-object v0
    :try_end_at
    .catchall {:try_start_at .. :try_end_at} :catch_at

    :catch_at
    :cond_proc
    :try_start_proc
    new-instance v0, Ljava/io/FileInputStream;
    const-string v1, "/proc/self/cmdline"
    invoke-direct {v0, v1}, Ljava/io/FileInputStream;-><init>(Ljava/lang/String;)V

    const/16 v1, 0x100
    new-array v1, v1, [B
    invoke-virtual {v0, v1}, Ljava/io/FileInputStream;->read([B)I
    move-result v2
    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V

    if-lez v2, :cond_fallback
    const/4 v3, 0x0
    :loop_zero
    if-ge v3, v2, :done_zero
    aget-byte v4, v1, v3
    if-eqz v4, :done_zero
    add-int/lit8 v3, v3, 0x1
    goto :loop_zero

    :done_zero
    new-instance v0, Ljava/lang/String;
    const/4 v4, 0x0
    invoke-direct {v0, v1, v4, v3}, Ljava/lang/String;-><init>([BII)V
    return-object v0
    :try_end_proc
    .catchall {:try_start_proc .. :try_end_proc} :catch_proc

    :catch_proc
    :cond_fallback
    const-string v0, "com.android.chrome.pie"
    return-object v0
.end method

.method public static getLongVersionCode(Landroid/content/pm/PackageInfo;)J
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/content/pm/PackageInfo;->getLongVersionCode()J
    move-result-wide v0
    return-wide v0

    :cond_legacy
    iget v0, p0, Landroid/content/pm/PackageInfo;->versionCode:I
    int-to-long v0, v0
    return-wide v0
.end method

.method public static startForegroundService(Landroid/content/Context;Landroid/content/Intent;)Landroid/content/ComponentName;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0, p1}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;
    move-result-object v0
    return-object v0

    :cond_legacy
    invoke-virtual {p0, p1}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    move-result-object v0
    return-object v0
.end method

.method public static setDefaultFocusHighlightEnabled(Landroid/view/View;Z)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setDefaultFocusHighlightEnabled(Z)V

    :cond_skip
    return-void
.end method

.method public static setTooltipText(Landroid/view/View;Ljava/lang/CharSequence;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setTooltipText(Ljava/lang/CharSequence;)V

    :cond_skip
    return-void
.end method

.method public static createTypeface(Landroid/graphics/Typeface;IZ)Landroid/graphics/Typeface;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-static {p0, p1, p2}, Landroid/graphics/Typeface;->create(Landroid/graphics/Typeface;IZ)Landroid/graphics/Typeface;
    move-result-object v0
    return-object v0

    :cond_legacy
    const/4 v0, 0x0
    const/16 v1, 0x258
    if-lt p1, v1, :cond_not_bold
    or-int/lit8 v0, v0, 0x1

    :cond_not_bold
    if-eqz p2, :cond_not_italic
    or-int/lit8 v0, v0, 0x2

    :cond_not_italic
    invoke-static {p0, v0}, Landroid/graphics/Typeface;->create(Landroid/graphics/Typeface;I)Landroid/graphics/Typeface;
    move-result-object v0
    return-object v0
.end method

.method public static detectUnbufferedIo(Landroid/os/StrictMode$ThreadPolicy$Builder;)Landroid/os/StrictMode$ThreadPolicy$Builder;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0}, Landroid/os/StrictMode$ThreadPolicy$Builder;->detectUnbufferedIo()Landroid/os/StrictMode$ThreadPolicy$Builder;
    move-result-object v0
    return-object v0

    :cond_skip
    return-object p0
.end method

.method public static getSplitNames(Landroid/content/pm/ApplicationInfo;)[Ljava/lang/String;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    iget-object v0, p0, Landroid/content/pm/ApplicationInfo;->splitNames:[Ljava/lang/String;
    return-object v0

    :cond_legacy
    const/4 v0, 0x0
    return-object v0
.end method

.method public static isWideColorGamut(Landroid/view/Display;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/Display;->isWideColorGamut()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static isScreenWideColorGamut(Landroid/content/res/Configuration;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/content/res/Configuration;->isScreenWideColorGamut()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static setImportantForAutofill(Landroid/view/View;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setImportantForAutofill(I)V

    :cond_skip
    return-void
.end method

.method public static getImportantForAutofill(Landroid/view/View;)I
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/View;->getImportantForAutofill()I
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static setColorMode(Landroid/view/Window;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/Window;->setColorMode(I)V

    :cond_skip
    return-void
.end method

.method public static setNavigationBarDividerColor(Landroid/view/Window;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/Window;->setNavigationBarDividerColor(I)V

    :cond_skip
    return-void
.end method

.method public static getNavigationBarDividerColor(Landroid/view/Window;)I
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/Window;->getNavigationBarDividerColor()I
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static setLayoutInDisplayCutoutMode(Landroid/view/WindowManager$LayoutParams;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    iput p1, p0, Landroid/view/WindowManager$LayoutParams;->layoutInDisplayCutoutMode:I

    :cond_skip
    return-void
.end method

.method public static getLayoutInDisplayCutoutMode(Landroid/view/WindowManager$LayoutParams;)I
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    iget v0, p0, Landroid/view/WindowManager$LayoutParams;->layoutInDisplayCutoutMode:I
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static setA11yTooltipText(Landroid/view/accessibility/AccessibilityNodeInfo;Ljava/lang/CharSequence;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/accessibility/AccessibilityNodeInfo;->setTooltipText(Ljava/lang/CharSequence;)V

    :cond_skip
    return-void
.end method

.method public static setA11yHintText(Landroid/view/accessibility/AccessibilityNodeInfo;Ljava/lang/CharSequence;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/accessibility/AccessibilityNodeInfo;->setHintText(Ljava/lang/CharSequence;)V

    :cond_skip
    return-void
.end method

.method public static setA11yPaneTitle(Landroid/view/accessibility/AccessibilityNodeInfo;Ljava/lang/CharSequence;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/accessibility/AccessibilityNodeInfo;->setPaneTitle(Ljava/lang/CharSequence;)V

    :cond_skip
    return-void
.end method

.method public static setA11yHeading(Landroid/view/accessibility/AccessibilityNodeInfo;Z)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/accessibility/AccessibilityNodeInfo;->setHeading(Z)V

    :cond_skip
    return-void
.end method

.method public static setA11yScreenReaderFocusable(Landroid/view/accessibility/AccessibilityNodeInfo;Z)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/accessibility/AccessibilityNodeInfo;->setScreenReaderFocusable(Z)V

    :cond_skip
    return-void
.end method

.method public static setFirstBaselineToTopHeight(Landroid/widget/TextView;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/widget/TextView;->setFirstBaselineToTopHeight(I)V

    :cond_skip
    return-void
.end method

.method public static setLastBaselineToBottomHeight(Landroid/widget/TextView;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/widget/TextView;->setLastBaselineToBottomHeight(I)V

    :cond_skip
    return-void
.end method

.method public static setOutlineAmbientShadowColor(Landroid/view/View;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setOutlineAmbientShadowColor(I)V

    :cond_skip
    return-void
.end method

.method public static setOutlineSpotShadowColor(Landroid/view/View;I)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setOutlineSpotShadowColor(I)V

    :cond_skip
    return-void
.end method

.method public static registerReceiver(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual/range {p0 .. p5}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;
    move-result-object v0
    return-object v0

    :cond_legacy
    invoke-virtual {p0, p1, p2, p3, p4}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;)Landroid/content/Intent;
    move-result-object v0
    return-object v0
.end method

.method public static registerReceiver(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0, p1, p2, p3}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;
    move-result-object v0
    return-object v0

    :cond_legacy
    invoke-virtual {p0, p1, p2}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;
    move-result-object v0
    return-object v0
.end method

.method public static getScaledHorizontalScrollFactor(Landroid/view/ViewConfiguration;)F
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/ViewConfiguration;->getScaledHorizontalScrollFactor()F
    move-result v0
    return v0

    :cond_legacy
    const/high16 v0, 0x42800000    # 64.0f
    return v0
.end method

.method public static getScaledVerticalScrollFactor(Landroid/view/ViewConfiguration;)F
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/ViewConfiguration;->getScaledVerticalScrollFactor()F
    move-result v0
    return v0

    :cond_legacy
    const/high16 v0, 0x42800000    # 64.0f
    return v0
.end method

.method public static getScaledHoverSlop(Landroid/view/ViewConfiguration;)I
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/ViewConfiguration;->getScaledHoverSlop()I
    move-result v0
    return v0

    :cond_legacy
    const/16 v0, 0x8
    return v0
.end method

.method public static shouldShowMenuShortcutsWhenKeyboardPresent(Landroid/view/ViewConfiguration;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/ViewConfiguration;->shouldShowMenuShortcutsWhenKeyboardPresent()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static setAccessibilityPaneTitle(Landroid/view/View;Ljava/lang/CharSequence;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setAccessibilityPaneTitle(Ljava/lang/CharSequence;)V

    :cond_skip
    return-void
.end method

.method public static setAccessibilityHeading(Landroid/view/View;Z)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setAccessibilityHeading(Z)V

    :cond_skip
    return-void
.end method

.method public static setScreenReaderFocusable(Landroid/view/View;Z)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setScreenReaderFocusable(Z)V

    :cond_skip
    return-void
.end method

.method public static setFocusedByDefault(Landroid/view/View;Z)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setFocusedByDefault(Z)V

    :cond_skip
    return-void
.end method

.method public static setKeyboardNavigationCluster(Landroid/view/View;Z)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/view/View;->setKeyboardNavigationCluster(Z)V

    :cond_skip
    return-void
.end method

.method public static toUnsignedInt(B)I
    .locals 1

    and-int/lit16 v0, p0, 0xff
    return v0
.end method

.method public static toUnsignedInt(S)I
    .locals 1

    const v0, 0xffff
    and-int/2addr v0, p0
    return v0
.end method

.method public static compareUnsigned(JJ)I
    .locals 6

    const-wide/high16 v0, -0x8000000000000000L
    xor-long v2, p0, v0
    xor-long v4, p2, v0
    cmp-long v0, v2, v4
    return v0
.end method

.method public static isInputDeviceEnabled(Landroid/view/InputDevice;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1b
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/InputDevice;->isEnabled()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x1
    return v0
.end method

.method public static isPrivateDnsActive(Landroid/net/LinkProperties;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/net/LinkProperties;->isPrivateDnsActive()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static getPrivateDnsServerName(Landroid/net/LinkProperties;)Ljava/lang/String;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/net/LinkProperties;->getPrivateDnsServerName()Ljava/lang/String;
    move-result-object v0
    return-object v0

    :cond_legacy
    const/4 v0, 0x0
    return-object v0
.end method

.method public static getNotificationChannels(Landroid/app/NotificationManager;)Ljava/util/List;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/app/NotificationManager;->getNotificationChannels()Ljava/util/List;
    move-result-object v0
    return-object v0

    :cond_legacy
    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;
    move-result-object v0
    return-object v0
.end method

.method public static getNotificationChannelGroups(Landroid/app/NotificationManager;)Ljava/util/List;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/app/NotificationManager;->getNotificationChannelGroups()Ljava/util/List;
    move-result-object v0
    return-object v0

    :cond_legacy
    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;
    move-result-object v0
    return-object v0
.end method

.method public static deleteNotificationChannel(Landroid/app/NotificationManager;Ljava/lang/String;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/app/NotificationManager;->deleteNotificationChannel(Ljava/lang/String;)V

    :cond_skip
    return-void
.end method

.method public static deleteNotificationChannelGroup(Landroid/app/NotificationManager;Ljava/lang/String;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/app/NotificationManager;->deleteNotificationChannelGroup(Ljava/lang/String;)V

    :cond_skip
    return-void
.end method

.method public static registerDefaultNetworkCallback(Landroid/net/ConnectivityManager;Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0, p1, p2}, Landroid/net/ConnectivityManager;->registerDefaultNetworkCallback(Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V
    return-void

    :cond_legacy
    if-eqz p2, :cond_direct
    new-instance v0, Lorg/chromium/nuga/NugaNetworkCallback;
    invoke-direct {v0, p1, p2}, Lorg/chromium/nuga/NugaNetworkCallback;-><init>(Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V
    invoke-virtual {p0, v0}, Landroid/net/ConnectivityManager;->registerDefaultNetworkCallback(Landroid/net/ConnectivityManager$NetworkCallback;)V
    return-void

    :cond_direct
    invoke-virtual {p0, p1}, Landroid/net/ConnectivityManager;->registerDefaultNetworkCallback(Landroid/net/ConnectivityManager$NetworkCallback;)V
    return-void
.end method

.method public static registerNetworkCallback(Landroid/net/ConnectivityManager;Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0, p1, p2, p3}, Landroid/net/ConnectivityManager;->registerNetworkCallback(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V
    return-void

    :cond_legacy
    if-eqz p3, :cond_direct
    new-instance v0, Lorg/chromium/nuga/NugaNetworkCallback;
    invoke-direct {v0, p2, p3}, Lorg/chromium/nuga/NugaNetworkCallback;-><init>(Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V
    invoke-virtual {p0, p1, v0}, Landroid/net/ConnectivityManager;->registerNetworkCallback(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;)V
    return-void

    :cond_direct
    invoke-virtual {p0, p1, p2}, Landroid/net/ConnectivityManager;->registerNetworkCallback(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;)V
    return-void
.end method

.method public static isBackgroundRestricted(Landroid/app/ActivityManager;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/app/ActivityManager;->isBackgroundRestricted()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static getAppStandbyBucket(Landroid/app/usage/UsageStatsManager;)I
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/app/usage/UsageStatsManager;->getAppStandbyBucket()I
    move-result v0
    return v0

    :cond_legacy
    const/16 v0, 0xa
    return v0
.end method

.method public static isWindowWideColorGamut(Landroid/view/Window;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/Window;->isWideColorGamut()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static getColorMode(Landroid/view/Window;)I
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/Window;->getColorMode()I
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static reachabilityFence(Ljava/lang/Object;)V
    .locals 0
    return-void
.end method

.method public static setJustificationMode(Landroid/text/StaticLayout$Builder;I)Landroid/text/StaticLayout$Builder;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/text/StaticLayout$Builder;->setJustificationMode(I)Landroid/text/StaticLayout$Builder;
    move-result-object v0
    return-object v0

    :cond_skip
    return-object p0
.end method

.method public static setUseLineSpacingFromFallbacks(Landroid/text/StaticLayout$Builder;Z)Landroid/text/StaticLayout$Builder;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_skip

    invoke-virtual {p0, p1}, Landroid/text/StaticLayout$Builder;->setUseLineSpacingFromFallbacks(Z)Landroid/text/StaticLayout$Builder;
    move-result-object v0
    return-object v0

    :cond_skip
    return-object p0
.end method

.method public static getRgbaF16Config()Landroid/graphics/Bitmap$Config;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    sget-object v0, Landroid/graphics/Bitmap$Config;->RGBA_F16:Landroid/graphics/Bitmap$Config;
    return-object v0

    :cond_legacy
    const/4 v0, 0x0
    return-object v0
.end method

.method public static getHardwareConfig()Landroid/graphics/Bitmap$Config;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    sget-object v0, Landroid/graphics/Bitmap$Config;->HARDWARE:Landroid/graphics/Bitmap$Config;
    return-object v0

    :cond_legacy
    const/4 v0, 0x0
    return-object v0
.end method

.method public static areAnimatorsEnabled()Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-static {}, Landroid/animation/ValueAnimator;->areAnimatorsEnabled()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x1
    return v0
.end method

.method public static clearPrimaryClip(Landroid/content/ClipboardManager;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/content/ClipboardManager;->clearPrimaryClip()V
    return-void

    :cond_legacy
    const-string v0, ""
    invoke-static {v0, v0}, Landroid/content/ClipData;->newPlainText(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;
    move-result-object v0
    invoke-virtual {p0, v0}, Landroid/content/ClipboardManager;->setPrimaryClip(Landroid/content/ClipData;)V
    return-void
.end method

.method public static openMediaDrmSession(Landroid/media/MediaDrm;I)[B
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0, p1}, Landroid/media/MediaDrm;->openSession(I)[B
    move-result-object v0
    return-object v0

    :cond_legacy
    invoke-virtual {p0}, Landroid/media/MediaDrm;->openSession()[B
    move-result-object v0
    return-object v0
.end method

.method public static isCryptoSchemeSupported(Ljava/util/UUID;Ljava/lang/String;I)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-static {p0, p1, p2}, Landroid/media/MediaDrm;->isCryptoSchemeSupported(Ljava/util/UUID;Ljava/lang/String;I)Z
    move-result v0
    return v0

    :cond_legacy
    invoke-static {p0, p1}, Landroid/media/MediaDrm;->isCryptoSchemeSupported(Ljava/util/UUID;Ljava/lang/String;)Z
    move-result v0
    return v0
.end method

.method public static closeMediaDrm(Landroid/media/MediaDrm;)V
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/media/MediaDrm;->close()V
    return-void

    :cond_legacy
    invoke-virtual {p0}, Landroid/media/MediaDrm;->release()V
    return-void
.end method

.method public static createBitmap(IILandroid/graphics/Bitmap$Config;Z)Landroid/graphics/Bitmap;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-static {p0, p1, p2, p3}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;Z)Landroid/graphics/Bitmap;
    move-result-object v0
    return-object v0

    :cond_legacy
    invoke-static {p0, p1, p2}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;
    move-result-object v0
    if-eqz v0, :cond_ret
    invoke-virtual {v0, p3}, Landroid/graphics/Bitmap;->setHasAlpha(Z)V
    :cond_ret
    return-object v0
.end method

.method public static isRequestPinShortcutSupported(Landroid/content/pm/ShortcutManager;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/content/pm/ShortcutManager;->isRequestPinShortcutSupported()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static requestPinShortcut(Landroid/content/pm/ShortcutManager;Landroid/content/pm/ShortcutInfo;Landroid/content/IntentSender;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0, p1, p2}, Landroid/content/pm/ShortcutManager;->requestPinShortcut(Landroid/content/pm/ShortcutInfo;Landroid/content/IntentSender;)Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static createAsyncHandler(Landroid/os/Looper;)Landroid/os/Handler;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-static {p0}, Landroid/os/Handler;->createAsync(Landroid/os/Looper;)Landroid/os/Handler;
    move-result-object v0
    return-object v0

    :cond_legacy
    new-instance v0, Landroid/os/Handler;
    invoke-direct {v0, p0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    return-object v0
.end method

.method public static createAsyncHandler(Landroid/os/Looper;Landroid/os/Handler$Callback;)Landroid/os/Handler;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-static {p0, p1}, Landroid/os/Handler;->createAsync(Landroid/os/Looper;Landroid/os/Handler$Callback;)Landroid/os/Handler;
    move-result-object v0
    return-object v0

    :cond_legacy
    new-instance v0, Landroid/os/Handler;
    invoke-direct {v0, p0, p1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;Landroid/os/Handler$Callback;)V
    return-object v0
.end method

.method private static animEndingSet()Ljava/util/Set;
    .locals 2

    sget-object v0, Lorg/chromium/nuga/NugaCompat;->sAnimEnding:Ljava/util/Set;
    if-nez v0, :cond_ok
    new-instance v1, Ljava/util/IdentityHashMap;
    invoke-direct {v1}, Ljava/util/IdentityHashMap;-><init>()V
    invoke-static {v1}, Ljava/util/Collections;->newSetFromMap(Ljava/util/Map;)Ljava/util/Set;
    move-result-object v0
    sput-object v0, Lorg/chromium/nuga/NugaCompat;->sAnimEnding:Ljava/util/Set;
    :cond_ok
    return-object v0
.end method

.method public static animEnd(Landroid/animation/Animator;)V
    .locals 3

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy
    invoke-virtual {p0}, Landroid/animation/Animator;->end()V
    return-void

    :cond_legacy
    invoke-static {}, Lorg/chromium/nuga/NugaCompat;->animEndingSet()Ljava/util/Set;
    move-result-object v0
    invoke-interface {v0, p0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_run
    return-void

    :cond_run
    invoke-interface {v0, p0}, Ljava/util/Set;->add(Ljava/lang/Object;)Z
    :try_start
    invoke-virtual {p0}, Landroid/animation/Animator;->end()V
    :try_end
    .catchall {:try_start .. :try_end} :catch_all
    invoke-interface {v0, p0}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z
    return-void

    :catch_all
    move-exception v2
    invoke-interface {v0, p0}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z
    throw v2
.end method

.method public static animCancel(Landroid/animation/Animator;)V
    .locals 3

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy
    invoke-virtual {p0}, Landroid/animation/Animator;->cancel()V
    return-void

    :cond_legacy
    invoke-static {}, Lorg/chromium/nuga/NugaCompat;->animEndingSet()Ljava/util/Set;
    move-result-object v0
    invoke-interface {v0, p0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_run
    return-void

    :cond_run
    invoke-interface {v0, p0}, Ljava/util/Set;->add(Ljava/lang/Object;)Z
    :try_start
    invoke-virtual {p0}, Landroid/animation/Animator;->cancel()V
    :try_end
    .catchall {:try_start .. :try_end} :catch_all
    invoke-interface {v0, p0}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z
    return-void

    :catch_all
    move-exception v2
    invoke-interface {v0, p0}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z
    throw v2
.end method

.method public static animIsRunning(Landroid/animation/Animator;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-ge v0, v1, :cond_call
    sget-object v0, Lorg/chromium/nuga/NugaCompat;->sAnimEnding:Ljava/util/Set;
    if-eqz v0, :cond_call
    invoke-interface {v0, p0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_call
    const/4 v0, 0x0
    return v0

    :cond_call
    invoke-virtual {p0}, Landroid/animation/Animator;->isRunning()Z
    move-result v0
    return v0
.end method

.method public static animIsStarted(Landroid/animation/Animator;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-ge v0, v1, :cond_call
    sget-object v0, Lorg/chromium/nuga/NugaCompat;->sAnimEnding:Ljava/util/Set;
    if-eqz v0, :cond_call
    invoke-interface {v0, p0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_call
    const/4 v0, 0x0
    return v0

    :cond_call
    invoke-virtual {p0}, Landroid/animation/Animator;->isStarted()Z
    move-result v0
    return v0
.end method

.method public static getChannelId(Landroid/app/Notification;)Ljava/lang/String;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/app/Notification;->getChannelId()Ljava/lang/String;
    move-result-object v0
    return-object v0

    :cond_legacy
    const/4 v0, 0x0
    return-object v0
.end method

.method public static getAccessibilityPaneTitle(Landroid/view/View;)Ljava/lang/CharSequence;
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/View;->getAccessibilityPaneTitle()Ljava/lang/CharSequence;
    move-result-object v0
    return-object v0

    :cond_legacy
    const/4 v0, 0x0
    return-object v0
.end method

.method public static isAccessibilityHeading(Landroid/view/View;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/View;->isAccessibilityHeading()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static isScreenReaderFocusable(Landroid/view/View;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/view/View;->isScreenReaderFocusable()Z
    move-result v0
    return v0

    :cond_legacy
    const/4 v0, 0x0
    return v0
.end method

.method public static stringJoin(Ljava/lang/CharSequence;Ljava/lang/Iterable;)Ljava/lang/String;
    .locals 1

    invoke-static {p0, p1}, Landroid/text/TextUtils;->join(Ljava/lang/CharSequence;Ljava/lang/Iterable;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public static stringJoin(Ljava/lang/CharSequence;[Ljava/lang/CharSequence;)Ljava/lang/String;
    .locals 1

    invoke-static {p0, p1}, Landroid/text/TextUtils;->join(Ljava/lang/CharSequence;[Ljava/lang/Object;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public static isLocationEnabled(Landroid/location/LocationManager;)Z
    .locals 2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1c
    if-lt v0, v1, :cond_legacy

    invoke-virtual {p0}, Landroid/location/LocationManager;->isLocationEnabled()Z
    move-result v0
    return v0

    :cond_legacy
    :try_start
    const-string v0, "gps"
    invoke-virtual {p0, v0}, Landroid/location/LocationManager;->isProviderEnabled(Ljava/lang/String;)Z
    move-result v0
    if-nez v0, :cond_true
    const-string v0, "network"
    invoke-virtual {p0, v0}, Landroid/location/LocationManager;->isProviderEnabled(Ljava/lang/String;)Z
    move-result v0
    return v0
    :cond_true
    const/4 v0, 0x1
    return v0
    :try_end
    .catch Ljava/lang/Exception; {:try_start .. :try_end} :catch_e

    :catch_e
    const/4 v0, 0x0
    return v0
.end method
