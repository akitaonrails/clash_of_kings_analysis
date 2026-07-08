package com.appcoins.sdk.billing.mappers;

import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PurchasesResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@kotlin.Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\b\u0013\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B?\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\b\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\n¢\u0006\u0002\u0010\u000bJ\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0017\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0018\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\u0019\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\t\u0010\u001a\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001b\u001a\u00020\nHÆ\u0003JQ\u0010\u001c\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00032\b\b\u0002\u0010\u0006\u001a\u00020\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\nHÆ\u0001J\u0013\u0010\u001d\u001a\u00020\u001e2\b\u0010\u001f\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010 \u001a\u00020!HÖ\u0001J\t\u0010\"\u001a\u00020\u0003HÖ\u0001R\u0011\u0010\b\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0011\u0010\u0006\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\rR\u0013\u0010\u0007\u001a\u0004\u0018\u00010\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\rR\u0011\u0010\u0004\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\rR\u0011\u0010\u0005\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\rR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\rR\u0011\u0010\t\u001a\u00020\n¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014¨\u0006#"}, d2 = {"Lcom/appcoins/sdk/billing/mappers/Purchase;", "", "uid", "", "sku", "state", "orderUid", "payload", "created", "verification", "Lcom/appcoins/sdk/billing/mappers/Verification;", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/appcoins/sdk/billing/mappers/Verification;)V", "getCreated", "()Ljava/lang/String;", "getOrderUid", "getPayload", "getSku", "getState", "getUid", "getVerification", "()Lcom/appcoins/sdk/billing/mappers/Verification;", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "equals", "", "other", "hashCode", "", "toString", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final /* data */ class Purchase {
    private final String created;
    private final String orderUid;
    private final String payload;
    private final String sku;
    private final String state;
    private final String uid;
    private final Verification verification;

    public static /* synthetic */ Purchase copy$default(Purchase purchase, String str, String str2, String str3, String str4, String str5, String str6, Verification verification, int i, Object obj) {
        if ((i & 1) != 0) {
            str = purchase.uid;
        }
        if ((i & 2) != 0) {
            str2 = purchase.sku;
        }
        String str7 = str2;
        if ((i & 4) != 0) {
            str3 = purchase.state;
        }
        String str8 = str3;
        if ((i & 8) != 0) {
            str4 = purchase.orderUid;
        }
        String str9 = str4;
        if ((i & 16) != 0) {
            str5 = purchase.payload;
        }
        String str10 = str5;
        if ((i & 32) != 0) {
            str6 = purchase.created;
        }
        String str11 = str6;
        if ((i & 64) != 0) {
            verification = purchase.verification;
        }
        return purchase.copy(str, str7, str8, str9, str10, str11, verification);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getUid() {
        return this.uid;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getSku() {
        return this.sku;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getState() {
        return this.state;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getOrderUid() {
        return this.orderUid;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getPayload() {
        return this.payload;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getCreated() {
        return this.created;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Verification getVerification() {
        return this.verification;
    }

    public final Purchase copy(String uid, String sku, String state, String orderUid, String payload, String created, Verification verification) {
        Intrinsics.checkNotNullParameter(uid, "uid");
        Intrinsics.checkNotNullParameter(sku, "sku");
        Intrinsics.checkNotNullParameter(state, "state");
        Intrinsics.checkNotNullParameter(orderUid, "orderUid");
        Intrinsics.checkNotNullParameter(created, "created");
        Intrinsics.checkNotNullParameter(verification, "verification");
        return new Purchase(uid, sku, state, orderUid, payload, created, verification);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof Purchase)) {
            return false;
        }
        Purchase purchase = (Purchase) other;
        return Intrinsics.areEqual(this.uid, purchase.uid) && Intrinsics.areEqual(this.sku, purchase.sku) && Intrinsics.areEqual(this.state, purchase.state) && Intrinsics.areEqual(this.orderUid, purchase.orderUid) && Intrinsics.areEqual(this.payload, purchase.payload) && Intrinsics.areEqual(this.created, purchase.created) && Intrinsics.areEqual(this.verification, purchase.verification);
    }

    public int hashCode() {
        int iHashCode = ((((((this.uid.hashCode() * 31) + this.sku.hashCode()) * 31) + this.state.hashCode()) * 31) + this.orderUid.hashCode()) * 31;
        String str = this.payload;
        return ((((iHashCode + (str == null ? 0 : str.hashCode())) * 31) + this.created.hashCode()) * 31) + this.verification.hashCode();
    }

    public String toString() {
        return "Purchase(uid=" + this.uid + ", sku=" + this.sku + ", state=" + this.state + ", orderUid=" + this.orderUid + ", payload=" + ((Object) this.payload) + ", created=" + this.created + ", verification=" + this.verification + ')';
    }

    public Purchase(String uid, String sku, String state, String orderUid, String str, String created, Verification verification) {
        Intrinsics.checkNotNullParameter(uid, "uid");
        Intrinsics.checkNotNullParameter(sku, "sku");
        Intrinsics.checkNotNullParameter(state, "state");
        Intrinsics.checkNotNullParameter(orderUid, "orderUid");
        Intrinsics.checkNotNullParameter(created, "created");
        Intrinsics.checkNotNullParameter(verification, "verification");
        this.uid = uid;
        this.sku = sku;
        this.state = state;
        this.orderUid = orderUid;
        this.payload = str;
        this.created = created;
        this.verification = verification;
    }

    public final String getUid() {
        return this.uid;
    }

    public final String getSku() {
        return this.sku;
    }

    public final String getState() {
        return this.state;
    }

    public final String getOrderUid() {
        return this.orderUid;
    }

    public final String getPayload() {
        return this.payload;
    }

    public final String getCreated() {
        return this.created;
    }

    public final Verification getVerification() {
        return this.verification;
    }
}
