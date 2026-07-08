package com.elex.chatservice.controller;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.content.Context;
import android.content.Intent;
import android.graphics.drawable.ColorDrawable;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import com.elex.chatservice.R;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TranslateManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.MemberSelectorFragment;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.elex.chatservice.view.allianceshare.model.AllianceShareComment;
import com.elex.chatservice.view.allianceshare.model.AllianceShareInfo;
import java.util.ArrayList;
import java.util.List;
import net.aihelp.ui.helper.LogoutMqttHelper;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes.dex */
public class MenuController {
    /* JADX WARN: Removed duplicated region for block: B:20:0x0039  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void handleItemClick(com.elex.chatservice.view.MessagesAdapter r7, net.londatiga.android.QuickAction r8, int r9, int r10) {
        /*
            Method dump skipped, instruction units count: 940
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.controller.MenuController.handleItemClick(com.elex.chatservice.view.MessagesAdapter, net.londatiga.android.QuickAction, int, int):void");
    }

    private static void sayHello(MsgItem msgItem) {
        String langByKey;
        String[] strArr = {LanguageKeys.SAY_HELLO1, LanguageKeys.SAY_HELLO2, LanguageKeys.SAY_HELLO3, LanguageKeys.SAY_HELLO4};
        int iRound = (int) Math.round(Math.random() * ((double) 4));
        if (iRound >= 0 && iRound < 4) {
            if (!StringUtils.isNotEmpty(strArr[iRound]) || !StringUtils.isNumeric(strArr[iRound])) {
                langByKey = "Welcome!";
            } else {
                langByKey = LanguageManager.getLangByKey(strArr[iRound]);
                if (langByKey.contains("{0}")) {
                    if (langByKey.contains("{1}")) {
                        langByKey = LanguageManager.getLangByKey(strArr[iRound], msgItem.getASN(), msgItem.getName());
                    } else {
                        langByKey = LanguageManager.getLangByKey(strArr[iRound], msgItem.getASN());
                    }
                }
            }
        } else {
            langByKey = LanguageManager.getLangByKey(LanguageKeys.SAY_HELLO1);
        }
        final String str = StringUtils.isEmpty(langByKey) ? "Welcome!" : langByKey;
        ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.MenuController.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().setEditText(str);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    private static Window initAlertDialog(AlertDialog alertDialog, int i) {
        alertDialog.show();
        Window window = alertDialog.getWindow();
        window.setContentView(i);
        window.setBackgroundDrawable(new ColorDrawable());
        window.setLayout(-1, -1);
        return window;
    }

    private static void setDismissListener(View view, final Dialog dialog) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.controller.MenuController.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                dialog.dismiss();
                return true;
            }
        });
    }

    private static void setDismissListener(View view, final Dialog dialog, final View.OnClickListener onClickListener) {
        view.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.controller.MenuController.3
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                onClickListener.onClick(view2);
                dialog.dismiss();
                return true;
            }
        });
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
        View.OnClickListener onClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.4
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
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                int i2 = 0;
                while (true) {
                    if (i2 >= arrayList.size()) {
                        i2 = 0;
                        break;
                    } else if (((CheckBox) arrayList.get(i2)).isChecked()) {
                        break;
                    } else {
                        i2++;
                    }
                }
                if (msgItem.isHornMessage()) {
                    JniController.getInstance().excuteJNIVoidMethod("banPlayerNoticeByIndex", new Object[]{msgItem.uid, Integer.valueOf(i2), msgItem.msg});
                    UserManager.getInstance().addRestrictUser(msgItem.uid, 6);
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("banPlayerByIndex", new Object[]{msgItem.uid, Integer.valueOf(i2), msgItem.msg});
                    UserManager.getInstance().addRestrictUser(msgItem.uid, 2);
                }
            }
        });
        Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.cancelBanBtn);
        button2.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
            }
        });
        adjustBanDialog(textView, button, button2, arrayList);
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

    private static void showConfirm(String str, final MsgItem msgItem, final int i) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                int i2 = i;
                if (i2 == 1) {
                    JniController.getInstance().excuteJNIVoidMethod("shieldPlayer", new Object[]{msgItem.uid});
                    UserManager.getInstance().addRestrictUser(msgItem.uid, i);
                    return;
                }
                if (i2 == 3) {
                    JniController.getInstance().excuteJNIVoidMethod("reportCustomHeadImg", new Object[]{msgItem.uid});
                    Toast toastMakeText = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_HEADIMG_SUCCESS), 0);
                    toastMakeText.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
                    toastMakeText.show();
                    UserManager.getInstance().addRestrictUser(msgItem.uid, i);
                    return;
                }
                if (i2 == 4) {
                    ChatServiceController.oldReportContentTime = System.currentTimeMillis();
                    JniController.getInstance().excuteJNIVoidMethod("reportPlayerChatContent", new Object[]{msgItem.uid, msgItem.isVoiceMessage() ? msgItem.mediaUrl : msgItem.msg});
                    Toast toastMakeText2 = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_CONTENT_SUCCESS), 0);
                    toastMakeText2.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
                    toastMakeText2.show();
                    UserManager.getInstance().addReportContent(msgItem, i);
                    return;
                }
                if (i2 == 5) {
                    JniController.getInstance().excuteJNIVoidMethod("translateOptimize", new Object[]{"notunderstand", msgItem.originalLang, msgItem.translatedLang, msgItem.msg, msgItem.translateMsg});
                    Toast toastMakeText3 = Toast.makeText(ChatServiceController.getCurrentActivity(), LanguageManager.getLangByKey(LanguageKeys.TIP_REPORT_TRANSLATION_SUCCESS), 0);
                    toastMakeText3.setGravity(48, 0, ChatServiceController.getInstance().getToastPosY());
                    toastMakeText3.show();
                    UserManager.getInstance().addReportContent(msgItem, i);
                }
            }
        }, 0, true);
    }

    public static void showAllianceShareDeleteComfirm(String str, final AllianceShareInfo allianceShareInfo) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                JniController.getInstance().excuteJNIVoidMethod("deleteAllianceShare", new Object[]{allianceShareInfo.getId(), UserManager.getInstance().getCurrentUser().allianceId, "", "", 1, allianceShareInfo.getSender()});
            }
        }, 0, true);
    }

    public static void showAllianceShareCommentDeleteComfirm(String str, final AllianceShareComment allianceShareComment, final String str2) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.9
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                JniController.getInstance().excuteJNIVoidMethod("deleteAllianceShare", new Object[]{allianceShareComment.getId(), UserManager.getInstance().getCurrentUser().allianceId, allianceShareComment.getFid(), str2, 102, str2});
            }
        }, 0, true);
    }

    private static void adjustConfirmDialog(TextView textView, Button button, Button button2) {
        if (!ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button2, ConfigManager.scaleRatio);
    }

    private static void adjustConfirmCoinDialog(TextView textView, TextView textView2, TextView textView3, Button button) {
        if (!ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
            return;
        }
        ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView2, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(textView3, ConfigManager.scaleRatio);
        ScaleUtil.adjustTextSize(button, ConfigManager.scaleRatio);
    }

    public static void showReSendConfirm(String str, final MsgItem msgItem) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController$$ExternalSyntheticLambda0
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                MenuController.lambda$showReSendConfirm$0(alertDialogCreateAlertDialog, msgItem, view);
            }
        }, 0, true);
    }

    static /* synthetic */ void lambda$showReSendConfirm$0(AlertDialog alertDialog, MsgItem msgItem, View view) {
        int iIntValue;
        alertDialog.cancel();
        int iIntValue2 = 0;
        if (msgItem.isHornMessage()) {
            try {
                iIntValue = ((Integer) JniController.getInstance().excuteJNIMethod("getHornBanedTime", null)).intValue();
            } catch (Exception unused) {
                iIntValue = 0;
            }
            if (iIntValue == 0) {
                try {
                    iIntValue2 = ((Integer) JniController.getInstance().excuteJNIMethod("isHornEnough", null)).intValue();
                } catch (Exception unused2) {
                }
                String langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_HORN);
                if (iIntValue2 == 0) {
                    showResendHornMessageConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_USEITEM, langByKey), msgItem);
                    return;
                } else {
                    if (iIntValue2 > 0) {
                        showResendHornWithCornConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_ITEM_NOT_ENOUGH, langByKey), msgItem, iIntValue2);
                        return;
                    }
                    return;
                }
            }
            Toast.makeText(ChatServiceController.getCurrentActivity(), "you have been baned!", 0).show();
            return;
        }
        if (msgItem.isAudioMessage()) {
            ChatServiceController.getInstance();
            ChatServiceController.resendAudioMsg(msgItem);
        } else {
            ChatServiceController.getInstance();
            ChatServiceController.resendMsg(msgItem, false, false);
        }
    }

    public static void showResendHornMessageConfirm(String str, final MsgItem msgItem) {
        int iIntValue = ((Integer) JniController.getInstance().excuteJNIMethod("isHornEnough", null)).intValue();
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.10
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                ChatServiceController.resendMsg(msgItem, true, false);
            }
        }, iIntValue, true);
    }

    public static void showResendHornWithCornConfirm(String str, final MsgItem msgItem, final int i) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogViewWithCoin(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.11
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                if (((Boolean) JniController.getInstance().excuteJNIMethod("isCornEnough", new Object[]{Integer.valueOf(i)})).booleanValue()) {
                    ChatServiceController.resendMsg(msgItem, true, true);
                } else {
                    MenuController.showCornNotEnoughConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CORN_NOT_ENOUGH));
                }
            }
        }, i, true);
    }

    public static void showSendHornMessageConfirm(String str, final String str2) {
        int iIntValue = ((Integer) JniController.getInstance().excuteJNIMethod("isHornEnough", null)).intValue();
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.12
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                ChatServiceController.sendMsg(str2, true, false, null);
            }
        }, iIntValue, true);
    }

    public static void showSendHornWithCornConfirm(String str, final String str2, final int i) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogViewWithCoin(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.13
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                if (((Boolean) JniController.getInstance().excuteJNIMethod("isCornEnough", new Object[]{Integer.valueOf(i)})).booleanValue()) {
                    ChatServiceController.sendMsg(str2, true, true, null);
                } else {
                    MenuController.showCornNotEnoughConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CORN_NOT_ENOUGH));
                }
            }
        }, i, true);
    }

    public static void showSendTranslateDevelopMsg(String str, String str2, MsgItem msgItem) {
        AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogViewWithCheckbox(alertDialogCreateAlertDialog, str, str2, msgItem);
    }

    public static void showCornNotEnoughConfirm(String str) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.14
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
            }
        }, 0, false);
    }

    public static void showAutoTranslateSettingConfirm(String str) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        View.OnClickListener onClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.15
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ChatServiceController.doHostAction("showLanguageSetting", "", "", "", false);
                alertDialogCreateAlertDialog.cancel();
            }
        };
        try {
            Window windowInitAlertDialog = initAlertDialog(alertDialogCreateAlertDialog, R.layout.cs__confirm_dialog);
            setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialogCreateAlertDialog);
            TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
            Button button = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn0);
            Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn1);
            adjustConfirmDialog(textView, button, button2);
            textView.setText(str);
            button.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_TEXT_GOTO_SETTING));
            button.setOnClickListener(onClickListener);
            button2.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_TEXT_KNOW));
            button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.16
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    alertDialogCreateAlertDialog.cancel();
                }
            });
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void showExitAllianceShareConfirm(String str, final MyActionBarActivity myActionBarActivity) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        View.OnClickListener onClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.17
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                myActionBarActivity.exitActivity();
            }
        };
        try {
            Window windowInitAlertDialog = initAlertDialog(alertDialogCreateAlertDialog, R.layout.cs__confirm_dialog);
            setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialogCreateAlertDialog);
            TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
            Button button = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn0);
            Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn1);
            adjustConfirmDialog(textView, button, button2);
            textView.setText(str);
            button.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_TEXT_ABORT));
            button.setOnClickListener(onClickListener);
            button2.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_TEXT_KEEPON));
            button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.18
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    alertDialogCreateAlertDialog.cancel();
                }
            });
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void showChatRestrictConfirm(String str) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.19
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                ChatServiceController.doHostAction("changeNickName", "", "", "", false);
            }
        }, 0, false).setText(LanguageManager.getLangByKey(LanguageKeys.BTN_CHANGE_NAME));
    }

    public static void showCreateChatRoomConfirm(final MyActionBarActivity myActionBarActivity, String str, final ArrayList<String> arrayList) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.20
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                int i;
                alertDialogCreateAlertDialog.cancel();
                String strCreateNameStr = MemberSelectorFragment.roomName;
                if (StringUtils.isEmpty(strCreateNameStr)) {
                    strCreateNameStr = UserManager.getInstance().createNameStr(arrayList);
                    if (!strCreateNameStr.contains(UserManager.getInstance().getCurrentUser().userName)) {
                        strCreateNameStr = UserManager.getInstance().getCurrentUser().userName + "," + strCreateNameStr;
                    }
                    i = 0;
                } else {
                    i = 1;
                }
                if (ECGUtils.customWebSocketEnable()) {
                    WebSocketManager.getInstance().roomGroupCreate(strCreateNameStr, UserManager.getInstance().getUidStr(arrayList));
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("createChatRoom", new Object[]{UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList), strCreateNameStr, "", Integer.valueOf(i)});
                }
                myActionBarActivity.exitActivity();
            }
        }, 0, true);
    }

    public static void showChatRoomManagerConfirm(final MyActionBarActivity myActionBarActivity, String str, final ArrayList<String> arrayList, final ArrayList<String> arrayList2, final String str2) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.21
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                if (ChatServiceController.isCreateChatRoom) {
                    if (ChatServiceController.isNewMailListEnable) {
                        ChatServiceController.isCreateChatRoom = true;
                        Intent intent = new Intent();
                        intent.putExtra("roomName", MemberSelectorFragment.roomName);
                        intent.putExtra("uidStr", UserManager.getInstance().createUidStr(arrayList));
                        intent.putExtra("nameStr", UserManager.getInstance().createNameStr(arrayList));
                        myActionBarActivity.setResult(-1, intent);
                        myActionBarActivity.exitActivity();
                        return;
                    }
                    JniController.getInstance().excuteJNIVoidMethod("selectChatRoomMember", new Object[]{MemberSelectorFragment.roomName, UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList)});
                    myActionBarActivity.exitActivity();
                    return;
                }
                ArrayList arrayList3 = arrayList;
                if (arrayList3 != null && arrayList3.size() > 0) {
                    if (ECGUtils.customWebSocketEnable()) {
                        WebSocketManager.getInstance().roomGroupInvite(UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().getUidStr(arrayList));
                    } else {
                        JniController.getInstance().excuteJNIVoidMethod("inviteChatRoomMember", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList)});
                    }
                }
                ArrayList arrayList4 = arrayList2;
                if (arrayList4 != null && arrayList4.size() > 0) {
                    if (ECGUtils.customWebSocketEnable()) {
                        WebSocketManager.getInstance().roomGroupKick(UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().getUidStr(arrayList2));
                    } else {
                        JniController.getInstance().excuteJNIVoidMethod("kickChatRoomMember", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().createNameStr(arrayList2), UserManager.getInstance().createUidStr(arrayList2)});
                    }
                }
                String str3 = str2;
                if (str3 != null && !str3.equals("")) {
                    if (ECGUtils.customWebSocketEnable()) {
                        WebSocketManager.getInstance().roomGroupModifyName(UserManager.getInstance().getCurrentMail().opponentUid, str2);
                    } else {
                        JniController.getInstance().excuteJNIVoidMethod("modifyChatRoomName", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, str2});
                    }
                }
                myActionBarActivity.exitActivity();
            }
        }, 0, true);
    }

    public static void showInviteChatRoomMemberConfirm(final MyActionBarActivity myActionBarActivity, String str, final ArrayList<String> arrayList) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.22
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                if (ChatServiceController.isCreateChatRoom) {
                    if (ChatServiceController.isNewMailListEnable) {
                        ChatServiceController.isCreateChatRoom = true;
                        Intent intent = new Intent();
                        intent.putExtra("roomName", MemberSelectorFragment.roomName);
                        intent.putExtra("uidStr", UserManager.getInstance().createUidStr(arrayList));
                        intent.putExtra("nameStr", UserManager.getInstance().createNameStr(arrayList));
                        myActionBarActivity.setResult(-1, intent);
                        myActionBarActivity.exitActivity();
                        return;
                    }
                    JniController.getInstance().excuteJNIVoidMethod("selectChatRoomMember", new Object[]{MemberSelectorFragment.roomName, UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList)});
                    myActionBarActivity.exitActivity();
                    return;
                }
                if (ECGUtils.customWebSocketEnable()) {
                    WebSocketManager.getInstance().roomGroupInvite(UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().getUidStr(arrayList));
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("inviteChatRoomMember", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, UserManager.getInstance().createNameStr(arrayList), UserManager.getInstance().createUidStr(arrayList)});
                }
                myActionBarActivity.exitActivity();
            }
        }, 0, true);
    }

    public static void quitChatRoomConfirm(final MyActionBarActivity myActionBarActivity, String str) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.23
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
                if (ECGUtils.customWebSocketEnable()) {
                    WebSocketManager.getInstance().roomGroupQuit(UserManager.getInstance().getCurrentMail().opponentUid);
                } else {
                    JniController.getInstance().excuteJNIVoidMethod("quitChatRoom", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid});
                }
                myActionBarActivity.exitActivity();
            }
        }, 0, true);
    }

    private static AlertDialog createAlertDialog() {
        if (ChatServiceController.getCurrentActivity() == null) {
            return null;
        }
        return createAlertDialog(ChatServiceController.getCurrentActivity());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static AlertDialog createAlertDialog(Context context) {
        try {
            return new AlertDialog.Builder(context).create();
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    private static Button setDialogView(AlertDialog alertDialog, String str, View.OnClickListener onClickListener, int i, boolean z) {
        return setDialogView(alertDialog, str, i, onClickListener, "", z, null, "", false, false, false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static Button setDialogView(final AlertDialog alertDialog, String str, int i, View.OnClickListener onClickListener, String str2, boolean z, final View.OnClickListener onClickListener2, String str3, boolean z2, boolean z3, boolean z4) {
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
            button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.24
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

    private static void setDialogViewWithCoin(final AlertDialog alertDialog, String str, View.OnClickListener onClickListener, int i, boolean z) {
        Window windowInitAlertDialog = initAlertDialog(alertDialog, R.layout.cs__gold_confirm_dialog);
        setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.goldConfirmFrameLayout), alertDialog);
        TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
        LinearLayout linearLayout = (LinearLayout) windowInitAlertDialog.findViewById(R.id.confirm_layout);
        TextView textView2 = (TextView) windowInitAlertDialog.findViewById(R.id.confirm_coin_count);
        TextView textView3 = (TextView) windowInitAlertDialog.findViewById(R.id.ok_btn_text);
        Button button = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn1);
        button.setVisibility(z ? 0 : 8);
        adjustConfirmCoinDialog(textView, textView3, textView2, button);
        textView.setText(str);
        textView2.setText("" + i);
        textView3.setText(LanguageManager.getLangByKey("confirm"));
        linearLayout.setOnClickListener(onClickListener);
        button.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.25
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialog.cancel();
            }
        });
    }

    private static void setDialogViewWithCheckbox(final AlertDialog alertDialog, String str, String str2, final MsgItem msgItem) {
        Window windowInitAlertDialog = initAlertDialog(alertDialog, R.layout.cs__confirm_dialog_with_checkbox);
        setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialog);
        TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
        final CheckBox checkBox = (CheckBox) windowInitAlertDialog.findViewById(R.id.can_not_see_check);
        Button button = (Button) windowInitAlertDialog.findViewById(R.id.confirm_btn);
        Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.cancel_btn);
        checkBox.setText(str2);
        checkBox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.controller.MenuController.26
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
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.27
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
        button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.28
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialog.cancel();
            }
        });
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

    public static void showOldContentConfirm(String str) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        View.OnClickListener onClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.29
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                alertDialogCreateAlertDialog.cancel();
            }
        };
        try {
            Window windowInitAlertDialog = initAlertDialog(alertDialogCreateAlertDialog, R.layout.cs__confirm_dialog);
            setDismissListener((FrameLayout) windowInitAlertDialog.findViewById(R.id.confirmFrameLayout), alertDialogCreateAlertDialog);
            TextView textView = (TextView) windowInitAlertDialog.findViewById(R.id.alertTextView);
            Button button = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn0);
            Button button2 = (Button) windowInitAlertDialog.findViewById(R.id.exitBtn1);
            button2.setVisibility(8);
            adjustConfirmDialog(textView, button, button2);
            textView.setText(str);
            button.setText(LanguageManager.getLangByKey("confirm"));
            button.setOnClickListener(onClickListener);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void showDeleteChannelConfirm(String str, final ChatChannel chatChannel) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.30
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (ChatServiceController.getChannelListFragment() != null) {
                    ChatServiceController.getChannelListFragment().actualDeleteSingleChannel(chatChannel);
                }
                alertDialogCreateAlertDialog.cancel();
            }
        }, 0, true);
    }

    public static void showDeleteRecyclerChannelConfirm(String str, final ChatChannel chatChannel, final int i) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.31
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (ChatServiceController.getBaseListActivity() != null) {
                    ChatServiceController.getBaseListActivity().actualDeleteSingleChannel(chatChannel, i);
                }
                alertDialogCreateAlertDialog.cancel();
            }
        }, 0, true);
    }

    public static void showClearLocationConfirm(String str) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.32
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                LogUtil.trackNearby("nearby_cleanLocation");
                WebSocketManager.getInstance().clearLocation();
                alertDialogCreateAlertDialog.cancel();
            }
        }, 0, true);
    }

    public static void showOperateMutiMail(String str, final List<ChannelListItem> list, final int i) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.33
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (ChatServiceController.getChannelListFragment() != null) {
                    ChatServiceController.getChannelListFragment().comfirmOperateMutiMail(list, i);
                }
                alertDialogCreateAlertDialog.cancel();
            }
        }, 0, true);
    }

    public static void showRecyclerOperateMutiMail(String str, final List<ChannelListItem> list, final int i) {
        final AlertDialog alertDialogCreateAlertDialog = createAlertDialog();
        if (alertDialogCreateAlertDialog == null) {
            return;
        }
        setDialogView(alertDialogCreateAlertDialog, str, new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.34
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (ChatServiceController.getBaseListActivity() != null) {
                    ChatServiceController.getBaseListActivity().comfirmOperateMutiMail(list, i);
                }
                alertDialogCreateAlertDialog.cancel();
            }
        }, 0, true);
    }

    public static void showPermissionDialog(final Activity activity, final String str, final String str2, final boolean z, final View.OnClickListener onClickListener) {
        activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.MenuController.35
            @Override // java.lang.Runnable
            public void run() {
                try {
                    final AlertDialog alertDialogCreateAlertDialog = MenuController.createAlertDialog(activity);
                    if (alertDialogCreateAlertDialog == null) {
                        return;
                    }
                    View.OnClickListener onClickListener2 = new View.OnClickListener() { // from class: com.elex.chatservice.controller.MenuController.35.1
                        @Override // android.view.View.OnClickListener
                        public void onClick(View view) {
                            if (z) {
                                PermissionManager.getInstance().onInfoDialogConfirm(str2);
                            }
                            alertDialogCreateAlertDialog.cancel();
                        }
                    };
                    if (onClickListener == null) {
                        MenuController.setDialogView(alertDialogCreateAlertDialog, str, 0, onClickListener2, "", false, null, "", true, true, true);
                    } else {
                        MenuController.setDialogView(alertDialogCreateAlertDialog, str, 0, onClickListener2, LanguageManager.getLangByKey(LanguageKeys.PERMISSION_BTN_REQUEST_NOW), true, onClickListener, LanguageManager.getLangByKey(LanguageKeys.PERMISSION_BTN_REQUEST_NEXT_TIME), true, true, true);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }
}
