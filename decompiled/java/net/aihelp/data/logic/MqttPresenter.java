package net.aihelp.data.logic;

import android.content.Context;
import net.aihelp.common.Const;
import net.aihelp.core.mvp.AbsPresenter;
import net.aihelp.core.mvp.IRepository;
import net.aihelp.core.mvp.IView;
import net.aihelp.core.net.mqtt.AIHelpMqtt;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.db.bot.ConversationDBHelper;
import net.aihelp.ui.helper.LogoutMqttHelper;
import net.aihelp.utils.AppInfoUtil;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.ToastUtil;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public abstract class MqttPresenter<V extends IView, R extends IRepository> extends AbsPresenter<V, R> {
    public MqttPresenter(Context context) {
        super(context);
    }

    @Override // net.aihelp.core.mvp.AbsPresenter
    public boolean isNetworkAvailable() {
        return AppInfoUtil.isNetworkAvailable(this.mContext);
    }

    public boolean validateNetwork() {
        boolean zIsNetworkAvailable = isNetworkAvailable();
        if (!zIsNetworkAvailable) {
            ToastUtil.INSTANCE.makeRawToast(this.mContext, ResResolver.getString("aihelp_network_no_connect"));
        }
        return zIsNetworkAvailable;
    }

    public void logoutMqtt(boolean z) {
        logoutMqtt(z, -1);
    }

    public void logoutMqtt(final boolean z, final int i) {
        ApiExecutorFactory.getHandlerExecutor().runAsync(new Runnable() { // from class: net.aihelp.data.logic.MqttPresenter.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    JSONObject jSONObject = new JSONObject();
                    JSONArray elvaMsgArray = ConversationDBHelper.getElvaMsgArray();
                    jSONObject.put("type", z ? 2 : 1);
                    jSONObject.put("feedback", LogoutMqttHelper.getLogoutType());
                    jSONObject.put("gameinfo", String.format("{\"platform\":\"android\",\"language\":\"%s\"}", Const.CORRECT_LANGUAGE));
                    jSONObject.put("session_msgs", elvaMsgArray);
                    jSONObject.put("tags", LogoutMqttHelper.getTagsFromMessageList(elvaMsgArray));
                    if (i != -1) {
                        JSONObject jSONObject2 = new JSONObject();
                        jSONObject2.put("resolveType", i);
                        jSONObject.put("resolveEvaluation", jSONObject2);
                    }
                    AIHelpMqtt.getInstance().postToServer("logout", jSONObject);
                    LogoutMqttHelper.resetTypeWhenLogout();
                    ConversationDBHelper.clearElvaMsg();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }
}
