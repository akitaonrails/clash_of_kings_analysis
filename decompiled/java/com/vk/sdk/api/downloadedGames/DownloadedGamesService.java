package com.vk.sdk.api.downloadedGames;

import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.downloadedGames.dto.DownloadedGamesPaidStatusResponse;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DownloadedGamesService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u001c\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u0018\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007¨\u0006\b"}, d2 = {"Lcom/vk/sdk/api/downloadedGames/DownloadedGamesService;", "", "()V", "downloadedGamesGetPaidStatus", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/downloadedGames/dto/DownloadedGamesPaidStatusResponse;", "userId", "Lcom/vk/dto/common/id/UserId;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class DownloadedGamesService {
    public static /* synthetic */ VKRequest downloadedGamesGetPaidStatus$default(DownloadedGamesService downloadedGamesService, UserId userId, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        return downloadedGamesService.downloadedGamesGetPaidStatus(userId);
    }

    public final VKRequest<DownloadedGamesPaidStatusResponse> downloadedGamesGetPaidStatus(UserId userId) {
        NewApiRequest newApiRequest = new NewApiRequest("downloadedGames.getPaidStatus", new ApiResponseParser() { // from class: com.vk.sdk.api.downloadedGames.DownloadedGamesService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return DownloadedGamesService.downloadedGamesGetPaidStatus$lambda$0(jsonElement);
            }
        });
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final DownloadedGamesPaidStatusResponse downloadedGamesGetPaidStatus$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (DownloadedGamesPaidStatusResponse) GsonHolder.INSTANCE.getGson().fromJson(it, DownloadedGamesPaidStatusResponse.class);
    }
}
