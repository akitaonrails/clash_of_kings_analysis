package com.gamelumi.sdk.mvp.model;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class TokenResponse {
    private String id;
    private String token_for_business;

    public static List<TokenResponse> arrayTokenResponseFromData(String str) {
        return (List) new Gson().fromJson(str, new TypeToken<ArrayList<TokenResponse>>() { // from class: com.gamelumi.sdk.mvp.model.TokenResponse.1
        }.getType());
    }

    public String getToken_for_business() {
        return this.token_for_business;
    }

    public void setToken_for_business(String str) {
        this.token_for_business = str;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }
}
