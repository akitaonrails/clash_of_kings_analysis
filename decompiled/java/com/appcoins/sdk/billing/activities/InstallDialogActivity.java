package com.appcoins.sdk.billing.activities;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.res.Resources;
import android.graphics.Color;
import android.graphics.PorterDuff;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.text.SpannableStringBuilder;
import android.text.style.StyleSpan;
import android.util.TypedValue;
import android.view.View;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.appcoins.billing.sdk.BuildConfig;
import com.appcoins.billing.sdk.R;
import com.appcoins.sdk.billing.BuyItemProperties;
import com.appcoins.sdk.billing.analytics.SdkAnalytics;
import com.appcoins.sdk.billing.analytics.SdkUpdateFlowActions;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.listeners.PaymentResponseStream;
import com.appcoins.sdk.billing.listeners.PendingPurchaseStream;
import com.appcoins.sdk.billing.listeners.SDKPaymentResponse;
import com.appcoins.sdk.billing.usecases.GetAppInstalledVersion;
import com.appcoins.sdk.billing.utils.LayoutUtils;
import com.appcoins.sdk.core.logger.Logger;
import com.facebook.internal.AnalyticsEvents;
import com.google.android.gms.cast.MediaError;
import com.parse.ParseException;
import kotlin.Pair;

/* JADX INFO: loaded from: classes.dex */
public class InstallDialogActivity extends Activity {
    private static final String BUY_ITEM_PROPERTIES = "buy_item_properties";
    private static final String INSTALL_BUTTON_COLOR = "#ffffbb33";
    private static final String INSTALL_BUTTON_TEXT_COLOR = "#ffffffff";
    private static final int MINIMUM_APTOIDE_VERSION = 9908;
    public BuyItemProperties buyItemProperties;
    public SdkAnalytics sdkAnalytics;
    private boolean shouldSendCancelResult = true;

    public static Intent newIntent(Context context, BuyItemProperties buyItemProperties) {
        Intent intent = new Intent(context, (Class<?>) InstallDialogActivity.class);
        intent.putExtra(BUY_ITEM_PROPERTIES, buyItemProperties);
        return intent;
    }

