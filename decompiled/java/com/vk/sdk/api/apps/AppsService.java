package com.vk.sdk.api.apps;

import com.elex.chatservice.net.WebSocketManager;
import com.facebook.GraphRequest;
import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.apps.dto.AppsCatalogList;
import com.vk.sdk.api.apps.dto.AppsGetCatalogFilter;
import com.vk.sdk.api.apps.dto.AppsGetCatalogSort;
import com.vk.sdk.api.apps.dto.AppsGetFriendsListResponse;
import com.vk.sdk.api.apps.dto.AppsGetFriendsListType;
import com.vk.sdk.api.apps.dto.AppsGetLeaderboardExtendedResponse;
import com.vk.sdk.api.apps.dto.AppsGetLeaderboardExtendedType;
import com.vk.sdk.api.apps.dto.AppsGetLeaderboardResponse;
import com.vk.sdk.api.apps.dto.AppsGetLeaderboardType;
import com.vk.sdk.api.apps.dto.AppsGetMiniAppPoliciesResponse;
import com.vk.sdk.api.apps.dto.AppsGetNameCase;
import com.vk.sdk.api.apps.dto.AppsGetPlatform;
import com.vk.sdk.api.apps.dto.AppsGetResponse;
import com.vk.sdk.api.apps.dto.AppsGetScopesResponse;
import com.vk.sdk.api.apps.dto.AppsGetScopesType;
import com.vk.sdk.api.apps.dto.AppsSendRequestType;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.users.dto.UsersFields;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.Intrinsics;
import sfs2x.client.requests.mmo.SetUserPositionRequest;

