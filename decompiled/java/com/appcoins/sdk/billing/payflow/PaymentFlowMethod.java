package com.appcoins.sdk.billing.payflow;

import java.io.Serializable;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PayflowResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00002\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0007\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\b6\u0018\u0000 \u00102\u00020\u0001:\u0005\u000f\u0010\u0011\u0012\u0013B\u0017\b\u0004\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\u0006J\u0013\u0010\u000b\u001a\u00020\f2\b\u0010\r\u001a\u0004\u0018\u00010\u0001H\u0096\u0002J\b\u0010\u000e\u001a\u00020\u0003H\u0016R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0011\u0010\u0004\u001a\u00020\u0005¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n\u0082\u0001\u0004\u0014\u0015\u0016\u0017¨\u0006\u0018"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "", "name", "", "priority", "", "(Ljava/lang/String;I)V", "getName", "()Ljava/lang/String;", "getPriority", "()I", "equals", "", "other", "toString", "AptoideGames", "Companion", "GamesHub", "Wallet", "WebPayment", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$Wallet;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$GamesHub;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$AptoideGames;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public abstract class PaymentFlowMethod {

    /* JADX INFO: renamed from: Companion, reason: from kotlin metadata */
    public static final Companion INSTANCE = new Companion(null);
    public static final String DEFAULT_PAYMENT_FLOW = "default";
    public static final String DEFAULT_WEB_PAYMENT_URL_VERSION = "v1";
    public static final int SCREEN_ORIENTATION_LANDSCAPE = 2;
    public static final int SCREEN_ORIENTATION_PORTRAIT = 1;
    private final String name;
    private final int priority;

    public /* synthetic */ PaymentFlowMethod(String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, i);
    }

    private PaymentFlowMethod(String str, int i) {
        this.name = str;
        this.priority = i;
    }

    public final String getName() {
        return this.name;
    }

    public final int getPriority() {
        return this.priority;
    }

    /* JADX INFO: compiled from: PayflowResponseMapper.kt */
    @Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$Wallet;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "name", "", "priority", "", "(Ljava/lang/String;I)V", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    public static final class Wallet extends PaymentFlowMethod {
        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public Wallet(String name, int i) {
            super(name, i, null);
            Intrinsics.checkNotNullParameter(name, "name");
        }
    }

    /* JADX INFO: compiled from: PayflowResponseMapper.kt */
    @Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$GamesHub;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "name", "", "priority", "", "(Ljava/lang/String;I)V", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    public static final class GamesHub extends PaymentFlowMethod {
        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public GamesHub(String name, int i) {
            super(name, i, null);
            Intrinsics.checkNotNullParameter(name, "name");
        }
    }

    /* JADX INFO: compiled from: PayflowResponseMapper.kt */
    @Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$AptoideGames;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "name", "", "priority", "", "(Ljava/lang/String;I)V", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    public static final class AptoideGames extends PaymentFlowMethod {
        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public AptoideGames(String name, int i) {
            super(name, i, null);
            Intrinsics.checkNotNullParameter(name, "name");
        }
    }

    /* JADX INFO: compiled from: PayflowResponseMapper.kt */
    @Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0007\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\u0000\n\u0002\b\u0004\u0018\u0000 \u00152\u00020\u0001:\u0002\u0015\u0016B3\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\b\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\b\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\b\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\nJ\u0013\u0010\u0010\u001a\u00020\u00112\b\u0010\u0012\u001a\u0004\u0018\u00010\u0013H\u0096\u0002J\b\u0010\u0014\u001a\u00020\u0003H\u0016R\u0013\u0010\u0007\u001a\u0004\u0018\u00010\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0013\u0010\u0006\u001a\u0004\u0018\u00010\u0003¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\fR\u0013\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000f¨\u0006\u0017"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "name", "", "priority", "", "version", "paymentFlow", "webViewDetails", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails;", "(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails;)V", "getPaymentFlow", "()Ljava/lang/String;", "getVersion", "getWebViewDetails", "()Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails;", "equals", "", "other", "", "toString", "Companion", "WebViewDetails", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    public static final class WebPayment extends PaymentFlowMethod {

        /* JADX INFO: renamed from: Companion, reason: from kotlin metadata */
        public static final Companion INSTANCE = new Companion(null);
        private final String paymentFlow;
        private final String version;
        private final WebViewDetails webViewDetails;

        public final String getVersion() {
            return this.version;
        }

        public final String getPaymentFlow() {
            return this.paymentFlow;
        }

        public final WebViewDetails getWebViewDetails() {
            return this.webViewDetails;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public WebPayment(String name, int i, String str, String str2, WebViewDetails webViewDetails) {
            super(name, i, null);
            Intrinsics.checkNotNullParameter(name, "name");
            this.version = str;
            this.paymentFlow = str2;
            this.webViewDetails = webViewDetails;
        }

        /* JADX INFO: compiled from: PayflowResponseMapper.kt */
        @Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0013\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\u0000\n\u0002\b\u0004\n\u0002\u0010\u000e\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001:\u0001!B)\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007J\u0010\u0010\u0013\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0005HÆ\u0003J2\u0010\u0016\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0017J\u0013\u0010\u0018\u001a\u00020\u00192\b\u0010\u001a\u001a\u0004\u0018\u00010\u001bHÖ\u0003J\u0006\u0010\u001c\u001a\u00020\u0019J\u0006\u0010\u001d\u001a\u00020\u0019J\t\u0010\u001e\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001f\u001a\u00020 HÖ\u0001R\u001e\u0010\u0002\u001a\u0004\u0018\u00010\u0003X\u0086\u000e¢\u0006\u0010\n\u0002\u0010\f\u001a\u0004\b\b\u0010\t\"\u0004\b\n\u0010\u000bR\u001c\u0010\u0004\u001a\u0004\u0018\u00010\u0005X\u0086\u000e¢\u0006\u000e\n\u0000\u001a\u0004\b\r\u0010\u000e\"\u0004\b\u000f\u0010\u0010R\u001c\u0010\u0006\u001a\u0004\u0018\u00010\u0005X\u0086\u000e¢\u0006\u000e\n\u0000\u001a\u0004\b\u0011\u0010\u000e\"\u0004\b\u0012\u0010\u0010¨\u0006\""}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails;", "Ljava/io/Serializable;", "forcedScreenOrientation", "", "landscapeScreenDimensions", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;", "portraitScreenDimensions", "(Ljava/lang/Integer;Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;)V", "getForcedScreenOrientation", "()Ljava/lang/Integer;", "setForcedScreenOrientation", "(Ljava/lang/Integer;)V", "Ljava/lang/Integer;", "getLandscapeScreenDimensions", "()Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;", "setLandscapeScreenDimensions", "(Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;)V", "getPortraitScreenDimensions", "setPortraitScreenDimensions", "component1", "component2", "component3", "copy", "(Ljava/lang/Integer;Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;)Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails;", "equals", "", "other", "", "hasLandscapeDetails", "hasPortraitDetails", "hashCode", "toString", "", "OrientedScreenDimensions", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
        public static final /* data */ class WebViewDetails implements Serializable {
            private Integer forcedScreenOrientation;
            private OrientedScreenDimensions landscapeScreenDimensions;
            private OrientedScreenDimensions portraitScreenDimensions;

            public WebViewDetails() {
                this(null, null, null, 7, null);
            }

            public static /* synthetic */ WebViewDetails copy$default(WebViewDetails webViewDetails, Integer num, OrientedScreenDimensions orientedScreenDimensions, OrientedScreenDimensions orientedScreenDimensions2, int i, Object obj) {
                if ((i & 1) != 0) {
                    num = webViewDetails.forcedScreenOrientation;
                }
                if ((i & 2) != 0) {
                    orientedScreenDimensions = webViewDetails.landscapeScreenDimensions;
                }
                if ((i & 4) != 0) {
                    orientedScreenDimensions2 = webViewDetails.portraitScreenDimensions;
                }
                return webViewDetails.copy(num, orientedScreenDimensions, orientedScreenDimensions2);
            }

            /* JADX INFO: renamed from: component1, reason: from getter */
            public final Integer getForcedScreenOrientation() {
                return this.forcedScreenOrientation;
            }

            /* JADX INFO: renamed from: component2, reason: from getter */
            public final OrientedScreenDimensions getLandscapeScreenDimensions() {
                return this.landscapeScreenDimensions;
            }

            /* JADX INFO: renamed from: component3, reason: from getter */
            public final OrientedScreenDimensions getPortraitScreenDimensions() {
                return this.portraitScreenDimensions;
            }

            public final WebViewDetails copy(Integer forcedScreenOrientation, OrientedScreenDimensions landscapeScreenDimensions, OrientedScreenDimensions portraitScreenDimensions) {
                return new WebViewDetails(forcedScreenOrientation, landscapeScreenDimensions, portraitScreenDimensions);
            }

            public boolean equals(Object other) {
                if (this == other) {
                    return true;
                }
                if (!(other instanceof WebViewDetails)) {
                    return false;
                }
                WebViewDetails webViewDetails = (WebViewDetails) other;
                return Intrinsics.areEqual(this.forcedScreenOrientation, webViewDetails.forcedScreenOrientation) && Intrinsics.areEqual(this.landscapeScreenDimensions, webViewDetails.landscapeScreenDimensions) && Intrinsics.areEqual(this.portraitScreenDimensions, webViewDetails.portraitScreenDimensions);
            }

            public int hashCode() {
                Integer num = this.forcedScreenOrientation;
                int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
                OrientedScreenDimensions orientedScreenDimensions = this.landscapeScreenDimensions;
                int iHashCode2 = (iHashCode + (orientedScreenDimensions == null ? 0 : orientedScreenDimensions.hashCode())) * 31;
                OrientedScreenDimensions orientedScreenDimensions2 = this.portraitScreenDimensions;
                return iHashCode2 + (orientedScreenDimensions2 != null ? orientedScreenDimensions2.hashCode() : 0);
            }

            public String toString() {
                return "WebViewDetails(forcedScreenOrientation=" + this.forcedScreenOrientation + ", landscapeScreenDimensions=" + this.landscapeScreenDimensions + ", portraitScreenDimensions=" + this.portraitScreenDimensions + ')';
            }

            public WebViewDetails(Integer num, OrientedScreenDimensions orientedScreenDimensions, OrientedScreenDimensions orientedScreenDimensions2) {
                this.forcedScreenOrientation = num;
                this.landscapeScreenDimensions = orientedScreenDimensions;
                this.portraitScreenDimensions = orientedScreenDimensions2;
            }

            public /* synthetic */ WebViewDetails(Integer num, OrientedScreenDimensions orientedScreenDimensions, OrientedScreenDimensions orientedScreenDimensions2, int i, DefaultConstructorMarker defaultConstructorMarker) {
                this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : orientedScreenDimensions, (i & 4) != 0 ? null : orientedScreenDimensions2);
            }

            public final Integer getForcedScreenOrientation() {
                return this.forcedScreenOrientation;
            }

            public final void setForcedScreenOrientation(Integer num) {
                this.forcedScreenOrientation = num;
            }

            public final OrientedScreenDimensions getLandscapeScreenDimensions() {
                return this.landscapeScreenDimensions;
            }

            public final void setLandscapeScreenDimensions(OrientedScreenDimensions orientedScreenDimensions) {
                this.landscapeScreenDimensions = orientedScreenDimensions;
            }

            public final OrientedScreenDimensions getPortraitScreenDimensions() {
                return this.portraitScreenDimensions;
            }

            public final void setPortraitScreenDimensions(OrientedScreenDimensions orientedScreenDimensions) {
                this.portraitScreenDimensions = orientedScreenDimensions;
            }

            /* JADX WARN: Removed duplicated region for block: B:14:0x001b  */
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public final boolean hasLandscapeDetails() {
                /*
                    r2 = this;
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.landscapeScreenDimensions
                    if (r0 == 0) goto L34
                    r1 = 0
                    if (r0 != 0) goto L9
                    r0 = r1
                    goto Ld
                L9:
                    java.lang.Integer r0 = r0.getHeightDp()
                Ld:
                    if (r0 != 0) goto L1b
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.landscapeScreenDimensions
                    if (r0 != 0) goto L15
                    r0 = r1
                    goto L19
                L15:
                    java.lang.Double r0 = r0.getHeightPercentage()
                L19:
                    if (r0 == 0) goto L34
                L1b:
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.landscapeScreenDimensions
                    if (r0 != 0) goto L21
                    r0 = r1
                    goto L25
                L21:
                    java.lang.Integer r0 = r0.getWidthDp()
                L25:
                    if (r0 != 0) goto L32
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.landscapeScreenDimensions
                    if (r0 != 0) goto L2c
                    goto L30
                L2c:
                    java.lang.Double r1 = r0.getWidthPercentage()
                L30:
                    if (r1 == 0) goto L34
                L32:
                    r0 = 1
                    goto L35
                L34:
                    r0 = 0
                L35:
                    return r0
                */
                throw new UnsupportedOperationException("Method not decompiled: com.appcoins.sdk.billing.payflow.PaymentFlowMethod.WebPayment.WebViewDetails.hasLandscapeDetails():boolean");
            }

            /* JADX WARN: Removed duplicated region for block: B:14:0x001b  */
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public final boolean hasPortraitDetails() {
                /*
                    r2 = this;
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.portraitScreenDimensions
                    if (r0 == 0) goto L34
                    r1 = 0
                    if (r0 != 0) goto L9
                    r0 = r1
                    goto Ld
                L9:
                    java.lang.Integer r0 = r0.getHeightDp()
                Ld:
                    if (r0 != 0) goto L1b
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.portraitScreenDimensions
                    if (r0 != 0) goto L15
                    r0 = r1
                    goto L19
                L15:
                    java.lang.Double r0 = r0.getHeightPercentage()
                L19:
                    if (r0 == 0) goto L34
                L1b:
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.portraitScreenDimensions
                    if (r0 != 0) goto L21
                    r0 = r1
                    goto L25
                L21:
                    java.lang.Integer r0 = r0.getWidthDp()
                L25:
                    if (r0 != 0) goto L32
                    com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions r0 = r2.portraitScreenDimensions
                    if (r0 != 0) goto L2c
                    goto L30
                L2c:
                    java.lang.Double r1 = r0.getWidthPercentage()
                L30:
                    if (r1 == 0) goto L34
                L32:
                    r0 = 1
                    goto L35
                L34:
                    r0 = 0
                L35:
                    return r0
                */
                throw new UnsupportedOperationException("Method not decompiled: com.appcoins.sdk.billing.payflow.PaymentFlowMethod.WebPayment.WebViewDetails.hasPortraitDetails():boolean");
            }

            /* JADX INFO: compiled from: PayflowResponseMapper.kt */
            @Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u0006\n\u0002\b\u0017\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B-\u0012\b\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\b\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\b\u0010\u0005\u001a\u0004\u0018\u00010\u0006\u0012\b\u0010\u0007\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\bJ\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\nJ\u0010\u0010\u0019\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u0010\u0010\u001a\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u000fJ>\u0010\u001b\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0006HÆ\u0001¢\u0006\u0002\u0010\u001cJ\u0013\u0010\u001d\u001a\u00020\u001e2\b\u0010\u001f\u001a\u0004\u0018\u00010 HÖ\u0003J\t\u0010!\u001a\u00020\u0003HÖ\u0001J\t\u0010\"\u001a\u00020#HÖ\u0001R\u001e\u0010\u0004\u001a\u0004\u0018\u00010\u0003X\u0086\u000e¢\u0006\u0010\n\u0002\u0010\r\u001a\u0004\b\t\u0010\n\"\u0004\b\u000b\u0010\fR\u001e\u0010\u0007\u001a\u0004\u0018\u00010\u0006X\u0086\u000e¢\u0006\u0010\n\u0002\u0010\u0012\u001a\u0004\b\u000e\u0010\u000f\"\u0004\b\u0010\u0010\u0011R\u001e\u0010\u0002\u001a\u0004\u0018\u00010\u0003X\u0086\u000e¢\u0006\u0010\n\u0002\u0010\r\u001a\u0004\b\u0013\u0010\n\"\u0004\b\u0014\u0010\fR\u001e\u0010\u0005\u001a\u0004\u0018\u00010\u0006X\u0086\u000e¢\u0006\u0010\n\u0002\u0010\u0012\u001a\u0004\b\u0015\u0010\u000f\"\u0004\b\u0016\u0010\u0011¨\u0006$"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;", "Ljava/io/Serializable;", "widthDp", "", "heightDp", "widthPercentage", "", "heightPercentage", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Double;Ljava/lang/Double;)V", "getHeightDp", "()Ljava/lang/Integer;", "setHeightDp", "(Ljava/lang/Integer;)V", "Ljava/lang/Integer;", "getHeightPercentage", "()Ljava/lang/Double;", "setHeightPercentage", "(Ljava/lang/Double;)V", "Ljava/lang/Double;", "getWidthDp", "setWidthDp", "getWidthPercentage", "setWidthPercentage", "component1", "component2", "component3", "component4", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Double;Ljava/lang/Double;)Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$WebViewDetails$OrientedScreenDimensions;", "equals", "", "other", "", "hashCode", "toString", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
            public static final /* data */ class OrientedScreenDimensions implements Serializable {
                private Integer heightDp;
                private Double heightPercentage;
                private Integer widthDp;
                private Double widthPercentage;

                public static /* synthetic */ OrientedScreenDimensions copy$default(OrientedScreenDimensions orientedScreenDimensions, Integer num, Integer num2, Double d, Double d2, int i, Object obj) {
                    if ((i & 1) != 0) {
                        num = orientedScreenDimensions.widthDp;
                    }
                    if ((i & 2) != 0) {
                        num2 = orientedScreenDimensions.heightDp;
                    }
                    if ((i & 4) != 0) {
                        d = orientedScreenDimensions.widthPercentage;
                    }
                    if ((i & 8) != 0) {
                        d2 = orientedScreenDimensions.heightPercentage;
                    }
                    return orientedScreenDimensions.copy(num, num2, d, d2);
                }

                /* JADX INFO: renamed from: component1, reason: from getter */
                public final Integer getWidthDp() {
                    return this.widthDp;
                }

                /* JADX INFO: renamed from: component2, reason: from getter */
                public final Integer getHeightDp() {
                    return this.heightDp;
                }

                /* JADX INFO: renamed from: component3, reason: from getter */
                public final Double getWidthPercentage() {
                    return this.widthPercentage;
                }

                /* JADX INFO: renamed from: component4, reason: from getter */
                public final Double getHeightPercentage() {
                    return this.heightPercentage;
                }

                public final OrientedScreenDimensions copy(Integer widthDp, Integer heightDp, Double widthPercentage, Double heightPercentage) {
                    return new OrientedScreenDimensions(widthDp, heightDp, widthPercentage, heightPercentage);
                }

                public boolean equals(Object other) {
                    if (this == other) {
                        return true;
                    }
                    if (!(other instanceof OrientedScreenDimensions)) {
                        return false;
                    }
                    OrientedScreenDimensions orientedScreenDimensions = (OrientedScreenDimensions) other;
                    return Intrinsics.areEqual(this.widthDp, orientedScreenDimensions.widthDp) && Intrinsics.areEqual(this.heightDp, orientedScreenDimensions.heightDp) && Intrinsics.areEqual((Object) this.widthPercentage, (Object) orientedScreenDimensions.widthPercentage) && Intrinsics.areEqual((Object) this.heightPercentage, (Object) orientedScreenDimensions.heightPercentage);
                }

                public int hashCode() {
                    Integer num = this.widthDp;
                    int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
                    Integer num2 = this.heightDp;
                    int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
                    Double d = this.widthPercentage;
                    int iHashCode3 = (iHashCode2 + (d == null ? 0 : d.hashCode())) * 31;
                    Double d2 = this.heightPercentage;
                    return iHashCode3 + (d2 != null ? d2.hashCode() : 0);
                }

                public String toString() {
                    return "OrientedScreenDimensions(widthDp=" + this.widthDp + ", heightDp=" + this.heightDp + ", widthPercentage=" + this.widthPercentage + ", heightPercentage=" + this.heightPercentage + ')';
                }

                public OrientedScreenDimensions(Integer num, Integer num2, Double d, Double d2) {
                    this.widthDp = num;
                    this.heightDp = num2;
                    this.widthPercentage = d;
                    this.heightPercentage = d2;
                }

                public final Integer getWidthDp() {
                    return this.widthDp;
                }

                public final void setWidthDp(Integer num) {
                    this.widthDp = num;
                }

                public final Integer getHeightDp() {
                    return this.heightDp;
                }

                public final void setHeightDp(Integer num) {
                    this.heightDp = num;
                }

                public final Double getWidthPercentage() {
                    return this.widthPercentage;
                }

                public final void setWidthPercentage(Double d) {
                    this.widthPercentage = d;
                }

                public final Double getHeightPercentage() {
                    return this.heightPercentage;
                }

                public final void setHeightPercentage(Double d) {
                    this.heightPercentage = d;
                }
            }
        }

        /* JADX INFO: compiled from: PayflowResponseMapper.kt */
        @Metadata(d1 = {"\u0000$\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0000\b\u0086\u0003\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J \u0010\u0003\u001a\u00020\u00042\b\u0010\u0005\u001a\u0004\u0018\u00010\u00062\u0006\u0010\u0007\u001a\u00020\b2\u0006\u0010\t\u001a\u00020\n¨\u0006\u000b"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment$Companion;", "", "()V", "fromJsonObject", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$WebPayment;", "paymentMethodsJsonObject", "Lorg/json/JSONObject;", "methodName", "", "priority", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
        public static final class Companion {
            public /* synthetic */ Companion(DefaultConstructorMarker defaultConstructorMarker) {
                this();
            }

            private Companion() {
            }

            /* JADX WARN: Removed duplicated region for block: B:4:0x000f  */
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public final com.appcoins.sdk.billing.payflow.PaymentFlowMethod.WebPayment fromJsonObject(org.json.JSONObject r17, java.lang.String r18, int r19) {
                /*
                    Method dump skipped, instruction units count: 344
                    To view this dump add '--comments-level debug' option
                */
                throw new UnsupportedOperationException("Method not decompiled: com.appcoins.sdk.billing.payflow.PaymentFlowMethod.WebPayment.Companion.fromJsonObject(org.json.JSONObject, java.lang.String, int):com.appcoins.sdk.billing.payflow.PaymentFlowMethod$WebPayment");
            }
        }

        @Override // com.appcoins.sdk.billing.payflow.PaymentFlowMethod
        public String toString() {
            return ((Object) getClass().getName()) + ": [name: " + getName() + ", priority: " + getPriority() + ", version: " + ((Object) this.version) + ", paymentFlow: " + ((Object) this.paymentFlow) + ", webViewDetails: " + this.webViewDetails + ']';
        }

        @Override // com.appcoins.sdk.billing.payflow.PaymentFlowMethod
        public boolean equals(Object other) {
            if (other == null || !Intrinsics.areEqual(other.getClass(), getClass())) {
                return false;
            }
            WebPayment webPayment = (WebPayment) other;
            return Intrinsics.areEqual(webPayment.getName(), getName()) && webPayment.getPriority() == getPriority() && Intrinsics.areEqual(webPayment.paymentFlow, this.paymentFlow) && Intrinsics.areEqual(webPayment.version, this.version) && Intrinsics.areEqual(webPayment.webViewDetails, this.webViewDetails);
        }
    }

    public String toString() {
        return ((Object) getClass().getName()) + ": [name: " + this.name + ", priority: " + this.priority + ']';
    }

    public boolean equals(Object other) {
        if (other == null || !Intrinsics.areEqual(other.getClass(), getClass())) {
            return false;
        }
        PaymentFlowMethod paymentFlowMethod = (PaymentFlowMethod) other;
        return Intrinsics.areEqual(paymentFlowMethod.name, this.name) && paymentFlowMethod.priority == this.priority;
    }

    /* JADX INFO: compiled from: PayflowResponseMapper.kt */
    @Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0010!\n\u0002\u0018\u0002\n\u0002\b\u0002\b\u0086\u0003\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0018\u0010\t\u001a\u0004\u0018\u00010\u00042\u000e\u0010\n\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u000bJ\u0016\u0010\r\u001a\u0004\u0018\u00010\u00042\f\u0010\n\u001a\b\u0012\u0004\u0012\u00020\f0\u000bR\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0007X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\b\u001a\u00020\u0007X\u0086T¢\u0006\u0002\n\u0000¨\u0006\u000e"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod$Companion;", "", "()V", "DEFAULT_PAYMENT_FLOW", "", "DEFAULT_WEB_PAYMENT_URL_VERSION", "SCREEN_ORIENTATION_LANDSCAPE", "", "SCREEN_ORIENTATION_PORTRAIT", "getPaymentFlowFromPayflowMethod", "payflowMethodsList", "", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "getPaymentUrlVersionFromPayflowMethod", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    public static final class Companion {
        public /* synthetic */ Companion(DefaultConstructorMarker defaultConstructorMarker) {
            this();
        }

        private Companion() {
        }

        public final String getPaymentUrlVersionFromPayflowMethod(List<PaymentFlowMethod> payflowMethodsList) {
            Object next;
            Intrinsics.checkNotNullParameter(payflowMethodsList, "payflowMethodsList");
            Iterator<T> it = payflowMethodsList.iterator();
            while (true) {
                if (!it.hasNext()) {
                    next = null;
                    break;
                }
                next = it.next();
                if (((PaymentFlowMethod) next) instanceof WebPayment) {
                    break;
                }
            }
            WebPayment webPayment = (WebPayment) next;
            if (webPayment == null) {
                return null;
            }
            return webPayment.getVersion();
        }

        public final String getPaymentFlowFromPayflowMethod(List<PaymentFlowMethod> payflowMethodsList) {
            Object next;
            PaymentFlowMethod paymentFlowMethod;
            if (payflowMethodsList == null) {
                paymentFlowMethod = null;
            } else {
                Iterator<T> it = payflowMethodsList.iterator();
                while (true) {
                    if (!it.hasNext()) {
                        next = null;
                        break;
                    }
                    next = it.next();
                    if (((PaymentFlowMethod) next) instanceof WebPayment) {
                        break;
                    }
                }
                paymentFlowMethod = (PaymentFlowMethod) next;
            }
            WebPayment webPayment = (WebPayment) paymentFlowMethod;
            if (webPayment == null) {
                return null;
            }
            return webPayment.getPaymentFlow();
        }
    }
}
