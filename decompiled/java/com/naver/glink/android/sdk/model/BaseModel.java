package com.naver.glink.android.sdk.model;

import com.google.gson.GsonBuilder;

/* JADX INFO: loaded from: classes5.dex */
public class BaseModel {
    public String toJsonString() {
        return new GsonBuilder().create().toJson(this);
    }

    public String toPrettyJsonString() {
        return new GsonBuilder().setPrettyPrinting().create().toJson(this);
    }
}
