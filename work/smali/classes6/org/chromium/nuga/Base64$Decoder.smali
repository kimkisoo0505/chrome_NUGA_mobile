.class public Lorg/chromium/nuga/Base64$Decoder;
.super Ljava/lang/Object;

.field private final flags:I

.method public constructor <init>(I)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput p1, p0, Lorg/chromium/nuga/Base64$Decoder;->flags:I
    return-void
.end method

.method public decode(Ljava/lang/String;)[B
    .locals 1
    iget v0, p0, Lorg/chromium/nuga/Base64$Decoder;->flags:I
    invoke-static {p1, v0}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B
    move-result-object v0
    return-object v0
.end method

.method public decode([B)[B
    .locals 1
    iget v0, p0, Lorg/chromium/nuga/Base64$Decoder;->flags:I
    invoke-static {p1, v0}, Landroid/util/Base64;->decode([BI)[B
    move-result-object v0
    return-object v0
.end method
