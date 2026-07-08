package com.parse;

import bolts.Continuation;
import bolts.Task;
import com.parse.ParseObject;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class NetworkObjectController implements ParseObjectController {
    private ParseHttpClient client;
    private ParseObjectCoder coder = ParseObjectCoder.get();

    public NetworkObjectController(ParseHttpClient parseHttpClient) {
        this.client = parseHttpClient;
    }

    @Override // com.parse.ParseObjectController
    public Task<ParseObject.State> fetchAsync(final ParseObject.State state, String str, final ParseDecoder parseDecoder) {
        ParseRESTObjectCommand objectCommand = ParseRESTObjectCommand.getObjectCommand(state.objectId(), state.className(), str);
        objectCommand.enableRetrying();
        return objectCommand.executeAsync(this.client).onSuccess(new Continuation<JSONObject, ParseObject.State>() { // from class: com.parse.NetworkObjectController.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public ParseObject.State then(Task<JSONObject> task) throws Exception {
                JSONObject result = task.getResult();
                return NetworkObjectController.this.coder.decode(state.newBuilder().clear(), result, parseDecoder).isComplete(true).build();
            }
        });
    }

    @Override // com.parse.ParseObjectController
    public Task<ParseObject.State> saveAsync(final ParseObject.State state, ParseOperationSet parseOperationSet, String str, final ParseDecoder parseDecoder) {
        ParseRESTObjectCommand parseRESTObjectCommandSaveObjectCommand = ParseRESTObjectCommand.saveObjectCommand(state, this.coder.encode(state, parseOperationSet, PointerEncoder.get()), str);
        parseRESTObjectCommandSaveObjectCommand.enableRetrying();
        return parseRESTObjectCommandSaveObjectCommand.executeAsync(this.client).onSuccess(new Continuation<JSONObject, ParseObject.State>() { // from class: com.parse.NetworkObjectController.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public ParseObject.State then(Task<JSONObject> task) throws Exception {
                JSONObject result = task.getResult();
                return NetworkObjectController.this.coder.decode(state.newBuilder().clear(), result, parseDecoder).isComplete(false).build();
            }
        });
    }

    @Override // com.parse.ParseObjectController
    public List<Task<ParseObject.State>> saveAllAsync(List<ParseObject.State> list, List<ParseOperationSet> list2, String str, List<ParseDecoder> list3) {
        int size = list.size();
        ArrayList arrayList = new ArrayList(size);
        PointerEncoder pointerEncoder = PointerEncoder.get();
        for (int i = 0; i < size; i++) {
            ParseObject.State state = list.get(i);
            arrayList.add(ParseRESTObjectCommand.saveObjectCommand(state, this.coder.encode(state, list2.get(i), pointerEncoder), str));
        }
        List<Task<JSONObject>> listExecuteBatch = ParseRESTObjectBatchCommand.executeBatch(this.client, arrayList, str);
        ArrayList arrayList2 = new ArrayList(size);
        for (int i2 = 0; i2 < size; i2++) {
            final ParseObject.State state2 = list.get(i2);
            final ParseDecoder parseDecoder = list3.get(i2);
            arrayList2.add(listExecuteBatch.get(i2).onSuccess(new Continuation<JSONObject, ParseObject.State>() { // from class: com.parse.NetworkObjectController.3
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public ParseObject.State then(Task<JSONObject> task) throws Exception {
                    JSONObject result = task.getResult();
                    return NetworkObjectController.this.coder.decode(state2.newBuilder().clear(), result, parseDecoder).isComplete(false).build();
                }
            }));
        }
        return arrayList2;
    }

    @Override // com.parse.ParseObjectController
    public Task<Void> deleteAsync(ParseObject.State state, String str) {
        ParseRESTObjectCommand parseRESTObjectCommandDeleteObjectCommand = ParseRESTObjectCommand.deleteObjectCommand(state, str);
        parseRESTObjectCommandDeleteObjectCommand.enableRetrying();
        return parseRESTObjectCommandDeleteObjectCommand.executeAsync(this.client).makeVoid();
    }

    @Override // com.parse.ParseObjectController
    public List<Task<Void>> deleteAllAsync(List<ParseObject.State> list, String str) {
        int size = list.size();
        ArrayList arrayList = new ArrayList(size);
        for (int i = 0; i < size; i++) {
            ParseRESTObjectCommand parseRESTObjectCommandDeleteObjectCommand = ParseRESTObjectCommand.deleteObjectCommand(list.get(i), str);
            parseRESTObjectCommandDeleteObjectCommand.enableRetrying();
            arrayList.add(parseRESTObjectCommandDeleteObjectCommand);
        }
        List<Task<JSONObject>> listExecuteBatch = ParseRESTObjectBatchCommand.executeBatch(this.client, arrayList, str);
        ArrayList arrayList2 = new ArrayList(size);
        for (int i2 = 0; i2 < size; i2++) {
            arrayList2.add(listExecuteBatch.get(i2).makeVoid());
        }
        return arrayList2;
    }
}
