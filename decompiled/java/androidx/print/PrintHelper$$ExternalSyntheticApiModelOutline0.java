package androidx.print;

import android.app.Notification;
import android.media.AudioFocusRequest;
import android.media.MediaRoute2Info;
import android.media.RouteDiscoveryPreference;
import android.media.RoutingSessionInfo;
import android.media.session.MediaSessionManager;
import java.util.List;

/* JADX INFO: compiled from: D8$$SyntheticClass */
/* JADX INFO: loaded from: classes.dex */
public final /* synthetic */ class PrintHelper$$ExternalSyntheticApiModelOutline0 {
    public static /* synthetic */ Notification.DecoratedMediaCustomViewStyle m() {
        return new Notification.DecoratedMediaCustomViewStyle();
    }

    public static /* synthetic */ AudioFocusRequest.Builder m(int i) {
        return new AudioFocusRequest.Builder(i);
    }

    public static /* bridge */ /* synthetic */ AudioFocusRequest m(Object obj) {
        return (AudioFocusRequest) obj;
    }

    public static /* synthetic */ MediaRoute2Info.Builder m(String str, CharSequence charSequence) {
        return new MediaRoute2Info.Builder(str, charSequence);
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ MediaRoute2Info m175m(Object obj) {
        return (MediaRoute2Info) obj;
    }

    public static /* synthetic */ RouteDiscoveryPreference.Builder m(List list, boolean z) {
        return new RouteDiscoveryPreference.Builder(list, z);
    }

    public static /* synthetic */ RoutingSessionInfo.Builder m(RoutingSessionInfo routingSessionInfo) {
        return new RoutingSessionInfo.Builder(routingSessionInfo);
    }

    public static /* synthetic */ RoutingSessionInfo.Builder m(String str, String str2) {
        return new RoutingSessionInfo.Builder(str, str2);
    }

    public static /* synthetic */ MediaSessionManager.RemoteUserInfo m(String str, int i, int i2) {
        return new MediaSessionManager.RemoteUserInfo(str, i, i2);
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* synthetic */ void m191m() {
    }

    public static /* synthetic */ void m$1() {
    }

    public static /* synthetic */ void m$2() {
    }
}
