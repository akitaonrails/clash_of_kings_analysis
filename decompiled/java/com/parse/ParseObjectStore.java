package com.parse;

import bolts.Task;
import com.parse.ParseObject;

/* JADX INFO: loaded from: classes5.dex */
interface ParseObjectStore<T extends ParseObject> {
    Task<Void> deleteAsync();

    Task<Boolean> existsAsync();

    Task<T> getAsync();

    Task<Void> setAsync(T t);
}
