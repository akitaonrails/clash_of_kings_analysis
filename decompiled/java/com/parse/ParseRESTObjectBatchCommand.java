package com.parse;

import bolts.Continuation;
import bolts.Task;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.parse.http.ParseHttpRequest;
import com.parse.http.ParseHttpResponse;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.apache.http.cookie.ClientCookie;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseRESTObjectBatchCommand extends ParseRESTCommand {
    public static final int COMMAND_OBJECT_BATCH_MAX_SIZE = 50;
    private static final String KEY_RESULTS = "results";

    public static List<Task<JSONObject>> executeBatch(ParseHttpClient parseHttpClient, List<ParseRESTObjectCommand> list, String str) {
        final int size = list.size();
        ArrayList arrayList = new ArrayList(size);
        if (size == 1) {
            arrayList.add(list.get(0).executeAsync(parseHttpClient));
            return arrayList;
        }
        if (size > 50) {
            List listPartition = Lists.partition(list, 50);
            int size2 = listPartition.size();
            for (int i = 0; i < size2; i++) {
                arrayList.addAll(executeBatch(parseHttpClient, (List) listPartition.get(i), str));
            }
            return arrayList;
        }
        final ArrayList arrayList2 = new ArrayList(size);
        for (int i2 = 0; i2 < size; i2++) {
            Task.TaskCompletionSource taskCompletionSourceCreate = Task.create();
            arrayList2.add(taskCompletionSourceCreate);
            arrayList.add(taskCompletionSourceCreate.getTask());
        }
        ArrayList arrayList3 = new ArrayList(size);
        try {
            for (ParseRESTObjectCommand parseRESTObjectCommand : list) {
                JSONObject jSONObject = new JSONObject();
                jSONObject.put(FirebaseAnalytics.Param.METHOD, parseRESTObjectCommand.method.toString());
                jSONObject.put(ClientCookie.PATH_ATTR, String.format("/1/%s", parseRESTObjectCommand.httpPath));
                JSONObject jSONObject2 = parseRESTObjectCommand.jsonParameters;
                if (jSONObject2 != null) {
                    jSONObject.put(SDKConstants.PARAM_A2U_BODY, jSONObject2);
                }
                arrayList3.add(jSONObject);
            }
            HashMap map = new HashMap();
            map.put("requests", arrayList3);
            new ParseRESTObjectBatchCommand("batch", ParseHttpRequest.Method.POST, map, str).executeAsync(parseHttpClient).continueWith(new Continuation<JSONObject, Void>() { // from class: com.parse.ParseRESTObjectBatchCommand.1
                @Override // bolts.Continuation
                public Void then(Task<JSONObject> task) throws Exception {
                    if (task.isFaulted() || task.isCancelled()) {
                        for (int i3 = 0; i3 < size; i3++) {
                            Task.TaskCompletionSource taskCompletionSource = (Task.TaskCompletionSource) arrayList2.get(i3);
                            if (task.isFaulted()) {
                                taskCompletionSource.setError(task.getError());
                            } else {
                                taskCompletionSource.setCancelled();
                            }
                        }
                    }
                    JSONArray jSONArray = task.getResult().getJSONArray(ParseRESTObjectBatchCommand.KEY_RESULTS);
                    int length = jSONArray.length();
                    if (length != size) {
                        for (int i4 = 0; i4 < size; i4++) {
                            ((Task.TaskCompletionSource) arrayList2.get(i4)).setError(new IllegalStateException("Batch command result count expected: " + size + " but was: " + length));
                        }
                    }
                    for (int i5 = 0; i5 < size; i5++) {
                        JSONObject jSONObject3 = jSONArray.getJSONObject(i5);
                        Task.TaskCompletionSource taskCompletionSource2 = (Task.TaskCompletionSource) arrayList2.get(i5);
                        if (jSONObject3.has("success")) {
                            taskCompletionSource2.setResult(jSONObject3.getJSONObject("success"));
                        } else if (jSONObject3.has("error")) {
                            JSONObject jSONObject4 = jSONObject3.getJSONObject("error");
                            taskCompletionSource2.setError(new ParseException(jSONObject4.getInt(AuthorizationResponseParser.CODE), jSONObject4.getString("error")));
                        }
                    }
                    return null;
                }
            });
            return arrayList;
        } catch (JSONException e) {
            throw new RuntimeException(e);
        }
    }

    private ParseRESTObjectBatchCommand(String str, ParseHttpRequest.Method method, Map<String, ?> map, String str2) {
        super(str, method, map, str2);
    }

    @Override // com.parse.ParseRESTCommand, com.parse.ParseRequest
    protected Task<JSONObject> onResponseAsync(ParseHttpResponse parseHttpResponse, ProgressCallback progressCallback) {
        InputStream content = null;
        try {
            content = parseHttpResponse.getContent();
            try {
                JSONArray jSONArray = new JSONArray(new String(ParseIOUtils.toByteArray(content)));
                JSONObject jSONObject = new JSONObject();
                jSONObject.put(KEY_RESULTS, jSONArray);
                return Task.forResult(jSONObject);
            } catch (JSONException e) {
                return Task.forError(newTemporaryException("bad json response", e));
            }
        } catch (IOException e2) {
            return Task.forError(e2);
        } finally {
            ParseIOUtils.closeQuietly(content);
        }
    }
}
