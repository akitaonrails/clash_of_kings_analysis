package com.vk.sdk.api.newsfeed;

import com.facebook.GraphRequest;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.base.dto.BaseUserGroupFields;
import com.vk.sdk.api.newsfeed.dto.NewsfeedCommentsFilters;
import com.vk.sdk.api.newsfeed.dto.NewsfeedFilters;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetBannedExtendedNameCase;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetBannedExtendedResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetBannedNameCase;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetBannedResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetCommentsResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetListsExtendedResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetListsResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetMentionsResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetRecommendedResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedGetSuggestedSourcesResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedSearchExtendedResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedSearchResponse;
import com.vk.sdk.api.newsfeed.dto.NewsfeedUnsubscribeType;
import com.vk.sdk.api.users.dto.UsersFields;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.Intrinsics;
import sfs2x.client.requests.mmo.SetUserPositionRequest;

/* JADX INFO: compiled from: NewsfeedService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000¶\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0010\b\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0004\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0007\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J0\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00072\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007J0\u0010\n\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0010\b\u0002\u0010\u0006\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00072\u0010\b\u0002\u0010\t\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007J\u0014\u0010\u000b\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\f\u001a\u00020\bJ\u0095\u0001\u0010\r\u001a\b\u0012\u0004\u0012\u00020\u000e0\u00042\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u00072\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\b2\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u001b\u0018\u00010\u00072\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u0017¢\u0006\u0002\u0010\u001dJ*\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\u001f0\u00042\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020 \u0018\u00010\u00072\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\"J*\u0010#\u001a\b\u0012\u0004\u0012\u00020$0\u00042\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020 \u0018\u00010\u00072\n\b\u0002\u0010!\u001a\u0004\u0018\u00010%J}\u0010&\u001a\b\u0012\u0004\u0012\u00020'0\u00042\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\b2\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020(\u0018\u00010\u00072\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00172\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u001b\u0018\u00010\u0007¢\u0006\u0002\u0010+J\u001e\u0010,\u001a\b\u0012\u0004\u0012\u00020-0\u00042\u0010\b\u0002\u0010.\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007J\u001e\u0010/\u001a\b\u0012\u0004\u0012\u0002000\u00042\u0010\b\u0002\u0010.\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0007JM\u00101\u001a\b\u0012\u0004\u0012\u0002020\u00042\n\b\u0002\u00103\u001a\u0004\u0018\u0001042\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b2\n\b\u0002\u00105\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u00106J_\u00107\u001a\b\u0012\u0004\u0012\u0002080\u00042\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\b2\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u001b\u0018\u00010\u0007¢\u0006\u0002\u00109JG\u0010:\u001a\b\u0012\u0004\u0012\u00020;0\u00042\n\b\u0002\u00105\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010<\u001a\u0004\u0018\u00010\u00122\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u001b\u0018\u00010\u0007¢\u0006\u0002\u0010=J1\u0010>\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010?\u001a\u00020\u00172\n\b\u0002\u00103\u001a\u0004\u0018\u0001042\n\b\u0002\u0010@\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010AJC\u0010B\u001a\b\u0012\u0004\u0012\u00020\b0\u00042\u0006\u0010C\u001a\u00020\u00172\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\b2\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00072\n\b\u0002\u0010D\u001a\u0004\u0018\u00010\u0012¢\u0006\u0002\u0010EJw\u0010F\u001a\b\u0012\u0004\u0012\u00020G0\u00042\n\b\u0002\u0010H\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010I\u001a\u0004\u0018\u00010J2\n\b\u0002\u0010K\u001a\u0004\u0018\u00010J2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00172\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u001b\u0018\u00010\u0007¢\u0006\u0002\u0010LJw\u0010M\u001a\b\u0012\u0004\u0012\u00020N0\u00042\n\b\u0002\u0010H\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010I\u001a\u0004\u0018\u00010J2\n\b\u0002\u0010K\u001a\u0004\u0018\u00010J2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00172\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u001b\u0018\u00010\u0007¢\u0006\u0002\u0010LJ0\u0010O\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010?\u001a\u00020\u00172\u0006\u00103\u001a\u0002042\u0006\u0010@\u001a\u00020\b2\n\b\u0002\u0010P\u001a\u0004\u0018\u00010\u0017J(\u0010Q\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010?\u001a\u00020R2\u0006\u0010@\u001a\u00020\b2\n\b\u0002\u00103\u001a\u0004\u0018\u000104¨\u0006S"}, d2 = {"Lcom/vk/sdk/api/newsfeed/NewsfeedService;", "", "()V", "newsfeedAddBan", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "userIds", "", "", "groupIds", "newsfeedDeleteBan", "newsfeedDeleteList", "listId", "newsfeedGet", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetResponse;", "filters", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedFilters;", "returnBanned", "", "startTime", SDKConstants.PARAM_END_TIME, "maxPhotos", "sourceIds", "", "startFrom", "count", GraphRequest.FIELDS_PARAM, "Lcom/vk/sdk/api/base/dto/BaseUserGroupFields;", "section", "(Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/String;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedGetBanned", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetBannedResponse;", "Lcom/vk/sdk/api/users/dto/UsersFields;", "nameCase", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetBannedNameCase;", "newsfeedGetBannedExtended", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetBannedExtendedResponse;", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetBannedExtendedNameCase;", "newsfeedGetComments", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetCommentsResponse;", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedCommentsFilters;", "reposts", "lastCommentsCount", "(Ljava/lang/Integer;Ljava/util/List;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedGetLists", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetListsResponse;", "listIds", "newsfeedGetListsExtended", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetListsExtendedResponse;", "newsfeedGetMentions", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetMentionsResponse;", "ownerId", "Lcom/vk/dto/common/id/UserId;", "offset", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedGetRecommended", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetRecommendedResponse;", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedGetSuggestedSources", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedGetSuggestedSourcesResponse;", "shuffle", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedIgnoreItem", "type", "itemId", "(Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedSaveList", "title", "noReposts", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedSearch", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedSearchResponse;", SetUserPositionRequest.KEY_PLUS_ITEM_LIST, "latitude", "", "longitude", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "newsfeedSearchExtended", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedSearchExtendedResponse;", "newsfeedUnignoreItem", "trackCode", "newsfeedUnsubscribe", "Lcom/vk/sdk/api/newsfeed/dto/NewsfeedUnsubscribeType;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class NewsfeedService {
    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedAddBan$default(NewsfeedService newsfeedService, List list, List list2, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            list2 = null;
        }
        return newsfeedService.newsfeedAddBan(list, list2);
    }

    public final VKRequest<BaseOkResponse> newsfeedAddBan(List<Integer> userIds, List<Integer> groupIds) {
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.addBan", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedAddBan$lambda$0(jsonElement);
            }
        });
        if (userIds != null) {
            newApiRequest.addParam("user_ids", userIds);
        }
        if (groupIds != null) {
            newApiRequest.addParam("group_ids", groupIds);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse newsfeedAddBan$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedDeleteBan$default(NewsfeedService newsfeedService, List list, List list2, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            list2 = null;
        }
        return newsfeedService.newsfeedDeleteBan(list, list2);
    }

    public final VKRequest<BaseOkResponse> newsfeedDeleteBan(List<Integer> userIds, List<Integer> groupIds) {
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.deleteBan", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedDeleteBan$lambda$4(jsonElement);
            }
        });
        if (userIds != null) {
            newApiRequest.addParam("user_ids", userIds);
        }
        if (groupIds != null) {
            newApiRequest.addParam("group_ids", groupIds);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse newsfeedDeleteBan$lambda$4(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> newsfeedDeleteList(int listId) {
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.deleteList", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda13
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedDeleteList$lambda$8(jsonElement);
            }
        });
        newApiRequest.addParam("list_id", listId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse newsfeedDeleteList$lambda$8(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGet$default(NewsfeedService newsfeedService, List list, Boolean bool, Integer num, Integer num2, Integer num3, String str, String str2, Integer num4, List list2, String str3, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            bool = null;
        }
        if ((i & 4) != 0) {
            num = null;
        }
        if ((i & 8) != 0) {
            num2 = null;
        }
        if ((i & 16) != 0) {
            num3 = null;
        }
        if ((i & 32) != 0) {
            str = null;
        }
        if ((i & 64) != 0) {
            str2 = null;
        }
        if ((i & 128) != 0) {
            num4 = null;
        }
        if ((i & 256) != 0) {
            list2 = null;
        }
        if ((i & 512) != 0) {
            str3 = null;
        }
        return newsfeedService.newsfeedGet(list, bool, num, num2, num3, str, str2, num4, list2, str3);
    }

    public final VKRequest<NewsfeedGetResponse> newsfeedGet(List<? extends NewsfeedFilters> filters, Boolean returnBanned, Integer startTime, Integer endTime, Integer maxPhotos, String sourceIds, String startFrom, Integer count, List<? extends BaseUserGroupFields> fields, String section) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.get", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda11
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGet$lambda$10(jsonElement);
            }
        });
        ArrayList arrayList2 = null;
        if (filters != null) {
            List<? extends NewsfeedFilters> list = filters;
            ArrayList arrayList3 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList3.add(((NewsfeedFilters) it.next()).getValue());
            }
            arrayList = arrayList3;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam("filters", (Iterable<?>) arrayList);
        }
        if (returnBanned != null) {
            newApiRequest.addParam("return_banned", returnBanned.booleanValue());
        }
        if (startTime != null) {
            newApiRequest.addParam("start_time", startTime.intValue());
        }
        if (endTime != null) {
            newApiRequest.addParam(SDKConstants.PARAM_TOURNAMENTS_END_TIME, endTime.intValue());
        }
        if (maxPhotos != null) {
            newApiRequest.addParam("max_photos", maxPhotos.intValue());
        }
        if (sourceIds != null) {
            newApiRequest.addParam("source_ids", sourceIds);
        }
        if (startFrom != null) {
            newApiRequest.addParam("start_from", startFrom);
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (fields != null) {
            List<? extends BaseUserGroupFields> list2 = fields;
            ArrayList arrayList4 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list2, 10));
            Iterator<T> it2 = list2.iterator();
            while (it2.hasNext()) {
                arrayList4.add(((BaseUserGroupFields) it2.next()).getValue());
            }
            arrayList2 = arrayList4;
        }
        if (arrayList2 != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList2);
        }
        if (section != null) {
            newApiRequest.addParam("section", section);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final NewsfeedGetResponse newsfeedGet$lambda$10(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGetBanned$default(NewsfeedService newsfeedService, List list, NewsfeedGetBannedNameCase newsfeedGetBannedNameCase, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            newsfeedGetBannedNameCase = null;
        }
        return newsfeedService.newsfeedGetBanned(list, newsfeedGetBannedNameCase);
    }

    public final VKRequest<NewsfeedGetBannedResponse> newsfeedGetBanned(List<? extends UsersFields> fields, NewsfeedGetBannedNameCase nameCase) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getBanned", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda10
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetBanned$lambda$24(jsonElement);
            }
        });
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
    public static final NewsfeedGetBannedResponse newsfeedGetBanned$lambda$24(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetBannedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetBannedResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGetBannedExtended$default(NewsfeedService newsfeedService, List list, NewsfeedGetBannedExtendedNameCase newsfeedGetBannedExtendedNameCase, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            newsfeedGetBannedExtendedNameCase = null;
        }
        return newsfeedService.newsfeedGetBannedExtended(list, newsfeedGetBannedExtendedNameCase);
    }

    public final VKRequest<NewsfeedGetBannedExtendedResponse> newsfeedGetBannedExtended(List<? extends UsersFields> fields, NewsfeedGetBannedExtendedNameCase nameCase) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getBanned", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetBannedExtended$lambda$29(jsonElement);
            }
        });
        newApiRequest.addParam("extended", true);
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
    public static final NewsfeedGetBannedExtendedResponse newsfeedGetBannedExtended$lambda$29(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetBannedExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetBannedExtendedResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGetComments$default(NewsfeedService newsfeedService, Integer num, List list, String str, Integer num2, Integer num3, Integer num4, String str2, List list2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            list = null;
        }
        if ((i & 4) != 0) {
            str = null;
        }
        if ((i & 8) != 0) {
            num2 = null;
        }
        if ((i & 16) != 0) {
            num3 = null;
        }
        if ((i & 32) != 0) {
            num4 = null;
        }
        if ((i & 64) != 0) {
            str2 = null;
        }
        if ((i & 128) != 0) {
            list2 = null;
        }
        return newsfeedService.newsfeedGetComments(num, list, str, num2, num3, num4, str2, list2);
    }

    public final VKRequest<NewsfeedGetCommentsResponse> newsfeedGetComments(Integer count, List<? extends NewsfeedCommentsFilters> filters, String reposts, Integer startTime, Integer endTime, Integer lastCommentsCount, String startFrom, List<? extends BaseUserGroupFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getComments", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda15
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetComments$lambda$34(jsonElement);
            }
        });
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        ArrayList arrayList2 = null;
        if (filters != null) {
            List<? extends NewsfeedCommentsFilters> list = filters;
            ArrayList arrayList3 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList3.add(((NewsfeedCommentsFilters) it.next()).getValue());
            }
            arrayList = arrayList3;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam("filters", (Iterable<?>) arrayList);
        }
        if (reposts != null) {
            newApiRequest.addParam("reposts", reposts);
        }
        if (startTime != null) {
            newApiRequest.addParam("start_time", startTime.intValue());
        }
        if (endTime != null) {
            newApiRequest.addParam(SDKConstants.PARAM_TOURNAMENTS_END_TIME, endTime.intValue());
        }
        if (lastCommentsCount != null) {
            newApiRequest.addParam("last_comments_count", lastCommentsCount.intValue());
        }
        if (startFrom != null) {
            newApiRequest.addParam("start_from", startFrom);
        }
        if (fields != null) {
            List<? extends BaseUserGroupFields> list2 = fields;
            ArrayList arrayList4 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list2, 10));
            Iterator<T> it2 = list2.iterator();
            while (it2.hasNext()) {
                arrayList4.add(((BaseUserGroupFields) it2.next()).getValue());
            }
            arrayList2 = arrayList4;
        }
        if (arrayList2 != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList2);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final NewsfeedGetCommentsResponse newsfeedGetComments$lambda$34(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetCommentsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetCommentsResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGetLists$default(NewsfeedService newsfeedService, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        return newsfeedService.newsfeedGetLists(list);
    }

    public final VKRequest<NewsfeedGetListsResponse> newsfeedGetLists(List<Integer> listIds) {
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getLists", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda17
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetLists$lambda$46(jsonElement);
            }
        });
        if (listIds != null) {
            newApiRequest.addParam("list_ids", listIds);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final NewsfeedGetListsResponse newsfeedGetLists$lambda$46(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetListsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetListsResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGetListsExtended$default(NewsfeedService newsfeedService, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        return newsfeedService.newsfeedGetListsExtended(list);
    }

    public final VKRequest<NewsfeedGetListsExtendedResponse> newsfeedGetListsExtended(List<Integer> listIds) {
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getLists", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetListsExtended$lambda$49(jsonElement);
            }
        });
        if (listIds != null) {
            newApiRequest.addParam("list_ids", listIds);
        }
        newApiRequest.addParam("extended", true);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final NewsfeedGetListsExtendedResponse newsfeedGetListsExtended$lambda$49(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetListsExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetListsExtendedResponse.class);
    }

    public static /* synthetic */ VKRequest newsfeedGetMentions$default(NewsfeedService newsfeedService, UserId userId, Integer num, Integer num2, Integer num3, Integer num4, int i, Object obj) {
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
        if ((i & 16) != 0) {
            num4 = null;
        }
        return newsfeedService.newsfeedGetMentions(userId, num, num2, num3, num4);
    }

    public final VKRequest<NewsfeedGetMentionsResponse> newsfeedGetMentions(UserId ownerId, Integer startTime, Integer endTime, Integer offset, Integer count) {
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getMentions", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetMentions$lambda$52(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (startTime != null) {
            newApiRequest.addParam("start_time", startTime.intValue());
        }
        if (endTime != null) {
            newApiRequest.addParam(SDKConstants.PARAM_TOURNAMENTS_END_TIME, endTime.intValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final NewsfeedGetMentionsResponse newsfeedGetMentions$lambda$52(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetMentionsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetMentionsResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGetRecommended$default(NewsfeedService newsfeedService, Integer num, Integer num2, Integer num3, String str, Integer num4, List list, int i, Object obj) {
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
            str = null;
        }
        if ((i & 16) != 0) {
            num4 = null;
        }
        if ((i & 32) != 0) {
            list = null;
        }
        return newsfeedService.newsfeedGetRecommended(num, num2, num3, str, num4, list);
    }

    public final VKRequest<NewsfeedGetRecommendedResponse> newsfeedGetRecommended(Integer startTime, Integer endTime, Integer maxPhotos, String startFrom, Integer count, List<? extends BaseUserGroupFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getRecommended", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetRecommended$lambda$59(jsonElement);
            }
        });
        if (startTime != null) {
            newApiRequest.addParam("start_time", startTime.intValue());
        }
        if (endTime != null) {
            newApiRequest.addParam(SDKConstants.PARAM_TOURNAMENTS_END_TIME, endTime.intValue());
        }
        if (maxPhotos != null) {
            newApiRequest.addParam("max_photos", maxPhotos.intValue());
        }
        if (startFrom != null) {
            newApiRequest.addParam("start_from", startFrom);
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (fields != null) {
            List<? extends BaseUserGroupFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((BaseUserGroupFields) it.next()).getValue());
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
    public static final NewsfeedGetRecommendedResponse newsfeedGetRecommended$lambda$59(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetRecommendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetRecommendedResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedGetSuggestedSources$default(NewsfeedService newsfeedService, Integer num, Integer num2, Boolean bool, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        if ((i & 4) != 0) {
            bool = null;
        }
        if ((i & 8) != 0) {
            list = null;
        }
        return newsfeedService.newsfeedGetSuggestedSources(num, num2, bool, list);
    }

    public final VKRequest<NewsfeedGetSuggestedSourcesResponse> newsfeedGetSuggestedSources(Integer offset, Integer count, Boolean shuffle, List<? extends BaseUserGroupFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.getSuggestedSources", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda9
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedGetSuggestedSources$lambda$68(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (shuffle != null) {
            newApiRequest.addParam("shuffle", shuffle.booleanValue());
        }
        if (fields != null) {
            List<? extends BaseUserGroupFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((BaseUserGroupFields) it.next()).getValue());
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
    public static final NewsfeedGetSuggestedSourcesResponse newsfeedGetSuggestedSources$lambda$68(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedGetSuggestedSourcesResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedGetSuggestedSourcesResponse.class);
    }

    public static /* synthetic */ VKRequest newsfeedIgnoreItem$default(NewsfeedService newsfeedService, String str, UserId userId, Integer num, int i, Object obj) {
        if ((i & 2) != 0) {
            userId = null;
        }
        if ((i & 4) != 0) {
            num = null;
        }
        return newsfeedService.newsfeedIgnoreItem(str, userId, num);
    }

    public final VKRequest<BaseOkResponse> newsfeedIgnoreItem(String type, UserId ownerId, Integer itemId) {
        Intrinsics.checkNotNullParameter(type, "type");
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.ignoreItem", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedIgnoreItem$lambda$75(jsonElement);
            }
        });
        newApiRequest.addParam("type", type);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (itemId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.ITEM_ID, itemId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse newsfeedIgnoreItem$lambda$75(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedSaveList$default(NewsfeedService newsfeedService, String str, Integer num, List list, Boolean bool, int i, Object obj) {
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            list = null;
        }
        if ((i & 8) != 0) {
            bool = null;
        }
        return newsfeedService.newsfeedSaveList(str, num, list, bool);
    }

    public final VKRequest<Integer> newsfeedSaveList(String title, Integer listId, List<Integer> sourceIds, Boolean noReposts) {
        Intrinsics.checkNotNullParameter(title, "title");
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.saveList", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedSaveList$lambda$79(jsonElement);
            }
        });
        newApiRequest.addParam("title", title);
        if (listId != null) {
            newApiRequest.addParam("list_id", listId.intValue());
        }
        if (sourceIds != null) {
            newApiRequest.addParam("source_ids", sourceIds);
        }
        if (noReposts != null) {
            newApiRequest.addParam("no_reposts", noReposts.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer newsfeedSaveList$lambda$79(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedSearch$default(NewsfeedService newsfeedService, String str, Integer num, Float f, Float f2, Integer num2, Integer num3, String str2, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            f = null;
        }
        if ((i & 8) != 0) {
            f2 = null;
        }
        if ((i & 16) != 0) {
            num2 = null;
        }
        if ((i & 32) != 0) {
            num3 = null;
        }
        if ((i & 64) != 0) {
            str2 = null;
        }
        if ((i & 128) != 0) {
            list = null;
        }
        return newsfeedService.newsfeedSearch(str, num, f, f2, num2, num3, str2, list);
    }

    public final VKRequest<NewsfeedSearchResponse> newsfeedSearch(String q, Integer count, Float latitude, Float longitude, Integer startTime, Integer endTime, String startFrom, List<? extends BaseUserGroupFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.search", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda12
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedSearch$lambda$84(jsonElement);
            }
        });
        if (q != null) {
            newApiRequest.addParam(SetUserPositionRequest.KEY_PLUS_ITEM_LIST, q);
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (latitude != null) {
            newApiRequest.addParam("latitude", latitude.floatValue());
        }
        if (longitude != null) {
            newApiRequest.addParam("longitude", longitude.floatValue());
        }
        if (startTime != null) {
            newApiRequest.addParam("start_time", startTime.intValue());
        }
        if (endTime != null) {
            newApiRequest.addParam(SDKConstants.PARAM_TOURNAMENTS_END_TIME, endTime.intValue());
        }
        if (startFrom != null) {
            newApiRequest.addParam("start_from", startFrom);
        }
        if (fields != null) {
            List<? extends BaseUserGroupFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((BaseUserGroupFields) it.next()).getValue());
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
    public static final NewsfeedSearchResponse newsfeedSearch$lambda$84(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedSearchResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedSearchResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest newsfeedSearchExtended$default(NewsfeedService newsfeedService, String str, Integer num, Float f, Float f2, Integer num2, Integer num3, String str2, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            f = null;
        }
        if ((i & 8) != 0) {
            f2 = null;
        }
        if ((i & 16) != 0) {
            num2 = null;
        }
        if ((i & 32) != 0) {
            num3 = null;
        }
        if ((i & 64) != 0) {
            str2 = null;
        }
        if ((i & 128) != 0) {
            list = null;
        }
        return newsfeedService.newsfeedSearchExtended(str, num, f, f2, num2, num3, str2, list);
    }

    public final VKRequest<NewsfeedSearchExtendedResponse> newsfeedSearchExtended(String q, Integer count, Float latitude, Float longitude, Integer startTime, Integer endTime, String startFrom, List<? extends BaseUserGroupFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.search", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda14
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedSearchExtended$lambda$95(jsonElement);
            }
        });
        if (q != null) {
            newApiRequest.addParam(SetUserPositionRequest.KEY_PLUS_ITEM_LIST, q);
        }
        newApiRequest.addParam("extended", true);
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (latitude != null) {
            newApiRequest.addParam("latitude", latitude.floatValue());
        }
        if (longitude != null) {
            newApiRequest.addParam("longitude", longitude.floatValue());
        }
        if (startTime != null) {
            newApiRequest.addParam("start_time", startTime.intValue());
        }
        if (endTime != null) {
            newApiRequest.addParam(SDKConstants.PARAM_TOURNAMENTS_END_TIME, endTime.intValue());
        }
        if (startFrom != null) {
            newApiRequest.addParam("start_from", startFrom);
        }
        if (fields != null) {
            List<? extends BaseUserGroupFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((BaseUserGroupFields) it.next()).getValue());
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
    public static final NewsfeedSearchExtendedResponse newsfeedSearchExtended$lambda$95(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (NewsfeedSearchExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, NewsfeedSearchExtendedResponse.class);
    }

    public static /* synthetic */ VKRequest newsfeedUnignoreItem$default(NewsfeedService newsfeedService, String str, UserId userId, int i, String str2, int i2, Object obj) {
        if ((i2 & 8) != 0) {
            str2 = null;
        }
        return newsfeedService.newsfeedUnignoreItem(str, userId, i, str2);
    }

    public final VKRequest<BaseOkResponse> newsfeedUnignoreItem(String type, UserId ownerId, int itemId, String trackCode) {
        Intrinsics.checkNotNullParameter(type, "type");
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.unignoreItem", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedUnignoreItem$lambda$106(jsonElement);
            }
        });
        newApiRequest.addParam("type", type);
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam(FirebaseAnalytics.Param.ITEM_ID, itemId);
        if (trackCode != null) {
            newApiRequest.addParam("track_code", trackCode);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse newsfeedUnignoreItem$lambda$106(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest newsfeedUnsubscribe$default(NewsfeedService newsfeedService, NewsfeedUnsubscribeType newsfeedUnsubscribeType, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            userId = null;
        }
        return newsfeedService.newsfeedUnsubscribe(newsfeedUnsubscribeType, i, userId);
    }

    public final VKRequest<BaseOkResponse> newsfeedUnsubscribe(NewsfeedUnsubscribeType type, int itemId, UserId ownerId) {
        Intrinsics.checkNotNullParameter(type, "type");
        NewApiRequest newApiRequest = new NewApiRequest("newsfeed.unsubscribe", new ApiResponseParser() { // from class: com.vk.sdk.api.newsfeed.NewsfeedService$$ExternalSyntheticLambda16
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return NewsfeedService.newsfeedUnsubscribe$lambda$109(jsonElement);
            }
        });
        newApiRequest.addParam("type", type.getValue());
        newApiRequest.addParam(FirebaseAnalytics.Param.ITEM_ID, itemId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse newsfeedUnsubscribe$lambda$109(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
