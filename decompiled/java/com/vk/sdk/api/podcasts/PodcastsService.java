package com.vk.sdk.api.podcasts;

import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.podcasts.dto.PodcastsSearchPodcastResponse;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PodcastsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000$\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J1\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\u000b¨\u0006\f"}, d2 = {"Lcom/vk/sdk/api/podcasts/PodcastsService;", "", "()V", "podcastsSearchPodcast", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/podcasts/dto/PodcastsSearchPodcastResponse;", "searchString", "", "offset", "", "count", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class PodcastsService {
    public static /* synthetic */ VKRequest podcastsSearchPodcast$default(PodcastsService podcastsService, String str, Integer num, Integer num2, int i, Object obj) {
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            num2 = null;
        }
        return podcastsService.podcastsSearchPodcast(str, num, num2);
    }

    public final VKRequest<PodcastsSearchPodcastResponse> podcastsSearchPodcast(String searchString, Integer offset, Integer count) {
        Intrinsics.checkNotNullParameter(searchString, "searchString");
        NewApiRequest newApiRequest = new NewApiRequest("podcasts.searchPodcast", new ApiResponseParser() { // from class: com.vk.sdk.api.podcasts.PodcastsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PodcastsService.podcastsSearchPodcast$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("search_string", searchString);
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PodcastsSearchPodcastResponse podcastsSearchPodcast$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PodcastsSearchPodcastResponse) GsonHolder.INSTANCE.getGson().fromJson(it, PodcastsSearchPodcastResponse.class);
    }
}
