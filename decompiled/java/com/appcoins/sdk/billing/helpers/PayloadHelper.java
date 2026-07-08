package com.appcoins.sdk.billing.helpers;

import android.net.Uri;

/* JADX INFO: loaded from: classes.dex */
public class PayloadHelper {
    private static final String ORDER_PARAMETER = "order_reference";
    private static final String ORIGIN_PARAMETER = "origin";
    private static final String PAYLOAD_PARAMETER = "payload";
    private static final String SCHEME = "appcoins";

    public static String buildIntentPayload(String orderReference, String developerPayload, String origin) {
        Uri.Builder builder = new Uri.Builder();
        builder.scheme(SCHEME).authority("appcoins.io");
        if (developerPayload != null && !developerPayload.isEmpty()) {
            builder.appendQueryParameter("payload", developerPayload);
        }
        if (orderReference != null && !orderReference.isEmpty()) {
            builder.appendQueryParameter("order_reference", orderReference);
        }
        if (origin != null && !origin.isEmpty()) {
            builder.appendQueryParameter("origin", origin);
        }
        return builder.toString();
    }

    public static String getPayload(String uriString) {
        Uri uriCheckRequirements = checkRequirements(uriString);
        if (uriCheckRequirements == null) {
            return null;
        }
        return uriCheckRequirements.getQueryParameter("payload");
    }

    private static Uri checkRequirements(String uriString) {
        if (uriString == null) {
            return null;
        }
        Uri uri = Uri.parse(uriString);
        if (SCHEME.equalsIgnoreCase(uri.getScheme())) {
            return uri;
        }
        throw new IllegalArgumentException();
    }

    public static String getOrderReference(String uriString) {
        Uri uriCheckRequirements = checkRequirements(uriString);
        if (uriCheckRequirements == null) {
            return null;
        }
        return uriCheckRequirements.getQueryParameter("order_reference");
    }

    public static String getOrigin(String uriString) {
        Uri uriCheckRequirements = checkRequirements(uriString);
        if (uriCheckRequirements == null) {
            return null;
        }
        return uriCheckRequirements.getQueryParameter("origin");
    }
}
