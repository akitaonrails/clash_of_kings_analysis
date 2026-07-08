package com.naver.glink.android.sdk.ui.write.model;

import android.text.TextUtils;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.facebook.share.internal.ShareConstants;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonArray;
import com.google.gson.JsonDeserializationContext;
import com.google.gson.JsonDeserializer;
import com.google.gson.JsonElement;
import com.google.gson.JsonPrimitive;
import com.google.gson.reflect.TypeToken;
import com.naver.glink.android.sdk.api.Responses;
import java.lang.reflect.Type;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: compiled from: ContentsHelper.java */
/* JADX INFO: loaded from: classes5.dex */
public class a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static JsonDeserializer<List> f524a = new JsonDeserializer<List>() { // from class: com.naver.glink.android.sdk.ui.write.model.a.2
        @Override // com.google.gson.JsonDeserializer
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public List deserialize(JsonElement jsonElement, Type type, JsonDeserializationContext jsonDeserializationContext) {
            Object asString;
            ArrayList arrayList = new ArrayList();
            JsonArray asJsonArray = jsonElement.getAsJsonArray();
            for (int i = 0; i < asJsonArray.size(); i++) {
                JsonElement jsonElement2 = asJsonArray.get(i);
                LinkedHashMap linkedHashMap = new LinkedHashMap();
                for (Map.Entry<String, JsonElement> entry : jsonElement2.getAsJsonObject().entrySet()) {
                    JsonElement value = entry.getValue();
                    if (value.isJsonPrimitive() && ((JsonPrimitive) value).isNumber()) {
                        try {
                            if (value.getAsString().contains(InstructionFileId.DOT)) {
                                asString = Double.valueOf(value.getAsDouble());
                            } else {
                                asString = Integer.valueOf(value.getAsInt());
                            }
                        } catch (Exception unused) {
                            asString = null;
                        }
                    } else {
                        asString = null;
                    }
                    if (asString == null) {
                        try {
                            asString = value.getAsString();
                        } catch (Exception unused2) {
                        }
                    }
                    linkedHashMap.put(entry.getKey(), asString);
                }
                arrayList.add(linkedHashMap);
            }
            return arrayList;
        }
    };

    public static List<Content> a(List<Responses.Property.ResolvedArticle> list) {
        ArrayList arrayList = new ArrayList();
        for (Responses.Property.ResolvedArticle resolvedArticle : list) {
            if (TextUtils.equals(resolvedArticle.mediaType, "TEXT")) {
                arrayList.add(new Text(resolvedArticle));
            } else if (TextUtils.equals(resolvedArticle.mediaType, ShareConstants.IMAGE_URL)) {
                arrayList.add(new ImageAttachment(resolvedArticle));
            } else if (TextUtils.equals(resolvedArticle.mediaType, "MOVIE")) {
                arrayList.add(new VideoAttachment(resolvedArticle));
            }
        }
        return arrayList;
    }

    public static Gson a() {
        return new GsonBuilder().registerTypeAdapter(new TypeToken<List>() { // from class: com.naver.glink.android.sdk.ui.write.model.a.1
        }.getType(), f524a).create();
    }

    public static List<Content> a(String str) {
        ArrayList arrayList = new ArrayList();
        for (Map map : (List) a().fromJson(str, List.class)) {
            String str2 = (String) map.get("type");
            if (TextUtils.equals(str2, "text")) {
                arrayList.add(new Text((Map<String, Object>) map));
            } else if (TextUtils.equals(str2, "photo")) {
                arrayList.add(new ImageAttachment((Map<String, Object>) map));
            } else if (TextUtils.equals(str2, "video")) {
                arrayList.add(new VideoAttachment((Map<String, Object>) map));
            }
        }
        return arrayList;
    }

    public static List<Attachment> b(List<Content> list) {
        ArrayList arrayList = new ArrayList();
        for (Content content : list) {
            if (content instanceof Attachment) {
                arrayList.add((Attachment) content);
            }
        }
        return arrayList;
    }

    public static List<ImageAttachment> c(List<Content> list) {
        ArrayList arrayList = new ArrayList();
        for (Attachment attachment : b(list)) {
            if (attachment instanceof ImageAttachment) {
                ImageAttachment imageAttachment = (ImageAttachment) attachment;
                if (imageAttachment.d != null) {
                    arrayList.add(imageAttachment);
                }
            }
        }
        return arrayList;
    }

    public static List<VideoAttachment> d(List<Content> list) {
        ArrayList arrayList = new ArrayList();
        for (Attachment attachment : b(list)) {
            if (attachment instanceof VideoAttachment) {
                VideoAttachment videoAttachment = (VideoAttachment) attachment;
                if (videoAttachment.d != null) {
                    arrayList.add(videoAttachment);
                }
            }
        }
        return arrayList;
    }
}
