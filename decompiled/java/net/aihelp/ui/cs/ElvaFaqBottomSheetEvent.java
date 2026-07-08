package net.aihelp.ui.cs;

import android.content.DialogInterface;
import android.view.View;
import android.widget.ImageView;
import android.widget.RelativeLayout;
import androidx.fragment.app.Fragment;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.dialog.AlertDialog;
import net.aihelp.core.util.bus.EventBus;
import net.aihelp.core.util.bus.Subscribe;
import net.aihelp.core.util.bus.ThreadMode;
import net.aihelp.data.event.OrientationChangeEvent;
import net.aihelp.data.model.cs.ElvaBotMsg;
import net.aihelp.data.model.faq.FaqContentEntity;
import net.aihelp.ui.webkit.AIHelpWebChromeClient;
import net.aihelp.ui.webkit.AIHelpWebProgress;
import net.aihelp.ui.webkit.AIHelpWebView;
import net.aihelp.ui.webkit.AIHelpWebViewClient;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class ElvaFaqBottomSheetEvent implements View.OnClickListener {
    private AlertDialog faqAlertDialog;
    private OnBotFaqInteractionCallback mListener;
    private AIHelpWebView mWebView;
    private RelativeLayout rootLayout;

    public static abstract class OnBotFaqInteractionCallback {
        public void onDialogDismissed() {
        }

        public void onEvaluatedFaq(boolean z) {
        }
    }

    public ElvaFaqBottomSheetEvent(Fragment fragment, ElvaBotMsg elvaBotMsg) {
        if (fragment == null || fragment.getContext() == null) {
            return;
        }
        fragment.getContext();
        AlertDialog alertDialogCreate = new AlertDialog.Builder(fragment.getContext()).setContentView(ResResolver.getLayoutId("aihelp_dia_elva_faq")).setGravity(80).fromBottom(true).setCancelableOntheOutside(true).setOnDismissListener(new DialogInterface.OnDismissListener() { // from class: net.aihelp.ui.cs.ElvaFaqBottomSheetEvent.1
            @Override // android.content.DialogInterface.OnDismissListener
            public void onDismiss(DialogInterface dialogInterface) {
                EventBus.getDefault().unregister(ElvaFaqBottomSheetEvent.this);
                if (ElvaFaqBottomSheetEvent.this.mListener != null) {
                    ElvaFaqBottomSheetEvent.this.mListener.onDialogDismissed();
                }
            }
        }).setWidthAndHeight(-1, 500).setHeightByDevice().create();
        this.faqAlertDialog = alertDialogCreate;
        RelativeLayout relativeLayout = (RelativeLayout) alertDialogCreate.findViewById(ResResolver.getViewId("aihelp_rl_root"));
        this.rootLayout = relativeLayout;
        relativeLayout.setBackgroundColor(Styles.getColor(CustomConfig.CommonSetting.upperBackgroundColor));
        final ImageView imageView = (ImageView) this.faqAlertDialog.findViewById(ResResolver.getViewId("aihelp_iv_back"));
        imageView.setOnClickListener(this);
        Styles.reRenderImageView(imageView, "aihelp_svg_ic_back");
        ImageView imageView2 = (ImageView) this.faqAlertDialog.findViewById(ResResolver.getViewId("aihelp_iv_close"));
        imageView2.setOnClickListener(this);
        Styles.reRenderImageView(imageView2, "aihelp_svg_ic_close_dialog");
        this.mWebView = (AIHelpWebView) this.faqAlertDialog.findViewById(ResResolver.getViewId("aihelp_web_view"));
        AIHelpWebProgress aIHelpWebProgress = (AIHelpWebProgress) this.faqAlertDialog.findViewById(ResResolver.getViewId("aihelp_progress_bar"));
        AIHelpWebViewClient aIHelpWebViewClient = new AIHelpWebViewClient(fragment.getContext(), aIHelpWebProgress);
        aIHelpWebViewClient.setUrlLoadingListener(new AIHelpWebViewClient.ShouldOverrideUrlLoadingListener() { // from class: net.aihelp.ui.cs.ElvaFaqBottomSheetEvent.2
            @Override // net.aihelp.ui.webkit.AIHelpWebViewClient.ShouldOverrideUrlLoadingListener
            public void handleUrlClickAndCancelCurrentLoad(boolean z) {
                imageView.setVisibility(0);
            }
        });
        this.mWebView.setWebViewClient(aIHelpWebViewClient);
        this.mWebView.setWebChromeClient(new AIHelpWebChromeClient(fragment, aIHelpWebProgress));
        this.mWebView.setBackgroundColor(0);
        prepareEvaluateView(elvaBotMsg);
        EventBus.getDefault().register(this);
    }

    /* JADX WARN: Removed duplicated region for block: B:12:0x003b  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void prepareEvaluateView(final net.aihelp.data.model.cs.ElvaBotMsg r5) {
        /*
            r4 = this;
            net.aihelp.core.ui.dialog.AlertDialog r0 = r4.faqAlertDialog
            java.lang.String r1 = "aihelp_evaluate_bot_faq"
            int r1 = net.aihelp.utils.ResResolver.getViewId(r1)
            android.view.View r0 = r0.findViewById(r1)
            net.aihelp.ui.widget.AIHelpEvaluateView r0 = (net.aihelp.ui.widget.AIHelpEvaluateView) r0
            java.lang.String r1 = r5.getFaqMainId()
            r0.setMainId(r1)
            java.lang.String r1 = r5.getFaqContentId()
            r0.setContentId(r1)
            boolean r1 = net.aihelp.common.CustomConfig.CommonSetting.isEvaluationForBotEnable
            r2 = 2
            if (r1 == 0) goto L3f
            int r1 = r5.getMsgStatus()
            r3 = 200(0xc8, float:2.8E-43)
            if (r1 == r3) goto L3b
            r3 = 300(0x12c, float:4.2E-43)
            if (r1 == r3) goto L36
            r3 = 400(0x190, float:5.6E-43)
            if (r1 == r3) goto L3b
            r1 = 1
            r0.setEvaluateState(r1)
            goto L42
        L36:
            r1 = 4
            r0.setEvaluateState(r1)
            goto L42
        L3b:
            r0.setEvaluateState(r2)
            goto L42
        L3f:
            r0.setEvaluateState(r2)
        L42:
            net.aihelp.ui.cs.ElvaFaqBottomSheetEvent$3 r1 = new net.aihelp.ui.cs.ElvaFaqBottomSheetEvent$3
            r1.<init>()
            r0.setOnAIHelpEvaluateViewCallback(r1)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.ui.cs.ElvaFaqBottomSheetEvent.prepareEvaluateView(net.aihelp.data.model.cs.ElvaBotMsg):void");
    }

    private void onBackPressed(View view) {
        if (this.mWebView.canGoBack()) {
            this.mWebView.goBack();
            if (this.mWebView.canGoBack()) {
                return;
            }
            view.setVisibility(8);
        }
    }

    public void show(FaqContentEntity faqContentEntity) {
        AlertDialog alertDialog = this.faqAlertDialog;
        if (alertDialog != null) {
            alertDialog.show();
        }
        this.mWebView.loadDataWithBaseURL(null, faqContentEntity.getFaqContent(), "text/html", "utf-8", null);
    }

    public void show(String str) {
        this.mWebView.loadUrl(str);
        AlertDialog alertDialog = this.faqAlertDialog;
        if (alertDialog != null) {
            alertDialog.show();
        }
    }

    public void setOnBotFaqInteractionCallback(OnBotFaqInteractionCallback onBotFaqInteractionCallback) {
        this.mListener = onBotFaqInteractionCallback;
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (this.faqAlertDialog == null) {
            return;
        }
        if (view.getId() == ResResolver.getViewId("aihelp_iv_close")) {
            this.faqAlertDialog.dismiss();
        }
        if (view.getId() == ResResolver.getViewId("aihelp_iv_back")) {
            onBackPressed(view);
        }
    }

    @Subscribe(threadMode = ThreadMode.MAIN)
    public void onEventComing(OrientationChangeEvent orientationChangeEvent) {
        AlertDialog alertDialog = this.faqAlertDialog;
        if (alertDialog == null || !alertDialog.isShowing()) {
            return;
        }
        this.faqAlertDialog.dismiss();
    }
}
