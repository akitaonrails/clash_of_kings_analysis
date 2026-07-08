package com.naver.glink.android.sdk.api;

import com.elex.ecg.chatui.helper.MessageSpanList;
import com.naver.glink.android.sdk.model.BaseModel;
import org.apache.http.HttpStatus;

/* JADX INFO: loaded from: classes5.dex */
public class GlinkError extends BaseModel {
    public final int errorCode;
    public final String errorMessage;
    public final String moreInfo;
    public final Status status;

    GlinkError(int i, int i2, String str, String str2) {
        this.status = Status.by(i);
        this.errorCode = i2;
        this.errorMessage = str;
        this.moreInfo = str2;
    }

    public boolean isNeedJoinError() {
        return this.status == Status.FORBIDDEN && this.errorCode == 9003;
    }

    public boolean isPendingJoinError() {
        return this.status == Status.UNAUTHORIZED && this.errorCode == 4016;
    }

    public boolean isAgreeTermsError() {
        return this.status == Status.UNAUTHORIZED && this.errorCode == 9005;
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.api.GlinkError$1, reason: invalid class name */
    static /* synthetic */ class AnonymousClass1 {
        static final /* synthetic */ int[] $SwitchMap$com$naver$glink$android$sdk$api$GlinkError$Status;

        static {
            int[] iArr = new int[Status.values().length];
            $SwitchMap$com$naver$glink$android$sdk$api$GlinkError$Status = iArr;
            try {
                iArr[Status.OPEN_API_ERROR.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$naver$glink$android$sdk$api$GlinkError$Status[Status.UNAUTHORIZED.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
        }
    }

    public boolean isAuthenticationError() {
        String str;
        int i = AnonymousClass1.$SwitchMap$com$naver$glink$android$sdk$api$GlinkError$Status[this.status.ordinal()];
        return i != 1 ? i == 2 && this.errorCode == 9001 : this.errorCode == 24 || ((str = this.errorMessage) != null && str.contains("Authentication"));
    }

    public boolean isLoginError() {
        return this.status == Status.UNAUTHORIZED && this.errorCode == 9001;
    }

    public boolean isGeneralError() {
        return this.status == Status.INTERNAL_SERVER_ERROR && this.errorCode == 1001;
    }

    public enum Status {
        OPEN_API_ERROR(-1),
        OK(200),
        BAD_REQUEST(400),
        UNAUTHORIZED(HttpStatus.SC_UNAUTHORIZED),
        FORBIDDEN(403),
        NOT_FOUND(404),
        CONFLICT(409),
        INTERNAL_SERVER_ERROR(500),
        SERVICE(HttpStatus.SC_SERVICE_UNAVAILABLE),
        APPLICATION(MessageSpanList.ALLIANCE_ALL_COLOR_INDEX);

        final int code;

        Status(int i) {
            this.code = i;
        }

        static Status by(int i) {
            for (Status status : values()) {
                if (status.code == i) {
                    return status;
                }
            }
            return null;
        }
    }
}
