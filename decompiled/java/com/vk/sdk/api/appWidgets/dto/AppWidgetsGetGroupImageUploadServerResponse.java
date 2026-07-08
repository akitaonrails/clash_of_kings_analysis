package com.vk.sdk.api.appWidgets.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AppWidgetsGetGroupImageUploadServerResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u0011\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0004J\u000b\u0010\u0007\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0015\u0010\b\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\t\u001a\u00020\n2\b\u0010\u000b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\f\u001a\u00020\rHÖ\u0001J\t\u0010\u000e\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006¨\u0006\u000f"}, d2 = {"Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetGroupImageUploadServerResponse;", "", "uploadUrl", "", "(Ljava/lang/String;)V", "getUploadUrl", "()Ljava/lang/String;", "component1", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AppWidgetsGetGroupImageUploadServerResponse {

    @SerializedName("upload_url")
    private final String uploadUrl;

    /* JADX WARN: Multi-variable type inference failed */
    public AppWidgetsGetGroupImageUploadServerResponse() {
        this(null, 1, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ AppWidgetsGetGroupImageUploadServerResponse copy$default(AppWidgetsGetGroupImageUploadServerResponse appWidgetsGetGroupImageUploadServerResponse, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            str = appWidgetsGetGroupImageUploadServerResponse.uploadUrl;
        }
        return appWidgetsGetGroupImageUploadServerResponse.copy(str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getUploadUrl() {
        return this.uploadUrl;
    }

    public final AppWidgetsGetGroupImageUploadServerResponse copy(String uploadUrl) {
        return new AppWidgetsGetGroupImageUploadServerResponse(uploadUrl);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        return (other instanceof AppWidgetsGetGroupImageUploadServerResponse) && Intrinsics.areEqual(this.uploadUrl, ((AppWidgetsGetGroupImageUploadServerResponse) other).uploadUrl);
    }

    public int hashCode() {
        String str = this.uploadUrl;
        if (str == null) {
            return 0;
        }
        return str.hashCode();
    }

    public String toString() {
        return "AppWidgetsGetGroupImageUploadServerResponse(uploadUrl=" + this.uploadUrl + ')';
    }

    public AppWidgetsGetGroupImageUploadServerResponse(String str) {
        this.uploadUrl = str;
    }

    public /* synthetic */ AppWidgetsGetGroupImageUploadServerResponse(String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str);
    }

    public final String getUploadUrl() {
        return this.uploadUrl;
    }
}
