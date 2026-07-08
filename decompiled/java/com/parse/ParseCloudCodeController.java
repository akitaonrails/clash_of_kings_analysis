package com.parse;

import bolts.Continuation;
import bolts.Task;
import java.util.Map;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseCloudCodeController {
    final ParseHttpClient restClient;

    public ParseCloudCodeController(ParseHttpClient parseHttpClient) {
        this.restClient = parseHttpClient;
    }

    public <T> Task<T> callFunctionInBackground(String str, Map<String, ?> map, String str2) {
        return (Task<T>) ParseRESTCloudCommand.callFunctionCommand(str, map, str2).executeAsync(this.restClient).onSuccess(new Continuation<JSONObject, T>() { // from class: com.parse.ParseCloudCodeController.1
            @Override // bolts.Continuation
            public T then(Task<JSONObject> task) throws Exception {
                return (T) ParseCloudCodeController.this.convertCloudResponse(task.getResult());
            }
        });
    }

    Object convertCloudResponse(Object obj) {
        if (obj instanceof JSONObject) {
            obj = ((JSONObject) obj).opt("result");
        }
        Object objDecode = ParseDecoder.get().decode(obj);
        return objDecode != null ? objDecode : obj;
    }
}
