package com.elex.chatservice.controller.inputfield;

import android.app.Activity;
import android.view.ViewGroup;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.inputfield.ChatInputView;

/* JADX INFO: loaded from: classes.dex */
public class InputViewServiceInterface {
    private static ChatInputView chatInputView;

    public static void initChatInputView(Activity activity) {
        if (ConfigManager.getInstance().enableChatInputField) {
            try {
                getChatInputView(activity);
                activity.addContentView(chatInputView, new ViewGroup.LayoutParams(-1, -1));
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    public static ChatInputView getChatInputView(Activity activity) {
        int visibility;
        if (!ConfigManager.getInstance().enableChatInputField) {
            return null;
        }
        ChatInputView chatInputView2 = chatInputView;
        if (chatInputView2 != null) {
            visibility = chatInputView2.getVisibility();
            ((ViewGroup) chatInputView.getParent()).removeView(chatInputView);
        } else {
            visibility = 8;
        }
        ChatInputView chatInputView3 = new ChatInputView(activity);
        chatInputView = chatInputView3;
        chatInputView3.setVisibility(visibility);
        return chatInputView;
    }

    public static String getChatInputText() {
        ChatInputView chatInputView2;
        if (ConfigManager.getInstance().enableChatInputField && (chatInputView2 = chatInputView) != null) {
            try {
                return chatInputView2.getInputText();
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        return "";
    }

    public static void disableChatInputView() {
        if (ConfigManager.getInstance().enableChatInputField) {
            setChatInputViewEnabled(false);
        }
    }

    public static void enableChatInputView() {
        if (ConfigManager.getInstance().enableChatInputField) {
            setChatInputViewEnabled(true);
        }
    }

    private static void setChatInputViewEnabled(final boolean z) {
        if (ConfigManager.getInstance().enableChatInputField) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.inputfield.InputViewServiceInterface.1
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        if (InputViewServiceInterface.chatInputView == null || InputViewServiceInterface.chatInputView.getVisibility() != 0) {
                            return;
                        }
                        InputViewServiceInterface.chatInputView.setEnabled(z);
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public static void showChatInputView() {
        if (ConfigManager.getInstance().enableChatInputField && chatInputView != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.inputfield.InputViewServiceInterface.2
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        InputViewServiceInterface.chatInputView.setVisibility(0);
                    } catch (Exception unused) {
                    }
                }
            });
        }
    }

    public static void hideChatInputView() {
        if (ConfigManager.getInstance().enableChatInputField && chatInputView != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.inputfield.InputViewServiceInterface.3
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        InputViewServiceInterface.chatInputView.setVisibility(8);
                        InputViewServiceInterface.chatInputView.hideKeyboard();
                    } catch (Exception unused) {
                    }
                }
            });
        }
    }

    public static void setSendButtonText(final String str) {
        if (ConfigManager.getInstance().enableChatInputField && chatInputView != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.inputfield.InputViewServiceInterface.4
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        InputViewServiceInterface.chatInputView.setSendButtonText(str);
                    } catch (Exception unused) {
                    }
                }
            });
        }
    }

    public static void setEditTextHintText(final String str) {
        if (ConfigManager.getInstance().enableChatInputField && chatInputView != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.controller.inputfield.InputViewServiceInterface.5
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        InputViewServiceInterface.chatInputView.setEditTextHintText(str);
                    } catch (Exception unused) {
                    }
                }
            });
        }
    }
}
