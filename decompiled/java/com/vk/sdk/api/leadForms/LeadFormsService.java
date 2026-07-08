package com.vk.sdk.api.leadForms;

import com.google.android.gms.common.data.DataBufferUtils;
import com.google.android.gms.measurement.api.AppMeasurementSdk;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.NewApiRequest;
import java.util.List;
import kotlin.Metadata;
import kotlin.Unit;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: LeadFormsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00004\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010 \n\u0002\b\u000e\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u00ad\u0001\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\t2\u0006\u0010\u000b\u001a\u00020\t2\u0006\u0010\f\u001a\u00020\t2\u0006\u0010\r\u001a\u00020\t2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\u0007\u0018\u00010\u00162\u0010\b\u0002\u0010\u0017\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\u0016¢\u0006\u0002\u0010\u0018J\u001c\u0010\u0019\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u001a\u001a\u00020\u0007J\u001c\u0010\u001b\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u001a\u001a\u00020\u0007J9\u0010\u001c\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u001a\u001a\u00020\u00072\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\u001fJ\f\u0010 \u001a\b\u0012\u0004\u0012\u00020\u00050\u0004J\u0014\u0010!\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u0007Jµ\u0001\u0010\"\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u001a\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\t2\u0006\u0010\u000b\u001a\u00020\t2\u0006\u0010\f\u001a\u00020\t2\u0006\u0010\r\u001a\u00020\t2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00122\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\u0007\u0018\u00010\u00162\u0010\b\u0002\u0010\u0017\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010\u0016¢\u0006\u0002\u0010#¨\u0006$"}, d2 = {"Lcom/vk/sdk/api/leadForms/LeadFormsService;", "", "()V", "leadFormsCreate", "Lcom/vk/api/sdk/requests/VKRequest;", "", "groupId", "", "name", "", "title", "description", "questions", "policyLinkUrl", "photo", "confirmation", "siteLinkUrl", AppMeasurementSdk.ConditionalUserProperty.ACTIVE, "", "oncePerUser", "pixelCode", "notifyAdmins", "", "notifyEmails", "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/String;Ljava/util/List;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "leadFormsDelete", "formId", "leadFormsGet", "leadFormsGetLeads", "limit", "nextPageToken", "(IILjava/lang/Integer;Ljava/lang/String;)Lcom/vk/api/sdk/requests/VKRequest;", "leadFormsGetUploadURL", "leadFormsList", "leadFormsUpdate", "(IILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/String;Ljava/util/List;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class LeadFormsService {
    public final VKRequest<Unit> leadFormsCreate(int groupId, String name, String title, String description, String questions, String policyLinkUrl, String photo, String confirmation, String siteLinkUrl, Boolean active, Boolean oncePerUser, String pixelCode, List<Integer> notifyAdmins, List<String> notifyEmails) {
        Intrinsics.checkNotNullParameter(name, "name");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(questions, "questions");
        Intrinsics.checkNotNullParameter(policyLinkUrl, "policyLinkUrl");
        NewApiRequest newApiRequest = new NewApiRequest("leadForms.create", new ApiResponseParser() { // from class: com.vk.sdk.api.leadForms.LeadFormsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return LeadFormsService.leadFormsCreate$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("name", name);
        newApiRequest.addParam("title", title);
        newApiRequest.addParam("description", description);
        newApiRequest.addParam("questions", questions);
        newApiRequest.addParam("policy_link_url", policyLinkUrl);
        if (photo != null) {
            newApiRequest.addParam("photo", photo);
        }
        if (confirmation != null) {
            newApiRequest.addParam("confirmation", confirmation);
        }
        if (siteLinkUrl != null) {
            newApiRequest.addParam("site_link_url", siteLinkUrl);
        }
        if (active != null) {
            newApiRequest.addParam(AppMeasurementSdk.ConditionalUserProperty.ACTIVE, active.booleanValue());
        }
        if (oncePerUser != null) {
            newApiRequest.addParam("once_per_user", oncePerUser.booleanValue());
        }
        if (pixelCode != null) {
            newApiRequest.addParam("pixel_code", pixelCode);
        }
        if (notifyAdmins != null) {
            newApiRequest.addParam("notify_admins", notifyAdmins);
        }
        if (notifyEmails != null) {
            newApiRequest.addParam("notify_emails", notifyEmails);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit leadFormsCreate$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public final VKRequest<Unit> leadFormsDelete(int groupId, int formId) {
        NewApiRequest newApiRequest = new NewApiRequest("leadForms.delete", new ApiResponseParser() { // from class: com.vk.sdk.api.leadForms.LeadFormsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return LeadFormsService.leadFormsDelete$lambda$10(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("form_id", formId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit leadFormsDelete$lambda$10(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public final VKRequest<Unit> leadFormsGet(int groupId, int formId) {
        NewApiRequest newApiRequest = new NewApiRequest("leadForms.get", new ApiResponseParser() { // from class: com.vk.sdk.api.leadForms.LeadFormsService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return LeadFormsService.leadFormsGet$lambda$12(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("form_id", formId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit leadFormsGet$lambda$12(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public static /* synthetic */ VKRequest leadFormsGetLeads$default(LeadFormsService leadFormsService, int i, int i2, Integer num, String str, int i3, Object obj) {
        if ((i3 & 4) != 0) {
            num = null;
        }
        if ((i3 & 8) != 0) {
            str = null;
        }
        return leadFormsService.leadFormsGetLeads(i, i2, num, str);
    }

    public final VKRequest<Unit> leadFormsGetLeads(int groupId, int formId, Integer limit, String nextPageToken) {
        NewApiRequest newApiRequest = new NewApiRequest("leadForms.getLeads", new ApiResponseParser() { // from class: com.vk.sdk.api.leadForms.LeadFormsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return LeadFormsService.leadFormsGetLeads$lambda$14(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("form_id", formId);
        if (limit != null) {
            newApiRequest.addParam("limit", limit.intValue());
        }
        if (nextPageToken != null) {
            newApiRequest.addParam(DataBufferUtils.KEY_NEXT_PAGE_TOKEN, nextPageToken);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit leadFormsGetLeads$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public final VKRequest<Unit> leadFormsGetUploadURL() {
        return new NewApiRequest("leadForms.getUploadURL", new ApiResponseParser() { // from class: com.vk.sdk.api.leadForms.LeadFormsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return LeadFormsService.leadFormsGetUploadURL$lambda$18(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit leadFormsGetUploadURL$lambda$18(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public final VKRequest<Unit> leadFormsList(int groupId) {
        NewApiRequest newApiRequest = new NewApiRequest("leadForms.list", new ApiResponseParser() { // from class: com.vk.sdk.api.leadForms.LeadFormsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return LeadFormsService.leadFormsList$lambda$19(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit leadFormsList$lambda$19(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    public final VKRequest<Unit> leadFormsUpdate(int groupId, int formId, String name, String title, String description, String questions, String policyLinkUrl, String photo, String confirmation, String siteLinkUrl, Boolean active, Boolean oncePerUser, String pixelCode, List<Integer> notifyAdmins, List<String> notifyEmails) {
        Intrinsics.checkNotNullParameter(name, "name");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(questions, "questions");
        Intrinsics.checkNotNullParameter(policyLinkUrl, "policyLinkUrl");
        NewApiRequest newApiRequest = new NewApiRequest("leadForms.update", new ApiResponseParser() { // from class: com.vk.sdk.api.leadForms.LeadFormsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return LeadFormsService.leadFormsUpdate$lambda$21(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("form_id", formId);
        newApiRequest.addParam("name", name);
        newApiRequest.addParam("title", title);
        newApiRequest.addParam("description", description);
        newApiRequest.addParam("questions", questions);
        newApiRequest.addParam("policy_link_url", policyLinkUrl);
        if (photo != null) {
            newApiRequest.addParam("photo", photo);
        }
        if (confirmation != null) {
            newApiRequest.addParam("confirmation", confirmation);
        }
        if (siteLinkUrl != null) {
            newApiRequest.addParam("site_link_url", siteLinkUrl);
        }
        if (active != null) {
            newApiRequest.addParam(AppMeasurementSdk.ConditionalUserProperty.ACTIVE, active.booleanValue());
        }
        if (oncePerUser != null) {
            newApiRequest.addParam("once_per_user", oncePerUser.booleanValue());
        }
        if (pixelCode != null) {
            newApiRequest.addParam("pixel_code", pixelCode);
        }
        if (notifyAdmins != null) {
            newApiRequest.addParam("notify_admins", notifyAdmins);
        }
        if (notifyEmails != null) {
            newApiRequest.addParam("notify_emails", notifyEmails);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit leadFormsUpdate$lambda$21(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }
}
