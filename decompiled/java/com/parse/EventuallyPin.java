package com.parse;

import bolts.Continuation;
import bolts.Task;
import com.parse.http.ParseHttpRequest;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Date;
import java.util.Iterator;
import java.util.List;
import java.util.UUID;
import net.sf.json.xml.JSONTypes;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
@ParseClassName("_EventuallyPin")
class EventuallyPin extends ParseObject {
    public static final String PIN_NAME = "_eventuallyPin";
    public static final int TYPE_COMMAND = 3;
    public static final int TYPE_DELETE = 2;
    public static final int TYPE_SAVE = 1;

    @Override // com.parse.ParseObject
    boolean needsDefaultACL() {
        return false;
    }

    public EventuallyPin() {
        super("_EventuallyPin");
    }

    public String getUUID() {
        return getString("uuid");
    }

    public int getType() {
        return getInt("type");
    }

    public ParseObject getObject() {
        return getParseObject(JSONTypes.OBJECT);
    }

    public String getOperationSetUUID() {
        return getString("operationSetUUID");
    }

    public String getSessionToken() {
        return getString("sessionToken");
    }

    public ParseRESTCommand getCommand() throws JSONException {
        JSONObject jSONObject = getJSONObject("command");
        if (ParseRESTCommand.isValidCommandJSONObject(jSONObject)) {
            return ParseRESTCommand.fromJSONObject(jSONObject);
        }
        if (ParseRESTCommand.isValidOldFormatCommandJSONObject(jSONObject)) {
            return null;
        }
        throw new JSONException("Failed to load command from JSON.");
    }

    public static Task<EventuallyPin> pinEventuallyCommand(ParseObject parseObject, ParseRESTCommand parseRESTCommand) {
        JSONObject jSONObject;
        int i = 3;
        if (parseRESTCommand.httpPath.startsWith("classes")) {
            jSONObject = null;
            if (parseRESTCommand.method == ParseHttpRequest.Method.POST || parseRESTCommand.method == ParseHttpRequest.Method.PUT) {
                i = 1;
            } else if (parseRESTCommand.method == ParseHttpRequest.Method.DELETE) {
                i = 2;
            }
        } else {
            jSONObject = parseRESTCommand.toJSONObject();
        }
        return pinEventuallyCommand(i, parseObject, parseRESTCommand.getOperationSetUUID(), parseRESTCommand.getSessionToken(), jSONObject);
    }

    private static Task<EventuallyPin> pinEventuallyCommand(int i, ParseObject parseObject, String str, String str2, JSONObject jSONObject) {
        EventuallyPin eventuallyPin = new EventuallyPin();
        eventuallyPin.put("uuid", UUID.randomUUID().toString());
        eventuallyPin.put(RtspHeaders.Values.TIME, new Date());
        eventuallyPin.put("type", Integer.valueOf(i));
        if (parseObject != null) {
            eventuallyPin.put(JSONTypes.OBJECT, parseObject);
        }
        if (str != null) {
            eventuallyPin.put("operationSetUUID", str);
        }
        if (str2 != null) {
            eventuallyPin.put("sessionToken", str2);
        }
        if (jSONObject != null) {
            eventuallyPin.put("command", jSONObject);
        }
        return eventuallyPin.pinInBackground(PIN_NAME).continueWith(new Continuation<Void, EventuallyPin>() { // from class: com.parse.EventuallyPin.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public EventuallyPin then(Task<Void> task) throws Exception {
                return EventuallyPin.this;
            }
        });
    }

    public static Task<List<EventuallyPin>> findAllPinned() {
        return findAllPinned(null);
    }

    public static Task<List<EventuallyPin>> findAllPinned(Collection<String> collection) {
        ParseQuery parseQueryOrderByAscending = new ParseQuery(EventuallyPin.class).fromPin(PIN_NAME).ignoreACLs().orderByAscending(RtspHeaders.Values.TIME);
        if (collection != null) {
            parseQueryOrderByAscending.whereNotContainedIn("uuid", collection);
        }
        return parseQueryOrderByAscending.findInBackground().continueWithTask(new Continuation<List<EventuallyPin>, Task<List<EventuallyPin>>>() { // from class: com.parse.EventuallyPin.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<List<EventuallyPin>> then(Task<List<EventuallyPin>> task) throws Exception {
                final List<EventuallyPin> result = task.getResult();
                ArrayList arrayList = new ArrayList();
                Iterator<EventuallyPin> it = result.iterator();
                while (it.hasNext()) {
                    ParseObject object = it.next().getObject();
                    if (object != null) {
                        arrayList.add(object.fetchFromLocalDatastoreAsync().makeVoid());
                    }
                }
                return Task.whenAll(arrayList).continueWithTask(new Continuation<Void, Task<List<EventuallyPin>>>() { // from class: com.parse.EventuallyPin.2.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<List<EventuallyPin>> then(Task<Void> task2) throws Exception {
                        return Task.forResult(result);
                    }
                });
            }
        });
    }
}
