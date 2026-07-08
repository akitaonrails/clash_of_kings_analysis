package com.vk.sdk.api.appWidgets;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsGetAppImageUploadServerImageType;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsGetAppImageUploadServerResponse;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsGetAppImagesImageType;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsGetGroupImageUploadServerImageType;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsGetGroupImageUploadServerResponse;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsGetGroupImagesImageType;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsPhoto;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsPhotos;
import com.vk.sdk.api.appWidgets.dto.AppWidgetsUpdateType;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AppWidgetsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000b\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u0014\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u0007J5\u0010\b\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\r¢\u0006\u0002\u0010\u000eJ\u0014\u0010\u000f\u001a\b\u0012\u0004\u0012\u00020\u00100\u00042\u0006\u0010\u0006\u001a\u00020\u0011J5\u0010\u0012\u001a\b\u0012\u0004\u0012\u00020\t0\u00042\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0013¢\u0006\u0002\u0010\u0014J \u0010\u0015\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00170\u00160\u00042\f\u0010\u0018\u001a\b\u0012\u0004\u0012\u00020\u00190\u0016J\u001c\u0010\u001a\u001a\b\u0012\u0004\u0012\u00020\u00170\u00042\u0006\u0010\u001b\u001a\u00020\u00192\u0006\u0010\u001c\u001a\u00020\u0019J\u001c\u0010\u001d\u001a\b\u0012\u0004\u0012\u00020\u00170\u00042\u0006\u0010\u001b\u001a\u00020\u00192\u0006\u0010\u001c\u001a\u00020\u0019J\u001c\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\u001f0\u00042\u0006\u0010 \u001a\u00020\u00192\u0006\u0010!\u001a\u00020\"¨\u0006#"}, d2 = {"Lcom/vk/sdk/api/appWidgets/AppWidgetsService;", "", "()V", "appWidgetsGetAppImageUploadServer", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetAppImageUploadServerResponse;", "imageType", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetAppImageUploadServerImageType;", "appWidgetsGetAppImages", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsPhotos;", "offset", "", "count", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetAppImagesImageType;", "(Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetAppImagesImageType;)Lcom/vk/api/sdk/requests/VKRequest;", "appWidgetsGetGroupImageUploadServer", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetGroupImageUploadServerResponse;", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetGroupImageUploadServerImageType;", "appWidgetsGetGroupImages", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetGroupImagesImageType;", "(Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsGetGroupImagesImageType;)Lcom/vk/api/sdk/requests/VKRequest;", "appWidgetsGetImagesById", "", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsPhoto;", "images", "", "appWidgetsSaveAppImage", "hash", "image", "appWidgetsSaveGroupImage", "appWidgetsUpdate", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", AuthorizationResponseParser.CODE, "type", "Lcom/vk/sdk/api/appWidgets/dto/AppWidgetsUpdateType;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class AppWidgetsService {
    public final VKRequest<AppWidgetsGetAppImageUploadServerResponse> appWidgetsGetAppImageUploadServer(AppWidgetsGetAppImageUploadServerImageType imageType) {
        Intrinsics.checkNotNullParameter(imageType, "imageType");
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.getAppImageUploadServer", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsGetAppImageUploadServer$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("image_type", imageType.getValue());
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppWidgetsGetAppImageUploadServerResponse appWidgetsGetAppImageUploadServer$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppWidgetsGetAppImageUploadServerResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppWidgetsGetAppImageUploadServerResponse.class);
    }

    public static /* synthetic */ VKRequest appWidgetsGetAppImages$default(AppWidgetsService appWidgetsService, Integer num, Integer num2, AppWidgetsGetAppImagesImageType appWidgetsGetAppImagesImageType, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        if ((i & 4) != 0) {
            appWidgetsGetAppImagesImageType = null;
        }
        return appWidgetsService.appWidgetsGetAppImages(num, num2, appWidgetsGetAppImagesImageType);
    }

    public final VKRequest<AppWidgetsPhotos> appWidgetsGetAppImages(Integer offset, Integer count, AppWidgetsGetAppImagesImageType imageType) {
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.getAppImages", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsGetAppImages$lambda$2(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (imageType != null) {
            newApiRequest.addParam("image_type", imageType.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppWidgetsPhotos appWidgetsGetAppImages$lambda$2(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppWidgetsPhotos) GsonHolder.INSTANCE.getGson().fromJson(it, AppWidgetsPhotos.class);
    }

    public final VKRequest<AppWidgetsGetGroupImageUploadServerResponse> appWidgetsGetGroupImageUploadServer(AppWidgetsGetGroupImageUploadServerImageType imageType) {
        Intrinsics.checkNotNullParameter(imageType, "imageType");
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.getGroupImageUploadServer", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsGetGroupImageUploadServer$lambda$7(jsonElement);
            }
        });
        newApiRequest.addParam("image_type", imageType.getValue());
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppWidgetsGetGroupImageUploadServerResponse appWidgetsGetGroupImageUploadServer$lambda$7(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppWidgetsGetGroupImageUploadServerResponse) GsonHolder.INSTANCE.getGson().fromJson(it, AppWidgetsGetGroupImageUploadServerResponse.class);
    }

    public static /* synthetic */ VKRequest appWidgetsGetGroupImages$default(AppWidgetsService appWidgetsService, Integer num, Integer num2, AppWidgetsGetGroupImagesImageType appWidgetsGetGroupImagesImageType, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        if ((i & 4) != 0) {
            appWidgetsGetGroupImagesImageType = null;
        }
        return appWidgetsService.appWidgetsGetGroupImages(num, num2, appWidgetsGetGroupImagesImageType);
    }

    public final VKRequest<AppWidgetsPhotos> appWidgetsGetGroupImages(Integer offset, Integer count, AppWidgetsGetGroupImagesImageType imageType) {
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.getGroupImages", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsGetGroupImages$lambda$9(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (imageType != null) {
            newApiRequest.addParam("image_type", imageType.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppWidgetsPhotos appWidgetsGetGroupImages$lambda$9(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppWidgetsPhotos) GsonHolder.INSTANCE.getGson().fromJson(it, AppWidgetsPhotos.class);
    }

    public final VKRequest<List<AppWidgetsPhoto>> appWidgetsGetImagesById(List<String> images) {
        Intrinsics.checkNotNullParameter(images, "images");
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.getImagesById", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsGetImagesById$lambda$14(jsonElement);
            }
        });
        newApiRequest.addParam("images", images);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List appWidgetsGetImagesById$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends AppWidgetsPhoto>>() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$appWidgetsGetImagesById$1$typeToken$1
        }.getType());
    }

    public final VKRequest<AppWidgetsPhoto> appWidgetsSaveAppImage(String hash, String image) {
        Intrinsics.checkNotNullParameter(hash, "hash");
        Intrinsics.checkNotNullParameter(image, "image");
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.saveAppImage", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsSaveAppImage$lambda$16(jsonElement);
            }
        });
        newApiRequest.addParam("hash", hash);
        newApiRequest.addParam("image", image);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppWidgetsPhoto appWidgetsSaveAppImage$lambda$16(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppWidgetsPhoto) GsonHolder.INSTANCE.getGson().fromJson(it, AppWidgetsPhoto.class);
    }

    public final VKRequest<AppWidgetsPhoto> appWidgetsSaveGroupImage(String hash, String image) {
        Intrinsics.checkNotNullParameter(hash, "hash");
        Intrinsics.checkNotNullParameter(image, "image");
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.saveGroupImage", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsSaveGroupImage$lambda$18(jsonElement);
            }
        });
        newApiRequest.addParam("hash", hash);
        newApiRequest.addParam("image", image);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final AppWidgetsPhoto appWidgetsSaveGroupImage$lambda$18(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (AppWidgetsPhoto) GsonHolder.INSTANCE.getGson().fromJson(it, AppWidgetsPhoto.class);
    }

    public final VKRequest<BaseOkResponse> appWidgetsUpdate(String code, AppWidgetsUpdateType type) {
        Intrinsics.checkNotNullParameter(code, "code");
        Intrinsics.checkNotNullParameter(type, "type");
        NewApiRequest newApiRequest = new NewApiRequest("appWidgets.update", new ApiResponseParser() { // from class: com.vk.sdk.api.appWidgets.AppWidgetsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return AppWidgetsService.appWidgetsUpdate$lambda$20(jsonElement);
            }
        });
        newApiRequest.addParam(AuthorizationResponseParser.CODE, code);
        newApiRequest.addParam("type", type.getValue());
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse appWidgetsUpdate$lambda$20(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
