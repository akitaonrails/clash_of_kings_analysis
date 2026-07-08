package com.twitter.sdk.android.core.internal.scribe;

import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import net.aihelp.ui.helper.LogoutMqttHelper;

/* JADX INFO: loaded from: classes3.dex */
public class SyndicationClientEvent extends ScribeEvent {
    public static final String CLIENT_NAME = "tfw";
    private static final String SCRIBE_CATEGORY = "tfw_client_event";

    @SerializedName("event_info")
    public final String eventInfo;

    @SerializedName("external_ids")
    public final ExternalIds externalIds;

    @SerializedName(AnalyticsSuperLabels.LANGUAGE)
    public final String language;

    public SyndicationClientEvent(EventNamespace eventNamespace, String str, long j, String str2, String str3, List<ScribeItem> list) {
        super(SCRIBE_CATEGORY, eventNamespace, j, list);
        this.language = str2;
        this.eventInfo = str;
        this.externalIds = new ExternalIds(str3);
    }

    public class ExternalIds {

        @SerializedName(LogoutMqttHelper.LOGOUT_TYPE_ACTION_DISPLAY)
        public final String adId;

        public ExternalIds(String str) {
            this.adId = str;
        }
    }
}
