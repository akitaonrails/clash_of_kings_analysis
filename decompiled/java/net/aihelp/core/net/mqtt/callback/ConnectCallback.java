package net.aihelp.core.net.mqtt.callback;

import net.aihelp.core.net.mqtt.AIHelpMqtt;
import net.aihelp.core.net.mqtt.client.Callback;
import net.aihelp.core.net.mqtt.config.MqttConfig;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.core.util.logger.AIHelpLogger;

/* JADX INFO: loaded from: classes6.dex */
public class ConnectCallback implements Callback<Void> {
    private final IMqttCallback callback;
    private final int connectionId;
    private final boolean isFaq;

    public ConnectCallback(boolean z, IMqttCallback iMqttCallback, int i) {
        this.isFaq = z;
        this.callback = iMqttCallback;
        this.connectionId = i;
    }

    @Override // net.aihelp.core.net.mqtt.client.Callback
    public void onSuccess(Void r2) {
        if (this.connectionId != AIHelpMqtt.getInstance().getMqttConnectionId() || this.isFaq) {
            return;
        }
        MqttConfig.getInstance().setConnected(true);
    }

    @Override // net.aihelp.core.net.mqtt.client.Callback
    public void onFailure(final Throwable th) {
        if (this.connectionId == AIHelpMqtt.getInstance().getMqttConnectionId()) {
            AIHelpLogger.error("mqtt connect failure", th);
            if (this.isFaq) {
                return;
            }
            ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.core.net.mqtt.callback.ConnectCallback.1
                @Override // java.lang.Runnable
                public void run() {
                    if (ConnectCallback.this.callback != null) {
                        ConnectCallback.this.callback.onMqttFailure("ConnectCallback " + th.getMessage());
                    }
                }
            });
        }
    }
}
