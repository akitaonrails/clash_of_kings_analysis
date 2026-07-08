package com.vk.sdk.api.auth.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AuthRestoreResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0003\b\u0086\b\u0018\u00002\u00020\u0001:\u0001\u0014B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u000b\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J!\u0010\r\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0005HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/auth/dto/AuthRestoreResponse;", "", "success", "Lcom/vk/sdk/api/auth/dto/AuthRestoreResponse$Success;", "sid", "", "(Lcom/vk/sdk/api/auth/dto/AuthRestoreResponse$Success;Ljava/lang/String;)V", "getSid", "()Ljava/lang/String;", "getSuccess", "()Lcom/vk/sdk/api/auth/dto/AuthRestoreResponse$Success;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "Success", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AuthRestoreResponse {

    @SerializedName("sid")
    private final String sid;

    @SerializedName("success")
    private final Success success;

    /* JADX WARN: Multi-variable type inference failed */
    public AuthRestoreResponse() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ AuthRestoreResponse copy$default(AuthRestoreResponse authRestoreResponse, Success success, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            success = authRestoreResponse.success;
        }
        if ((i & 2) != 0) {
            str = authRestoreResponse.sid;
        }
        return authRestoreResponse.copy(success, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Success getSuccess() {
        return this.success;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getSid() {
        return this.sid;
    }

    public final AuthRestoreResponse copy(Success success, String sid) {
        return new AuthRestoreResponse(success, sid);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AuthRestoreResponse)) {
            return false;
        }
        AuthRestoreResponse authRestoreResponse = (AuthRestoreResponse) other;
        return this.success == authRestoreResponse.success && Intrinsics.areEqual(this.sid, authRestoreResponse.sid);
    }

    public int hashCode() {
        Success success = this.success;
        int iHashCode = (success == null ? 0 : success.hashCode()) * 31;
        String str = this.sid;
        return iHashCode + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "AuthRestoreResponse(success=" + this.success + ", sid=" + this.sid + ')';
    }

    public AuthRestoreResponse(Success success, String str) {
        this.success = success;
        this.sid = str;
    }

    public /* synthetic */ AuthRestoreResponse(Success success, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : success, (i & 2) != 0 ? null : str);
    }

    public final Success getSuccess() {
        return this.success;
    }

    public final String getSid() {
        return this.sid;
    }

    /* JADX INFO: compiled from: AuthRestoreResponse.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\b\n\u0002\b\u0005\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007¨\u0006\b"}, d2 = {"Lcom/vk/sdk/api/auth/dto/AuthRestoreResponse$Success;", "", "value", "", "(Ljava/lang/String;II)V", "getValue", "()I", "OK", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Success {
        OK(1);

        private final int value;

        Success(int i) {
            this.value = i;
        }

        public final int getValue() {
            return this.value;
        }
    }
}