    @Override // android.app.Activity
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        this.buyItemProperties = (BuyItemProperties) getIntent().getSerializableExtra(BUY_ITEM_PROPERTIES);
        this.sdkAnalytics = WalletUtils.INSTANCE.getSdkAnalytics();
        String str = "market://details?id=com.appcoins.wallet&utm_source=appcoinssdk&app_source=" + getPackageName();
        Logger.logInfo("Starting InstallDialogActivity");
        showInstallationDialog(setupInstallationDialog(str));
        this.sdkAnalytics.walletInstallImpression();
    }

    @Override // android.app.Activity
    protected void onResume() {
        super.onResume();
        if (WalletUtils.INSTANCE.hasBillingServiceInstalled()) {
            this.shouldSendCancelResult = false;
            showLoadingDialog();
            this.sdkAnalytics.installWalletAptoideSuccess();
            PendingPurchaseStream.getInstance().emit(new Pair<>(this, this.buyItemProperties));
            finish();
        }
    }

    @Override // android.app.Activity
    public void onBackPressed() {
        Logger.logInfo("Pressed back_button on InstallDialogActivity.");
        this.sdkAnalytics.walletInstallClick("back_button");
        finish();
        super.onBackPressed();
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        Logger.logInfo("InstallDialogActivity is being destroyed.");
        if (this.shouldSendCancelResult) {
            Logger.logInfo("Sending cancel event.");
            PaymentResponseStream.getInstance().emit(SDKPaymentResponse.INSTANCE.createCanceledTypeResponse());
        }
        super.onDestroy();
    }

    private void showLoadingDialog() {
        boolean z = getLayoutOrientation() == 2;
        RelativeLayout relativeLayoutBuildBackground = buildBackground();
        RelativeLayout relativeLayoutBuildDialogLayout = buildDialogLayout(z);
        relativeLayoutBuildBackground.addView(relativeLayoutBuildDialogLayout);
        ProgressBar progressBar = new ProgressBar(this);
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(-2, -2);
        layoutParams.addRule(13, -1);
        progressBar.getIndeterminateDrawable().setColorFilter(Color.parseColor("#fd786b"), PorterDuff.Mode.MULTIPLY);
        progressBar.setLayoutParams(layoutParams);
        relativeLayoutBuildDialogLayout.addView(progressBar);
        showInstallationDialog(relativeLayoutBuildBackground);
    }

    private RelativeLayout setupInstallationDialog(String storeUrl) {
        boolean z = getLayoutOrientation() == 2;
        RelativeLayout relativeLayoutBuildBackground = buildBackground();
        RelativeLayout relativeLayoutBuildDialogLayout = buildDialogLayout(z);
        relativeLayoutBuildBackground.addView(relativeLayoutBuildDialogLayout);
        ImageView imageViewBuildAppBanner = buildAppBanner();
        relativeLayoutBuildDialogLayout.addView(imageViewBuildAppBanner);
        ImageView imageViewBuildAppIcon = buildAppIcon(z, relativeLayoutBuildDialogLayout);
        relativeLayoutBuildBackground.addView(imageViewBuildAppIcon);
        relativeLayoutBuildBackground.addView(buildDialogBody(z, imageViewBuildAppIcon));
        Button buttonBuildInstallButton = buildInstallButton(relativeLayoutBuildDialogLayout, storeUrl);
        relativeLayoutBuildBackground.addView(buttonBuildInstallButton);
        relativeLayoutBuildBackground.addView(buildSkipButton(buttonBuildInstallButton));
        showAppRelatedImagery(imageViewBuildAppIcon, imageViewBuildAppBanner);
        return relativeLayoutBuildBackground;
    }

    private void showInstallationDialog(RelativeLayout dialogLayout) {
        setContentView(dialogLayout, new RelativeLayout.LayoutParams(-1, -1));
    }

    private RelativeLayout buildBackground() {
        int color = Color.parseColor("#64000000");
        RelativeLayout relativeLayout = new RelativeLayout(this);
        relativeLayout.setBackgroundColor(color);
        return relativeLayout;
    }

    private Button buildSkipButton(Button installButton) {
        int color = Color.parseColor("#8f000000");
        Button button = new Button(this);
        button.setText(getResources().getString(R.string.iab_wallet_not_installed_popup_close_button));
        button.setTextSize(12.0f);
        button.setTextColor(color);
        button.setGravity(8388629);
        button.setBackgroundColor(0);
        button.setIncludeFontPadding(false);
        button.setClickable(true);
        button.setOnClickListener(new View.OnClickListener() { // from class: com.appcoins.sdk.billing.activities.InstallDialogActivity$$ExternalSyntheticLambda0
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m268xbf664561(view);
            }
        });
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(-2, dpToPx(36));
        layoutParams.addRule(8, installButton.getId());
        layoutParams.addRule(0, installButton.getId());
        layoutParams.setMargins(0, 0, dpToPx(80), 0);
        button.setLayoutParams(layoutParams);
        return button;
    }

    /* JADX INFO: renamed from: lambda$buildSkipButton$0$com-appcoins-sdk-billing-activities-InstallDialogActivity, reason: not valid java name */
    /* synthetic */ void m268xbf664561(View view) {
        Logger.logInfo("Pressed cancel button on InstallDialogActivity.");
        this.sdkAnalytics.walletInstallClick(SdkUpdateFlowActions.CANCEL);
        finish();
    }

    private Button buildInstallButton(RelativeLayout dialogLayout, final String storeUrl) {
        Button button = new Button(this);
        button.setText(getResources().getString(R.string.iab_wallet_not_installed_popup_close_install));
        button.setTextSize(12.0f);
        button.setTextColor(Color.parseColor(INSTALL_BUTTON_TEXT_COLOR));
        button.setId(LayoutUtils.generateRandomId());
        button.setGravity(17);
        button.setIncludeFontPadding(false);
        button.setPadding(0, 0, 0, 0);
        GradientDrawable gradientDrawable = new GradientDrawable();
        gradientDrawable.setColor(Color.parseColor(INSTALL_BUTTON_COLOR));
        gradientDrawable.setCornerRadius(dpToPx(16));
        button.setBackground(gradientDrawable);
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(dpToPx(MediaError.DetailedErrorCode.SOURCE_BUFFER_FAILURE), dpToPx(36));
        layoutParams.addRule(8, dialogLayout.getId());
        layoutParams.addRule(7, dialogLayout.getId());
        layoutParams.setMargins(0, 0, dpToPx(20), dpToPx(16));
        button.setLayoutParams(layoutParams);
        button.setOnClickListener(new View.OnClickListener() { // from class: com.appcoins.sdk.billing.activities.InstallDialogActivity$$ExternalSyntheticLambda2
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m267x5cdb8c3c(storeUrl, view);
            }
        });
        return button;
    }

    /* JADX INFO: renamed from: lambda$buildInstallButton$1$com-appcoins-sdk-billing-activities-InstallDialogActivity, reason: not valid java name */
    /* synthetic */ void m267x5cdb8c3c(String str, View view) {
        Logger.logInfo("Pressed install button on InstallDialogActivity.");
        this.sdkAnalytics.walletInstallClick("install_wallet");
        redirectToRemainingStores(str);
    }

    private void redirectToRemainingStores(String storeUrl) {
        Pair<Intent, Boolean> pairBuildStoreViewIntent = buildStoreViewIntent(storeUrl);
        if (isAbleToRedirect(pairBuildStoreViewIntent.getFirst())) {
            Logger.logInfo("Sending to available Store storeUrl: " + storeUrl);
            sendInternalAppDownloadAnalytic(pairBuildStoreViewIntent.getSecond());
            startActivity(pairBuildStoreViewIntent.getFirst());
            return;
        }
        Logger.logInfo("No store available. Sending to browser.");
        this.sdkAnalytics.downloadWalletFallbackImpression("browser");
        startActivityForBrowser();
    }

    private void sendInternalAppDownloadAnalytic(Boolean isAptoidePackage) {
        if (isAptoidePackage.booleanValue()) {
            this.sdkAnalytics.downloadWalletAptoideImpression();
        } else {
            this.sdkAnalytics.downloadWalletFallbackImpression(AnalyticsEvents.PARAMETER_SHARE_DIALOG_SHOW_NATIVE);
        }
    }

    private void startActivityForBrowser() {
        Intent intentBuildBrowserIntent = buildBrowserIntent();
        if (isAbleToRedirect(intentBuildBrowserIntent)) {
            startActivity(intentBuildBrowserIntent);
        } else {
            buildAlertNoBrowserAndStores();
        }
    }

    private TextView buildDialogBody(boolean isLandscape, ImageView appIcon) {
        int iDpToPx;
        int color = Color.parseColor("#4a4a4a");
        TextView textView = new TextView(this);
        textView.setMaxLines(2);
        textView.setTextColor(color);
        textView.setTextSize(16.0f);
        textView.setGravity(1);
        int iDpToPx2 = dpToPx(20);
        if (isLandscape) {
            iDpToPx = dpToPx(384);
            iDpToPx2 = dpToPx(10);
        } else {
            iDpToPx = -1;
        }
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(iDpToPx, -2);
        layoutParams.addRule(3, appIcon.getId());
        layoutParams.addRule(14);
        layoutParams.setMargins(dpToPx(32), iDpToPx2, dpToPx(32), 0);
        textView.setLayoutParams(layoutParams);
        textView.setText(setHighlightDialogBody());
        return textView;
    }

    private SpannableStringBuilder setHighlightDialogBody() {
        String string = getResources().getString(R.string.appcoins_wallet);
        String str = String.format(getResources().getString(R.string.iab_wallet_not_installed_popup_body), string);
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(str);
        spannableStringBuilder.setSpan(new StyleSpan(1), str.indexOf(string), str.indexOf(string) + string.length(), 18);
        return spannableStringBuilder;
    }

    private ImageView buildAppIcon(boolean isLandscape, RelativeLayout dialogLayout) {
        ImageView imageView = new ImageView(this);
        imageView.setId(LayoutUtils.generateRandomId());
        imageView.setScaleType(ImageView.ScaleType.CENTER_CROP);
        int iDpToPx = dpToPx(85);
        int iDpToPx2 = dpToPx(66);
        if (isLandscape) {
            iDpToPx = dpToPx(80);
            iDpToPx2 = dpToPx(80);
        }
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(iDpToPx2, iDpToPx2);
        layoutParams.addRule(14);
        layoutParams.addRule(6, dialogLayout.getId());
        layoutParams.setMargins(0, iDpToPx, 0, 0);
        imageView.setLayoutParams(layoutParams);
        return imageView;
    }

    private ImageView buildAppBanner() {
        ImageView imageView = new ImageView(this);
        imageView.setScaleType(ImageView.ScaleType.CENTER_CROP);
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(-1, dpToPx(ParseException.CACHE_MISS));
        layoutParams.addRule(14);
        imageView.setLayoutParams(layoutParams);
        return imageView;
    }

    private RelativeLayout buildDialogLayout(boolean isLandscape) {
        RelativeLayout relativeLayout = new RelativeLayout(this);
        relativeLayout.setId(LayoutUtils.generateRandomId());
        relativeLayout.setClipToPadding(false);
        relativeLayout.setBackgroundColor(-1);
        int iDpToPx = dpToPx(12);
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(isLandscape ? dpToPx(384) : -1, dpToPx(288));
        layoutParams.addRule(13);
        layoutParams.setMargins(iDpToPx, 0, iDpToPx, 0);
        relativeLayout.setLayoutParams(layoutParams);
        return relativeLayout;
    }

    private int dpToPx(int dp) {
        return (int) TypedValue.applyDimension(1, dp, Resources.getSystem().getDisplayMetrics());
    }

    private Pair<Intent, Boolean> buildStoreViewIntent(String storeUrl) {
        Intent intent = new Intent("android.intent.action.VIEW", Uri.parse(storeUrl));
        if (GetAppInstalledVersion.INSTANCE.invoke(BuildConfig.APTOIDE_PACKAGE_NAME, WalletUtils.INSTANCE.getContext()) >= MINIMUM_APTOIDE_VERSION) {
            intent.setPackage(BuildConfig.APTOIDE_PACKAGE_NAME);
            return new Pair<>(intent, true);
        }
        return new Pair<>(intent, false);
    }

    private void showAppRelatedImagery(ImageView appIcon, ImageView appBanner) {
        Drawable applicationIcon;
        try {
            applicationIcon = getPackageManager().getApplicationIcon(getPackageName());
        } catch (PackageManager.NameNotFoundException e) {
            Logger.logWarning("Failed to find Application Icon: " + e);
            applicationIcon = null;
        }
        appIcon.setVisibility(0);
        appIcon.setScaleType(ImageView.ScaleType.CENTER_CROP);
        appIcon.setImageDrawable(applicationIcon);
        appBanner.setImageDrawable(getResources().getDrawable(R.drawable.dialog_wallet_install_empty_image));
    }

    private int getLayoutOrientation() {
        return getResources().getConfiguration().orientation;
    }

    private boolean isAbleToRedirect(Intent intent) {
        return intent.resolveActivityInfo(getPackageManager(), 0) != null;
    }

    private Intent buildBrowserIntent() {
        return new Intent("android.intent.action.VIEW", Uri.parse(BuildConfig.WALLET_APP_BROWSER_URL));
    }

    private void buildAlertNoBrowserAndStores() {
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        String string = getResources().getString(R.string.iap_wallet_and_appstore_not_installed_popup_body);
        String string2 = getResources().getString(R.string.iap_wallet_and_appstore_not_installed_popup_button);
        builder.setMessage(string);
        builder.setCancelable(true);
        builder.setPositiveButton(string2, new DialogInterface.OnClickListener() { // from class: com.appcoins.sdk.billing.activities.InstallDialogActivity$$ExternalSyntheticLambda1
            @Override // android.content.DialogInterface.OnClickListener
            public final void onClick(DialogInterface dialogInterface, int i) {
                this.f$0.m266x9a4d5e8e(dialogInterface, i);
            }
        });
        builder.create().show();
    }

    /* JADX INFO: renamed from: lambda$buildAlertNoBrowserAndStores$2$com-appcoins-sdk-billing-activities-InstallDialogActivity, reason: not valid java name */
    /* synthetic */ void m266x9a4d5e8e(DialogInterface dialogInterface, int i) {
        finish();
    }
}
