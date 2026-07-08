package net.aihelp.core.net.mqtt.callback;

import android.os.Handler;
import net.aihelp.core.net.mqtt.AIHelpMqtt;
import net.aihelp.core.net.mqtt.client.Listener;
import net.aihelp.core.net.mqtt.config.MqttConfig;
import net.aihelp.core.net.mqtt.hawtbuf.Buffer;
import net.aihelp.core.net.mqtt.hawtbuf.UTF8Buffer;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.core.util.logger.AIHelpLogger;
import net.aihelp.utils.TLog;

/* JADX INFO: loaded from: classes6.dex */
public class ReceiveListener implements Listener {
    private final IMqttCallback callback;
    private final int connectionId;
    private final Handler handler;
    private final boolean isFaq;

    @Override // net.aihelp.core.net.mqtt.client.Listener
    public void onDisconnected() {
    }

    public ReceiveListener(boolean z, IMqttCallback iMqttCallback, Handler handler, int i) {
        this.isFaq = z;
        this.callback = iMqttCallback;
        this.handler = handler;
        this.connectionId = i;
    }

    @Override // net.aihelp.core.net.mqtt.client.Listener
    public void onConnected() {
        this.callback.onMqttConnected();
    }

    @Override // net.aihelp.core.net.mqtt.client.Listener
    public void onPublish(UTF8Buffer uTF8Buffer, Buffer buffer, Runnable runnable) {
        Handler handler;
        if (this.isFaq || this.connectionId == AIHelpMqtt.getInstance().getMqttConnectionId()) {
            if (this.callback != null) {
                String[] strArrSplit = uTF8Buffer.toString().split("/");
                final String str = strArrSplit[strArrSplit.length - 1];
                final String strTrim = new String(buffer.toByteArray()).trim();
                if ("login".equals(str) && (handler = this.handler) != null) {
                    handler.removeCallbacksAndMessages(null);
                }
                TLog.json(String.format("MQTT %s [onResponse] %s", toString().replace(getClass().getName(), getClass().getSimpleName()), str), strTrim);
                ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.core.net.mqtt.callback.ReceiveListener.1
                    @Override // java.lang.Runnable
                    public void run() {
                        ReceiveListener.this.callback.onMqttResponse(MqttConfig.getInstance().getLoginType(), str, strTrim);
                    }
                });
            }
            runnable.run();
        }
    }

    @Override // net.aihelp.core.net.mqtt.client.Listener
    public void onFailure(Throwable th) {
        if (this.connectionId == AIHelpMqtt.getInstance().getMqttConnectionId()) {
            MqttConfig.getInstance().setConnected(false);
            AIHelpLogger.error("ReceiveListener onFailure", th);
        }
    }
}
