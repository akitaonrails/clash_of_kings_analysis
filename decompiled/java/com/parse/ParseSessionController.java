package com.parse;

import bolts.Task;
import com.parse.ParseObject;

/* JADX INFO: loaded from: classes5.dex */
interface ParseSessionController {
    Task<ParseObject.State> getSessionAsync(String str);

    Task<Void> revokeAsync(String str);

    Task<ParseObject.State> upgradeToRevocable(String str);
}
