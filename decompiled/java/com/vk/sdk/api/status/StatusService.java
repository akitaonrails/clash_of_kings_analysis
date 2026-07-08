package com.vk.sdk.api.status;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.status.dto.StatusStatus;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StatusService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J$\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0007J$\u0010\t\u001a\b\u0012\u0004\u0012\u00020\n0\u00042\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0007¨\u0006\r"}, d2 = {"Lcom/vk/sdk/api/status/StatusService;", "", "()V", "statusGet", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/status/dto/StatusStatus;", "userId", "Lcom/vk/dto/common/id/UserId;", "groupId", "statusSet", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "text", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class StatusService {
    public static /* synthetic */ VKRequest statusGet$default(StatusService statusService, UserId userId, UserId userId2, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            userId2 = null;
        }
        return statusService.statusGet(userId, userId2);
    }

    public final VKRequest<StatusStatus> statusGet(UserId userId, UserId groupId) {
        NewApiRequest newApiRequest = new NewApiRequest("status.get", new ApiResponseParser() { // from class: com.vk.sdk.api.status.StatusService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StatusService.statusGet$lambda$0(jsonElement);
            }
        });
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final StatusStatus statusGet$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (StatusStatus) GsonHolder.INSTANCE.getGson().fromJson(it, StatusStatus.class);
    }

    public static /* synthetic */ VKRequest statusSet$default(StatusService statusService, String str, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            userId = null;
        }
        return statusService.statusSet(str, userId);
    }

    public final VKRequest<BaseOkResponse> statusSet(String text, UserId groupId) {
        NewApiRequest newApiRequest = new NewApiRequest("status.set", new ApiResponseParser() { // from class: com.vk.sdk.api.status.StatusService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StatusService.statusSet$lambda$4(jsonElement);
            }
        });
        if (text != null) {
            newApiRequest.addParam("text", text);
        }
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse statusSet$lambda$4(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
