package com.amazon.identity.auth.device.api.authorization;

import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public interface Workflow {
    String getName();

    JSONObject getWorkflowData();
}
