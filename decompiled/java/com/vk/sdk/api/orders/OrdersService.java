package com.vk.sdk.api.orders;

import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.orders.dto.OrdersAmount;
import com.vk.sdk.api.orders.dto.OrdersChangeStateAction;
import com.vk.sdk.api.orders.dto.OrdersGetUserSubscriptionsResponse;
import com.vk.sdk.api.orders.dto.OrdersOrder;
import com.vk.sdk.api.orders.dto.OrdersSubscription;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: OrdersService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\\\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J-\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b¢\u0006\u0002\u0010\fJ9\u0010\r\u001a\b\u0012\u0004\u0012\u00020\u000e0\u00042\u0006\u0010\u000f\u001a\u00020\t2\u0006\u0010\u0010\u001a\u00020\u00112\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u000b¢\u0006\u0002\u0010\u0014J;\u0010\u0015\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00170\u00160\u00042\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u000b¢\u0006\u0002\u0010\u001aJ(\u0010\u001b\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u001c0\u00160\u00042\u0006\u0010\u0006\u001a\u00020\u00072\f\u0010\u001d\u001a\b\u0012\u0004\u0012\u00020\u000e0\u0016JA\u0010\u001e\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00170\u00160\u00042\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010\u001f\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\u00162\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u000b¢\u0006\u0002\u0010 J\u001c\u0010!\u001a\b\u0012\u0004\u0012\u00020\"0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\tJ\u0014\u0010#\u001a\b\u0012\u0004\u0012\u00020$0\u00042\u0006\u0010\u0006\u001a\u00020\u0007J$\u0010%\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\u0006\u0010&\u001a\u00020\t¨\u0006'"}, d2 = {"Lcom/vk/sdk/api/orders/OrdersService;", "", "()V", "ordersCancelSubscription", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "userId", "Lcom/vk/dto/common/id/UserId;", "subscriptionId", "", "pendingCancel", "", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "ordersChangeState", "", PurchaseData.ORDER_ID, "action", "Lcom/vk/sdk/api/orders/dto/OrdersChangeStateAction;", "appOrderId", "testMode", "(ILcom/vk/sdk/api/orders/dto/OrdersChangeStateAction;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "ordersGet", "", "Lcom/vk/sdk/api/orders/dto/OrdersOrder;", "offset", "count", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "ordersGetAmount", "Lcom/vk/sdk/api/orders/dto/OrdersAmount;", "votes", "ordersGetById", "orderIds", "(Ljava/lang/Integer;Ljava/util/List;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "ordersGetUserSubscriptionById", "Lcom/vk/sdk/api/orders/dto/OrdersSubscription;", "ordersGetUserSubscriptions", "Lcom/vk/sdk/api/orders/dto/OrdersGetUserSubscriptionsResponse;", "ordersUpdateSubscription", FirebaseAnalytics.Param.PRICE, "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class OrdersService {
    public static /* synthetic */ VKRequest ordersCancelSubscription$default(OrdersService ordersService, UserId userId, int i, Boolean bool, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            bool = null;
        }
        return ordersService.ordersCancelSubscription(userId, i, bool);
    }

    public final VKRequest<BaseBoolInt> ordersCancelSubscription(UserId userId, int subscriptionId, Boolean pendingCancel) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("orders.cancelSubscription", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersCancelSubscription$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        newApiRequest.addParam("subscription_id", subscriptionId);
        if (pendingCancel != null) {
            newApiRequest.addParam("pending_cancel", pendingCancel.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt ordersCancelSubscription$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public static /* synthetic */ VKRequest ordersChangeState$default(OrdersService ordersService, int i, OrdersChangeStateAction ordersChangeStateAction, Integer num, Boolean bool, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            num = null;
        }
        if ((i2 & 8) != 0) {
            bool = null;
        }
        return ordersService.ordersChangeState(i, ordersChangeStateAction, num, bool);
    }

    public final VKRequest<String> ordersChangeState(int orderId, OrdersChangeStateAction action, Integer appOrderId, Boolean testMode) {
        Intrinsics.checkNotNullParameter(action, "action");
        NewApiRequest newApiRequest = new NewApiRequest("orders.changeState", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersChangeState$lambda$3(jsonElement);
            }
        });
        newApiRequest.addParam("order_id", orderId);
        newApiRequest.addParam("action", action.getValue());
        if (appOrderId != null) {
            newApiRequest.addParam("app_order_id", appOrderId.intValue());
        }
        if (testMode != null) {
            newApiRequest.addParam("test_mode", testMode.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final String ordersChangeState$lambda$3(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (String) GsonHolder.INSTANCE.getGson().fromJson(it, String.class);
    }

    public static /* synthetic */ VKRequest ordersGet$default(OrdersService ordersService, Integer num, Integer num2, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        if ((i & 4) != 0) {
            bool = null;
        }
        return ordersService.ordersGet(num, num2, bool);
    }

    public final VKRequest<List<OrdersOrder>> ordersGet(Integer offset, Integer count, Boolean testMode) {
        NewApiRequest newApiRequest = new NewApiRequest("orders.get", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersGet$lambda$7(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (testMode != null) {
            newApiRequest.addParam("test_mode", testMode.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List ordersGet$lambda$7(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends OrdersOrder>>() { // from class: com.vk.sdk.api.orders.OrdersService$ordersGet$1$typeToken$1
        }.getType());
    }

    public final VKRequest<List<OrdersAmount>> ordersGetAmount(UserId userId, List<String> votes) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        Intrinsics.checkNotNullParameter(votes, "votes");
        NewApiRequest newApiRequest = new NewApiRequest("orders.getAmount", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersGetAmount$lambda$12(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        newApiRequest.addParam("votes", votes);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List ordersGetAmount$lambda$12(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends OrdersAmount>>() { // from class: com.vk.sdk.api.orders.OrdersService$ordersGetAmount$1$typeToken$1
        }.getType());
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest ordersGetById$default(OrdersService ordersService, Integer num, List list, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            list = null;
        }
        if ((i & 4) != 0) {
            bool = null;
        }
        return ordersService.ordersGetById(num, list, bool);
    }

    public final VKRequest<List<OrdersOrder>> ordersGetById(Integer orderId, List<Integer> orderIds, Boolean testMode) {
        NewApiRequest newApiRequest = new NewApiRequest("orders.getById", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersGetById$lambda$14(jsonElement);
            }
        });
        if (orderId != null) {
            newApiRequest.addParam("order_id", orderId.intValue());
        }
        if (orderIds != null) {
            newApiRequest.addParam("order_ids", orderIds);
        }
        if (testMode != null) {
            newApiRequest.addParam("test_mode", testMode.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List ordersGetById$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends OrdersOrder>>() { // from class: com.vk.sdk.api.orders.OrdersService$ordersGetById$1$typeToken$1
        }.getType());
    }

    public final VKRequest<OrdersSubscription> ordersGetUserSubscriptionById(UserId userId, int subscriptionId) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("orders.getUserSubscriptionById", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersGetUserSubscriptionById$lambda$19(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        newApiRequest.addParam("subscription_id", subscriptionId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final OrdersSubscription ordersGetUserSubscriptionById$lambda$19(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (OrdersSubscription) GsonHolder.INSTANCE.getGson().fromJson(it, OrdersSubscription.class);
    }

    public final VKRequest<OrdersGetUserSubscriptionsResponse> ordersGetUserSubscriptions(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("orders.getUserSubscriptions", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersGetUserSubscriptions$lambda$21(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final OrdersGetUserSubscriptionsResponse ordersGetUserSubscriptions$lambda$21(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (OrdersGetUserSubscriptionsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, OrdersGetUserSubscriptionsResponse.class);
    }

    public final VKRequest<BaseBoolInt> ordersUpdateSubscription(UserId userId, int subscriptionId, int price) {
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("orders.updateSubscription", new ApiResponseParser() { // from class: com.vk.sdk.api.orders.OrdersService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return OrdersService.ordersUpdateSubscription$lambda$23(jsonElement);
            }
        });
        newApiRequest.addParam("user_id", userId);
        newApiRequest.addParam("subscription_id", subscriptionId);
        newApiRequest.addParam(FirebaseAnalytics.Param.PRICE, price);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt ordersUpdateSubscription$lambda$23(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }
}
