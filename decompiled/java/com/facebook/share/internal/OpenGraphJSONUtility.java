package com.facebook.share.internal;

import com.facebook.share.model.ShareOpenGraphAction;
import com.facebook.share.model.ShareOpenGraphObject;
import com.facebook.share.model.SharePhoto;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.JvmStatic;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: compiled from: OpenGraphJSONUtility.kt */
/* JADX INFO: loaded from: classes3.dex */
@Metadata(d1 = {"\u00002\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\bÆ\u0002\u0018\u00002\u00020\u0001:\u0001\u0011B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u001e\u0010\u0003\u001a\u00020\u00042\n\u0010\u0005\u001a\u0006\u0012\u0002\b\u00030\u00062\b\u0010\u0007\u001a\u0004\u0018\u00010\bH\u0002J\u001e\u0010\t\u001a\u0004\u0018\u00010\n2\b\u0010\u000b\u001a\u0004\u0018\u00010\f2\b\u0010\u0007\u001a\u0004\u0018\u00010\bH\u0007J\u001a\u0010\t\u001a\u00020\n2\u0006\u0010\r\u001a\u00020\u000e2\b\u0010\u0007\u001a\u0004\u0018\u00010\bH\u0002J\u001e\u0010\u000f\u001a\u0004\u0018\u00010\u00012\b\u0010\u0010\u001a\u0004\u0018\u00010\u00012\b\u0010\u0007\u001a\u0004\u0018\u00010\bH\u0007¨\u0006\u0012"}, d2 = {"Lcom/facebook/share/internal/OpenGraphJSONUtility;", "", "()V", "toJSONArray", "Lorg/json/JSONArray;", "list", "", "photoJSONProcessor", "Lcom/facebook/share/internal/OpenGraphJSONUtility$PhotoJSONProcessor;", "toJSONObject", "Lorg/json/JSONObject;", "action", "Lcom/facebook/share/model/ShareOpenGraphAction;", "graphObject", "Lcom/facebook/share/model/ShareOpenGraphObject;", "toJSONValue", "value", "PhotoJSONProcessor", "facebook-common_release"}, k = 1, mv = {1, 5, 1})
public final class OpenGraphJSONUtility {
    public static final OpenGraphJSONUtility INSTANCE = new OpenGraphJSONUtility();

    /* JADX INFO: compiled from: OpenGraphJSONUtility.kt */
    @Metadata(d1 = {"\u0000\u0016\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\bæ\u0080\u0001\u0018\u00002\u00020\u0001J\u0012\u0010\u0002\u001a\u0004\u0018\u00010\u00032\u0006\u0010\u0004\u001a\u00020\u0005H&¨\u0006\u0006"}, d2 = {"Lcom/facebook/share/internal/OpenGraphJSONUtility$PhotoJSONProcessor;", "", "toJSONObject", "Lorg/json/JSONObject;", "photo", "Lcom/facebook/share/model/SharePhoto;", "facebook-common_release"}, k = 1, mv = {1, 5, 1})
    public interface PhotoJSONProcessor {
        JSONObject toJSONObject(SharePhoto photo);
    }

    private OpenGraphJSONUtility() {
    }

    @JvmStatic
    public static final JSONObject toJSONObject(ShareOpenGraphAction action, PhotoJSONProcessor photoJSONProcessor) throws JSONException {
        if (action == null) {
            return null;
        }
        JSONObject jSONObject = new JSONObject();
        for (String str : action.keySet()) {
            jSONObject.put(str, toJSONValue(action.get(str), photoJSONProcessor));
        }
        return jSONObject;
    }

    private final JSONObject toJSONObject(ShareOpenGraphObject graphObject, PhotoJSONProcessor photoJSONProcessor) throws JSONException {
        JSONObject jSONObject = new JSONObject();
        for (String str : graphObject.keySet()) {
            jSONObject.put(str, toJSONValue(graphObject.get(str), photoJSONProcessor));
        }
        return jSONObject;
    }

    private final JSONArray toJSONArray(List<?> list, PhotoJSONProcessor photoJSONProcessor) throws JSONException {
        JSONArray jSONArray = new JSONArray();
        Iterator<?> it = list.iterator();
        while (it.hasNext()) {
            jSONArray.put(toJSONValue(it.next(), photoJSONProcessor));
        }
        return jSONArray;
    }

    @JvmStatic
    public static final Object toJSONValue(Object value, PhotoJSONProcessor photoJSONProcessor) throws JSONException {
        if (value == null) {
            return JSONObject.NULL;
        }
        if ((value instanceof String) || (value instanceof Boolean) || (value instanceof Double) || (value instanceof Float) || (value instanceof Integer) || (value instanceof Long)) {
            return value;
        }
        if (value instanceof SharePhoto) {
            if (photoJSONProcessor != null) {
                return photoJSONProcessor.toJSONObject((SharePhoto) value);
            }
            return null;
        }
        if (value instanceof ShareOpenGraphObject) {
            return INSTANCE.toJSONObject((ShareOpenGraphObject) value, photoJSONProcessor);
        }
        if (value instanceof List) {
            return INSTANCE.toJSONArray((List) value, photoJSONProcessor);
        }
        return null;
    }
}
