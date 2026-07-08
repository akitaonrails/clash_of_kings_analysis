package com.vk.sdk.api.store;

import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.base.dto.BaseSticker;
import com.vk.sdk.api.store.dto.StoreGetStickersKeywordsResponse;
import com.vk.sdk.api.store.dto.StoreProduct;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoreService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000D\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0002\b\u0005\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u001a\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\f\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u0007J\u0012\u0010\t\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\n0\u00070\u0004JZ\u0010\u000b\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\f0\u00070\u00042\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u000e2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u000e2\u0010\b\u0002\u0010\u0011\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00072\u0010\b\u0002\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\u000e\u0018\u00010\u0007JY\u0010\u0013\u001a\b\u0012\u0004\u0012\u00020\u00140\u00042\u0010\b\u0002\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00072\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00072\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010\u001bJ\u001a\u0010\u001c\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\f\u0010\u0006\u001a\b\u0012\u0004\u0012\u00020\b0\u0007¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/store/StoreService;", "", "()V", "storeAddStickersToFavorite", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "stickerIds", "", "", "storeGetFavoriteStickers", "Lcom/vk/sdk/api/base/dto/BaseSticker;", "storeGetProducts", "Lcom/vk/sdk/api/store/dto/StoreProduct;", "type", "", "merchant", "section", "productIds", "filters", "storeGetStickersKeywords", "Lcom/vk/sdk/api/store/dto/StoreGetStickersKeywordsResponse;", "stickersIds", "productsIds", "aliases", "", "allProducts", "needStickers", "(Ljava/util/List;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "storeRemoveStickersFromFavorite", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class StoreService {
    public final VKRequest<BaseOkResponse> storeAddStickersToFavorite(List<Integer> stickerIds) {
        Intrinsics.checkNotNullParameter(stickerIds, "stickerIds");
        NewApiRequest newApiRequest = new NewApiRequest("store.addStickersToFavorite", new ApiResponseParser() { // from class: com.vk.sdk.api.store.StoreService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StoreService.storeAddStickersToFavorite$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("sticker_ids", stickerIds);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse storeAddStickersToFavorite$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<List<BaseSticker>> storeGetFavoriteStickers() {
        return new NewApiRequest("store.getFavoriteStickers", new ApiResponseParser() { // from class: com.vk.sdk.api.store.StoreService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StoreService.storeGetFavoriteStickers$lambda$2(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List storeGetFavoriteStickers$lambda$2(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends BaseSticker>>() { // from class: com.vk.sdk.api.store.StoreService$storeGetFavoriteStickers$1$typeToken$1
        }.getType());
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson…eSticker>>(it, typeToken)");
        return (List) objFromJson;
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest storeGetProducts$default(StoreService storeService, String str, String str2, String str3, List list, List list2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            str2 = null;
        }
        if ((i & 4) != 0) {
            str3 = null;
        }
        if ((i & 8) != 0) {
            list = null;
        }
        if ((i & 16) != 0) {
            list2 = null;
        }
        return storeService.storeGetProducts(str, str2, str3, list, list2);
    }

    public final VKRequest<List<StoreProduct>> storeGetProducts(String type, String merchant, String section, List<Integer> productIds, List<String> filters) {
        NewApiRequest newApiRequest = new NewApiRequest("store.getProducts", new ApiResponseParser() { // from class: com.vk.sdk.api.store.StoreService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StoreService.storeGetProducts$lambda$3(jsonElement);
            }
        });
        if (type != null) {
            newApiRequest.addParam("type", type);
        }
        if (merchant != null) {
            newApiRequest.addParam("merchant", merchant);
        }
        if (section != null) {
            newApiRequest.addParam("section", section);
        }
        if (productIds != null) {
            newApiRequest.addParam("product_ids", productIds);
        }
        if (filters != null) {
            newApiRequest.addParam("filters", filters);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List storeGetProducts$lambda$3(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends StoreProduct>>() { // from class: com.vk.sdk.api.store.StoreService$storeGetProducts$1$typeToken$1
        }.getType());
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest storeGetStickersKeywords$default(StoreService storeService, List list, List list2, Boolean bool, Boolean bool2, Boolean bool3, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            list2 = null;
        }
        if ((i & 4) != 0) {
            bool = null;
        }
        if ((i & 8) != 0) {
            bool2 = null;
        }
        if ((i & 16) != 0) {
            bool3 = null;
        }
        return storeService.storeGetStickersKeywords(list, list2, bool, bool2, bool3);
    }

    public final VKRequest<StoreGetStickersKeywordsResponse> storeGetStickersKeywords(List<Integer> stickersIds, List<Integer> productsIds, Boolean aliases, Boolean allProducts, Boolean needStickers) {
        NewApiRequest newApiRequest = new NewApiRequest("store.getStickersKeywords", new ApiResponseParser() { // from class: com.vk.sdk.api.store.StoreService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StoreService.storeGetStickersKeywords$lambda$10(jsonElement);
            }
        });
        if (stickersIds != null) {
            newApiRequest.addParam("stickers_ids", stickersIds);
        }
        if (productsIds != null) {
            newApiRequest.addParam("products_ids", productsIds);
        }
        if (aliases != null) {
            newApiRequest.addParam("aliases", aliases.booleanValue());
        }
        if (allProducts != null) {
            newApiRequest.addParam("all_products", allProducts.booleanValue());
        }
        if (needStickers != null) {
            newApiRequest.addParam("need_stickers", needStickers.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final StoreGetStickersKeywordsResponse storeGetStickersKeywords$lambda$10(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (StoreGetStickersKeywordsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, StoreGetStickersKeywordsResponse.class);
    }

    public final VKRequest<BaseOkResponse> storeRemoveStickersFromFavorite(List<Integer> stickerIds) {
        Intrinsics.checkNotNullParameter(stickerIds, "stickerIds");
        NewApiRequest newApiRequest = new NewApiRequest("store.removeStickersFromFavorite", new ApiResponseParser() { // from class: com.vk.sdk.api.store.StoreService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return StoreService.storeRemoveStickersFromFavorite$lambda$17(jsonElement);
            }
        });
        newApiRequest.addParam("sticker_ids", stickerIds);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse storeRemoveStickersFromFavorite$lambda$17(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
