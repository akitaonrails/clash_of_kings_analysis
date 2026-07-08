package com.elex.ecg.chatui.helper;

import android.text.style.ClickableSpan;
import android.util.Log;
import android.view.View;
import android.widget.Toast;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.util.LogUtil;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MessageClickSpan extends ClickableSpan {
    private static final String TAG = "MessageClickSpan";
    private int mPost;
    private String mUrl;

    public MessageClickSpan(String str) {
        this.mPost = 0;
        this.mUrl = str;
    }

    public MessageClickSpan(String str, int i) {
        this.mUrl = str;
        this.mPost = i;
    }

    @Override // android.text.style.ClickableSpan
    public void onClick(View view) {
        Log.d(TAG, "onClick");
        onURLClick(view, this.mUrl, this.mPost);
    }

    private void onURLClick(View view, String str, int i) {
        try {
            if (MsgItem.isSingleChatCommon(i)) {
                GameAction.onSingleChatCommon(str, i);
            } else if (MsgItem.isGoldCoinFountain(i)) {
                GameAction.onGoldCoinFountain(str, i);
            } else if (i >= 25) {
                onCoordinateClick(view, str, i);
            } else {
                onOtherClick(view, str, i);
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    private void onCoordinateClick(View view, String str, int i) {
        String[] strArrSplit = str.split("\\|");
        if (strArrSplit[0].equals(GameAction.SHOW_GAME_LINK)) {
            if (strArrSplit.length == 1) {
                GameAction.showGamePopupView(i, "");
                return;
            } else {
                if (strArrSplit.length == 2 && StringUtils.isNotEmpty(strArrSplit[1])) {
                    GameAction.showGamePopupView(i, strArrSplit[1]);
                    return;
                }
                return;
            }
        }
        if (!isCoordinateValid(strArrSplit[0]) || !isCoordinateValid(strArrSplit[1])) {
            Toast.makeText(view.getContext(), "coordinate (" + strArrSplit[0] + "," + strArrSplit[1] + ") is invalid!", 1).show();
            return;
        }
        GameAction.gotoCoordinate(strArrSplit[0], strArrSplit[1]);
    }

    private void onOtherClick(View view, String str, int i) {
        String[] strArrSplit = str.split(",");
        if (strArrSplit[0].equals(GameAction.SHOW_EQUIP_URL)) {
            if (strArrSplit.length == 2 && StringUtils.isNotEmpty(strArrSplit[1])) {
                GameAction.showEquipment(strArrSplit[1]);
                ChatServiceController.doHostAction("showEquipment", "", "", strArrSplit[1], true);
                return;
            }
            return;
        }
        if (!isCoordinateValid(strArrSplit[0]) || !isCoordinateValid(strArrSplit[1])) {
            Toast.makeText(view.getContext(), "coordinate (" + strArrSplit[0] + "," + strArrSplit[1] + ") is invalid!", 1).show();
            return;
        }
        GameAction.gotoCoordinate(strArrSplit[0], strArrSplit[1]);
    }

    private boolean isCoordinateValid(String str) {
        return Integer.parseInt(str) >= 0 && Integer.parseInt(str) <= 1200;
    }
}
