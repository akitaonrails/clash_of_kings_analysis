package com.vk.sdk.api.account;

import com.amazon.identity.auth.device.utils.MAPConstants;
import com.amazon.identity.auth.map.device.token.Token;
import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.facebook.GraphRequest;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.vk.api.sdk.exceptions.VKApiCodes;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.account.dto.AccountAccountCounters;
import com.vk.sdk.api.account.dto.AccountChangePasswordResponse;
import com.vk.sdk.api.account.dto.AccountGetActiveOffersResponse;
import com.vk.sdk.api.account.dto.AccountGetBannedResponse;
import com.vk.sdk.api.account.dto.AccountGetCountersFilter;
import com.vk.sdk.api.account.dto.AccountGetInfoFields;
import com.vk.sdk.api.account.dto.AccountInfo;
import com.vk.sdk.api.account.dto.AccountPushSettings;
import com.vk.sdk.api.account.dto.AccountSaveProfileInfoBdateVisibility;
import com.vk.sdk.api.account.dto.AccountSaveProfileInfoRelation;
import com.vk.sdk.api.account.dto.AccountSaveProfileInfoResponse;
import com.vk.sdk.api.account.dto.AccountSaveProfileInfoSex;
import com.vk.sdk.api.account.dto.AccountUserSettings;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.Intrinsics;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: compiled from: AccountService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u008e\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\b\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0018\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u0018\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007J8\u0010\b\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\u0006\u0010\n\u001a\u00020\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000bJ)\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\u00100\u00042\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0012¢\u0006\u0002\u0010\u0014J\u0014\u0010\u0015\u001a\b\u0012\u0004\u0012\u00020\u00120\u00042\u0006\u0010\u0016\u001a\u00020\u0007J)\u0010\u0017\u001a\b\u0012\u0004\u0012\u00020\u00180\u00042\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0012¢\u0006\u0002\u0010\u0014J*\u0010\u0019\u001a\b\u0012\u0004\u0012\u00020\u001a0\u00042\u0010\b\u0002\u0010\u001b\u001a\n\u0012\u0004\u0012\u00020\u001d\u0018\u00010\u001c2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0007J\u001e\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\u001f0\u00042\u0010\b\u0002\u0010 \u001a\n\u0012\u0004\u0012\u00020!\u0018\u00010\u001cJ\f\u0010\"\u001a\b\u0012\u0004\u0012\u00020#0\u0004J\u0018\u0010$\u001a\b\u0012\u0004\u0012\u00020%0\u00042\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u000bJ]\u0010'\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010(\u001a\u00020\u000b2\u0006\u0010&\u001a\u00020\u000b2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010+\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010,\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010-\u001a\u0004\u0018\u00010.¢\u0006\u0002\u0010/J¹\u0001\u00100\u001a\b\u0012\u0004\u0012\u0002010\u00042\n\b\u0002\u00102\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u00105\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u00106\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u00107\u001a\u0004\u0018\u0001082\n\b\u0002\u00109\u001a\u0004\u0018\u00010:2\n\b\u0002\u0010;\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010<\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010=\u001a\u0004\u0018\u00010>2\n\b\u0002\u0010?\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010@\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010A\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010B\u001a\u0004\u0018\u00010\u000b¢\u0006\u0002\u0010CJ$\u0010D\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010E\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010F\u001a\u0004\u0018\u00010\u000bJ \u0010G\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0016\u001a\u00020\u00072\n\b\u0002\u0010E\u001a\u0004\u0018\u00010\u000bJ\f\u0010H\u001a\b\u0012\u0004\u0012\u00020\u00050\u0004J\u001d\u0010I\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010J\u001a\u0004\u0018\u00010.¢\u0006\u0002\u0010KJ>\u0010L\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010&\u001a\u00020\u000b2\n\b\u0002\u0010,\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010M\u001a\u0004\u0018\u00010\u000b2\u0010\b\u0002\u0010F\u001a\n\u0012\u0004\u0012\u00020\u000b\u0018\u00010\u001cJA\u0010N\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010O\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010P\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010Q\u001a\u0004\u0018\u00010\u0012¢\u0006\u0002\u0010RJ\u0018\u0010S\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007J)\u0010T\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010-\u001a\u0004\u0018\u00010.¢\u0006\u0002\u0010U¨\u0006V"}, d2 = {"Lcom/vk/sdk/api/account/AccountService;", "", "()V", "accountBan", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "ownerId", "Lcom/vk/dto/common/id/UserId;", "accountChangePassword", "Lcom/vk/sdk/api/account/dto/AccountChangePasswordResponse;", "newPassword", "", "restoreSid", "changePasswordHash", "oldPassword", "accountGetActiveOffers", "Lcom/vk/sdk/api/account/dto/AccountGetActiveOffersResponse;", "offset", "", "count", "(Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "accountGetAppPermissions", "userId", "accountGetBanned", "Lcom/vk/sdk/api/account/dto/AccountGetBannedResponse;", "accountGetCounters", "Lcom/vk/sdk/api/account/dto/AccountAccountCounters;", "filter", "", "Lcom/vk/sdk/api/account/dto/AccountGetCountersFilter;", "accountGetInfo", "Lcom/vk/sdk/api/account/dto/AccountInfo;", GraphRequest.FIELDS_PARAM, "Lcom/vk/sdk/api/account/dto/AccountGetInfoFields;", "accountGetProfileInfo", "Lcom/vk/sdk/api/account/dto/AccountUserSettings;", "accountGetPushSettings", "Lcom/vk/sdk/api/account/dto/AccountPushSettings;", "deviceId", "accountRegisterDevice", Token.KEY_TOKEN, "deviceModel", "deviceYear", "systemVersion", "settings", MAPConstants.SANDBOX_MODE_QUERY_PARAM, "", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "accountSaveProfileInfo", "Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoResponse;", "firstName", "lastName", "maidenName", "screenName", "cancelRequestId", "sex", "Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoSex;", "relation", "Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoRelation;", "relationPartnerId", "bdate", "bdateVisibility", "Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoBdateVisibility;", "homeTown", "countryId", "cityId", "status", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoSex;Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoRelation;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoBdateVisibility;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/api/sdk/requests/VKRequest;", "accountSetInfo", "name", "value", "accountSetNameInMenu", "accountSetOffline", "accountSetOnline", "voip", "(Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "accountSetPushSettings", "key", "accountSetSilenceMode", RtspHeaders.Values.TIME, "peerId", "sound", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "accountUnban", "accountUnregisterDevice", "(Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class AccountService {
    public static /* synthetic */ VKRequest accountBan$default(AccountService accountService, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        return accountService.accountBan(userId);
    }

    public final VKRequest<BaseOkResponse> accountBan(UserId ownerId) {
        NewApiRequest newApiRequest = new NewApiRequest("account.ban", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda9
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountBan$lambda$0(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountBan$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest accountChangePassword$default(AccountService accountService, String str, String str2, String str3, String str4, int i, Object obj) {
        if ((i & 2) != 0) {
            str2 = null;
        }
        if ((i & 4) != 0) {
            str3 = null;
        }
        if ((i & 8) != 0) {
            str4 = null;
        }
        return accountService.accountChangePassword(str, str2, str3, str4);
    }

    public final VKRequest<AccountChangePasswordResponse> accountChangePassword(String newPassword, String restoreSid, String changePasswordHash, String oldPassword) {
        Intrinsics.checkNotNullParameter(newPassword, "newPassword");
        NewApiRequest newApiRequest = new NewApiRequest("account.changePassword", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountChangePassword$lambda$3(jsonElement);
            }
        });
        newApiRequest.addParam("new_password", newPassword);
        if (restoreSid != null) {
            newApiRequest.addParam("restore_sid", restoreSid);
        }
        if (changePasswordHash != null) {
            newApiRequest.addParam("change_password_hash", changePasswordHash);
        }
        if (oldPassword != null) {
            newApiRequest.addParam("old_password", oldPassword);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountChangePasswordResponse accountChangePassword$lambda$3(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AccountChangePasswordResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AccountChangePasswordResponse.class);
    }

    public static /* synthetic */ VKRequest accountGetActiveOffers$default(AccountService accountService, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        return accountService.accountGetActiveOffers(num, num2);
    }

    public final VKRequest<AccountGetActiveOffersResponse> accountGetActiveOffers(Integer offset, Integer count) {
        NewApiRequest newApiRequest = new NewApiRequest("account.getActiveOffers", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountGetActiveOffers$lambda$8(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountGetActiveOffersResponse accountGetActiveOffers$lambda$8(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AccountGetActiveOffersResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AccountGetActiveOffersResponse.class);
    }

    public final VKRequest<Integer> accountGetAppPermissions(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("account.getAppPermissions", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda11
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountGetAppPermissions$lambda$12(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer accountGetAppPermissions$lambda$12(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }

    public static /* synthetic */ VKRequest accountGetBanned$default(AccountService accountService, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        return accountService.accountGetBanned(num, num2);
    }

    public final VKRequest<AccountGetBannedResponse> accountGetBanned(Integer offset, Integer count) {
        NewApiRequest newApiRequest = new NewApiRequest("account.getBanned", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountGetBanned$lambda$14(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountGetBannedResponse accountGetBanned$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AccountGetBannedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AccountGetBannedResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest accountGetCounters$default(AccountService accountService, List list, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            userId = null;
        }
        return accountService.accountGetCounters(list, userId);
    }

    public final VKRequest<AccountAccountCounters> accountGetCounters(List<? extends AccountGetCountersFilter> filter, UserId userId) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("account.getCounters", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountGetCounters$lambda$18(jsonElement);
            }
        });
        if (filter != null) {
            List<? extends AccountGetCountersFilter> list = filter;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((AccountGetCountersFilter) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam("filter", (Iterable<?>) arrayList);
        }
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountAccountCounters accountGetCounters$lambda$18(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AccountAccountCounters) GsonHolder.INSTANCE.getGson().fromJson(it, AccountAccountCounters.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest accountGetInfo$default(AccountService accountService, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        return accountService.accountGetInfo(list);
    }

    public final VKRequest<AccountInfo> accountGetInfo(List<? extends AccountGetInfoFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("account.getInfo", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda16
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountGetInfo$lambda$23(jsonElement);
            }
        });
        if (fields != null) {
            List<? extends AccountGetInfoFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((AccountGetInfoFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountInfo accountGetInfo$lambda$23(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AccountInfo) GsonHolder.INSTANCE.getGson().fromJson(it, AccountInfo.class);
    }

    public final VKRequest<AccountUserSettings> accountGetProfileInfo() {
        return new NewApiRequest("account.getProfileInfo", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda14
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountGetProfileInfo$lambda$27(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountUserSettings accountGetProfileInfo$lambda$27(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) AccountUserSettings.class);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson…UserSettings::class.java)");
        return (AccountUserSettings) objFromJson;
    }

    public static /* synthetic */ VKRequest accountGetPushSettings$default(AccountService accountService, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        return accountService.accountGetPushSettings(str);
    }

    public final VKRequest<AccountPushSettings> accountGetPushSettings(String deviceId) {
        NewApiRequest newApiRequest = new NewApiRequest("account.getPushSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountGetPushSettings$lambda$28(jsonElement);
            }
        });
        if (deviceId != null) {
            newApiRequest.addParam(VKApiCodes.PARAM_DEVICE_ID, deviceId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountPushSettings accountGetPushSettings$lambda$28(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AccountPushSettings) GsonHolder.INSTANCE.getGson().fromJson(it, AccountPushSettings.class);
    }

    public final VKRequest<BaseOkResponse> accountRegisterDevice(String token, String deviceId, String deviceModel, Integer deviceYear, String systemVersion, String settings, Boolean sandbox) {
        Intrinsics.checkNotNullParameter(token, "token");
        Intrinsics.checkNotNullParameter(deviceId, "deviceId");
        NewApiRequest newApiRequest = new NewApiRequest("account.registerDevice", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda18
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountRegisterDevice$lambda$31(jsonElement);
            }
        });
        newApiRequest.addParam(Token.KEY_TOKEN, token);
        newApiRequest.addParam(VKApiCodes.PARAM_DEVICE_ID, deviceId);
        if (deviceModel != null) {
            newApiRequest.addParam(AnalyticsSuperLabels.MODEL, deviceModel);
        }
        if (deviceYear != null) {
            newApiRequest.addParam("device_year", deviceYear.intValue());
        }
        if (systemVersion != null) {
            newApiRequest.addParam("system_version", systemVersion);
        }
        if (settings != null) {
            newApiRequest.addParam("settings", settings);
        }
        if (sandbox != null) {
            newApiRequest.addParam(MAPConstants.SANDBOX_MODE_QUERY_PARAM, sandbox.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountRegisterDevice$lambda$31(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<AccountSaveProfileInfoResponse> accountSaveProfileInfo(String firstName, String lastName, String maidenName, String screenName, Integer cancelRequestId, AccountSaveProfileInfoSex sex, AccountSaveProfileInfoRelation relation, Integer relationPartnerId, String bdate, AccountSaveProfileInfoBdateVisibility bdateVisibility, String homeTown, Integer countryId, Integer cityId, String status) {
        NewApiRequest newApiRequest = new NewApiRequest("account.saveProfileInfo", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountSaveProfileInfo$lambda$38(jsonElement);
            }
        });
        if (firstName != null) {
            newApiRequest.addParam("first_name", firstName);
        }
        if (lastName != null) {
            newApiRequest.addParam("last_name", lastName);
        }
        if (maidenName != null) {
            newApiRequest.addParam("maiden_name", maidenName);
        }
        if (screenName != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.SCREEN_NAME, screenName);
        }
        if (cancelRequestId != null) {
            newApiRequest.addParam("cancel_request_id", cancelRequestId.intValue());
        }
        if (sex != null) {
            newApiRequest.addParam("sex", sex.getValue());
        }
        if (relation != null) {
            newApiRequest.addParam("relation", relation.getValue());
        }
        if (relationPartnerId != null) {
            newApiRequest.addParam("relation_partner_id", relationPartnerId.intValue());
        }
        if (bdate != null) {
            newApiRequest.addParam("bdate", bdate);
        }
        if (bdateVisibility != null) {
            newApiRequest.addParam("bdate_visibility", bdateVisibility.getValue());
        }
        if (homeTown != null) {
            newApiRequest.addParam("home_town", homeTown);
        }
        if (countryId != null) {
            newApiRequest.addParam("country_id", countryId.intValue());
        }
        if (cityId != null) {
            newApiRequest.addParam("city_id", cityId.intValue());
        }
        if (status != null) {
            newApiRequest.addParam("status", status);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AccountSaveProfileInfoResponse accountSaveProfileInfo$lambda$38(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AccountSaveProfileInfoResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AccountSaveProfileInfoResponse.class);
    }

    public static /* synthetic */ VKRequest accountSetInfo$default(AccountService accountService, String str, String str2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            str2 = null;
        }
        return accountService.accountSetInfo(str, str2);
    }

    public final VKRequest<BaseOkResponse> accountSetInfo(String name, String value) {
        NewApiRequest newApiRequest = new NewApiRequest("account.setInfo", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda13
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountSetInfo$lambda$54(jsonElement);
            }
        });
        if (name != null) {
            newApiRequest.addParam("name", name);
        }
        if (value != null) {
            newApiRequest.addParam("value", value);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountSetInfo$lambda$54(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest accountSetNameInMenu$default(AccountService accountService, UserId userId, String str, int i, Object obj) {
        if ((i & 2) != 0) {
            str = null;
        }
        return accountService.accountSetNameInMenu(userId, str);
    }

    public final VKRequest<BaseOkResponse> accountSetNameInMenu(UserId userId, String name) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("account.setNameInMenu", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountSetNameInMenu$lambda$58(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        if (name != null) {
            newApiRequest.addParam("name", name);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountSetNameInMenu$lambda$58(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> accountSetOffline() {
        return new NewApiRequest("account.setOffline", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda10
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountSetOffline$lambda$61(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountSetOffline$lambda$61(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) BaseOkResponse.class);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson…seOkResponse::class.java)");
        return (BaseOkResponse) objFromJson;
    }

    public static /* synthetic */ VKRequest accountSetOnline$default(AccountService accountService, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            bool = null;
        }
        return accountService.accountSetOnline(bool);
    }

    public final VKRequest<BaseOkResponse> accountSetOnline(Boolean voip) {
        NewApiRequest newApiRequest = new NewApiRequest("account.setOnline", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountSetOnline$lambda$62(jsonElement);
            }
        });
        if (voip != null) {
            newApiRequest.addParam("voip", voip.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountSetOnline$lambda$62(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest accountSetPushSettings$default(AccountService accountService, String str, String str2, String str3, List list, int i, Object obj) {
        if ((i & 2) != 0) {
            str2 = null;
        }
        if ((i & 4) != 0) {
            str3 = null;
        }
        if ((i & 8) != 0) {
            list = null;
        }
        return accountService.accountSetPushSettings(str, str2, str3, list);
    }

    public final VKRequest<BaseOkResponse> accountSetPushSettings(String deviceId, String settings, String key, List<String> value) {
        Intrinsics.checkNotNullParameter(deviceId, "deviceId");
        NewApiRequest newApiRequest = new NewApiRequest("account.setPushSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda12
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountSetPushSettings$lambda$65(jsonElement);
            }
        });
        newApiRequest.addParam(VKApiCodes.PARAM_DEVICE_ID, deviceId);
        if (settings != null) {
            newApiRequest.addParam("settings", settings);
        }
        if (key != null) {
            newApiRequest.addParam("key", key);
        }
        if (value != null) {
            newApiRequest.addParam("value", value);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountSetPushSettings$lambda$65(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest accountSetSilenceMode$default(AccountService accountService, String str, Integer num, Integer num2, Integer num3, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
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
        return accountService.accountSetSilenceMode(str, num, num2, num3);
    }

    public final VKRequest<BaseOkResponse> accountSetSilenceMode(String deviceId, Integer time, Integer peerId, Integer sound) {
        NewApiRequest newApiRequest = new NewApiRequest("account.setSilenceMode", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda15
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountSetSilenceMode$lambda$70(jsonElement);
            }
        });
        if (deviceId != null) {
            newApiRequest.addParam(VKApiCodes.PARAM_DEVICE_ID, deviceId);
        }
        if (time != null) {
            newApiRequest.addParam(RtspHeaders.Values.TIME, time.intValue());
        }
        if (peerId != null) {
            newApiRequest.addParam("peer_id", peerId.intValue());
        }
        if (sound != null) {
            newApiRequest.addParam("sound", sound.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountSetSilenceMode$lambda$70(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest accountUnban$default(AccountService accountService, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        return accountService.accountUnban(userId);
    }

    public final VKRequest<BaseOkResponse> accountUnban(UserId ownerId) {
        NewApiRequest newApiRequest = new NewApiRequest("account.unban", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda17
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountUnban$lambda$76(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountUnban$lambda$76(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest accountUnregisterDevice$default(AccountService accountService, String str, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            bool = null;
        }
        return accountService.accountUnregisterDevice(str, bool);
    }

    public final VKRequest<BaseOkResponse> accountUnregisterDevice(String deviceId, Boolean sandbox) {
        NewApiRequest newApiRequest = new NewApiRequest("account.unregisterDevice", new ApiResponseParser() { // from class: com.vk.sdk.api.account.AccountService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AccountService.accountUnregisterDevice$lambda$79(jsonElement);
            }
        });
        if (deviceId != null) {
            newApiRequest.addParam(VKApiCodes.PARAM_DEVICE_ID, deviceId);
        }
        if (sandbox != null) {
            newApiRequest.addParam(MAPConstants.SANDBOX_MODE_QUERY_PARAM, sandbox.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse accountUnregisterDevice$lambda$79(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
