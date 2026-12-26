.class public Lorg/chromium/nuga/Base64$Encoder;
.super Ljava/lang/Object;

.field private final flags:I

.method public constructor <init>(I)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput p1, p0, Lorg/chromium/nuga/Base64$Encoder;->flags:I
    return-void
.end method

.method public withoutPadding()Lorg/chromium/nuga/Base64$Encoder;
    .locals 3
    new-instance v0, Lorg/chromium/nuga/Base64$Encoder;
    iget v1, p0, Lorg/chromium/nuga/Base64$Encoder;->flags:I
    or-int/lit8 v1, v1, 0x1    # NO_PADDING
    invoke-direct {v0, v1}, Lorg/chromium/nuga/Base64$Encoder;-><init>(I)V
    return-object v0
.end method

.method public encodeToString([B)Ljava/lang/String;
    .locals 1
    iget v0, p0, Lorg/chromium/nuga/Base64$Encoder;->flags:I
    invoke-static {p1, v0}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public encode([B)[B
    .locals 1
    iget v0, p0, Lorg/chromium/nuga/Base64$Encoder;->flags:I
    invoke-static {p1, v0}, Landroid/util/Base64;->encode([BI)[B
    move-result-object v0
    return-object v0
.end method
