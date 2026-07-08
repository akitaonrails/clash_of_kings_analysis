package com.vk.api.sdk.utils;

import android.graphics.Point;
import android.os.Build;
import java.util.Arrays;
import java.util.Locale;
import kotlin.Lazy;
import kotlin.LazyKt;
import kotlin.Metadata;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.StringCompanionObject;

/* JADX INFO: compiled from: DefaultUserAgent.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B%\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0007¢\u0006\u0002\u0010\bJ\t\u0010\u0013\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0014\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0007HÆ\u0003J1\u0010\u0017\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u0007HÆ\u0001J\u0013\u0010\u0018\u001a\u00020\u00192\b\u0010\u001a\u001a\u0004\u0018\u00010\u001bHÖ\u0003J\b\u0010\u001c\u001a\u00020\u0003H\u0016J\t\u0010\u001d\u001a\u00020\u001eHÖ\u0001J\t\u0010\u001f\u001a\u00020\u0003HÖ\u0001R\u0011\u0010\u0005\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u0011\u0010\u0004\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\nR\u0011\u0010\u0006\u001a\u00020\u0007¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\nR\u001b\u0010\u000f\u001a\u00020\u00038BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b\u0011\u0010\u0012\u001a\u0004\b\u0010\u0010\n¨\u0006 "}, d2 = {"Lcom/vk/api/sdk/utils/DefaultUserAgent;", "Lcom/vk/api/sdk/utils/UserAgentProvider;", "prefix", "", "appVersion", "appBuild", "displaySize", "Landroid/graphics/Point;", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/graphics/Point;)V", "getAppBuild", "()Ljava/lang/String;", "getAppVersion", "getDisplaySize", "()Landroid/graphics/Point;", "getPrefix", "stringify", "getStringify", "stringify$delegate", "Lkotlin/Lazy;", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "", "getUserAgent", "hashCode", "", "toString", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DefaultUserAgent implements UserAgentProvider {
    private final String appBuild;
    private final String appVersion;
    private final Point displaySize;
    private final String prefix;

    /* JADX INFO: renamed from: stringify$delegate, reason: from kotlin metadata */
    private final Lazy stringify;

    public static /* synthetic */ DefaultUserAgent copy$default(DefaultUserAgent defaultUserAgent, String str, String str2, String str3, Point point, int i, Object obj) {
        if ((i & 1) != 0) {
            str = defaultUserAgent.prefix;
        }
        if ((i & 2) != 0) {
            str2 = defaultUserAgent.appVersion;
        }
        if ((i & 4) != 0) {
            str3 = defaultUserAgent.appBuild;
        }
        if ((i & 8) != 0) {
            point = defaultUserAgent.displaySize;
        }
        return defaultUserAgent.copy(str, str2, str3, point);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getPrefix() {
        return this.prefix;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getAppVersion() {
        return this.appVersion;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getAppBuild() {
        return this.appBuild;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Point getDisplaySize() {
        return this.displaySize;
    }

    public final DefaultUserAgent copy(String prefix, String appVersion, String appBuild, Point displaySize) {
        Intrinsics.checkNotNullParameter(prefix, "prefix");
        Intrinsics.checkNotNullParameter(appVersion, "appVersion");
        Intrinsics.checkNotNullParameter(appBuild, "appBuild");
        Intrinsics.checkNotNullParameter(displaySize, "displaySize");
        return new DefaultUserAgent(prefix, appVersion, appBuild, displaySize);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DefaultUserAgent)) {
            return false;
        }
        DefaultUserAgent defaultUserAgent = (DefaultUserAgent) other;
        return Intrinsics.areEqual(this.prefix, defaultUserAgent.prefix) && Intrinsics.areEqual(this.appVersion, defaultUserAgent.appVersion) && Intrinsics.areEqual(this.appBuild, defaultUserAgent.appBuild) && Intrinsics.areEqual(this.displaySize, defaultUserAgent.displaySize);
    }

    public int hashCode() {
        return (((((this.prefix.hashCode() * 31) + this.appVersion.hashCode()) * 31) + this.appBuild.hashCode()) * 31) + this.displaySize.hashCode();
    }

    public String toString() {
        return "DefaultUserAgent(prefix=" + this.prefix + ", appVersion=" + this.appVersion + ", appBuild=" + this.appBuild + ", displaySize=" + this.displaySize + ')';
    }

    public DefaultUserAgent(String prefix, String appVersion, String appBuild, Point displaySize) {
        Intrinsics.checkNotNullParameter(prefix, "prefix");
        Intrinsics.checkNotNullParameter(appVersion, "appVersion");
        Intrinsics.checkNotNullParameter(appBuild, "appBuild");
        Intrinsics.checkNotNullParameter(displaySize, "displaySize");
        this.prefix = prefix;
        this.appVersion = appVersion;
        this.appBuild = appBuild;
        this.displaySize = displaySize;
        this.stringify = LazyKt.lazy(new Function0<String>() { // from class: com.vk.api.sdk.utils.DefaultUserAgent$stringify$2
            {
                super(0);
            }

            @Override // kotlin.jvm.functions.Function0
            public final String invoke() {
                StringCompanionObject stringCompanionObject = StringCompanionObject.INSTANCE;
                String str = String.format(Locale.US, "%s/%s-%s (Android %s; SDK %d; %s; %s %s; %s; %dx%d)", Arrays.copyOf(new Object[]{this.this$0.getPrefix(), this.this$0.getAppVersion(), this.this$0.getAppBuild(), Build.VERSION.RELEASE, Integer.valueOf(Build.VERSION.SDK_INT), Build.CPU_ABI, Build.MANUFACTURER, Build.MODEL, System.getProperty("user.language"), Integer.valueOf(Math.max(this.this$0.getDisplaySize().x, this.this$0.getDisplaySize().y)), Integer.valueOf(Math.min(this.this$0.getDisplaySize().x, this.this$0.getDisplaySize().y))}, 11));
                Intrinsics.checkNotNullExpressionValue(str, "format(locale, format, *args)");
                return VKUtils.toHumanReadableAscii(str);
            }
        });
    }

    public final String getPrefix() {
        return this.prefix;
    }

    public final String getAppVersion() {
        return this.appVersion;
    }

    public final String getAppBuild() {
        return this.appBuild;
    }

    public final Point getDisplaySize() {
        return this.displaySize;
    }

    private final String getStringify() {
        return (String) this.stringify.getValue();
    }

    @Override // com.vk.api.sdk.utils.UserAgentProvider
    public String getUserAgent() {
        return getStringify();
    }
}
