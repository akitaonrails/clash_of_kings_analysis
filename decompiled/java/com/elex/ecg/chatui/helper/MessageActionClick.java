package com.elex.ecg.chatui.helper;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.graphics.drawable.ColorDrawable;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.widget.Toast;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.RallyMessageHelper;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TranslateManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.ecg.chatui.manager.ChatManager;
import com.elex.ecg.chatui.manager.ClipboardManager;
import com.elex.ecg.chatui.view.MessageTextItemView;
import java.util.ArrayList;
import net.aihelp.ui.helper.LogoutMqttHelper;
import net.londatiga.android.QuickAction;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MessageActionClick implements QuickAction.OnActionItemClickListener {
    private static final String TAG = "MessageActionClick";
    private MsgItem item;
    private View itemView;

    public MessageActionClick(View view, MsgItem msgItem) {
        this.itemView = view;
        this.item = msgItem;
    }

    @Override // net.londatiga.android.QuickAction.OnActionItemClickListener
    public void onItemClick(QuickAction quickAction, int i, int i2) {
        handleItemClick(quickAction, i, i2);
    }

    public void handleItemClick(QuickAction quickAction, int i, int i2) {
        String messageContent;
        MsgItem msgItem = this.item;
        if (msgItem == null) {
            return;
        }
        if (i2 < 30) {
            switch (i2) {
                case 1:
                    GameAction.joinAlliance(msgItem.uid, this.item.getName());
                    break;
                case 2:
                    if (CommonMessageHelper.isCommonMessage(msgItem)) {
                        messageContent = CommonMessageHelper.getMessageContent(this.item);
                    } else {
                        messageContent = this.item.canShowTranslateMsg() ? this.item.translateMsg : this.item.msg;
                    }
                    ClipboardManager.copy(ChatManager.getContext(), messageContent);
                    break;
                case 3:
                    GameAction.sendMail(msgItem.uid, this.item.getName());
                    break;
                case 4:
                    GameAction.showPlayer(msgItem.uid, this.item.getName());
                    break;
                case 5:
                    showBanConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_BAN, msgItem.getName()), this.item);
                    break;
                case 6:
                    setTranslateText(this.itemView, msgItem);
                    break;
                case 7:
                    setOriginText(this.itemView, msgItem);
                    break;
                case 8:
                    GameAction.unBanMessage(msgItem.uid, this.item.isHornMessage());
                    break;
                case 9:
                    GameAction.viewBattleReport(msgItem.uid, this.item.attachmentId);
                    break;
                case 10:
                    GameAction.inviteJoinAlliance(msgItem.uid, this.item.getName());
                    break;
                case 11:
                    showConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_SHIELD_PLAYER, msgItem.getName()), this.item, 1);
                    break;
                case 12:
                    GameAction.unShieldUser(msgItem.uid, this.item.getName());
                    break;
                case 13:
                    GameAction.viewDetectReport(msgItem.uid, this.item.attachmentId);
                    break;
                case 14:
                    if (UserManager.getInstance().isInRestrictList(this.item.uid, 3)) {
                        showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_HEADIMG_REPORTED));
                    } else {
                        showConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_HEADIMG, this.item.getName()), this.item, 3);
                    }
                    break;
                case 15:
                    GameAction.showEquipment(msgItem.attachmentId);
                    break;
                case 16:
                    if (ChatServiceController.oldReportContentTime == 0 || System.currentTimeMillis() - ChatServiceController.oldReportContentTime >= ChatServiceController.REPORT_CONTENT_TIME_INTERVAL) {
                        if (UserManager.getInstance().isInReportContentList(this.item, 4)) {
                            showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CONTETN_REPORTED));
                        } else {
                            showConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_CONTENT), this.item, 4);
                        }
                    } else {
                        showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_CONTENT_INTERVAL));
                    }
                    break;
                case 17:
                    if (UserManager.getInstance().isInReportContentList(this.item, 5)) {
                        showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_TRANSLATION_REPORTED));
                    } else {
                        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                        if (localConfig == null || !localConfig.isTranslateDevelopChecked()) {
                            showSendTranslateDevelopMsg(LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_TRASNALTION), LanguageManager.getLangByKey(LanguageKeys.TIP_TRANSLATION_REPORTED_CHECKBOX_TEXT), this.item);
                        } else {
                            TranslateManager.getInstance().submitTranslateDevelop(this.item);
                            Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_TRANSLATION_SUCCESS), 0);
                            toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
                            toastMakeText.show();
                            UserManager.getInstance().addReportContent(this.item, 5);
                        }
                    }
                    break;
                case 19:
                    String teamUuid = RallyMessageHelper.getTeamUuid(msgItem);
                    if (teamUuid == null) {
                        teamUuid = "";
                    }
                    GameAction.viewRallyInfo(teamUuid);
                    break;
                case 20:
                    GameAction.viewLotteryShare();
                    break;
                case 21:
                    GameAction.viewAllianceTaskShare();
                    break;
                case 22:
                    GameAction.viewRedPackage(msgItem);
                    break;
                case 23:
                    if (ChatServiceController.isInDragonSencen() || ChatServiceController.isInAncientSencen()) {
                        showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE_TREASURE_DISABLE));
                    } else if (ChatServiceController.currentLevel < 10) {
                        showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE_TREASURE_WARN));
                    } else {
                        GameAction.viewAllianceTreasure(this.item.getAllianceTreasureInfo(2));
                    }
                    break;
                case 26:
                    GameAction.showAllianceHelp(msgItem.attachmentId);
                    break;
                case 27:
                    GameAction.viewFirstKill(msgItem.attachmentId);
                    break;
                case 28:
                    GameAction.buyChatBubble();
                    break;
                case 29:
                    GameAction.viewVipLottery(msgItem.actionArgs);
                    break;
            }
            return;
        }
        if (msgItem.isNeedParseDialog()) {
            GameAction.showGamePopupView(this.item.post, this.item.actionArgs);
        }
    }

    public static void setOriginText(View view, MsgItem msgItem) {
        if (view == null || !(view instanceof MessageTextItemView)) {
            return;
        }
        TextMessageHelper.setOriginText((MessageTextItemView) view, msgItem);
    }

    public static void setTranslateText(View view, MsgItem msgItem) {
        if (view == null || !(view instanceof MessageTextItemView)) {
            return;
        }
        TextMessageHelper.setTranslateText((MessageTextItemView) view, msgItem);
    }

    public static void showSendTranslateDevelopMsg(String str, String str2, MsgItem msgItem) {
        AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogViewWithCheckbox(alertDialogCreateAlertDialog, str, str2, msgItem);
    }

    private static void setDialogViewWithCheckbox(final AlertDialog alertDialog, String str, String str2, final MsgItem msgItem) {
        Window windowInitAlertDialog = initAlertDialog(alertDialog, R.layout.cs__confirm_dialog_with_checkbox);
        setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog);
        TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
        final CheckBox checkBox = (CheckBox) windowInitAlertDialog.findViewById(R.id.can_not_see_check);
        Button button = (Button) windowInitAlertDialog.findViewById(R.id.confirm_btn);
        Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.cancel_btn);
        checkBox.setText(str2);
        checkBox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.1
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                if (z) {
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "isChecked", Boolean.valueOf(z));
                }
            }
        });
        if (ConfigManager.getInstance().scaleFontandUI && ConfigManager.scaleRatio > 0.0d) {
            ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(button, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(button2, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(checkBox, ConfigManager.scaleRatio);
        }
        textView.setText(str);
        button.setText(LanguageManager.getLangByKey("confirm"));
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) throws Throwable {
                alertDialog.cancel();
                TranslateManager.getInstance().submitTranslateDevelop(msgItem);
                Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_TRANSLATION_SUCCESS), 0);
                toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
                toastMakeText.show();
                UserManager.getInstance().addReportContent(msgItem, 5);
                if (checkBox.isChecked()) {
                    LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                    if (localConfig == null) {
                        localConfig = new LocalConfig();
                    }
                    localConfig.setTranslateDevelopChecked(true);
                    ConfigManager.getInstance().setLocalConfig(localConfig);
                    ConfigManager.getInstance().saveLocalConfig();
                }
            }
        });
        button2.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialog.cancel();
            }
        });
    }

    private static void showConfirm(String str, final MsgItem msgItem, final int i) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                int i2 = i;
                if (i2 == 1) {
                    GameAction.shieldUser(msgItem.uid, msgItem.getName());
                    return;
                }
                if (i2 == 3) {
                    GameAction.reportUserPhoto(msgItem.uid);
                    return;
                }
                if (i2 == 4) {
                    ChatServiceController.oldReportContentTime = System.currentTimeMillis();
                    GameAction.reportMessage(msgItem.uid, msgItem.isVoiceMessage() ? msgItem.mediaUrl : msgItem.msg, msgItem);
                } else if (i2 == 5) {
                    GameAction.reportTranslateOptiminze(msgItem);
                }
            }
        }, 0, true);
    }

    private static void showBanConfirm(String str, final MsgItem msgItem) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        Window windowInitAlertDialog = initAlertDialog(alertDialogCreateAlertDialog, R.layout.cs__ban_confirm_dialog);
        setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.banConfirmFrameLayout), alertDialogCreateAlertDialog);
        TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.textView1);
        textView.setText(str);
        final ArrayList arrayList = new ArrayList();
        int[] iArr = {R.id.checkBox1, R.id.checkBox2, R.id.checkBox3, R.id.checkBox4};
        int i = 0;
        String[] strArr = {"1", "2", "3", LogoutMqttHelper.LOGOUT_TYPE_FORM_DISPLAY};
        String[] strArrSplit = ChatServiceController.banTime.split("\\|");
        if (strArrSplit.length == 4) {
            strArr[0] = strArrSplit[0];
            strArr[1] = strArrSplit[1];
            strArr[2] = strArrSplit[2];
            strArr[3] = strArrSplit[3];
        }
        String langByKey = LanguageManager.getLangByKey("105591");
        View.OnClickListener onClickListener = new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                int i2 = 0;
                while (i2 < arrayList.size()) {
                    CheckBox checkBox = (CheckBox) arrayList.get(i2);
                    i2++;
                    checkBox.setChecked(i2 == ((Integer) view.getTag()).intValue());
                }
            }
        };
        while (i < 4) {
            CheckBox checkBox = (CheckBox) windowInitAlertDialog.findViewById(iArr[i]);
            checkBox.setText(" " + strArr[i] + langByKey);
            i++;
            checkBox.setTag(Integer.valueOf(i));
            checkBox.setOnClickListener(onClickListener);
            arrayList.add(checkBox);
        }
        Button button = (Button) windowInitAlertDialog.findViewById(R.id.okBanBtn);
        button.setText(LanguageManager.getLangByKey("confirm"));
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                int i2 = 0;
                int i3 = 0;
                while (true) {
                    if (i3 >= arrayList.size()) {
                        break;
                    }
                    if (((CheckBox) arrayList.get(i3)).isChecked()) {
                        i2 = i3;
                        break;
                    }
                    i3++;
                }
                GameAction.banPlayer(msgItem.uid, i2, msgItem.msg, msgItem.isHornMessage());
            }
        });
        Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.cancelBanBtn);
        button2.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
            }
        });
        adjustBanDialog(textView, button, button2, arrayList);
    }

    public static void showContentConfirm(String str) {
        LayoutInflater layoutInflater;
        if (ChatServiceController.getCurrentActivity() == null || (layoutInflater = ChatServiceController.getCurrentActivity().getLayoutInflater()) == null) {
            return;
        }
        View viewInflate = layoutInflater.inflate(R.layout.content_toast, (ViewGroup) null);
        TextView textView = (TextView) viewInflate.findViewById(R.id.alertTextView);
        if (textView != null) {
            textView.setText(str);
            Toast toast = new Toast(ChatServiceController.getCurrentActivity());
            toast.setGravity(17, 0, 200);
            toast.setDuration(0);
            toast.setView(viewInflate);
            toast.show();
        }
    }

    private static AlertDialog createAlertDialog() {
        try {
            Activity currentActivity = ChatServiceController.getCurrentActivity();
            if (currentActivity != null && !currentActivity.isFinishing()) {
                return new AlertDialog.Builder(currentActivity).create();
            }
            return null;
        } catch (Exception e) {
            Log.e(TAG, "createAlertDialog", e);
            return null;
        }
    }

    private static Button setDialogView(AlertDialog alertDialog, String str, View.OnClickListener onClickListener, int i, boolean z) {
        return setDialogView(alertDialog, str, i, onClickListener, "", z, null, "", false, false, false);
    }

    private static Button setDialogView(final AlertDialog alertDialog, String str, int i, View.OnClickListener onClickListener, String str2, boolean z, final View.OnClickListener onClickListener2, String str3, boolean z2, boolean z3, boolean z4) {
        try {
            Window windowInitAlertDialog = initAlertDialog(alertDialog, R.layout.cs__confirm_dialog);
            if (!z4) {
                if (!z2) {
                    setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog);
                } else {
                    setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog, onClickListener);
                }
            }
            int i2 = 0;
            if (z3) {
                alertDialog.setCancelable(false);
            }
            TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
            Button button = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn0);
            Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn1);
            if (!z) {
                i2 = 8;
            }
            button2.setVisibility(i2);
            adjustConfirmDialog(textView, button, button2);
            textView.setText(str);
            if (StringUtils.isEmpty(str2)) {
                str2 = LanguageManager.getLangByKey("confirm");
            }
            button.setText(str2);
            button.setOnClickListener(onClickListener);
            if (StringUtils.isEmpty(str3)) {
                str3 = LanguageManager.getLangByKey("cancel_btn_label");
            }
            button2.setText(str3);
            button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.8
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    View.OnClickListener onClickListener3 = onClickListener2;
                    if (onClickListener3 != null) {
                        onClickListener3.onClick(view);
                    }
                    alertDialog.cancel();
                }
            });
            return button;
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    private static void setDismissListener(View view, final Dialog dialog) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.9
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                dialog.dismiss();
                return true;
            }
        });
    }

    private static void setDismissListener(View view, final Dialog dialog, final View.OnClickListener onClickListener) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.ecg.chatui.helper.MessageActionClick.10
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                onClickListener.onClick(view2);
                dialog.dismiss();
                return true;
            }
        });
    }

    private static void adjustConfirmDialog(TextView textView, Button button, Button button2) {
        if (!ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button2, ConfigManager.scaleRatio);
    }

    private static void adjustBanDialog(TextView textView, Button button, Button button2, ArrayList<CheckBox> arrayList) {
        if (!ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button2, ConfigManager.scaleRatio);
        for (int i = 0; i < arrayList.size(); i++) {
            ScaleUtil.adjustTextSize(arrayList.get(i), ConfigManager.scaleRatio);
        }
    }

    private static Window initAlertDialog(AlertDialog alertDialog, int i) {
        alertDialog.show();
        Window window = alertDialog.getWindow();
        window.setContentView(i);
        window.setBackgroundDrawable(new ColorDrawable());
        window.setLayout(-1, -1);
        return window;
    }
}
