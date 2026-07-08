package com.vk.sdk.api.prettyCards;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.prettyCards.dto.PrettyCardsCreateResponse;
import com.vk.sdk.api.prettyCards.dto.PrettyCardsDeleteResponse;
import com.vk.sdk.api.prettyCards.dto.PrettyCardsEditResponse;
import com.vk.sdk.api.prettyCards.dto.PrettyCardsGetResponse;
import com.vk.sdk.api.prettyCards.dto.PrettyCardsPrettyCard;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PrettyCardsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000F\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0003\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002JP\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\t2\u0006\u0010\u000b\u001a\u00020\t2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\tJ\u001c\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\u00100\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u0011\u001a\u00020\u0007Jd\u0010\u0012\u001a\b\u0012\u0004\u0012\u00020\u00130\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u0011\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\tJ1\u0010\u0014\u001a\b\u0012\u0004\u0012\u00020\u00150\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\u0018J(\u0010\u0019\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u001b0\u001a0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\f\u0010\u001c\u001a\b\u0012\u0004\u0012\u00020\u00070\u001aJ\f\u0010\u001d\u001a\b\u0012\u0004\u0012\u00020\t0\u0004¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/prettyCards/PrettyCardsService;", "", "()V", "prettyCardsCreate", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/prettyCards/dto/PrettyCardsCreateResponse;", "ownerId", "", "photo", "", "title", "link", FirebaseAnalytics.Param.PRICE, "priceOld", "button", "prettyCardsDelete", "Lcom/vk/sdk/api/prettyCards/dto/PrettyCardsDeleteResponse;", "cardId", "prettyCardsEdit", "Lcom/vk/sdk/api/prettyCards/dto/PrettyCardsEditResponse;", "prettyCardsGet", "Lcom/vk/sdk/api/prettyCards/dto/PrettyCardsGetResponse;", "offset", "count", "(ILjava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "prettyCardsGetById", "", "Lcom/vk/sdk/api/prettyCards/dto/PrettyCardsPrettyCard;", "cardIds", "prettyCardsGetUploadURL", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class PrettyCardsService {
    public final VKRequest<PrettyCardsCreateResponse> prettyCardsCreate(int ownerId, String photo, String title, String link, String price, String priceOld, String button) {
        Intrinsics.checkNotNullParameter(photo, "photo");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(link, "link");
        NewApiRequest newApiRequest = new NewApiRequest("prettyCards.create", new ApiResponseParser() { // from class: com.vk.sdk.api.prettyCards.PrettyCardsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PrettyCardsService.prettyCardsCreate$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("photo", photo);
        newApiRequest.addParam("title", title);
        newApiRequest.addParam("link", link);
        if (price != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.PRICE, price);
        }
        if (priceOld != null) {
            newApiRequest.addParam("price_old", priceOld);
        }
        if (button != null) {
            newApiRequest.addParam("button", button);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PrettyCardsCreateResponse prettyCardsCreate$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PrettyCardsCreateResponse) GsonHolder.INSTANCE.getGson().fromJson(it, PrettyCardsCreateResponse.class);
    }

    public final VKRequest<PrettyCardsDeleteResponse> prettyCardsDelete(int ownerId, int cardId) {
        NewApiRequest newApiRequest = new NewApiRequest("prettyCards.delete", new ApiResponseParser() { // from class: com.vk.sdk.api.prettyCards.PrettyCardsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PrettyCardsService.prettyCardsDelete$lambda$5(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("card_id", cardId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PrettyCardsDeleteResponse prettyCardsDelete$lambda$5(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PrettyCardsDeleteResponse) GsonHolder.INSTANCE.getGson().fromJson(it, PrettyCardsDeleteResponse.class);
    }

    public final VKRequest<PrettyCardsEditResponse> prettyCardsEdit(int ownerId, int cardId, String photo, String title, String link, String price, String priceOld, String button) {
        NewApiRequest newApiRequest = new NewApiRequest("prettyCards.edit", new ApiResponseParser() { // from class: com.vk.sdk.api.prettyCards.PrettyCardsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PrettyCardsService.prettyCardsEdit$lambda$7(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("card_id", cardId);
        if (photo != null) {
            newApiRequest.addParam("photo", photo);
        }
        if (title != null) {
            newApiRequest.addParam("title", title);
        }
        if (link != null) {
            newApiRequest.addParam("link", link);
        }
        if (price != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.PRICE, price);
        }
        if (priceOld != null) {
            newApiRequest.addParam("price_old", priceOld);
        }
        if (button != null) {
            newApiRequest.addParam("button", button);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PrettyCardsEditResponse prettyCardsEdit$lambda$7(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PrettyCardsEditResponse) GsonHolder.INSTANCE.getGson().fromJson(it, PrettyCardsEditResponse.class);
    }

    public static /* synthetic */ VKRequest prettyCardsGet$default(PrettyCardsService prettyCardsService, int i, Integer num, Integer num2, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            num = null;
        }
        if ((i2 & 4) != 0) {
            num2 = null;
        }
        return prettyCardsService.prettyCardsGet(i, num, num2);
    }

    public final VKRequest<PrettyCardsGetResponse> prettyCardsGet(int ownerId, Integer offset, Integer count) {
        NewApiRequest newApiRequest = new NewApiRequest("prettyCards.get", new ApiResponseParser() { // from class: com.vk.sdk.api.prettyCards.PrettyCardsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PrettyCardsService.prettyCardsGet$lambda$15(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final PrettyCardsGetResponse prettyCardsGet$lambda$15(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (PrettyCardsGetResponse) GsonHolder.INSTANCE.getGson().fromJson(it, PrettyCardsGetResponse.class);
    }

    public final VKRequest<List<PrettyCardsPrettyCard>> prettyCardsGetById(int ownerId, List<Integer> cardIds) {
        Intrinsics.checkNotNullParameter(cardIds, "cardIds");
        NewApiRequest newApiRequest = new NewApiRequest("prettyCards.getById", new ApiResponseParser() { // from class: com.vk.sdk.api.prettyCards.PrettyCardsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PrettyCardsService.prettyCardsGetById$lambda$19(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("card_ids", cardIds);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List prettyCardsGetById$lambda$19(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends PrettyCardsPrettyCard>>() { // from class: com.vk.sdk.api.prettyCards.PrettyCardsService$prettyCardsGetById$1$typeToken$1
        }.getType());
    }

    public final VKRequest<String> prettyCardsGetUploadURL() {
        return new NewApiRequest("prettyCards.getUploadURL", new ApiResponseParser() { // from class: com.vk.sdk.api.prettyCards.PrettyCardsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return PrettyCardsService.prettyCardsGetUploadURL$lambda$21(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final String prettyCardsGetUploadURL$lambda$21(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) String.class);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson(it, String::class.java)");
        return (String) objFromJson;
    }
}
