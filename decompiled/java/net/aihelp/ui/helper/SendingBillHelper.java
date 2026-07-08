package net.aihelp.ui.helper;

import android.content.Context;
import android.content.DialogInterface;
import android.graphics.PorterDuff;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.view.View;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.ListView;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import net.aihelp.common.API;
import net.aihelp.common.Const;
import net.aihelp.common.CustomConfig;
import net.aihelp.common.UserProfile;
import net.aihelp.core.net.http.AIHelpRequest;
import net.aihelp.core.net.http.callback.ReqCallback;
import net.aihelp.core.ui.dialog.AlertDialog;
import net.aihelp.core.util.bus.EventBus;
import net.aihelp.core.util.bus.Subscribe;
import net.aihelp.core.util.bus.ThreadMode;
import net.aihelp.data.event.OrientationChangeEvent;
import net.aihelp.data.model.cs.storyline.BotOrderInfo;
import net.aihelp.ui.adapter.BillingListAdapter;
import net.aihelp.utils.AppInfoUtil;
import net.aihelp.utils.FastClickValidator;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class SendingBillHelper implements View.OnClickListener {
    private static SendingBillHelper sInstance;
    private AlertDialog billSelectDialog;
    private BotOrderInfo botOrderInfo;
    private BillingListAdapter mAdapter;
    private ListView mBillList;
    private RelativeLayout mEmptyLayout;
    private ImageView mIvClose;
    private TextView mTvSend;
    private ProgressBar progressBar;

    private SendingBillHelper() {
    }

    public static SendingBillHelper getInstance() {
        if (sInstance == null) {
            sInstance = new SendingBillHelper();
        }
        return sInstance;
    }

    public void readyToSelectBill(Context context, BotOrderInfo botOrderInfo) {
        this.botOrderInfo = botOrderInfo;
        AlertDialog alertDialogCreate = new AlertDialog.Builder(context).setContentView(ResResolver.getLayoutId("aihelp_dia_selecting_bill")).setGravity(80).fromBottom(true).setCancelableOntheOutside(true).setOnDismissListener(new DialogInterface.OnDismissListener() { // from class: net.aihelp.ui.helper.SendingBillHelper.1
            @Override // android.content.DialogInterface.OnDismissListener
            public void onDismiss(DialogInterface dialogInterface) {
                EventBus.getDefault().unregister(SendingBillHelper.this);
            }
        }).setWidthAndHeight(-1, 500).setHeightByDevice().create();
        this.billSelectDialog = alertDialogCreate;
        ((LinearLayout) alertDialogCreate.findViewById(ResResolver.getViewId("aihelp_ll_bill_dialog"))).setBackgroundColor(Styles.getColor(CustomConfig.CommonSetting.upperBackgroundColor));
        TextView textView = (TextView) this.billSelectDialog.findViewById(ResResolver.getViewId("aihelp_tv_send"));
        this.mTvSend = textView;
        Styles.reRenderTextView(textView, ResResolver.getString("aihelp_send"), Styles.getColor(CustomConfig.CommonSetting.interactElementTextColor));
        this.mTvSend.setOnClickListener(this);
        ImageView imageView = (ImageView) this.billSelectDialog.findViewById(ResResolver.getViewId("aihelp_iv_close"));
        this.mIvClose = imageView;
        Styles.reRenderImageView(imageView, "aihelp_svg_ic_close_dialog");
        this.mIvClose.setOnClickListener(this);
        this.mEmptyLayout = (RelativeLayout) this.billSelectDialog.findViewById(ResResolver.getViewId("aihelp_rl_empty"));
        ProgressBar progressBar = (ProgressBar) this.billSelectDialog.findViewById(ResResolver.getViewId("aihelp_loading_progress"));
        this.progressBar = progressBar;
        Drawable drawableMutate = progressBar.getIndeterminateDrawable().mutate();
        drawableMutate.setColorFilter(Styles.getColor(CustomConfig.CommonSetting.interactElementTextColor), PorterDuff.Mode.SRC_IN);
        this.progressBar.setIndeterminateDrawable(drawableMutate);
        this.progressBar.setVisibility(0);
        this.mBillList = (ListView) this.billSelectDialog.findViewById(ResResolver.getViewId("aihelp_lv_bill"));
        BillingListAdapter billingListAdapter = new BillingListAdapter(context, this.mBillList);
        this.mAdapter = billingListAdapter;
        billingListAdapter.setOnOrderCheckedListener(new BillingListAdapter.OnOrderCheckedListener() { // from class: net.aihelp.ui.helper.SendingBillHelper.2
            @Override // net.aihelp.ui.adapter.BillingListAdapter.OnOrderCheckedListener
            public void onOrderChecked() {
                SendingBillHelper.this.mTvSend.setEnabled(true);
                SendingBillHelper.this.mTvSend.setAlpha(1.0f);
            }
        });
        this.mBillList.setAdapter((ListAdapter) this.mAdapter);
        this.billSelectDialog.show();
        requestBillList(context, botOrderInfo);
        EventBus.getDefault().register(this);
    }

    private void requestBillList(Context context, BotOrderInfo botOrderInfo) {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("id", botOrderInfo.getId());
            jSONObject.put("userId", UserProfile.USER_ID);
            jSONObject.put("serverId", UserProfile.SERVER_ID);
            jSONObject.put("applicationIdentifier", context.getPackageName());
            if (!TextUtils.isEmpty(botOrderInfo.getUrl())) {
                AIHelpRequest.getInstance().requestPostByJson(botOrderInfo.getUrl(), jSONObject, new ReqCallback<String>() { // from class: net.aihelp.ui.helper.SendingBillHelper.3
                    @Override // net.aihelp.core.net.http.callback.ReqCallback, net.aihelp.core.net.http.callback.BaseCallback
                    public void onReqSuccess(String str) {
                        int i = 8;
                        SendingBillHelper.this.progressBar.setVisibility(8);
                        try {
                            JSONObject jSONObject2 = new JSONObject(str);
                            Const.TOGGLE_SHEET_DIALOG_ENABLE_INTERACTION = jSONObject2.optBoolean("enableInteraction");
                            SendingBillHelper.this.mTvSend.setVisibility(Const.TOGGLE_SHEET_DIALOG_ENABLE_INTERACTION ? 0 : 8);
                            ImageView imageView = SendingBillHelper.this.mIvClose;
                            if (!Const.TOGGLE_SHEET_DIALOG_ENABLE_INTERACTION) {
                                i = 0;
                            }
                            imageView.setVisibility(i);
                            JSONArray jSONArray = new JSONArray(jSONObject2.optString("list"));
                            if (jSONArray.length() > 0) {
                                SendingBillHelper.this.mAdapter.update(jSONArray);
                            } else {
                                SendingBillHelper.this.showEmpty(false);
                            }
                        } catch (Exception unused) {
                        }
                    }

                    @Override // net.aihelp.core.net.http.callback.ReqCallback, net.aihelp.core.net.http.callback.BaseCallback
                    public void onFailure(String str, int i, String str2) {
                        SendingBillHelper.this.progressBar.setVisibility(8);
                        SendingBillHelper.this.showEmpty(true);
                    }
                });
            } else {
                showEmpty(true);
            }
        } catch (Exception unused) {
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showEmpty(boolean z) {
        String string;
        this.mTvSend.setVisibility(8);
        this.mIvClose.setVisibility(8);
        this.mEmptyLayout.setVisibility(0);
        TextView textView = (TextView) this.mEmptyLayout.findViewById(ResResolver.getViewId("aihelp_tv_error_desc"));
        if (z) {
            string = ResResolver.getString("aihelp_data_retrieve_failed");
        } else {
            string = ResResolver.getString("aihelp_data_not_found_msg");
        }
        textView.setText(string);
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        AlertDialog alertDialog;
        if (view.getId() == ResResolver.getViewId("aihelp_tv_send") && FastClickValidator.validate() && AppInfoUtil.validateNetwork(view.getContext())) {
            String checkedBill = this.mAdapter.getCheckedBill();
            if (!TextUtils.isEmpty(checkedBill)) {
                try {
                    JSONObject jSONObject = new JSONObject();
                    jSONObject.put("userId", UserProfile.USER_ID);
                    jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, UserProfile.USER_NAME);
                    jSONObject.put("serverId", UserProfile.SERVER_ID);
                    jSONObject.put("message", checkedBill);
                    BotOrderInfo botOrderInfo = this.botOrderInfo;
                    if (botOrderInfo != null) {
                        jSONObject.put("externalName", botOrderInfo.getName());
                    }
                    AIHelpRequest.getInstance().requestPostByJson(API.GENERATE_NEW_TICKET, jSONObject, null);
                } catch (Exception unused) {
                }
            }
            AlertDialog alertDialog2 = this.billSelectDialog;
            if (alertDialog2 != null && alertDialog2.isShowing()) {
                this.billSelectDialog.dismiss();
            }
        }
        if (view.getId() == ResResolver.getViewId("aihelp_iv_close") && FastClickValidator.validate() && (alertDialog = this.billSelectDialog) != null && alertDialog.isShowing()) {
            this.billSelectDialog.dismiss();
        }
    }

    @Subscribe(threadMode = ThreadMode.MAIN)
    public void onEventComing(OrientationChangeEvent orientationChangeEvent) {
        AlertDialog alertDialog = this.billSelectDialog;
        if (alertDialog == null || !alertDialog.isShowing()) {
            return;
        }
        this.billSelectDialog.dismiss();
    }
}
