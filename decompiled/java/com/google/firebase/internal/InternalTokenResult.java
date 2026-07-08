package com.google.firebase.internal;

import com.amazon.identity.auth.map.device.token.Token;
import com.google.android.gms.common.internal.Objects;

/* JADX INFO: compiled from: com.google.firebase:firebase-auth-interop@@19.0.2 */
/* JADX INFO: loaded from: classes5.dex */
public class InternalTokenResult {
    private String zza;

    public InternalTokenResult(String str) {
        this.zza = str;
    }

    public boolean equals(Object obj) {
        if (obj instanceof InternalTokenResult) {
            return Objects.equal(this.zza, ((InternalTokenResult) obj).zza);
        }
        return false;
    }

    public String getToken() {
        return this.zza;
    }

    public int hashCode() {
        return Objects.hashCode(this.zza);
    }

    public String toString() {
        return Objects.toStringHelper(this).add(Token.KEY_TOKEN, this.zza).toString();
    }
}
