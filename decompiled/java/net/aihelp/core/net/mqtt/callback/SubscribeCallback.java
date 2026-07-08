package net.aihelp.core.net.mqtt.callback;

import net.aihelp.core.net.mqtt.AIHelpMqtt;
import net.aihelp.core.net.mqtt.client.Callback;
import net.aihelp.core.net.mqtt.config.MqttConfig;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.core.util.logger.AIHelpLogger;
import net.aihelp.ui.helper.LoginMqttHelper;

/* JADX INFO: loaded from: classes6.dex */
public class SubscribeCallback implements Callback<byte[]> {
    private int connectionId;
    private boolean isFaqRequest;
    private IMqttCallback mqttCallback;

    public SubscribeCallback(boolean z, IMqttCallback iMqttCallback, int i) {
        this.isFaqRequest = z;
        this.mqttCallback = iMqttCallback;
        this.connectionId = i;
    }

    @Override // net.aihelp.core.net.mqtt.client.Callback
    public void onSuccess(byte[] bArr) {
        if (this.connectionId == AIHelpMqtt.getInstance().getMqttConnectionId() && !this.isFaqRequest && MqttConfig.getInstance().isConnected()) {
            AIHelpMqtt.getInstance().postToServer("login", LoginMqttHelper.getLoginParams());
        }
    }

    @Override // net.aihelp.core.net.mqtt.client.Callback
    public void onFailure(final Throwable th) {
        if (this.connectionId == AIHelpMqtt.getInstance().getMqttConnectionId()) {
            AIHelpLogger.error("mqtt subscribe failure", th);
            ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.core.net.mqtt.callback.SubscribeCallback.1
                @Override // java.lang.Runnable
                public void run() {
                    if (SubscribeCallback.this.mqttCallback != null) {
                        SubscribeCallback.this.mqttCallback.onMqttFailure("SubscribeCallback " + th.getMessage());
                    }
                }
            });
        }
    }
}
