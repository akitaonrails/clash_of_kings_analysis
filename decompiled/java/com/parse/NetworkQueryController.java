package com.parse;

import bolts.Continuation;
import bolts.Task;
import com.parse.ParseQuery;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class NetworkQueryController extends AbstractQueryController {
    private static final String TAG = "NetworkQueryController";
    private final ParseHttpClient restClient;

    public NetworkQueryController(ParseHttpClient parseHttpClient) {
        this.restClient = parseHttpClient;
    }

    @Override // com.parse.ParseQueryController
    public <T extends ParseObject> Task<List<T>> findAsync(ParseQuery.State<T> state, ParseUser parseUser, Task<Void> task) {
        return findAsync(state, parseUser != null ? parseUser.getSessionToken() : null, true, task);
    }

    @Override // com.parse.ParseQueryController
    public <T extends ParseObject> Task<Integer> countAsync(ParseQuery.State<T> state, ParseUser parseUser, Task<Void> task) {
        return countAsync(state, parseUser != null ? parseUser.getSessionToken() : null, true, task);
    }

    <T extends ParseObject> Task<List<T>> findAsync(final ParseQuery.State<T> state, String str, boolean z, Task<Void> task) {
        final long jNanoTime = System.nanoTime();
        final ParseRESTQueryCommand parseRESTQueryCommandFindCommand = ParseRESTQueryCommand.findCommand(state, str);
        if (z) {
            parseRESTQueryCommandFindCommand.enableRetrying();
        }
        final long jNanoTime2 = System.nanoTime();
        return (Task<List<T>>) parseRESTQueryCommandFindCommand.executeAsync(this.restClient, task).onSuccess((Continuation<JSONObject, TContinuationResult>) new Continuation<JSONObject, List<T>>() { // from class: com.parse.NetworkQueryController.1
            @Override // bolts.Continuation
            public List<T> then(Task<JSONObject> task2) throws Exception {
                JSONObject result = task2.getResult();
                ParseQuery.CachePolicy cachePolicy = state.cachePolicy();
                if (cachePolicy != null && cachePolicy != ParseQuery.CachePolicy.IGNORE_CACHE) {
                    ParseKeyValueCache.saveToKeyValueCache(parseRESTQueryCommandFindCommand.getCacheKey(), result.toString());
                }
                long jNanoTime3 = System.nanoTime();
                List<T> listConvertFindResponse = NetworkQueryController.this.convertFindResponse(state, task2.getResult());
                long jNanoTime4 = System.nanoTime();
                if (result.has("trace")) {
                    PLog.d("ParseQuery", String.format("Query pre-processing took %f seconds\n%s\nClient side parsing took %f seconds\n", Float.valueOf((jNanoTime2 - jNanoTime) / 1000000.0f), result.get("trace"), Float.valueOf((jNanoTime4 - jNanoTime3) / 1000000.0f)));
                }
                return listConvertFindResponse;
            }
        }, Task.BACKGROUND_EXECUTOR);
    }

    <T extends ParseObject> Task<Integer> countAsync(final ParseQuery.State<T> state, String str, boolean z, Task<Void> task) {
        final ParseRESTQueryCommand parseRESTQueryCommandCountCommand = ParseRESTQueryCommand.countCommand(state, str);
        if (z) {
            parseRESTQueryCommandCountCommand.enableRetrying();
        }
        return parseRESTQueryCommandCountCommand.executeAsync(this.restClient, task).onSuccessTask((Continuation<JSONObject, Task<TContinuationResult>>) new Continuation<JSONObject, Task<JSONObject>>() { // from class: com.parse.NetworkQueryController.3
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<JSONObject> then(Task<JSONObject> task2) throws Exception {
                ParseQuery.CachePolicy cachePolicy = state.cachePolicy();
                if (cachePolicy != null && cachePolicy != ParseQuery.CachePolicy.IGNORE_CACHE) {
                    ParseKeyValueCache.saveToKeyValueCache(parseRESTQueryCommandCountCommand.getCacheKey(), task2.getResult().toString());
                }
                return task2;
            }
        }, Task.BACKGROUND_EXECUTOR).onSuccess(new Continuation<JSONObject, Integer>() { // from class: com.parse.NetworkQueryController.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Integer then(Task<JSONObject> task2) throws Exception {
                return Integer.valueOf(task2.getResult().optInt("count"));
            }
        });
    }

    <T extends ParseObject> List<T> convertFindResponse(ParseQuery.State<T> state, JSONObject jSONObject) throws JSONException {
        ArrayList arrayList = new ArrayList();
        JSONArray jSONArray = jSONObject.getJSONArray("results");
        if (jSONArray == null) {
            PLog.d(TAG, "null results in find response");
        } else {
            String strOptString = jSONObject.optString("className", null);
            if (strOptString == null) {
                strOptString = state.className();
            }
            for (int i = 0; i < jSONArray.length(); i++) {
                ParseObject parseObjectFromJSON = ParseObject.fromJSON(jSONArray.getJSONObject(i), strOptString, state.selectedKeys() == null);
                arrayList.add(parseObjectFromJSON);
                ParseQuery.RelationConstraint relationConstraint = (ParseQuery.RelationConstraint) state.constraints().get("$relatedTo");
                if (relationConstraint != null) {
                    relationConstraint.getRelation().addKnownObject(parseObjectFromJSON);
                }
            }
        }
        return arrayList;
    }
}
