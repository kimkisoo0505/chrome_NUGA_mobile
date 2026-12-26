.class final Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final delegate:Landroid/net/ConnectivityManager$NetworkCallback;
.field final op:I
.field final network:Landroid/net/Network;
.field final maxMs:I
.field final extra:Ljava/lang/Object;

.method constructor <init>(Landroid/net/ConnectivityManager$NetworkCallback;ILandroid/net/Network;ILjava/lang/Object;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    iput p2, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->op:I
    iput-object p3, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->network:Landroid/net/Network;
    iput p4, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->maxMs:I
    iput-object p5, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->extra:Ljava/lang/Object;
    return-void
.end method

.method public run()V
    .locals 4
    iget v0, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->op:I
    iget-object v1, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->delegate:Landroid/net/ConnectivityManager$NetworkCallback;
    iget-object v2, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->network:Landroid/net/Network;

    if-nez v0, :not_0
    invoke-virtual {v1, v2}, Landroid/net/ConnectivityManager$NetworkCallback;->onAvailable(Landroid/net/Network;)V
    return-void

    :not_0
    const/4 v3, 0x1
    if-ne v0, v3, :not_1
    iget v3, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->maxMs:I
    invoke-virtual {v1, v2, v3}, Landroid/net/ConnectivityManager$NetworkCallback;->onLosing(Landroid/net/Network;I)V
    return-void

    :not_1
    const/4 v3, 0x2
    if-ne v0, v3, :not_2
    invoke-virtual {v1, v2}, Landroid/net/ConnectivityManager$NetworkCallback;->onLost(Landroid/net/Network;)V
    return-void

    :not_2
    const/4 v3, 0x3
    if-ne v0, v3, :not_3
    iget-object v3, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->extra:Ljava/lang/Object;
    check-cast v3, Landroid/net/NetworkCapabilities;
    invoke-virtual {v1, v2, v3}, Landroid/net/ConnectivityManager$NetworkCallback;->onCapabilitiesChanged(Landroid/net/Network;Landroid/net/NetworkCapabilities;)V
    return-void

    :not_3
    iget-object v3, p0, Lorg/chromium/nuga/NugaNetworkCallback$Dispatch;->extra:Ljava/lang/Object;
    check-cast v3, Landroid/net/LinkProperties;
    invoke-virtual {v1, v2, v3}, Landroid/net/ConnectivityManager$NetworkCallback;->onLinkPropertiesChanged(Landroid/net/Network;Landroid/net/LinkProperties;)V
    return-void
.end method
