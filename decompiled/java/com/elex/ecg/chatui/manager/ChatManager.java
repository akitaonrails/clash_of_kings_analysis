package com.elex.ecg.chatui.manager;

import android.content.Context;
import android.util.ArrayMap;
import com.elex.chatservice.chatui.handler.HandlerManager;
import com.elex.chatservice.chatui.listener.RedPackageWrapper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.ecg.chatui.data.api.BaseApi;
import com.elex.ecg.chatui.data.api.ConversationApi;
import com.elex.ecg.chatui.data.api.FriendApi;
import com.elex.ecg.chatui.data.api.GroupApi;
import com.elex.ecg.chatui.data.api.impl.ConversationApiImpl;
import com.elex.ecg.chatui.data.api.impl.FriendApiImpl;
import com.elex.ecg.chatui.data.api.impl.GroupApiImpl;
import com.elex.ecg.chatui.handler.RedPackageHandlerImpl;
import com.elex.ecg.chatui.skin.SkinManager;
import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.atomic.AtomicBoolean;

/* JADX INFO: loaded from: classes3.dex */
public class ChatManager {
    private static final String TAG = "ChatManager";
    private static Context sContext;
    private static Map<String, BaseApi> sApis = new ArrayMap();
    private static AtomicBoolean apiInited = new AtomicBoolean(false);
    private static AtomicBoolean apiDestoryed = new AtomicBoolean(false);

    public static Context getContext() {
        return sContext;
    }

    public static void init(Context context) {
        SDKLog.d(TAG, "init");
        sContext = context.getApplicationContext();
        ConversationApiImpl conversationApiImpl = new ConversationApiImpl();
        ConversationManager.getInstance().setApi(conversationApiImpl);
        FriendApiImpl friendApiImpl = new FriendApiImpl();
        FriendManager.getInstance().setApi(friendApiImpl);
        GroupApiImpl groupApiImpl = new GroupApiImpl();
        GroupManager.getInstance().setApi(groupApiImpl);
        sApis.put("ConversationApi", conversationApiImpl);
        sApis.put("FriendApi", friendApiImpl);
        sApis.put("GroupApi", groupApiImpl);
        initRedPackageProxy();
        SkinManager.init(getContext());
        SDKLog.d(TAG, "init finish");
    }

    private static void initRedPackageProxy() {
        RedPackageWrapper.getInstance().registerListener(RedPackageProxyManager.getInstance());
        HandlerManager.getInstance().setRedPackageHandler(new RedPackageHandlerImpl());
    }

    public static void recoverApi(String str) {
        BaseApi conversationApiImpl;
        if (sApis.containsKey(str)) {
            sApis.remove(str);
        }
        str.hashCode();
        switch (str) {
            case "ConversationApi":
                conversationApiImpl = new ConversationApiImpl();
                ConversationManager.getInstance().setApi((ConversationApi) conversationApiImpl);
                break;
            case "GroupApi":
                conversationApiImpl = new GroupApiImpl();
                GroupManager.getInstance().setApi((GroupApi) conversationApiImpl);
                break;
            case "FriendApi":
                conversationApiImpl = new FriendApiImpl();
                FriendManager.getInstance().setApi((FriendApi) conversationApiImpl);
                break;
            default:
                conversationApiImpl = null;
                break;
        }
        if (apiInited.get() && !apiDestoryed.get()) {
            conversationApiImpl.init();
        }
        sApis.put(str, conversationApiImpl);
    }

    public static void initApi() {
        SDKLog.d(TAG, "initApi");
        Iterator<Map.Entry<String, BaseApi>> it = sApis.entrySet().iterator();
        while (it.hasNext()) {
            it.next().getValue().init();
        }
        apiInited.set(true);
        apiDestoryed.set(false);
    }

    public static void destroyApi() {
        SDKLog.d(TAG, "destroyApi");
        Iterator<Map.Entry<String, BaseApi>> it = sApis.entrySet().iterator();
        while (it.hasNext()) {
            it.next().getValue().destroy();
        }
        apiDestoryed.set(true);
    }

    public static BaseApi getApi(String str) {
        if (sApis.containsKey(str) && sApis.get(str) == null) {
            recoverApi(str);
        }
        return sApis.get(str);
    }

    public static String getAppId() {
        return WebSocketManager.getAppId();
    }

    public static String getUid() {
        return UserManager.getInstance().getCurrentUserId();
    }
}