/* JADX INFO: compiled from: AppsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000¬\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0005\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\f\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u0004Je\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\u00070\u00042\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010\n\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u000b2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\u0010\b\u0002\u0010\u0011\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u000b2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0014¢\u0006\u0002\u0010\u0015J\u008b\u0001\u0010\u0016\u001a\b\u0012\u0004\u0012\u00020\u00170\u00042\u0006\u0010\u0018\u001a\u00020\t2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001a2\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\u0010\b\u0002\u0010\u0011\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u000b2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u001f¢\u0006\u0002\u0010 JG\u0010!\u001a\b\u0012\u0004\u0012\u00020\"0\u00042\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010#\u001a\u0004\u0018\u00010$2\u0010\b\u0002\u0010\u0011\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u000b¢\u0006\u0002\u0010%J%\u0010&\u001a\b\u0012\u0004\u0012\u00020'0\u00042\u0006\u0010#\u001a\u00020(2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u0010¢\u0006\u0002\u0010*J%\u0010+\u001a\b\u0012\u0004\u0012\u00020,0\u00042\u0006\u0010#\u001a\u00020-2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u0010¢\u0006\u0002\u0010.J\u0014\u0010/\u001a\b\u0012\u0004\u0012\u0002000\u00042\u0006\u0010\b\u001a\u00020\tJ\u0018\u00101\u001a\b\u0012\u0004\u0012\u0002020\u00042\n\b\u0002\u0010#\u001a\u0004\u0018\u000103J\u0014\u00104\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\u0006\u00105\u001a\u000206J \u00107\u001a\b\u0012\u0004\u0012\u0002080\u00042\u0006\u00109\u001a\u00020\t2\n\b\u0002\u00105\u001a\u0004\u0018\u000106J \u0010:\u001a\b\u0012\u0004\u0012\u0002080\u00042\u0006\u00109\u001a\u00020\t2\n\b\u0002\u00105\u001a\u0004\u0018\u000106JU\u0010;\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\u0006\u00105\u001a\u0002062\n\b\u0002\u0010<\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010#\u001a\u0004\u0018\u00010=2\n\b\u0002\u0010>\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010?\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010@\u001a\u0004\u0018\u00010\u0010¢\u0006\u0002\u0010A¨\u0006B"}, d2 = {"Lcom/vk/sdk/api/apps/AppsService;", "", "()V", "appsDeleteAppRequests", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "appsGet", "Lcom/vk/sdk/api/apps/dto/AppsGetResponse;", "appId", "", "appIds", "", "", "platform", "Lcom/vk/sdk/api/apps/dto/AppsGetPlatform;", "returnFriends", "", GraphRequest.FIELDS_PARAM, "Lcom/vk/sdk/api/users/dto/UsersFields;", "nameCase", "Lcom/vk/sdk/api/apps/dto/AppsGetNameCase;", "(Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/apps/dto/AppsGetPlatform;Ljava/lang/Boolean;Ljava/util/List;Lcom/vk/sdk/api/apps/dto/AppsGetNameCase;)Lcom/vk/api/sdk/requests/VKRequest;", "appsGetCatalog", "Lcom/vk/sdk/api/apps/dto/AppsCatalogList;", "count", "sort", "Lcom/vk/sdk/api/apps/dto/AppsGetCatalogSort;", "offset", SetUserPositionRequest.KEY_PLUS_ITEM_LIST, "genreId", "filter", "Lcom/vk/sdk/api/apps/dto/AppsGetCatalogFilter;", "(ILcom/vk/sdk/api/apps/dto/AppsGetCatalogSort;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/apps/dto/AppsGetCatalogFilter;)Lcom/vk/api/sdk/requests/VKRequest;", "appsGetFriendsList", "Lcom/vk/sdk/api/apps/dto/AppsGetFriendsListResponse;", "type", "Lcom/vk/sdk/api/apps/dto/AppsGetFriendsListType;", "(Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/apps/dto/AppsGetFriendsListType;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "appsGetLeaderboard", "Lcom/vk/sdk/api/apps/dto/AppsGetLeaderboardResponse;", "Lcom/vk/sdk/api/apps/dto/AppsGetLeaderboardType;", WebSocketManager.GROUP_RANDOM_GLOBAL, "(Lcom/vk/sdk/api/apps/dto/AppsGetLeaderboardType;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "appsGetLeaderboardExtended", "Lcom/vk/sdk/api/apps/dto/AppsGetLeaderboardExtendedResponse;", "Lcom/vk/sdk/api/apps/dto/AppsGetLeaderboardExtendedType;", "(Lcom/vk/sdk/api/apps/dto/AppsGetLeaderboardExtendedType;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "appsGetMiniAppPolicies", "Lcom/vk/sdk/api/apps/dto/AppsGetMiniAppPoliciesResponse;", "appsGetScopes", "Lcom/vk/sdk/api/apps/dto/AppsGetScopesResponse;", "Lcom/vk/sdk/api/apps/dto/AppsGetScopesType;", "appsGetScore", "userId", "Lcom/vk/dto/common/id/UserId;", "appsPromoHasActiveGift", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "promoId", "appsPromoUseGift", "appsSendRequest", "text", "Lcom/vk/sdk/api/apps/dto/AppsSendRequestType;", "name", "key", "separate", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Lcom/vk/sdk/api/apps/dto/AppsSendRequestType;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class AppsService {
    public final VKRequest<BaseOkResponse> appsDeleteAppRequests() {
        return new NewApiRequest("apps.deleteAppRequests", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsDeleteAppRequests$lambda$0(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse appsDeleteAppRequests$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) BaseOkResponse.class);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson…seOkResponse::class.java)");
        return (BaseOkResponse) objFromJson;
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest appsGet$default(AppsService appsService, Integer num, List list, AppsGetPlatform appsGetPlatform, Boolean bool, List list2, AppsGetNameCase appsGetNameCase, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            list = null;
        }
        if ((i & 4) != 0) {
            appsGetPlatform = null;
        }
        if ((i & 8) != 0) {
            bool = null;
        }
        if ((i & 16) != 0) {
            list2 = null;
        }
        if ((i & 32) != 0) {
            appsGetNameCase = null;
        }
        return appsService.appsGet(num, list, appsGetPlatform, bool, list2, appsGetNameCase);
    }

    public final VKRequest<AppsGetResponse> appsGet(Integer appId, List<String> appIds, AppsGetPlatform platform, Boolean returnFriends, List<? extends UsersFields> fields, AppsGetNameCase nameCase) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("apps.get", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGet$lambda$1(jsonElement);
            }
        });
        if (appId != null) {
            newApiRequest.addParam("app_id", appId.intValue());
        }
        if (appIds != null) {
            newApiRequest.addParam("app_ids", appIds);
        }
        if (platform != null) {
            newApiRequest.addParam("platform", platform.getValue());
        }
        if (returnFriends != null) {
            newApiRequest.addParam("return_friends", returnFriends.booleanValue());
        }
        if (fields != null) {
            List<? extends UsersFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((UsersFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        if (nameCase != null) {
            newApiRequest.addParam("name_case", nameCase.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppsGetResponse appsGet$lambda$1(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppsGetResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppsGetResponse.class);
    }

    public final VKRequest<AppsCatalogList> appsGetCatalog(int count, AppsGetCatalogSort sort, Integer offset, String platform, Boolean returnFriends, List<? extends UsersFields> fields, String nameCase, String q, Integer genreId, AppsGetCatalogFilter filter) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("apps.getCatalog", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGetCatalog$lambda$10(jsonElement);
            }
        });
        newApiRequest.addParam("count", count);
        if (sort != null) {
            newApiRequest.addParam("sort", sort.getValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (platform != null) {
            newApiRequest.addParam("platform", platform);
        }
        if (returnFriends != null) {
            newApiRequest.addParam("return_friends", returnFriends.booleanValue());
        }
        if (fields != null) {
            List<? extends UsersFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((UsersFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        if (nameCase != null) {
            newApiRequest.addParam("name_case", nameCase);
        }
        if (q != null) {
            newApiRequest.addParam(SetUserPositionRequest.KEY_PLUS_ITEM_LIST, q);
        }
        if (genreId != null) {
            newApiRequest.addParam("genre_id", genreId.intValue());
        }
        if (filter != null) {
            newApiRequest.addParam("filter", filter.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppsCatalogList appsGetCatalog$lambda$10(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppsCatalogList) GsonHolder.INSTANCE.getGson().fromJson(it, AppsCatalogList.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest appsGetFriendsList$default(AppsService appsService, Integer num, Integer num2, AppsGetFriendsListType appsGetFriendsListType, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        if ((i & 4) != 0) {
            appsGetFriendsListType = null;
        }
        if ((i & 8) != 0) {
            list = null;
        }
        return appsService.appsGetFriendsList(num, num2, appsGetFriendsListType, list);
    }

    public final VKRequest<AppsGetFriendsListResponse> appsGetFriendsList(Integer count, Integer offset, AppsGetFriendsListType type, List<? extends UsersFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("apps.getFriendsList", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGetFriendsList$lambda$22(jsonElement);
            }
        });
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (type != null) {
            newApiRequest.addParam("type", type.getValue());
        }
        if (fields != null) {
            List<? extends UsersFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((UsersFields) it.next()).getValue());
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
    public static final AppsGetFriendsListResponse appsGetFriendsList$lambda$22(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppsGetFriendsListResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppsGetFriendsListResponse.class);
    }

    public static /* synthetic */ VKRequest appsGetLeaderboard$default(AppsService appsService, AppsGetLeaderboardType appsGetLeaderboardType, Boolean bool, int i, Object obj) {
        if ((i & 2) != 0) {
            bool = null;
        }
        return appsService.appsGetLeaderboard(appsGetLeaderboardType, bool);
    }

    public final VKRequest<AppsGetLeaderboardResponse> appsGetLeaderboard(AppsGetLeaderboardType type, Boolean global) {
        Intrinsics.checkNotNullParameter(type, "type");
        NewApiRequest newApiRequest = new NewApiRequest("apps.getLeaderboard", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGetLeaderboard$lambda$29(jsonElement);
            }
        });
        newApiRequest.addParam("type", type.getValue());
        if (global != null) {
            newApiRequest.addParam(WebSocketManager.GROUP_RANDOM_GLOBAL, global.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppsGetLeaderboardResponse appsGetLeaderboard$lambda$29(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppsGetLeaderboardResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppsGetLeaderboardResponse.class);
    }

    public static /* synthetic */ VKRequest appsGetLeaderboardExtended$default(AppsService appsService, AppsGetLeaderboardExtendedType appsGetLeaderboardExtendedType, Boolean bool, int i, Object obj) {
        if ((i & 2) != 0) {
            bool = null;
        }
        return appsService.appsGetLeaderboardExtended(appsGetLeaderboardExtendedType, bool);
    }

    public final VKRequest<AppsGetLeaderboardExtendedResponse> appsGetLeaderboardExtended(AppsGetLeaderboardExtendedType type, Boolean global) {
        Intrinsics.checkNotNullParameter(type, "type");
        NewApiRequest newApiRequest = new NewApiRequest("apps.getLeaderboard", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGetLeaderboardExtended$lambda$32(jsonElement);
            }
        });
        newApiRequest.addParam("type", type.getValue());
        if (global != null) {
            newApiRequest.addParam(WebSocketManager.GROUP_RANDOM_GLOBAL, global.booleanValue());
        }
        newApiRequest.addParam("extended", true);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppsGetLeaderboardExtendedResponse appsGetLeaderboardExtended$lambda$32(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppsGetLeaderboardExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppsGetLeaderboardExtendedResponse.class);
    }

    public final VKRequest<AppsGetMiniAppPoliciesResponse> appsGetMiniAppPolicies(int appId) {
        NewApiRequest newApiRequest = new NewApiRequest("apps.getMiniAppPolicies", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda11
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGetMiniAppPolicies$lambda$35(jsonElement);
            }
        });
        newApiRequest.addParam("app_id", appId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppsGetMiniAppPoliciesResponse appsGetMiniAppPolicies$lambda$35(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppsGetMiniAppPoliciesResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppsGetMiniAppPoliciesResponse.class);
    }

    public static /* synthetic */ VKRequest appsGetScopes$default(AppsService appsService, AppsGetScopesType appsGetScopesType, int i, Object obj) {
        if ((i & 1) != 0) {
            appsGetScopesType = null;
        }
        return appsService.appsGetScopes(appsGetScopesType);
    }

    public final VKRequest<AppsGetScopesResponse> appsGetScopes(AppsGetScopesType type) {
        NewApiRequest newApiRequest = new NewApiRequest("apps.getScopes", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGetScopes$lambda$37(jsonElement);
            }
        });
        if (type != null) {
            newApiRequest.addParam("type", type.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppsGetScopesResponse appsGetScopes$lambda$37(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppsGetScopesResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppsGetScopesResponse.class);
    }

    public final VKRequest<Integer> appsGetScore(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("apps.getScore", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsGetScore$lambda$40(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer appsGetScore$lambda$40(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }

    public static /* synthetic */ VKRequest appsPromoHasActiveGift$default(AppsService appsService, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        return appsService.appsPromoHasActiveGift(i, userId);
    }

    public final VKRequest<BaseBoolInt> appsPromoHasActiveGift(int promoId, UserId userId) {
        NewApiRequest newApiRequest = new NewApiRequest("apps.promoHasActiveGift", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda9
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsPromoHasActiveGift$lambda$42(jsonElement);
            }
        });
        newApiRequest.addParam("promo_id", promoId);
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt appsPromoHasActiveGift$lambda$42(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public static /* synthetic */ VKRequest appsPromoUseGift$default(AppsService appsService, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        return appsService.appsPromoUseGift(i, userId);
    }

    public final VKRequest<BaseBoolInt> appsPromoUseGift(int promoId, UserId userId) {
        NewApiRequest newApiRequest = new NewApiRequest("apps.promoUseGift", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsPromoUseGift$lambda$45(jsonElement);
            }
        });
        newApiRequest.addParam("promo_id", promoId);
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt appsPromoUseGift$lambda$45(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public final VKRequest<Integer> appsSendRequest(UserId userId, String text, AppsSendRequestType type, String name, String key, Boolean separate) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("apps.sendRequest", new ApiResponseParser() { // from class: com.vk.sdk.api.apps.AppsService$$ExternalSyntheticLambda10
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppsService.appsSendRequest$lambda$48(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        if (text != null) {
            newApiRequest.addParam("text", text);
        }
        if (type != null) {
            newApiRequest.addParam("type", type.getValue());
        }
        if (name != null) {
            newApiRequest.addParam("name", name);
        }
        if (key != null) {
            newApiRequest.addParam("key", key);
        }
        if (separate != null) {
            newApiRequest.addParam("separate", separate.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer appsSendRequest$lambda$48(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }
}
