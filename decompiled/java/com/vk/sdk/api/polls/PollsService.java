package com.vk.sdk.api.polls;

import com.facebook.GraphRequest;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.base.dto.BaseUploadServer;
import com.vk.sdk.api.polls.dto.PollsBackground;
import com.vk.sdk.api.polls.dto.PollsCreateBackgroundId;
import com.vk.sdk.api.polls.dto.PollsEditBackgroundId;
import com.vk.sdk.api.polls.dto.PollsGetByIdNameCase;
import com.vk.sdk.api.polls.dto.PollsGetVotersNameCase;
import com.vk.sdk.api.polls.dto.PollsPoll;
import com.vk.sdk.api.polls.dto.PollsVoters;
import com.vk.sdk.api.users.dto.UsersFields;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PollsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0080\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0007\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J?\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\f\u0010\b\u001a\b\u0012\u0004\u0012\u00020\u00070\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r¢\u0006\u0002\u0010\u000eJ\u0089\u0001\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\u00100\u00042\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u001a2\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\r¢\u0006\u0002\u0010\u001cJ9\u0010\u001d\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u001e\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r¢\u0006\u0002\u0010\u001fJy\u0010 \u001a\b\u0012\u0004\u0012\u00020!0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010#\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010$¢\u0006\u0002\u0010%J\u0012\u0010&\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020'0\t0\u0004J[\u0010(\u001a\b\u0012\u0004\u0012\u00020\u00100\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010*\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\t2\n\b\u0002\u0010+\u001a\u0004\u0018\u00010,¢\u0006\u0002\u0010-J\u0018\u0010.\u001a\b\u0012\u0004\u0012\u00020/0\u00042\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000bJ\u0087\u0001\u00100\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u0002010\t0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\f\u0010\b\u001a\b\u0012\u0004\u0012\u00020\u00070\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u00102\u001a\u0004\u0018\u00010\r2\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010*\u001a\n\u0012\u0004\u0012\u000205\u0018\u00010\t2\n\b\u0002\u0010+\u001a\u0004\u0018\u000106¢\u0006\u0002\u00107J\u001c\u00108\u001a\b\u0012\u0004\u0012\u00020'0\u00042\u0006\u00109\u001a\u00020\u00122\u0006\u0010:\u001a\u00020\u0012¨\u0006;"}, d2 = {"Lcom/vk/sdk/api/polls/PollsService;", "", "()V", "pollsAddVote", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "pollId", "", "answerIds", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "isBoard", "", "(ILjava/util/List;Lcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "pollsCreate", "Lcom/vk/sdk/api/polls/dto/PollsPoll;", "question", "", "isAnonymous", "isMultiple", "endDate", "appId", "addAnswers", "photoId", "backgroundId", "Lcom/vk/sdk/api/polls/dto/PollsCreateBackgroundId;", "disableUnvote", "(Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/sdk/api/polls/dto/PollsCreateBackgroundId;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "pollsDeleteVote", "answerId", "(IILcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "pollsEdit", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "editAnswers", "deleteAnswers", "Lcom/vk/sdk/api/polls/dto/PollsEditBackgroundId;", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/polls/dto/PollsEditBackgroundId;)Lcom/vk/api/sdk/requests/VKRequest;", "pollsGetBackgrounds", "Lcom/vk/sdk/api/polls/dto/PollsBackground;", "pollsGetById", "friendsCount", GraphRequest.FIELDS_PARAM, "nameCase", "Lcom/vk/sdk/api/polls/dto/PollsGetByIdNameCase;", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/polls/dto/PollsGetByIdNameCase;)Lcom/vk/api/sdk/requests/VKRequest;", "pollsGetPhotoUploadServer", "Lcom/vk/sdk/api/base/dto/BaseUploadServer;", "pollsGetVoters", "Lcom/vk/sdk/api/polls/dto/PollsVoters;", "friendsOnly", "offset", "count", "Lcom/vk/sdk/api/users/dto/UsersFields;", "Lcom/vk/sdk/api/polls/dto/PollsGetVotersNameCase;", "(ILjava/util/List;Lcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/polls/dto/PollsGetVotersNameCase;)Lcom/vk/api/sdk/requests/VKRequest;", "pollsSavePhoto", "photo", "hash", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class PollsService {
    public static /* synthetic */ VKRequest pollsAddVote$default(PollsService pollsService, int i, List list, UserId userId, Boolean bool, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            userId = null;
        }
        if ((i2 & 8) != 0) {
            bool = null;
        }
        return pollsService.pollsAddVote(i, list, userId, bool);
    }

    public final VKRequest<BaseBoolInt> pollsAddVote(int pollId, List<Integer> answerIds, UserId ownerId, Boolean isBoard) {
        Intrinsics.checkNotNullParameter(answerIds, "answerIds");
        NewApiRequest newApiRequest = new NewApiRequest("polls.addVote", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsAddVote$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("poll_id", pollId);
        newApiRequest.addParam("answer_ids", answerIds);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (isBoard != null) {
            newApiRequest.addParam("is_board", isBoard.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt pollsAddVote$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public static /* synthetic */ VKRequest pollsCreate$default(PollsService pollsService, String str, Boolean bool, Boolean bool2, Integer num, UserId userId, Integer num2, String str2, Integer num3, PollsCreateBackgroundId pollsCreateBackgroundId, Boolean bool3, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            bool = null;
        }
        if ((i & 4) != 0) {
            bool2 = null;
        }
        if ((i & 8) != 0) {
            num = null;
        }
        if ((i & 16) != 0) {
            userId = null;
        }
        if ((i & 32) != 0) {
            num2 = null;
        }
        if ((i & 64) != 0) {
            str2 = null;
        }
        if ((i & 128) != 0) {
            num3 = null;
        }
        if ((i & 256) != 0) {
            pollsCreateBackgroundId = null;
        }
        if ((i & 512) != 0) {
            bool3 = null;
        }
        return pollsService.pollsCreate(str, bool, bool2, num, userId, num2, str2, num3, pollsCreateBackgroundId, bool3);
    }

    public final VKRequest<PollsPoll> pollsCreate(String question, Boolean isAnonymous, Boolean isMultiple, Integer endDate, UserId ownerId, Integer appId, String addAnswers, Integer photoId, PollsCreateBackgroundId backgroundId, Boolean disableUnvote) {
        NewApiRequest newApiRequest = new NewApiRequest("polls.create", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsCreate$lambda$4(jsonElement);
            }
        });
        if (question != null) {
            newApiRequest.addParam("question", question);
        }
        if (isAnonymous != null) {
            newApiRequest.addParam("is_anonymous", isAnonymous.booleanValue());
        }
        if (isMultiple != null) {
            newApiRequest.addParam("is_multiple", isMultiple.booleanValue());
        }
        if (endDate != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.END_DATE, endDate.intValue());
        }
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (appId != null) {
            newApiRequest.addParam("app_id", appId.intValue());
        }
        if (addAnswers != null) {
            newApiRequest.addParam("add_answers", addAnswers);
        }
        if (photoId != null) {
            newApiRequest.addParam("photo_id", photoId.intValue());
        }
        if (backgroundId != null) {
            newApiRequest.addParam("background_id", backgroundId.getValue());
        }
        if (disableUnvote != null) {
            newApiRequest.addParam("disable_unvote", disableUnvote.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PollsPoll pollsCreate$lambda$4(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PollsPoll) GsonHolder.INSTANCE.getGson().fromJson(it, PollsPoll.class);
    }

    public static /* synthetic */ VKRequest pollsDeleteVote$default(PollsService pollsService, int i, int i2, UserId userId, Boolean bool, int i3, Object obj) {
        if ((i3 & 4) != 0) {
            userId = null;
        }
        if ((i3 & 8) != 0) {
            bool = null;
        }
        return pollsService.pollsDeleteVote(i, i2, userId, bool);
    }

    public final VKRequest<BaseBoolInt> pollsDeleteVote(int pollId, int answerId, UserId ownerId, Boolean isBoard) {
        NewApiRequest newApiRequest = new NewApiRequest("polls.deleteVote", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsDeleteVote$lambda$16(jsonElement);
            }
        });
        newApiRequest.addParam("poll_id", pollId);
        newApiRequest.addParam("answer_id", answerId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (isBoard != null) {
            newApiRequest.addParam("is_board", isBoard.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt pollsDeleteVote$lambda$16(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public final VKRequest<BaseOkResponse> pollsEdit(int pollId, UserId ownerId, String question, String addAnswers, String editAnswers, String deleteAnswers, Integer endDate, Integer photoId, PollsEditBackgroundId backgroundId) {
        NewApiRequest newApiRequest = new NewApiRequest("polls.edit", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsEdit$lambda$20(jsonElement);
            }
        });
        newApiRequest.addParam("poll_id", pollId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (question != null) {
            newApiRequest.addParam("question", question);
        }
        if (addAnswers != null) {
            newApiRequest.addParam("add_answers", addAnswers);
        }
        if (editAnswers != null) {
            newApiRequest.addParam("edit_answers", editAnswers);
        }
        if (deleteAnswers != null) {
            newApiRequest.addParam("delete_answers", deleteAnswers);
        }
        if (endDate != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.END_DATE, endDate.intValue());
        }
        if (photoId != null) {
            newApiRequest.addParam("photo_id", photoId.intValue());
        }
        if (backgroundId != null) {
            newApiRequest.addParam("background_id", backgroundId.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse pollsEdit$lambda$20(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<List<PollsBackground>> pollsGetBackgrounds() {
        return new NewApiRequest("polls.getBackgrounds", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsGetBackgrounds$lambda$30(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List pollsGetBackgrounds$lambda$30(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends PollsBackground>>() { // from class: com.vk.sdk.api.polls.PollsService$pollsGetBackgrounds$1$typeToken$1
        }.getType());
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson…ckground>>(it, typeToken)");
        return (List) objFromJson;
    }

    public final VKRequest<PollsPoll> pollsGetById(int pollId, UserId ownerId, Boolean isBoard, Integer friendsCount, List<String> fields, PollsGetByIdNameCase nameCase) {
        NewApiRequest newApiRequest = new NewApiRequest("polls.getById", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsGetById$lambda$31(jsonElement);
            }
        });
        newApiRequest.addParam("poll_id", pollId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (isBoard != null) {
            newApiRequest.addParam("is_board", isBoard.booleanValue());
        }
        if (friendsCount != null) {
            newApiRequest.addParam("friends_count", friendsCount.intValue());
        }
        if (fields != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, fields);
        }
        if (nameCase != null) {
            newApiRequest.addParam("name_case", nameCase.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PollsPoll pollsGetById$lambda$31(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PollsPoll) GsonHolder.INSTANCE.getGson().fromJson(it, PollsPoll.class);
    }

    public static /* synthetic */ VKRequest pollsGetPhotoUploadServer$default(PollsService pollsService, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        return pollsService.pollsGetPhotoUploadServer(userId);
    }

    public final VKRequest<BaseUploadServer> pollsGetPhotoUploadServer(UserId ownerId) {
        NewApiRequest newApiRequest = new NewApiRequest("polls.getPhotoUploadServer", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsGetPhotoUploadServer$lambda$38(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseUploadServer pollsGetPhotoUploadServer$lambda$38(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseUploadServer) GsonHolder.INSTANCE.getGson().fromJson(it, BaseUploadServer.class);
    }

    public final VKRequest<List<PollsVoters>> pollsGetVoters(int pollId, List<Integer> answerIds, UserId ownerId, Boolean isBoard, Boolean friendsOnly, Integer offset, Integer count, List<? extends UsersFields> fields, PollsGetVotersNameCase nameCase) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(answerIds, "answerIds");
        NewApiRequest newApiRequest = new NewApiRequest("polls.getVoters", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsGetVoters$lambda$41(jsonElement);
            }
        });
        newApiRequest.addParam("poll_id", pollId);
        newApiRequest.addParam("answer_ids", answerIds);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (isBoard != null) {
            newApiRequest.addParam("is_board", isBoard.booleanValue());
        }
        if (friendsOnly != null) {
            newApiRequest.addParam("friends_only", friendsOnly.booleanValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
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
    public static final List pollsGetVoters$lambda$41(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends PollsVoters>>() { // from class: com.vk.sdk.api.polls.PollsService$pollsGetVoters$1$typeToken$1
        }.getType());
    }

    public final VKRequest<PollsBackground> pollsSavePhoto(String photo, String hash) {
        Intrinsics.checkNotNullParameter(photo, "photo");
        Intrinsics.checkNotNullParameter(hash, "hash");
        NewApiRequest newApiRequest = new NewApiRequest("polls.savePhoto", new ApiResponseParser() { // from class: com.vk.sdk.api.polls.PollsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PollsService.pollsSavePhoto$lambda$51(jsonElement);
            }
        });
        newApiRequest.addParam("photo", photo);
        newApiRequest.addParam("hash", hash);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PollsBackground pollsSavePhoto$lambda$51(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PollsBackground) GsonHolder.INSTANCE.getGson().fromJson(it, PollsBackground.class);
    }
}
