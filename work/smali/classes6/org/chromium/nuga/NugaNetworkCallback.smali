.class public Lorg/chromium/nuga/NugaNetworkCallback;
.super Landroid/net/ConnectivityManager$NetworkCallback;

.field final delegate:Landroid/net/ConnectivityManager$NetworkCallback;
.field final handler:Landroid/os/Handler;

.method public constructor <init>(Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V
    .locals 0
    invoke-direct {p0}, Landroid/net/ConnectivityManager$NetworkCallback;-><init>()V
    iput-object p1, p0, Lorg/chromium/nuga/NugaNetworkCallback;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    iput-object p2, p0, Lorg/chromium/nuga/NugaNetworkCallback;->handler:Landroid/os/Handler;
    return-void
.end method

.method public onAvailable(Landroid/net/Network;)V
    .locals 7
    new-instance v0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;
    iget-object v1, p0, Lorg/chromium/nuga/NugaNetworkCallback;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    const/4 v2, 0x0
    const/4 v4, 0x0
    const/4 v5, 0x0
    move-object v3, p1
    invoke-direct/range {v0 .. v5}, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;-><init>(Landroid/net/ConnectivityManager$NetworkCallback;ILandroid/net/Network;ILjava/lang/Object;)V
    iget-object v6, p0, Lorg/chromium/nuga/NugaNetworkCallback;->handler:Landroid/os/Handler;
    invoke-virtual {v6, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onLosing(Landroid/net/Network;I)V
    .locals 7
    new-instance v0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;
    iget-object v1, p0, Lorg/chromium/nuga/NugaNetworkCallback;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    const/4 v2, 0x1
    const/4 v5, 0x0
    move-object v3, p1
    move v4, p2
    invoke-direct/range {v0 .. v5}, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;-><init>(Landroid/net/ConnectivityManager$NetworkCallback;ILandroid/net/Network;ILjava/lang/Object;)V
    iget-object v6, p0, Lorg/chromium/nuga/NugaNetworkCallback;->handler:Landroid/os/Handler;
    invoke-virtual {v6, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onLost(Landroid/net/Network;)V
    .locals 7
    new-instance v0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;
    iget-object v1, p0, Lorg/chromium/nuga/NugaNetworkCallback;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    const/4 v2, 0x2
    const/4 v4, 0x0
    const/4 v5, 0x0
    move-object v3, p1
    invoke-direct/range {v0 .. v5}, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;-><init>(Landroid/net/ConnectivityManager$NetworkCallback;ILandroid/net/Network;ILjava/lang/Object;)V
    iget-object v6, p0, Lorg/chromium/nuga/NugaNetworkCallback;->handler:Landroid/os/Handler;
    invoke-virtual {v6, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onCapabilitiesChanged(Landroid/net/Network;Landroid/net/NetworkCapabilities;)V
    .locals 7
    new-instance v0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;
    iget-object v1, p0, Lorg/chromium/nuga/NugaNetworkCallback;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    const/4 v2, 0x3
    const/4 v4, 0x0
    move-object v3, p1
    move-object v5, p2
    invoke-direct/range {v0 .. v5}, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;-><init>(Landroid/net/ConnectivityManager$NetworkCallback;ILandroid/net/Network;ILjava/lang/Object;)V
    iget-object v6, p0, Lorg/chromium/nuga/NugaNetworkCallback;->handler:Landroid/os/Handler;
    invoke-virtual {v6, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public onLinkPropertiesChanged(Landroid/net/Network;Landroid/net/LinkProperties;)V
    .locals 7
    new-instance v0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;
    iget-object v1, p0, Lorg/chromium/nuga/NugaNetworkCallback;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    const/4 v2, 0x4
    const/4 v4, 0x0
    move-object v3, p1
    move-object v5, p2
    invoke-direct/range {v0 .. v5}, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;-><init>(Landroid/net/ConnectivityManager$NetworkCallback;ILandroid/net/Network;ILjava/lang/Object;)V
    iget-object v6, p0, Lorg/chromium/nuga/NugaNetworkCallback;->handler:Landroid/os/Handler;
    invoke-virtual {v6, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method
