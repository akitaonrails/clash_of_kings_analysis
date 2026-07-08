package com.vk.sdk.api.base.dto;

import com.facebook.internal.NativeProtocol;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseError.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0012\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BG\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0006\u0012\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\rJ\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\rJ\u000b\u0010\u0017\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010\u0018\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u0011\u0010\u0019\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\tHÆ\u0003JP\u0010\u001a\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00062\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\tHÆ\u0001¢\u0006\u0002\u0010\u001bJ\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\u0003HÖ\u0001J\t\u0010 \u001a\u00020\u0006HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\f\u0010\rR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\u0011\u0010\rR\u0018\u0010\u0007\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0010R\u001e\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014¨\u0006!"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseError;", "", "errorCode", "", "errorSubcode", "errorMsg", "", "errorText", "requestParams", "", "Lcom/vk/sdk/api/base/dto/BaseRequestParam;", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)V", "getErrorCode", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getErrorMsg", "()Ljava/lang/String;", "getErrorSubcode", "getErrorText", "getRequestParams", "()Ljava/util/List;", "component1", "component2", "component3", "component4", "component5", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Lcom/vk/sdk/api/base/dto/BaseError;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseError {

    @SerializedName("error_code")
    private final Integer errorCode;

    @SerializedName("error_msg")
    private final String errorMsg;

    @SerializedName(NativeProtocol.BRIDGE_ARG_ERROR_SUBCODE)
    private final Integer errorSubcode;

    @SerializedName("error_text")
    private final String errorText;

    @SerializedName("request_params")
    private final List<BaseRequestParam> requestParams;

    public BaseError() {
        this(null, null, null, null, null, 31, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ BaseError copy$default(BaseError baseError, Integer num, Integer num2, String str, String str2, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            num = baseError.errorCode;
        }
        if ((i & 2) != 0) {
            num2 = baseError.errorSubcode;
        }
        Integer num3 = num2;
        if ((i & 4) != 0) {
            str = baseError.errorMsg;
        }
        String str3 = str;
        if ((i & 8) != 0) {
            str2 = baseError.errorText;
        }
        String str4 = str2;
        if ((i & 16) != 0) {
            list = baseError.requestParams;
        }
        return baseError.copy(num, num3, str3, str4, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getErrorCode() {
        return this.errorCode;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getErrorSubcode() {
        return this.errorSubcode;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getErrorMsg() {
        return this.errorMsg;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getErrorText() {
        return this.errorText;
    }

    public final List<BaseRequestParam> component5() {
        return this.requestParams;
    }

    public final BaseError copy(Integer errorCode, Integer errorSubcode, String errorMsg, String errorText, List<BaseRequestParam> requestParams) {
        return new BaseError(errorCode, errorSubcode, errorMsg, errorText, requestParams);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseError)) {
            return false;
        }
        BaseError baseError = (BaseError) other;
        return Intrinsics.areEqual(this.errorCode, baseError.errorCode) && Intrinsics.areEqual(this.errorSubcode, baseError.errorSubcode) && Intrinsics.areEqual(this.errorMsg, baseError.errorMsg) && Intrinsics.areEqual(this.errorText, baseError.errorText) && Intrinsics.areEqual(this.requestParams, baseError.requestParams);
    }

    public int hashCode() {
        Integer num = this.errorCode;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.errorSubcode;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        String str = this.errorMsg;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.errorText;
        int iHashCode4 = (iHashCode3 + (str2 == null ? 0 : str2.hashCode())) * 31;
        List<BaseRequestParam> list = this.requestParams;
        return iHashCode4 + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "BaseError(errorCode=" + this.errorCode + ", errorSubcode=" + this.errorSubcode + ", errorMsg=" + this.errorMsg + ", errorText=" + this.errorText + ", requestParams=" + this.requestParams + ')';
    }

    public BaseError(Integer num, Integer num2, String str, String str2, List<BaseRequestParam> list) {
        this.errorCode = num;
        this.errorSubcode = num2;
        this.errorMsg = str;
        this.errorText = str2;
        this.requestParams = list;
    }

    public /* synthetic */ BaseError(Integer num, Integer num2, String str, String str2, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : str2, (i & 16) != 0 ? null : list);
    }

    public final Integer getErrorCode() {
        return this.errorCode;
    }

    public final Integer getErrorSubcode() {
        return this.errorSubcode;
    }

    public final String getErrorMsg() {
        return this.errorMsg;
    }

    public final String getErrorText() {
        return this.errorText;
    }

    public final List<BaseRequestParam> getRequestParams() {
        return this.requestParams;
    }
}
