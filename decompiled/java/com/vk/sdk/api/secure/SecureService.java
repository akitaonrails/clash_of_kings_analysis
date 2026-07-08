package com.vk.sdk.api.secure;

import com.amazon.identity.auth.map.device.token.Token;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.firebase.database.core.ServerValues;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.tencent.mm.opensdk.constants.ConstantsAPI;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.secure.dto.SecureGiveEventStickerItem;
import com.vk.sdk.api.secure.dto.SecureLevel;
import com.vk.sdk.api.secure.dto.SecureSmsNotification;
import com.vk.sdk.api.secure.dto.SecureTokenChecked;
import com.vk.sdk.api.secure.dto.SecureTransaction;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: SecureService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000^\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\b\n\u0002\u0010\u000b\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J-\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\u000bJ$\u0010\f\u001a\b\u0012\u0004\u0012\u00020\r0\u00042\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u000fJ\f\u0010\u0011\u001a\b\u0012\u0004\u0012\u00020\t0\u0004JG\u0010\u0012\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00140\u00130\u00042\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\u0018J_\u0010\u0019\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u001a0\u00130\u00042\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\u001eJ \u0010\u001f\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020 0\u00130\u00042\f\u0010!\u001a\b\u0012\u0004\u0012\u00020\t0\u0013J(\u0010\"\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020#0\u00130\u00042\f\u0010!\u001a\b\u0012\u0004\u0012\u00020\t0\u00132\u0006\u0010$\u001a\u00020\tJ8\u0010%\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\t0\u00130\u00042\u0006\u0010&\u001a\u00020\u000f2\u0010\b\u0002\u0010!\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\u00132\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007J\u001c\u0010'\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010&\u001a\u00020\u000fJG\u0010(\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0010\b\u0002\u0010)\u001a\n\u0012\u0004\u0012\u00020\u000f\u0018\u00010\u00132\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010+\u001a\u0004\u0018\u00010,¢\u0006\u0002\u0010-¨\u0006."}, d2 = {"Lcom/vk/sdk/api/secure/SecureService;", "", "()V", "secureAddAppEvent", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "userId", "Lcom/vk/dto/common/id/UserId;", "activityId", "", "value", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "secureCheckToken", "Lcom/vk/sdk/api/secure/dto/SecureTokenChecked;", Token.KEY_TOKEN, "", "ip", "secureGetAppBalance", "secureGetSMSHistory", "", "Lcom/vk/sdk/api/secure/dto/SecureSmsNotification;", "dateFrom", "dateTo", "limit", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "secureGetTransactionsHistory", "Lcom/vk/sdk/api/secure/dto/SecureTransaction;", "type", "uidFrom", "uidTo", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "secureGetUserLevel", "Lcom/vk/sdk/api/secure/dto/SecureLevel;", "userIds", "secureGiveEventSticker", "Lcom/vk/sdk/api/secure/dto/SecureGiveEventStickerItem;", "achievementId", "secureSendNotification", "message", "secureSendSMSNotification", "secureSetCounter", "counters", "counter", ServerValues.NAME_OP_INCREMENT, "", "(Ljava/util/List;Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class SecureService {
    public static /* synthetic */ VKRequest secureAddAppEvent$default(SecureService secureService, UserId userId, int i, Integer num, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            num = null;
        }
        return secureService.secureAddAppEvent(userId, i, num);
    }

    public final VKRequest<BaseOkResponse> secureAddAppEvent(UserId userId, int activityId, Integer value) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("secure.addAppEvent", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureAddAppEvent$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        newApiRequest.addParam(ConstantsAPI.WXWebPage.KEY_ACTIVITY_ID, activityId);
        if (value != null) {
            newApiRequest.addParam("value", value.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse secureAddAppEvent$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest secureCheckToken$default(SecureService secureService, String str, String str2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            str2 = null;
        }
        return secureService.secureCheckToken(str, str2);
    }

    public final VKRequest<SecureTokenChecked> secureCheckToken(String token, String ip) {
        NewApiRequest newApiRequest = new NewApiRequest("secure.checkToken", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureCheckToken$lambda$3(jsonElement);
            }
        });
        if (token != null) {
            newApiRequest.addParam(Token.KEY_TOKEN, token);
        }
        if (ip != null) {
            newApiRequest.addParam("ip", ip);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final SecureTokenChecked secureCheckToken$lambda$3(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (SecureTokenChecked) GsonHolder.INSTANCE.getGson().fromJson(it, SecureTokenChecked.class);
    }

    public final VKRequest<Integer> secureGetAppBalance() {
        return new NewApiRequest("secure.getAppBalance", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return Integer.valueOf(SecureService.secureGetAppBalance$lambda$7(jsonElement));
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final int secureGetAppBalance$lambda$7(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) Integer.TYPE);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson(it, Int::class.java)");
        return ((Number) objFromJson).intValue();
    }

    public static /* synthetic */ VKRequest secureGetSMSHistory$default(SecureService secureService, UserId userId, Integer num, Integer num2, Integer num3, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            num2 = null;
        }
        if ((i & 8) != 0) {
            num3 = null;
        }
        return secureService.secureGetSMSHistory(userId, num, num2, num3);
    }

    public final VKRequest<List<SecureSmsNotification>> secureGetSMSHistory(UserId userId, Integer dateFrom, Integer dateTo, Integer limit) {
        NewApiRequest newApiRequest = new NewApiRequest("secure.getSMSHistory", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureGetSMSHistory$lambda$8(jsonElement);
            }
        });
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        if (dateFrom != null) {
            newApiRequest.addParam("date_from", dateFrom.intValue());
        }
        if (dateTo != null) {
            newApiRequest.addParam("date_to", dateTo.intValue());
        }
        if (limit != null) {
            newApiRequest.addParam("limit", limit.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List secureGetSMSHistory$lambda$8(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends SecureSmsNotification>>() { // from class: com.vk.sdk.api.secure.SecureService$secureGetSMSHistory$1$typeToken$1
        }.getType());
    }

    public static /* synthetic */ VKRequest secureGetTransactionsHistory$default(SecureService secureService, Integer num, Integer num2, Integer num3, Integer num4, Integer num5, Integer num6, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        if ((i & 4) != 0) {
            num3 = null;
        }
        if ((i & 8) != 0) {
            num4 = null;
        }
        if ((i & 16) != 0) {
            num5 = null;
        }
        if ((i & 32) != 0) {
            num6 = null;
        }
        return secureService.secureGetTransactionsHistory(num, num2, num3, num4, num5, num6);
    }

    public final VKRequest<List<SecureTransaction>> secureGetTransactionsHistory(Integer type, Integer uidFrom, Integer uidTo, Integer dateFrom, Integer dateTo, Integer limit) {
        NewApiRequest newApiRequest = new NewApiRequest("secure.getTransactionsHistory", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureGetTransactionsHistory$lambda$14(jsonElement);
            }
        });
        if (type != null) {
            newApiRequest.addParam("type", type.intValue());
        }
        if (uidFrom != null) {
            newApiRequest.addParam("uid_from", uidFrom.intValue());
        }
        if (uidTo != null) {
            newApiRequest.addParam("uid_to", uidTo.intValue());
        }
        if (dateFrom != null) {
            newApiRequest.addParam("date_from", dateFrom.intValue());
        }
        if (dateTo != null) {
            newApiRequest.addParam("date_to", dateTo.intValue());
        }
        if (limit != null) {
            newApiRequest.addParam("limit", limit.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List secureGetTransactionsHistory$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends SecureTransaction>>() { // from class: com.vk.sdk.api.secure.SecureService$secureGetTransactionsHistory$1$typeToken$1
        }.getType());
    }

    public final VKRequest<List<SecureLevel>> secureGetUserLevel(List<Integer> userIds) {
        Intrinsics.checkNotNullParameter(userIds, "userIds");
        NewApiRequest newApiRequest = new NewApiRequest("secure.getUserLevel", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureGetUserLevel$lambda$22(jsonElement);
            }
        });
        newApiRequest.addParam("user_ids", userIds);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List secureGetUserLevel$lambda$22(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends SecureLevel>>() { // from class: com.vk.sdk.api.secure.SecureService$secureGetUserLevel$1$typeToken$1
        }.getType());
    }

    public final VKRequest<List<SecureGiveEventStickerItem>> secureGiveEventSticker(List<Integer> userIds, int achievementId) {
        Intrinsics.checkNotNullParameter(userIds, "userIds");
        NewApiRequest newApiRequest = new NewApiRequest("secure.giveEventSticker", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureGiveEventSticker$lambda$24(jsonElement);
            }
        });
        newApiRequest.addParam("user_ids", userIds);
        newApiRequest.addParam(FirebaseAnalytics.Param.ACHIEVEMENT_ID, achievementId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List secureGiveEventSticker$lambda$24(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends SecureGiveEventStickerItem>>() { // from class: com.vk.sdk.api.secure.SecureService$secureGiveEventSticker$1$typeToken$1
        }.getType());
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest secureSendNotification$default(SecureService secureService, String str, List list, UserId userId, int i, Object obj) {
        if ((i & 2) != 0) {
            list = null;
        }
        if ((i & 4) != 0) {
            userId = null;
        }
        return secureService.secureSendNotification(str, list, userId);
    }

    public final VKRequest<List<Integer>> secureSendNotification(String message, List<Integer> userIds, UserId userId) {
        Intrinsics.checkNotNullParameter(message, "message");
        NewApiRequest newApiRequest = new NewApiRequest("secure.sendNotification", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda9
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureSendNotification$lambda$26(jsonElement);
            }
        });
        newApiRequest.addParam("message", message);
        if (userIds != null) {
            newApiRequest.addParam("user_ids", userIds);
        }
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List secureSendNotification$lambda$26(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends Integer>>() { // from class: com.vk.sdk.api.secure.SecureService$secureSendNotification$1$typeToken$1
        }.getType());
    }

    public final VKRequest<BaseOkResponse> secureSendSMSNotification(UserId userId, String message) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        Intrinsics.checkNotNullParameter(message, "message");
        NewApiRequest newApiRequest = new NewApiRequest("secure.sendSMSNotification", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureSendSMSNotification$lambda$30(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        newApiRequest.addParam("message", message);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse secureSendSMSNotification$lambda$30(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest secureSetCounter$default(SecureService secureService, List list, UserId userId, Integer num, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            userId = null;
        }
        if ((i & 4) != 0) {
            num = null;
        }
        if ((i & 8) != 0) {
            bool = null;
        }
        return secureService.secureSetCounter(list, userId, num, bool);
    }

    public final VKRequest<BaseOkResponse> secureSetCounter(List<String> counters, UserId userId, Integer counter, Boolean increment) {
        NewApiRequest newApiRequest = new NewApiRequest("secure.setCounter", new ApiResponseParser() { // from class: com.vk.sdk.api.secure.SecureService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return SecureService.secureSetCounter$lambda$32(jsonElement);
            }
        });
        if (counters != null) {
            newApiRequest.addParam("counters", counters);
        }
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        if (counter != null) {
            newApiRequest.addParam("counter", counter.intValue());
        }
        if (increment != null) {
            newApiRequest.addParam(ServerValues.NAME_OP_INCREMENT, increment.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse secureSetCounter$lambda$32(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
