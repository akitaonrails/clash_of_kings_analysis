package net.aihelp.data.logic;

import androidx.fragment.app.Fragment;
import java.lang.ref.WeakReference;
import net.aihelp.core.net.mqtt.callback.IMqttCallback;
import net.aihelp.core.util.bus.EventBus;
import net.aihelp.data.event.LoadingElvaEvent;
import net.aihelp.ui.cs.BaseCSFragment;
import net.aihelp.ui.cs.ConversationFragment;
import net.aihelp.ui.cs.ElvaBotFragment;
import net.aihelp.ui.faq.BaseFaqFragment;

/* JADX INFO: loaded from: classes6.dex */
public class MqttCallbackImpl implements IMqttCallback {
    private WeakReference<ConversationFragment> csConversation;
    private WeakReference<ElvaBotFragment> csElvaBot;
    private WeakReference<BaseCSFragment<?>> csFragment;
    private WeakReference<BaseFaqFragment<?>> faqFragment;

    @Override // net.aihelp.core.net.mqtt.callback.IMqttCallback
    public void onMqttConnected() {
    }

    @Override // net.aihelp.core.net.mqtt.callback.IMqttCallback
    public void onMqttException() {
    }

    @Override // net.aihelp.core.net.mqtt.callback.IMqttCallback
    public void updateHostView(Fragment fragment) {
        if (fragment instanceof BaseCSFragment) {
            this.csFragment = new WeakReference<>((BaseCSFragment) fragment);
            if (fragment instanceof ElvaBotFragment) {
                this.csElvaBot = new WeakReference<>((ElvaBotFragment) fragment);
                return;
            } else {
                if (fragment instanceof ConversationFragment) {
                    this.csConversation = new WeakReference<>((ConversationFragment) fragment);
                    return;
                }
                return;
            }
        }
        if (fragment instanceof BaseFaqFragment) {
            this.faqFragment = new WeakReference<>((BaseFaqFragment) fragment);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:55:0x00ba  */
    @Override // net.aihelp.core.net.mqtt.callback.IMqttCallback
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void onMqttResponse(int r6, java.lang.String r7, java.lang.String r8) {
        /*
            Method dump skipped, instruction units count: 872
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.data.logic.MqttCallbackImpl.onMqttResponse(int, java.lang.String, java.lang.String):void");
    }

    @Override // net.aihelp.core.net.mqtt.callback.IMqttCallback
    public void onMqttFailure(String str) {
        showMqttLoading();
    }

    @Override // net.aihelp.core.net.mqtt.callback.IMqttCallback
    public void showMqttLoading() {
        EventBus.getDefault().post(new LoadingElvaEvent(1003));
    }

    @Override // net.aihelp.core.net.mqtt.callback.IMqttCallback
    public void dismissMqttLoading() {
        EventBus.getDefault().post(new LoadingElvaEvent(1004));
    }

    private static final class LazyHolder {
        static final MqttCallbackImpl INSTANCE = new MqttCallbackImpl();

        private LazyHolder() {
        }
    }

    private MqttCallbackImpl() {
    }

    public static IMqttCallback getInstance() {
        return LazyHolder.INSTANCE;
    }
}
