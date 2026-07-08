package com.vk.sdk.api.utils;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.utils.dto.UtilsDomainResolved;
import com.vk.sdk.api.utils.dto.UtilsGetLastShortenedLinksResponse;
import com.vk.sdk.api.utils.dto.UtilsGetLinkStatsExtendedInterval;
import com.vk.sdk.api.utils.dto.UtilsGetLinkStatsExtendedSource;
import com.vk.sdk.api.utils.dto.UtilsGetLinkStatsInterval;
import com.vk.sdk.api.utils.dto.UtilsGetLinkStatsSource;
import com.vk.sdk.api.utils.dto.UtilsLinkChecked;
import com.vk.sdk.api.utils.dto.UtilsLinkStats;
import com.vk.sdk.api.utils.dto.UtilsLinkStatsExtended;
import com.vk.sdk.api.utils.dto.UtilsShortLink;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UtilsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000n\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u0014\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u0007J\u0014\u0010\b\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\u0006\u0010\n\u001a\u00020\u0007J)\u0010\u000b\u001a\b\u0012\u0004\u0012\u00020\f0\u00042\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u000e¢\u0006\u0002\u0010\u0010JI\u0010\u0011\u001a\b\u0012\u0004\u0012\u00020\u00120\u00042\u0006\u0010\n\u001a\u00020\u00072\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00172\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000e¢\u0006\u0002\u0010\u0019JI\u0010\u001a\u001a\b\u0012\u0004\u0012\u00020\u001b0\u00042\u0006\u0010\n\u001a\u00020\u00072\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u001d2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u000e¢\u0006\u0002\u0010\u001eJ\f\u0010\u001f\u001a\b\u0012\u0004\u0012\u00020\u000e0\u0004J%\u0010 \u001a\b\u0012\u0004\u0012\u00020!0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#¢\u0006\u0002\u0010$J\u0014\u0010%\u001a\b\u0012\u0004\u0012\u00020&0\u00042\u0006\u0010'\u001a\u00020\u0007¨\u0006("}, d2 = {"Lcom/vk/sdk/api/utils/UtilsService;", "", "()V", "utilsCheckLink", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/utils/dto/UtilsLinkChecked;", "url", "", "utilsDeleteFromLastShortened", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "key", "utilsGetLastShortenedLinks", "Lcom/vk/sdk/api/utils/dto/UtilsGetLastShortenedLinksResponse;", "count", "", "offset", "(Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "utilsGetLinkStats", "Lcom/vk/sdk/api/utils/dto/UtilsLinkStats;", "source", "Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsSource;", "accessKey", "interval", "Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsInterval;", "intervalsCount", "(Ljava/lang/String;Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsSource;Ljava/lang/String;Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsInterval;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "utilsGetLinkStatsExtended", "Lcom/vk/sdk/api/utils/dto/UtilsLinkStatsExtended;", "Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsExtendedSource;", "Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsExtendedInterval;", "(Ljava/lang/String;Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsExtendedSource;Ljava/lang/String;Lcom/vk/sdk/api/utils/dto/UtilsGetLinkStatsExtendedInterval;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "utilsGetServerTime", "utilsGetShortLink", "Lcom/vk/sdk/api/utils/dto/UtilsShortLink;", "private", "", "(Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "utilsResolveScreenName", "Lcom/vk/sdk/api/utils/dto/UtilsDomainResolved;", "screenName", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class UtilsService {
    public final VKRequest<UtilsLinkChecked> utilsCheckLink(String url) {
        Intrinsics.checkNotNullParameter(url, "url");
        NewApiRequest newApiRequest = new NewApiRequest("utils.checkLink", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return UtilsService.utilsCheckLink$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("url", url);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final UtilsLinkChecked utilsCheckLink$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (UtilsLinkChecked) GsonHolder.INSTANCE.getGson().fromJson(it, UtilsLinkChecked.class);
    }

    public final VKRequest<BaseOkResponse> utilsDeleteFromLastShortened(String key) {
        Intrinsics.checkNotNullParameter(key, "key");
        NewApiRequest newApiRequest = new NewApiRequest("utils.deleteFromLastShortened", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return UtilsService.utilsDeleteFromLastShortened$lambda$2(jsonElement);
            }
        });
        newApiRequest.addParam("key", key);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse utilsDeleteFromLastShortened$lambda$2(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest utilsGetLastShortenedLinks$default(UtilsService utilsService, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        return utilsService.utilsGetLastShortenedLinks(num, num2);
    }

    public final VKRequest<UtilsGetLastShortenedLinksResponse> utilsGetLastShortenedLinks(Integer count, Integer offset) {
        NewApiRequest newApiRequest = new NewApiRequest("utils.getLastShortenedLinks", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return UtilsService.utilsGetLastShortenedLinks$lambda$4(jsonElement);
            }
        });
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final UtilsGetLastShortenedLinksResponse utilsGetLastShortenedLinks$lambda$4(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (UtilsGetLastShortenedLinksResponse) GsonHolder.INSTANCE.getGson().fromJson(it, UtilsGetLastShortenedLinksResponse.class);
    }

    public final VKRequest<UtilsLinkStats> utilsGetLinkStats(String key, UtilsGetLinkStatsSource source, String accessKey, UtilsGetLinkStatsInterval interval, Integer intervalsCount) {
        Intrinsics.checkNotNullParameter(key, "key");
        NewApiRequest newApiRequest = new NewApiRequest("utils.getLinkStats", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return UtilsService.utilsGetLinkStats$lambda$8(jsonElement);
            }
        });
        newApiRequest.addParam("key", key);
        if (source != null) {
            newApiRequest.addParam("source", source.getValue());
        }
        if (accessKey != null) {
            newApiRequest.addParam("access_key", accessKey);
        }
        if (interval != null) {
            newApiRequest.addParam("interval", interval.getValue());
        }
        if (intervalsCount != null) {
            newApiRequest.addParam("intervals_count", intervalsCount.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final UtilsLinkStats utilsGetLinkStats$lambda$8(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (UtilsLinkStats) GsonHolder.INSTANCE.getGson().fromJson(it, UtilsLinkStats.class);
    }

    public final VKRequest<UtilsLinkStatsExtended> utilsGetLinkStatsExtended(String key, UtilsGetLinkStatsExtendedSource source, String accessKey, UtilsGetLinkStatsExtendedInterval interval, Integer intervalsCount) {
        Intrinsics.checkNotNullParameter(key, "key");
        NewApiRequest newApiRequest = new NewApiRequest("utils.getLinkStats", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return UtilsService.utilsGetLinkStatsExtended$lambda$14(jsonElement);
            }
        });
        newApiRequest.addParam("key", key);
        if (source != null) {
            newApiRequest.addParam("source", source.getValue());
        }
        if (accessKey != null) {
            newApiRequest.addParam("access_key", accessKey);
        }
        if (interval != null) {
            newApiRequest.addParam("interval", interval.getValue());
        }
        if (intervalsCount != null) {
            newApiRequest.addParam("intervals_count", intervalsCount.intValue());
        }
        newApiRequest.addParam("extended", true);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final UtilsLinkStatsExtended utilsGetLinkStatsExtended$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (UtilsLinkStatsExtended) GsonHolder.INSTANCE.getGson().fromJson(it, UtilsLinkStatsExtended.class);
    }

    public final VKRequest<Integer> utilsGetServerTime() {
        return new NewApiRequest("utils.getServerTime", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return Integer.valueOf(UtilsService.utilsGetServerTime$lambda$20(jsonElement));
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final int utilsGetServerTime$lambda$20(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) Integer.TYPE);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson(it, Int::class.java)");
        return ((Number) objFromJson).intValue();
    }

    public static /* synthetic */ VKRequest utilsGetShortLink$default(UtilsService utilsService, String str, Boolean bool, int i, Object obj) {
        if ((i & 2) != 0) {
            bool = null;
        }
        return utilsService.utilsGetShortLink(str, bool);
    }

    public final VKRequest<UtilsShortLink> utilsGetShortLink(String url, Boolean bool) {
        Intrinsics.checkNotNullParameter(url, "url");
        NewApiRequest newApiRequest = new NewApiRequest("utils.getShortLink", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return UtilsService.utilsGetShortLink$lambda$21(jsonElement);
            }
        });
        newApiRequest.addParam("url", url);
        if (bool != null) {
            newApiRequest.addParam("private", bool.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final UtilsShortLink utilsGetShortLink$lambda$21(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (UtilsShortLink) GsonHolder.INSTANCE.getGson().fromJson(it, UtilsShortLink.class);
    }

    public final VKRequest<UtilsDomainResolved> utilsResolveScreenName(String screenName) {
        Intrinsics.checkNotNullParameter(screenName, "screenName");
        NewApiRequest newApiRequest = new NewApiRequest("utils.resolveScreenName", new ApiResponseParser() { // from class: com.vk.sdk.api.utils.UtilsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return UtilsService.utilsResolveScreenName$lambda$24(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.SCREEN_NAME, screenName);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final UtilsDomainResolved utilsResolveScreenName$lambda$24(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (UtilsDomainResolved) GsonHolder.INSTANCE.getGson().fromJson(it, UtilsDomainResolved.class);
    }
}
