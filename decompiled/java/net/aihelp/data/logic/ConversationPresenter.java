package net.aihelp.data.logic;

import android.content.Context;
import android.text.TextUtils;
import androidx.fragment.app.Fragment;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.io.File;
import net.aihelp.common.API;
import net.aihelp.common.Const;
import net.aihelp.common.SpKeys;
import net.aihelp.common.UserProfile;
import net.aihelp.core.mvp.IRepository;
import net.aihelp.core.net.http.AIHelpRequest;
import net.aihelp.core.net.http.callback.ReqCallback;
import net.aihelp.core.net.http.callback.UploadCallback;
import net.aihelp.core.net.mqtt.AIHelpMqtt;
import net.aihelp.core.net.mqtt.callback.IMqttCallback;
import net.aihelp.data.model.init.UploadEntity;
import net.aihelp.ui.cs.ConversationFragment;
import net.aihelp.ui.helper.ConversationHelper;
import net.aihelp.utils.DeviceUuidFactory;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.TLog;
import net.aihelp.utils.ToastUtil;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class ConversationPresenter extends MqttPresenter<ConversationFragment, IRepository> {
    public ConversationPresenter(Context context) {
        super(context);
    }

    public void uploadImage(File file, final long j) {
        if (!validateNetwork() && this.mView != 0) {
            ((ConversationFragment) this.mView).showError(ResResolver.getString("aihelp_network_no_connect"));
            ((ConversationFragment) this.mView).updateMsgStatus(false, j);
        } else {
            AIHelpRequest.getInstance().requestUpLoadFile(API.UPLOAD_URL, file, new UploadCallback<UploadEntity.ImageResult>() { // from class: net.aihelp.data.logic.ConversationPresenter.1
                @Override // net.aihelp.core.net.http.callback.UploadCallback, net.aihelp.core.net.http.callback.BaseCallback
                public void onReqSuccess(UploadEntity.ImageResult imageResult) {
                    if (imageResult != null) {
                        ConversationPresenter.this.chatWithSupport(j, imageResult.getUrl());
                    }
                }
            });
        }
    }

    public void uploadVideo(File file, final long j) {
        if (!validateNetwork() && this.mView != 0) {
            ((ConversationFragment) this.mView).showError(ResResolver.getString("aihelp_network_no_connect"));
            ((ConversationFragment) this.mView).updateMsgStatus(false, j);
        } else {
            AIHelpRequest.getInstance().requestUpLoadFile(API.UPLOAD_VIDEO_URL, file, new UploadCallback<UploadEntity.VideoResult>() { // from class: net.aihelp.data.logic.ConversationPresenter.2
                @Override // net.aihelp.core.net.http.callback.UploadCallback, net.aihelp.core.net.http.callback.BaseCallback
                public void onReqSuccess(UploadEntity.VideoResult videoResult) {
                    if (videoResult != null) {
                        ConversationPresenter.this.chatWithSupport(j, videoResult.getData());
                    }
                }
            });
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    public void prepareMqttConnection(IMqttCallback iMqttCallback) {
        iMqttCallback.showMqttLoading();
        if (isNetworkAvailable()) {
            iMqttCallback.updateHostView((Fragment) this.mView);
            AIHelpMqtt.getInstance().prepare(2, iMqttCallback);
        } else if (this.mView != 0) {
            ((ConversationFragment) this.mView).showError(ResResolver.getString("aihelp_network_no_connect"));
        }
        goFetchUnreadMessageCount();
    }

    public void chatWithSupport(long j, String str) {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("msg", str);
            jSONObject.put("timeStamp", j);
            jSONObject.put("chatTags", "");
            jSONObject.put("imgFlag", "0");
            mqtt(API.TOPIC_CONVERSATION_SEND, jSONObject);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void evaluateSupport(int i, String str, JSONArray jSONArray) {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("star_index", i);
            jSONObject.put("else_msg", str);
            jSONObject.put("choose_list", jSONArray);
            mqtt(API.TOPIC_CONVERSATION_EVALUATE, jSONObject);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void saveInputDraftIfNeeded(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        this.mSp.put(SpKeys.INPUT_DRAFT, str);
    }

    public void getLastConversation(int i) {
        if (!isNetworkAvailable()) {
            ToastUtil.INSTANCE.makeRawToast(this.mContext, ResResolver.getString("aihelp_network_no_connect"));
            if (this.mView != 0) {
                ((ConversationFragment) this.mView).onLastConversationRetrieved(null);
                return;
            }
            return;
        }
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("userId", UserProfile.USER_ID);
            jSONObject.put("deviceId", DeviceUuidFactory.id(this.mContext));
            jSONObject.put(FirebaseAnalytics.Param.INDEX, String.valueOf(i));
            get(API.GET_LAST_CONVERSATION, jSONObject, new ReqCallback<String>() { // from class: net.aihelp.data.logic.ConversationPresenter.3
                @Override // net.aihelp.core.net.http.callback.ReqCallback, net.aihelp.core.net.http.callback.BaseCallback
                public void onReqSuccess(String str) {
                    if (ConversationPresenter.this.mView == null || TextUtils.isEmpty(str)) {
                        return;
                    }
                    try {
                        ((ConversationFragment) ConversationPresenter.this.mView).onLastConversationRetrieved(ConversationHelper.getRetrievedMsgList(new JSONObject(str)));
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }

                @Override // net.aihelp.core.net.http.callback.ReqCallback, net.aihelp.core.net.http.callback.BaseCallback
                public void onFailure(String str, int i2, String str2) {
                    if (ConversationPresenter.this.mView != null) {
                        ((ConversationFragment) ConversationPresenter.this.mView).onLastConversationRetrieved(null);
                    }
                }
            });
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void goFetchUnreadMessageCount() {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("appid", Const.APP_ID);
            jSONObject.put("uid", UserProfile.USER_ID);
            AIHelpRequest.getInstance().requestGetByAsync(API.FETCH_NEW_MSG, jSONObject, new ReqCallback<String>() { // from class: net.aihelp.data.logic.ConversationPresenter.4
                @Override // net.aihelp.core.net.http.callback.ReqCallback, net.aihelp.core.net.http.callback.BaseCallback
                public void onReqSuccess(String str) {
                    try {
                        if (TextUtils.isEmpty(str)) {
                            return;
                        }
                        JSONObject jSONObject2 = new JSONObject(str);
                        Const.TOGGLE_FETCH_MESSAGE = jSONObject2.optBoolean("isHaveChat");
                        ConversationPresenter.this.mSp.put(UserProfile.USER_ID, Integer.valueOf(jSONObject2.optInt("cs_message_count")));
                        if (!Const.TOGGLE_OPEN_UNREAD_MSG || Const.sMessageListener == null) {
                            return;
                        }
                        Const.sMessageListener.onMessageCountArrived(0);
                    } catch (Exception e) {
                        TLog.e("Conversation fetch new msg failed, because " + e.toString());
                    }
                }
            });
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void updateCachedUnreadMessageCount(boolean z) {
        int i = this.mSp.getInt(UserProfile.USER_ID, 0);
        this.mSp.put(UserProfile.USER_ID, Integer.valueOf(z ? i - 1 : i + 1));
    }

    public String getInputDraft() {
        return this.mSp.getString(SpKeys.INPUT_DRAFT, "");
    }

    public void clearInputDraft() {
        this.mSp.put(SpKeys.INPUT_DRAFT, "");
    }
}
