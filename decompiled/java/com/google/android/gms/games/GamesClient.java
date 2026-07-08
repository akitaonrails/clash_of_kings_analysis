package com.google.android.gms.games;

import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import com.google.android.gms.tasks.Task;

/* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
/* JADX INFO: loaded from: classes3.dex */
public interface GamesClient {
    Task<Bundle> getActivationHint();

    Task<String> getAppId();

    Task<String> getCurrentAccountName();

    Task<Intent> getSettingsIntent();

    Task<Void> setGravityForPopups(int i);

    Task<Void> setViewForPopups(View view);
}
