package com.vk.api.sdk;

import com.google.android.gms.analytics.ecommerce.ProductAction;
import com.vk.api.sdk.VKKeyValueStorage;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: VKKeyValueStorage.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010%\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0010\u0002\n\u0002\b\u0004\u0018\u0000 \u000e2\u00020\u0001:\u0001\u000eB\r\u0012\u0006\u0010\u0002\u001a\u00020\u0001¢\u0006\u0002\u0010\u0003J\u0012\u0010\u0007\u001a\u0004\u0018\u00010\u00062\u0006\u0010\b\u001a\u00020\u0006H\u0016J\u0012\u0010\t\u001a\u0004\u0018\u00010\u00062\u0006\u0010\b\u001a\u00020\u0006H\u0002J\u0018\u0010\n\u001a\u00020\u000b2\u0006\u0010\b\u001a\u00020\u00062\u0006\u0010\f\u001a\u00020\u0006H\u0016J\u0010\u0010\r\u001a\u00020\u000b2\u0006\u0010\b\u001a\u00020\u0006H\u0016R\u001a\u0010\u0004\u001a\u000e\u0012\u0004\u0012\u00020\u0006\u0012\u0004\u0012\u00020\u00060\u0005X\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0002\u001a\u00020\u0001X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u000f"}, d2 = {"Lcom/vk/api/sdk/VKCachedKeyValueStorage;", "Lcom/vk/api/sdk/VKKeyValueStorage;", "storage", "(Lcom/vk/api/sdk/VKKeyValueStorage;)V", "cache", "", "", "get", "key", "getFromStorage", "put", "", "value", ProductAction.ACTION_REMOVE, "Companion", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VKCachedKeyValueStorage implements VKKeyValueStorage {
    private static final String NULL_STRING = new String();
    private final Map<String, String> cache;
    private final VKKeyValueStorage storage;

    public VKCachedKeyValueStorage(VKKeyValueStorage storage) {
        Intrinsics.checkNotNullParameter(storage, "storage");
        this.storage = storage;
        this.cache = new ConcurrentHashMap();
    }

    @Override // com.vk.api.sdk.VKKeyValueStorage
    public void putOrRemove(String str, String str2) {
        VKKeyValueStorage.DefaultImpls.putOrRemove(this, str, str2);
    }

    @Override // com.vk.api.sdk.VKKeyValueStorage
    public void put(String key, String value) {
        Intrinsics.checkNotNullParameter(key, "key");
        Intrinsics.checkNotNullParameter(value, "value");
        if (Intrinsics.areEqual(this.cache.get(key), value)) {
            return;
        }
        this.cache.put(key, value);
        this.storage.put(key, value);
    }

    @Override // com.vk.api.sdk.VKKeyValueStorage
    public String get(String key) {
        Intrinsics.checkNotNullParameter(key, "key");
        String str = this.cache.get(key);
        if (str != NULL_STRING) {
            return str == null ? getFromStorage(key) : str;
        }
        return null;
    }

    @Override // com.vk.api.sdk.VKKeyValueStorage
    public void remove(String key) {
        Intrinsics.checkNotNullParameter(key, "key");
        String str = this.cache.get(key);
        String str2 = NULL_STRING;
        if (str != str2) {
            this.cache.put(key, str2);
            this.storage.remove(key);
        }
    }

    private final String getFromStorage(String key) {
        String str = this.storage.get(key);
        this.cache.put(key, str == null ? NULL_STRING : str);
        return str;
    }
}
