package net.aihelp.core.net.mqtt.callback;

import androidx.fragment.app.Fragment;

/* JADX INFO: loaded from: classes6.dex */
public interface IMqttCallback {
    void dismissMqttLoading();

    void onMqttConnected();

    void onMqttException();

    void onMqttFailure(String str);

    void onMqttResponse(int i, String str, String str2);

    void showMqttLoading();

    void updateHostView(Fragment fragment);
}
