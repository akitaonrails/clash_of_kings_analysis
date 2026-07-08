package com.vk.sdk.api.pages;

import com.amazonaws.mobileconnectors.s3.transferutility.TransferTable;
import com.elex.chatservice.net.WebSocketManager;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.pages.dto.PagesSaveAccessEdit;
import com.vk.sdk.api.pages.dto.PagesSaveAccessView;
import com.vk.sdk.api.pages.dto.PagesWikipage;
import com.vk.sdk.api.pages.dto.PagesWikipageFull;
import com.vk.sdk.api.pages.dto.PagesWikipageHistory;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PagesService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000V\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0006\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u0014\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u0007Je\u0010\b\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u000f¢\u0006\u0002\u0010\u0014J2\u0010\u0015\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00170\u00160\u00042\u0006\u0010\f\u001a\u00020\r2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u000bJ\u001e\u0010\u001a\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u001b0\u00160\u00042\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000bJ=\u0010\u001c\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\u0006\u0010\u001d\u001a\u00020\r2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u000f¢\u0006\u0002\u0010\u001eJ \u0010\u001f\u001a\b\u0012\u0004\u0012\u00020\u00070\u00042\u0006\u0010 \u001a\u00020\u00072\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000bJM\u0010!\u001a\b\u0012\u0004\u0012\u00020\r0\u00042\n\b\u0002\u0010 \u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\"JD\u0010#\u001a\b\u0012\u0004\u0012\u00020\r0\u00042\u0006\u0010\f\u001a\u00020\r2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010$\u001a\u0004\u0018\u00010%2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010'¨\u0006("}, d2 = {"Lcom/vk/sdk/api/pages/PagesService;", "", "()V", "pagesClearCache", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "url", "", "pagesGet", "Lcom/vk/sdk/api/pages/dto/PagesWikipageFull;", "ownerId", "Lcom/vk/dto/common/id/UserId;", "pageId", "", WebSocketManager.GROUP_RANDOM_GLOBAL, "", "sitePreview", "title", "needSource", "needHtml", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "pagesGetHistory", "", "Lcom/vk/sdk/api/pages/dto/PagesWikipageHistory;", "groupId", "userId", "pagesGetTitles", "Lcom/vk/sdk/api/pages/dto/PagesWikipage;", "pagesGetVersion", "versionId", "(ILcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "pagesParseWiki", "text", "pagesSave", "(Ljava/lang/String;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;)Lcom/vk/api/sdk/requests/VKRequest;", "pagesSaveAccess", "view", "Lcom/vk/sdk/api/pages/dto/PagesSaveAccessView;", "edit", "Lcom/vk/sdk/api/pages/dto/PagesSaveAccessEdit;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class PagesService {
    public final VKRequest<BaseOkResponse> pagesClearCache(String url) {
        Intrinsics.checkNotNullParameter(url, "url");
        NewApiRequest newApiRequest = new NewApiRequest("pages.clearCache", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesClearCache$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("url", url);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse pagesClearCache$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest pagesGet$default(PagesService pagesService, UserId userId, Integer num, Boolean bool, Boolean bool2, String str, Boolean bool3, Boolean bool4, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            bool = null;
        }
        if ((i & 8) != 0) {
            bool2 = null;
        }
        if ((i & 16) != 0) {
            str = null;
        }
        if ((i & 32) != 0) {
            bool3 = null;
        }
        if ((i & 64) != 0) {
            bool4 = null;
        }
        return pagesService.pagesGet(userId, num, bool, bool2, str, bool3, bool4);
    }

    public final VKRequest<PagesWikipageFull> pagesGet(UserId ownerId, Integer pageId, Boolean global, Boolean sitePreview, String title, Boolean needSource, Boolean needHtml) {
        NewApiRequest newApiRequest = new NewApiRequest("pages.get", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesGet$lambda$2(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (pageId != null) {
            newApiRequest.addParam("page_id", pageId.intValue());
        }
        if (global != null) {
            newApiRequest.addParam(WebSocketManager.GROUP_RANDOM_GLOBAL, global.booleanValue());
        }
        if (sitePreview != null) {
            newApiRequest.addParam("site_preview", sitePreview.booleanValue());
        }
        if (title != null) {
            newApiRequest.addParam("title", title);
        }
        if (needSource != null) {
            newApiRequest.addParam("need_source", needSource.booleanValue());
        }
        if (needHtml != null) {
            newApiRequest.addParam("need_html", needHtml.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PagesWikipageFull pagesGet$lambda$2(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PagesWikipageFull) GsonHolder.INSTANCE.getGson().fromJson(it, PagesWikipageFull.class);
    }

    public static /* synthetic */ VKRequest pagesGetHistory$default(PagesService pagesService, int i, UserId userId, UserId userId2, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        if ((i2 & 4) != 0) {
            userId2 = null;
        }
        return pagesService.pagesGetHistory(i, userId, userId2);
    }

    public final VKRequest<List<PagesWikipageHistory>> pagesGetHistory(int pageId, UserId groupId, UserId userId) {
        NewApiRequest newApiRequest = new NewApiRequest("pages.getHistory", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesGetHistory$lambda$11(jsonElement);
            }
        });
        newApiRequest.addParam("page_id", pageId);
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List pagesGetHistory$lambda$11(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends PagesWikipageHistory>>() { // from class: com.vk.sdk.api.pages.PagesService$pagesGetHistory$1$typeToken$1
        }.getType());
    }

    public static /* synthetic */ VKRequest pagesGetTitles$default(PagesService pagesService, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        return pagesService.pagesGetTitles(userId);
    }

    public final VKRequest<List<PagesWikipage>> pagesGetTitles(UserId groupId) {
        NewApiRequest newApiRequest = new NewApiRequest("pages.getTitles", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesGetTitles$lambda$15(jsonElement);
            }
        });
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List pagesGetTitles$lambda$15(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends PagesWikipage>>() { // from class: com.vk.sdk.api.pages.PagesService$pagesGetTitles$1$typeToken$1
        }.getType());
    }

    public static /* synthetic */ VKRequest pagesGetVersion$default(PagesService pagesService, int i, UserId userId, UserId userId2, Boolean bool, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        if ((i2 & 4) != 0) {
            userId2 = null;
        }
        if ((i2 & 8) != 0) {
            bool = null;
        }
        return pagesService.pagesGetVersion(i, userId, userId2, bool);
    }

    public final VKRequest<PagesWikipageFull> pagesGetVersion(int versionId, UserId groupId, UserId userId, Boolean needHtml) {
        NewApiRequest newApiRequest = new NewApiRequest("pages.getVersion", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesGetVersion$lambda$18(jsonElement);
            }
        });
        newApiRequest.addParam(TransferTable.COLUMN_VERSION_ID, versionId);
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        if (needHtml != null) {
            newApiRequest.addParam("need_html", needHtml.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PagesWikipageFull pagesGetVersion$lambda$18(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PagesWikipageFull) GsonHolder.INSTANCE.getGson().fromJson(it, PagesWikipageFull.class);
    }

    public static /* synthetic */ VKRequest pagesParseWiki$default(PagesService pagesService, String str, UserId userId, int i, Object obj) {
        if ((i & 2) != 0) {
            userId = null;
        }
        return pagesService.pagesParseWiki(str, userId);
    }

    public final VKRequest<String> pagesParseWiki(String text, UserId groupId) {
        Intrinsics.checkNotNullParameter(text, "text");
        NewApiRequest newApiRequest = new NewApiRequest("pages.parseWiki", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesParseWiki$lambda$23(jsonElement);
            }
        });
        newApiRequest.addParam("text", text);
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final String pagesParseWiki$lambda$23(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (String) GsonHolder.INSTANCE.getGson().fromJson(it, String.class);
    }

    public static /* synthetic */ VKRequest pagesSave$default(PagesService pagesService, String str, Integer num, UserId userId, UserId userId2, String str2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            userId = null;
        }
        if ((i & 8) != 0) {
            userId2 = null;
        }
        if ((i & 16) != 0) {
            str2 = null;
        }
        return pagesService.pagesSave(str, num, userId, userId2, str2);
    }

    public final VKRequest<Integer> pagesSave(String text, Integer pageId, UserId groupId, UserId userId, String title) {
        NewApiRequest newApiRequest = new NewApiRequest("pages.save", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesSave$lambda$26(jsonElement);
            }
        });
        if (text != null) {
            newApiRequest.addParam("text", text);
        }
        if (pageId != null) {
            newApiRequest.addParam("page_id", pageId.intValue());
        }
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        if (title != null) {
            newApiRequest.addParam("title", title);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer pagesSave$lambda$26(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }

    public final VKRequest<Integer> pagesSaveAccess(int pageId, UserId groupId, UserId userId, PagesSaveAccessView view, PagesSaveAccessEdit edit) {
        NewApiRequest newApiRequest = new NewApiRequest("pages.saveAccess", new ApiResponseParser() { // from class: com.vk.sdk.api.pages.PagesService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PagesService.pagesSaveAccess$lambda$33(jsonElement);
            }
        });
        newApiRequest.addParam("page_id", pageId);
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        if (view != null) {
            newApiRequest.addParam("view", view.getValue());
        }
        if (edit != null) {
            newApiRequest.addParam("edit", edit.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer pagesSaveAccess$lambda$33(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }
}
