.class public Lorg/chromium/nuga/Base64;
.super Ljava/lang/Object;

.method public static getEncoder()Lorg/chromium/nuga/Base64$Encoder;
    .locals 2
    new-instance v0, Lorg/chromium/nuga/Base64$Encoder;
    const/4 v1, 0x2    # NO_WRAP
    invoke-direct {v0, v1}, Lorg/chromium/nuga/Base64$Encoder;-><init>(I)V
    return-object v0
.end method

.method public static getUrlEncoder()Lorg/chromium/nuga/Base64$Encoder;
    .locals 2
    new-instance v0, Lorg/chromium/nuga/Base64$Encoder;
    const/16 v1, 0xa    # NO_WRAP | URL_SAFE
    invoke-direct {v0, v1}, Lorg/chromium/nuga/Base64$Encoder;-><init>(I)V
    return-object v0
.end method

.method public static getDecoder()Lorg/chromium/nuga/Base64$Decoder;
    .locals 2
    new-instance v0, Lorg/chromium/nuga/Base64$Decoder;
    const/4 v1, 0x0
    invoke-direct {v0, v1}, Lorg/chromium/nuga/Base64$Decoder;-><init>(I)V
    return-object v0
.end method

.method public static getUrlDecoder()Lorg/chromium/nuga/Base64$Decoder;
    .locals 2
    new-instance v0, Lorg/chromium/nuga/Base64$Decoder;
    const/16 v1, 0x8    # URL_SAFE
    invoke-direct {v0, v1}, Lorg/chromium/nuga/Base64$Decoder;-><init>(I)V
    return-object v0
.end method
