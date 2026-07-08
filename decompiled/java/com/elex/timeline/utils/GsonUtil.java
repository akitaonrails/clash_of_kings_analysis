package com.elex.timeline.utils;

import com.google.firebase.database.DataSnapshot;
import com.google.gson.Gson;
import com.google.gson.stream.JsonReader;
import java.io.StringReader;

/* JADX INFO: loaded from: classes3.dex */
public class GsonUtil {
    public static <T> T fromJson(DataSnapshot dataSnapshot, Class<T> cls) {
        JsonReader jsonReader = new JsonReader(new StringReader(new Gson().toJson(dataSnapshot.getValue())));
        jsonReader.setLenient(true);
        return (T) new Gson().fromJson(jsonReader, cls);
    }
}
