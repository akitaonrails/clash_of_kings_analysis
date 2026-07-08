package com.vk.sdk.api.docs;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.base.dto.BaseUploadServer;
import com.vk.sdk.api.docs.dto.DocsDoc;
import com.vk.sdk.api.docs.dto.DocsGetMessagesUploadServerType;
import com.vk.sdk.api.docs.dto.DocsGetResponse;
import com.vk.sdk.api.docs.dto.DocsGetType;
import com.vk.sdk.api.docs.dto.DocsGetTypesResponse;
import com.vk.sdk.api.docs.dto.DocsSaveResponse;
import com.vk.sdk.api.docs.dto.DocsSearchResponse;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;
import sfs2x.client.requests.mmo.SetUserPositionRequest;

/* JADX INFO: compiled from: DocsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000t\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010 \n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0004\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J(\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\u00052\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\nJ\u001c\u0010\u000b\u001a\b\u0012\u0004\u0012\u00020\f0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\u0005J6\u0010\r\u001a\b\u0012\u0004\u0012\u00020\f0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\u00052\u0006\u0010\u000e\u001a\u00020\n2\u0010\b\u0002\u0010\u000f\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\u0010JM\u0010\u0011\u001a\b\u0012\u0004\u0012\u00020\u00120\u00042\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00162\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010\u0019J1\u0010\u001a\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u001b0\u00100\u00042\f\u0010\u001c\u001a\b\u0012\u0004\u0012\u00020\n0\u00102\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010\u001dJ)\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\u001f0\u00042\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010 2\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\"J\u0014\u0010#\u001a\b\u0012\u0004\u0012\u00020$0\u00042\u0006\u0010\u0006\u001a\u00020\u0007J\u0018\u0010%\u001a\b\u0012\u0004\u0012\u00020\u001f0\u00042\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u0007J\u001d\u0010'\u001a\b\u0012\u0004\u0012\u00020\u001f0\u00042\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010(J=\u0010)\u001a\b\u0012\u0004\u0012\u00020*0\u00042\u0006\u0010+\u001a\u00020\n2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010,JI\u0010-\u001a\b\u0012\u0004\u0012\u00020.0\u00042\u0006\u0010/\u001a\u00020\n2\n\b\u0002\u00100\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u00101¨\u00062"}, d2 = {"Lcom/vk/sdk/api/docs/DocsService;", "", "()V", "docsAdd", "Lcom/vk/api/sdk/requests/VKRequest;", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "docId", "accessKey", "", "docsDelete", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "docsEdit", "title", "tags", "", "docsGet", "Lcom/vk/sdk/api/docs/dto/DocsGetResponse;", "count", "offset", "type", "Lcom/vk/sdk/api/docs/dto/DocsGetType;", "returnTags", "", "(Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/docs/dto/DocsGetType;Lcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "docsGetById", "Lcom/vk/sdk/api/docs/dto/DocsDoc;", "docs", "(Ljava/util/List;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "docsGetMessagesUploadServer", "Lcom/vk/sdk/api/base/dto/BaseUploadServer;", "Lcom/vk/sdk/api/docs/dto/DocsGetMessagesUploadServerType;", "peerId", "(Lcom/vk/sdk/api/docs/dto/DocsGetMessagesUploadServerType;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "docsGetTypes", "Lcom/vk/sdk/api/docs/dto/DocsGetTypesResponse;", "docsGetUploadServer", "groupId", "docsGetWallUploadServer", "(Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "docsSave", "Lcom/vk/sdk/api/docs/dto/DocsSaveResponse;", "file", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "docsSearch", "Lcom/vk/sdk/api/docs/dto/DocsSearchResponse;", SetUserPositionRequest.KEY_PLUS_ITEM_LIST, "searchOwn", "(Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class DocsService {
    public static /* synthetic */ VKRequest docsAdd$default(DocsService docsService, UserId userId, int i, String str, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            str = null;
        }
        return docsService.docsAdd(userId, i, str);
    }

    public final VKRequest<Integer> docsAdd(UserId ownerId, int docId, String accessKey) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("docs.add", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda9
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsAdd$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("doc_id", docId);
        if (accessKey != null) {
            newApiRequest.addParam("access_key", accessKey);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer docsAdd$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }

    public final VKRequest<BaseOkResponse> docsDelete(UserId ownerId, int docId) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("docs.delete", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsDelete$lambda$3(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("doc_id", docId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse docsDelete$lambda$3(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest docsEdit$default(DocsService docsService, UserId userId, int i, String str, List list, int i2, Object obj) {
        if ((i2 & 8) != 0) {
            list = null;
        }
        return docsService.docsEdit(userId, i, str, list);
    }

    public final VKRequest<BaseOkResponse> docsEdit(UserId ownerId, int docId, String title, List<String> tags) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(title, "title");
        NewApiRequest newApiRequest = new NewApiRequest("docs.edit", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsEdit$lambda$5(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("doc_id", docId);
        newApiRequest.addParam("title", title);
        if (tags != null) {
            newApiRequest.addParam("tags", tags);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse docsEdit$lambda$5(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest docsGet$default(DocsService docsService, Integer num, Integer num2, DocsGetType docsGetType, UserId userId, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        if ((i & 4) != 0) {
            docsGetType = null;
        }
        if ((i & 8) != 0) {
            userId = null;
        }
        if ((i & 16) != 0) {
            bool = null;
        }
        return docsService.docsGet(num, num2, docsGetType, userId, bool);
    }

    public final VKRequest<DocsGetResponse> docsGet(Integer count, Integer offset, DocsGetType type, UserId ownerId, Boolean returnTags) {
        NewApiRequest newApiRequest = new NewApiRequest("docs.get", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda10
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsGet$lambda$8(jsonElement);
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
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (returnTags != null) {
            newApiRequest.addParam("return_tags", returnTags.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final DocsGetResponse docsGet$lambda$8(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (DocsGetResponse) GsonHolder.INSTANCE.getGson().fromJson(it, DocsGetResponse.class);
    }

    public static /* synthetic */ VKRequest docsGetById$default(DocsService docsService, List list, Boolean bool, int i, Object obj) {
        if ((i & 2) != 0) {
            bool = null;
        }
        return docsService.docsGetById(list, bool);
    }

    public final VKRequest<List<DocsDoc>> docsGetById(List<String> docs, Boolean returnTags) {
        Intrinsics.checkNotNullParameter(docs, "docs");
        NewApiRequest newApiRequest = new NewApiRequest("docs.getById", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsGetById$lambda$15(jsonElement);
            }
        });
        newApiRequest.addParam("docs", docs);
        if (returnTags != null) {
            newApiRequest.addParam("return_tags", returnTags.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List docsGetById$lambda$15(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends DocsDoc>>() { // from class: com.vk.sdk.api.docs.DocsService$docsGetById$1$typeToken$1
        }.getType());
    }

    public static /* synthetic */ VKRequest docsGetMessagesUploadServer$default(DocsService docsService, DocsGetMessagesUploadServerType docsGetMessagesUploadServerType, Integer num, int i, Object obj) {
        if ((i & 1) != 0) {
            docsGetMessagesUploadServerType = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        return docsService.docsGetMessagesUploadServer(docsGetMessagesUploadServerType, num);
    }

    public final VKRequest<BaseUploadServer> docsGetMessagesUploadServer(DocsGetMessagesUploadServerType type, Integer peerId) {
        NewApiRequest newApiRequest = new NewApiRequest("docs.getMessagesUploadServer", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsGetMessagesUploadServer$lambda$18(jsonElement);
            }
        });
        if (type != null) {
            newApiRequest.addParam("type", type.getValue());
        }
        if (peerId != null) {
            newApiRequest.addParam("peer_id", peerId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseUploadServer docsGetMessagesUploadServer$lambda$18(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseUploadServer) GsonHolder.INSTANCE.getGson().fromJson(it, BaseUploadServer.class);
    }

    public final VKRequest<DocsGetTypesResponse> docsGetTypes(UserId ownerId) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("docs.getTypes", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsGetTypes$lambda$22(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final DocsGetTypesResponse docsGetTypes$lambda$22(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (DocsGetTypesResponse) GsonHolder.INSTANCE.getGson().fromJson(it, DocsGetTypesResponse.class);
    }

    public static /* synthetic */ VKRequest docsGetUploadServer$default(DocsService docsService, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        return docsService.docsGetUploadServer(userId);
    }

    public final VKRequest<BaseUploadServer> docsGetUploadServer(UserId groupId) {
        NewApiRequest newApiRequest = new NewApiRequest("docs.getUploadServer", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsGetUploadServer$lambda$24(jsonElement);
            }
        });
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseUploadServer docsGetUploadServer$lambda$24(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseUploadServer) GsonHolder.INSTANCE.getGson().fromJson(it, BaseUploadServer.class);
    }

    public static /* synthetic */ VKRequest docsGetWallUploadServer$default(DocsService docsService, Integer num, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        return docsService.docsGetWallUploadServer(num);
    }

    public final VKRequest<BaseUploadServer> docsGetWallUploadServer(Integer groupId) {
        NewApiRequest newApiRequest = new NewApiRequest("docs.getWallUploadServer", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsGetWallUploadServer$lambda$27(jsonElement);
            }
        });
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseUploadServer docsGetWallUploadServer$lambda$27(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseUploadServer) GsonHolder.INSTANCE.getGson().fromJson(it, BaseUploadServer.class);
    }

    public static /* synthetic */ VKRequest docsSave$default(DocsService docsService, String str, String str2, String str3, Boolean bool, int i, Object obj) {
        if ((i & 2) != 0) {
            str2 = null;
        }
        if ((i & 4) != 0) {
            str3 = null;
        }
        if ((i & 8) != 0) {
            bool = null;
        }
        return docsService.docsSave(str, str2, str3, bool);
    }

    public final VKRequest<DocsSaveResponse> docsSave(String file, String title, String tags, Boolean returnTags) {
        Intrinsics.checkNotNullParameter(file, "file");
        NewApiRequest newApiRequest = new NewApiRequest("docs.save", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsSave$lambda$30(jsonElement);
            }
        });
        newApiRequest.addParam("file", file);
        if (title != null) {
            newApiRequest.addParam("title", title);
        }
        if (tags != null) {
            newApiRequest.addParam("tags", tags);
        }
        if (returnTags != null) {
            newApiRequest.addParam("return_tags", returnTags.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final DocsSaveResponse docsSave$lambda$30(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (DocsSaveResponse) GsonHolder.INSTANCE.getGson().fromJson(it, DocsSaveResponse.class);
    }

    public final VKRequest<DocsSearchResponse> docsSearch(String q, Boolean searchOwn, Integer count, Integer offset, Boolean returnTags) {
        Intrinsics.checkNotNullParameter(q, "q");
        NewApiRequest newApiRequest = new NewApiRequest("docs.search", new ApiResponseParser() { // from class: com.vk.sdk.api.docs.DocsService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DocsService.docsSearch$lambda$35(jsonElement);
            }
        });
        newApiRequest.addParam(SetUserPositionRequest.KEY_PLUS_ITEM_LIST, q);
        if (searchOwn != null) {
            newApiRequest.addParam("search_own", searchOwn.booleanValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (returnTags != null) {
            newApiRequest.addParam("return_tags", returnTags.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final DocsSearchResponse docsSearch$lambda$35(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (DocsSearchResponse) GsonHolder.INSTANCE.getGson().fromJson(it, DocsSearchResponse.class);
    }
}
