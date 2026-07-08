package com.appcoins.sdk.billing.mappers;

/* JADX INFO: compiled from: AppVersionResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@kotlin.Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003¢\u0006\u0002\u0010\u0005J\t\u0010\t\u001a\u00020\u0003HÆ\u0003J\t\u0010\n\u001a\u00020\u0003HÆ\u0003J\u001d\u0010\u000b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\f\u001a\u00020\r2\b\u0010\u000e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u000f\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0010\u001a\u00020\u0011HÖ\u0001R\u0011\u0010\u0004\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0006\u0010\u0007R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\u0007¨\u0006\u0012"}, d2 = {"Lcom/appcoins/sdk/billing/mappers/Version;", "", "versionCode", "", "minSdk", "(II)V", "getMinSdk", "()I", "getVersionCode", "component1", "component2", "copy", "equals", "", "other", "hashCode", "toString", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final /* data */ class Version {
    private final int minSdk;
    private final int versionCode;

    public static /* synthetic */ Version copy$default(Version version, int i, int i2, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            i = version.versionCode;
        }
        if ((i3 & 2) != 0) {
            i2 = version.minSdk;
        }
        return version.copy(i, i2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getVersionCode() {
        return this.versionCode;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getMinSdk() {
        return this.minSdk;
    }

    public final Version copy(int versionCode, int minSdk) {
        return new Version(versionCode, minSdk);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof Version)) {
            return false;
        }
        Version version = (Version) other;
        return this.versionCode == version.versionCode && this.minSdk == version.minSdk;
    }

    public int hashCode() {
        return (this.versionCode * 31) + this.minSdk;
    }

    public String toString() {
        return "Version(versionCode=" + this.versionCode + ", minSdk=" + this.minSdk + ')';
    }

    public Version(int i, int i2) {
        this.versionCode = i;
        this.minSdk = i2;
    }

    public final int getVersionCode() {
        return this.versionCode;
    }

    public final int getMinSdk() {
        return this.minSdk;
    }
}
