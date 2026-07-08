package com.vk.sdk.api.streaming;

import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.streaming.dto.StreamingGetServerUrlResponse;
import com.vk.sdk.api.streaming.dto.StreamingGetStatsInterval;
import com.vk.sdk.api.streaming.dto.StreamingGetStatsType;
import com.vk.sdk.api.streaming.dto.StreamingSetSettingsMonthlyTier;
import kotlin.Metadata;
import kotlin.Unit;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StreamingService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000D\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0004\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\f\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u0004J\f\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\u00070\u0004JA\u0010\b\u001a\b\u0012\u0004\u0012\u00020\u00070\u00042\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u000e¢\u0006\u0002\u0010\u0010J\u0014\u0010\u0011\u001a\b\u0012\u0004\u0012\u00020\u00070\u00042\u0006\u0010\u0012\u001a\u00020\u0013J\u0018\u0010\u0014\u001a\b\u0012\u0004\u0012\u00020\u00150\u00042\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u0017¨\u0006\u0018"}, d2 = {"Lcom/vk/sdk/api/streaming/StreamingService;", "", "()V", "streamingGetServerUrl", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/streaming/dto/StreamingGetServerUrlResponse;", "streamingGetSettings", "", "streamingGetStats", "type", "Lcom/vk/sdk/api/streaming/dto/StreamingGetStatsType;", "interval", "Lcom/vk/sdk/api/streaming/dto/StreamingGetStatsInterval;", "startTime", "", SDKConstants.PARAM_END_TIME, "(Lcom/vk/sdk/api/streaming/dto/StreamingGetStatsType;Lcom/vk/sdk/api/streaming/dto/StreamingGetStatsInterval;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "streamingGetStem", "word", "", "streamingSetSettings", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "monthlyTier", "Lcom/vk/sdk/api/streaming/dto/StreamingSetSettingsMonthlyTier;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class StreamingService {
    public final VKRequest<StreamingGetServerUrlResponse> streamingGetServerUrl() {
        return new NewApiRequest("streaming.getServerUrl", new ApiResponseParser() { // from class: com.vk.sdk.api.streaming.StreamingService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StreamingService.streamingGetServerUrl$lambda$0(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final StreamingGetServerUrlResponse streamingGetServerUrl$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) StreamingGetServerUrlResponse.class);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson…rUrlResponse::class.java)");
        return (StreamingGetServerUrlResponse) objFromJson;
    }

    public final VKRequest<Unit> streamingGetSettings() {
        return new NewApiRequest("streaming.getSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.streaming.StreamingService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StreamingService.streamingGetSettings$lambda$1(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit streamingGetSettings$lambda$1(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public static /* synthetic */ VKRequest streamingGetStats$default(StreamingService streamingService, StreamingGetStatsType streamingGetStatsType, StreamingGetStatsInterval streamingGetStatsInterval, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            streamingGetStatsType = null;
        }
        if ((i & 2) != 0) {
            streamingGetStatsInterval = null;
        }
        if ((i & 4) != 0) {
            num = null;
        }
        if ((i & 8) != 0) {
            num2 = null;
        }
        return streamingService.streamingGetStats(streamingGetStatsType, streamingGetStatsInterval, num, num2);
    }

    public final VKRequest<Unit> streamingGetStats(StreamingGetStatsType type, StreamingGetStatsInterval interval, Integer startTime, Integer endTime) {
        NewApiRequest newApiRequest = new NewApiRequest("streaming.getStats", new ApiResponseParser() { // from class: com.vk.sdk.api.streaming.StreamingService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StreamingService.streamingGetStats$lambda$2(jsonElement);
            }
        });
        if (type != null) {
            newApiRequest.addParam("type", type.getValue());
        }
        if (interval != null) {
            newApiRequest.addParam("interval", interval.getValue());
        }
        if (startTime != null) {
            newApiRequest.addParam("start_time", startTime.intValue());
        }
        if (endTime != null) {
            newApiRequest.addParam(SDKConstants.PARAM_TOURNAMENTS_END_TIME, endTime.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit streamingGetStats$lambda$2(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public final VKRequest<Unit> streamingGetStem(String word) {
        Intrinsics.checkNotNullParameter(word, "word");
        NewApiRequest newApiRequest = new NewApiRequest("streaming.getStem", new ApiResponseParser() { // from class: com.vk.sdk.api.streaming.StreamingService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StreamingService.streamingGetStem$lambda$8(jsonElement);
            }
        });
        newApiRequest.addParam("word", word);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit streamingGetStem$lambda$8(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public static /* synthetic */ VKRequest streamingSetSettings$default(StreamingService streamingService, StreamingSetSettingsMonthlyTier streamingSetSettingsMonthlyTier, int i, Object obj) {
        if ((i & 1) != 0) {
            streamingSetSettingsMonthlyTier = null;
        }
        return streamingService.streamingSetSettings(streamingSetSettingsMonthlyTier);
    }

    public final VKRequest<BaseOkResponse> streamingSetSettings(StreamingSetSettingsMonthlyTier monthlyTier) {
        NewApiRequest newApiRequest = new NewApiRequest("streaming.setSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.streaming.StreamingService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StreamingService.streamingSetSettings$lambda$10(jsonElement);
            }
        });
        if (monthlyTier != null) {
            newApiRequest.addParam("monthly_tier", monthlyTier.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse streamingSetSettings$lambda$10(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
