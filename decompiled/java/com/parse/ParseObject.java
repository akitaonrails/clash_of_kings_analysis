package com.parse;

import bolts.Capture;
import bolts.Continuation;
import bolts.Task;
import com.parse.ParseUser;
import java.lang.reflect.Member;
import java.lang.reflect.Modifier;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.List;
import java.util.ListIterator;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.Callable;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class ParseObject {
    private static final String AUTO_CLASS_NAME = "_Automatic";
    public static final String DEFAULT_PIN = "_default";
    private static final String KEY_ACL = "ACL";
    private static final String KEY_CLASS_NAME = "className";
    private static final String KEY_COMPLETE = "__complete";
    private static final String KEY_CREATED_AT = "createdAt";
    static final String KEY_IS_DELETING_EVENTUALLY = "__isDeletingEventually";
    private static final String KEY_IS_DELETING_EVENTUALLY_OLD = "isDeletingEventually";
    private static final String KEY_OBJECT_ID = "objectId";
    private static final String KEY_OPERATIONS = "__operations";
    private static final String KEY_UPDATED_AT = "updatedAt";
    private static final String NEW_OFFLINE_OBJECT_ID_PLACEHOLDER = "*** Offline Object ***";
    static final String VERSION_NAME = "1.11.0";
    static String server = "https://api.parse.com";
    private final Map<String, Object> estimatedData;
    boolean isDeleted;
    int isDeletingEventually;
    private String localId;
    final Object mutex;
    final LinkedList<ParseOperationSet> operationSetQueue;
    private final ParseMulticastDelegate<ParseObject> saveEvent;
    private State state;
    final TaskQueue taskQueue;
    private static final Map<Class<? extends ParseObject>, String> classNames = new ConcurrentHashMap();
    private static final Map<String, Class<? extends ParseObject>> objectTypes = new ConcurrentHashMap();
    private static final ThreadLocal<String> isCreatingPointerForObjectId = new ThreadLocal<String>() { // from class: com.parse.ParseObject.1
        /* JADX INFO: Access modifiers changed from: protected */
        @Override // java.lang.ThreadLocal
        public String initialValue() {
            return null;
        }
    };

    boolean isKeyMutable(String str) {
        return true;
    }

    boolean needsDefaultACL() {
        return true;
    }

    void updateBeforeSave() {
    }

    void validateDelete() {
    }

    void validateSave() {
    }

    void validateSaveEventually() throws ParseException {
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static ParseObjectController getObjectController() {
        return ParseCorePlugins.getInstance().getObjectController();
    }

    private static LocalIdManager getLocalIdManager() {
        return ParseCorePlugins.getInstance().getLocalIdManager();
    }

    static class State {
        private final String className;
        private final long createdAt;
        private final boolean isComplete;
        private final String objectId;
        private final Map<String, Object> serverData;
        private final long updatedAt;

        public static Init<?> newBuilder(String str) {
            if ("_User".equals(str)) {
                return new ParseUser.State.Builder();
            }
            return new Builder(str);
        }

        static abstract class Init<T extends Init> {
            private final String className;
            private long createdAt;
            private boolean isComplete;
            private String objectId;
            Map<String, Object> serverData;
            private long updatedAt;

            abstract <S extends State> S build();

            abstract T self();

            public Init(String str) {
                this.createdAt = -1L;
                this.updatedAt = -1L;
                this.serverData = new HashMap();
                this.className = str;
            }

            Init(State state) {
                this.createdAt = -1L;
                this.updatedAt = -1L;
                this.serverData = new HashMap();
                this.className = state.className();
                this.objectId = state.objectId();
                this.createdAt = state.createdAt();
                this.updatedAt = state.updatedAt();
                for (String str : state.keySet()) {
                    this.serverData.put(str, state.get(str));
                }
                this.isComplete = state.isComplete();
            }

            public T objectId(String str) {
                this.objectId = str;
                return (T) self();
            }

            public T createdAt(Date date) {
                this.createdAt = date.getTime();
                return (T) self();
            }

            public T createdAt(long j) {
                this.createdAt = j;
                return (T) self();
            }

            public T updatedAt(Date date) {
                this.updatedAt = date.getTime();
                return (T) self();
            }

            public T updatedAt(long j) {
                this.updatedAt = j;
                return (T) self();
            }

            public T isComplete(boolean z) {
                this.isComplete = z;
                return (T) self();
            }

            public T put(String str, Object obj) {
                this.serverData.put(str, obj);
                return (T) self();
            }

            public T remove(String str) {
                this.serverData.remove(str);
                return (T) self();
            }

            public T clear() {
                this.objectId = null;
                this.createdAt = -1L;
                this.updatedAt = -1L;
                this.isComplete = false;
                this.serverData.clear();
                return (T) self();
            }

            public T apply(State state) {
                if (state.objectId() != null) {
                    objectId(state.objectId());
                }
                if (state.createdAt() > 0) {
                    createdAt(state.createdAt());
                }
                if (state.updatedAt() > 0) {
                    updatedAt(state.updatedAt());
                }
                isComplete(this.isComplete || state.isComplete());
                for (String str : state.keySet()) {
                    put(str, state.get(str));
                }
                return (T) self();
            }

            public T apply(ParseOperationSet parseOperationSet) {
                for (String str : parseOperationSet.keySet()) {
                    Object objApply = ((ParseFieldOperation) parseOperationSet.get(str)).apply(this.serverData.get(str), str);
                    if (objApply != null) {
                        put(str, objApply);
                    } else {
                        remove(str);
                    }
                }
                return (T) self();
            }
        }

        static class Builder extends Init<Builder> {
            /* JADX INFO: Access modifiers changed from: package-private */
            @Override // com.parse.ParseObject.State.Init
            public Builder self() {
                return this;
            }

            public Builder(String str) {
                super(str);
            }

            public Builder(State state) {
                super(state);
            }

            @Override // com.parse.ParseObject.State.Init
            public State build() {
                return new State(this);
            }
        }

        State(Init<?> init) {
            this.className = ((Init) init).className;
            this.objectId = ((Init) init).objectId;
            long j = ((Init) init).createdAt;
            this.createdAt = j;
            this.updatedAt = ((Init) init).updatedAt > 0 ? ((Init) init).updatedAt : j;
            this.serverData = Collections.unmodifiableMap(new HashMap(init.serverData));
            this.isComplete = ((Init) init).isComplete;
        }

        public <T extends Init<?>> T newBuilder() {
            return new Builder(this);
        }

        public String className() {
            return this.className;
        }

        public String objectId() {
            return this.objectId;
        }

        public long createdAt() {
            return this.createdAt;
        }

        public long updatedAt() {
            return this.updatedAt;
        }

        public boolean isComplete() {
            return this.isComplete;
        }

        public Object get(String str) {
            return this.serverData.get(str);
        }

        public Set<String> keySet() {
            return this.serverData.keySet();
        }

        public String toString() {
            return String.format(Locale.US, "%s@%s[className=%s, objectId=%s, createdAt=%d, updatedAt=%d, isComplete=%s, serverData=%s]", getClass().getName(), Integer.toHexString(hashCode()), this.className, this.objectId, Long.valueOf(this.createdAt), Long.valueOf(this.updatedAt), Boolean.valueOf(this.isComplete), this.serverData);
        }
    }

    protected ParseObject() {
        this(AUTO_CLASS_NAME);
    }

    public ParseObject(String str) {
        this.mutex = new Object();
        this.taskQueue = new TaskQueue();
        this.saveEvent = new ParseMulticastDelegate<>();
        String str2 = isCreatingPointerForObjectId.get();
        if (str == null) {
            throw new IllegalArgumentException("You must specify a Parse class name when creating a new ParseObject.");
        }
        str = AUTO_CLASS_NAME.equals(str) ? getClassName(getClass()) : str;
        if (getClass().equals(ParseObject.class)) {
            Map<String, Class<? extends ParseObject>> map = objectTypes;
            if (map.containsKey(str) && !map.get(str).isInstance(this)) {
                throw new IllegalArgumentException("You must create this type of ParseObject using ParseObject.create() or the proper subclass.");
            }
        }
        if (!getClass().equals(ParseObject.class) && !getClass().equals(objectTypes.get(str))) {
            throw new IllegalArgumentException("You must register this ParseObject subclass before instantiating it.");
        }
        LinkedList<ParseOperationSet> linkedList = new LinkedList<>();
        this.operationSetQueue = linkedList;
        linkedList.add(new ParseOperationSet());
        this.estimatedData = new HashMap();
        State.Init<?> initNewStateBuilder = newStateBuilder(str);
        if (str2 == null) {
            setDefaultValues();
            initNewStateBuilder.isComplete(true);
        } else {
            if (!str2.equals(NEW_OFFLINE_OBJECT_ID_PLACEHOLDER)) {
                initNewStateBuilder.objectId(str2);
            }
            initNewStateBuilder.isComplete(false);
        }
        this.state = initNewStateBuilder.build();
        OfflineStore localDatastore = Parse.getLocalDatastore();
        if (localDatastore != null) {
            localDatastore.registerNewObject(this);
        }
    }

    public static ParseObject create(String str) {
        Map<String, Class<? extends ParseObject>> map = objectTypes;
        if (map.containsKey(str)) {
            try {
                return map.get(str).newInstance();
            } catch (Exception e) {
                if (e instanceof RuntimeException) {
                    throw ((RuntimeException) e);
                }
                throw new RuntimeException("Failed to create instance of subclass.", e);
            }
        }
        return new ParseObject(str);
    }

    public static <T extends ParseObject> T create(Class<T> cls) {
        return (T) create(getClassName(cls));
    }

    public static ParseObject createWithoutData(String str, String str2) {
        OfflineStore localDatastore = Parse.getLocalDatastore();
        try {
            try {
                if (str2 == null) {
                    isCreatingPointerForObjectId.set(NEW_OFFLINE_OBJECT_ID_PLACEHOLDER);
                } else {
                    isCreatingPointerForObjectId.set(str2);
                }
                ParseObject object = (localDatastore == null || str2 == null) ? null : localDatastore.getObject(str, str2);
                if (object == null) {
                    object = create(str);
                    if (object.hasChanges()) {
                        throw new IllegalStateException("A ParseObject subclass default constructor must not make changes to the object that cause it to be dirty.");
                    }
                }
                return object;
            } catch (RuntimeException e) {
                throw e;
            } catch (Exception e2) {
                throw new RuntimeException("Failed to create instance of subclass.", e2);
            }
        } finally {
            isCreatingPointerForObjectId.set(null);
        }
    }

    public static <T extends ParseObject> T createWithoutData(Class<T> cls, String str) {
        return (T) createWithoutData(getClassName(cls), str);
    }

    private static boolean isAccessible(Member member) {
        return Modifier.isPublic(member.getModifiers()) || !(!member.getDeclaringClass().getPackage().getName().equals("com.parse") || Modifier.isPrivate(member.getModifiers()) || Modifier.isProtected(member.getModifiers()));
    }

    public static void registerSubclass(Class<? extends ParseObject> cls) {
        String className = getClassName(cls);
        if (className == null) {
            throw new IllegalArgumentException("No ParseClassName annotation provided on " + cls);
        }
        if (cls.getDeclaredConstructors().length > 0) {
            try {
                if (!isAccessible(cls.getDeclaredConstructor(null))) {
                    throw new IllegalArgumentException("Default constructor for " + cls + " is not accessible.");
                }
            } catch (NoSuchMethodException unused) {
                throw new IllegalArgumentException("No default constructor provided for " + cls);
            }
        }
        Map<String, Class<? extends ParseObject>> map = objectTypes;
        Class<? extends ParseObject> cls2 = map.get(className);
        if (cls2 == null || !cls.isAssignableFrom(cls2)) {
            map.put(className, cls);
            if (cls2 == null || cls.equals(cls2)) {
                return;
            }
            if (className.equals(getClassName(ParseUser.class))) {
                ParseUser.getCurrentUserController().clearFromMemory();
            } else if (className.equals(getClassName(ParseInstallation.class))) {
                ParseInstallation.getCurrentInstallationController().clearFromMemory();
            }
        }
    }

    static void unregisterSubclass(Class<? extends ParseObject> cls) {
        unregisterSubclass(getClassName(cls));
    }

    static void unregisterSubclass(String str) {
        objectTypes.remove(str);
    }

    static <T> Task<T> enqueueForAll(List<? extends ParseObject> list, Continuation<Void, Task<T>> continuation) {
        final Task.TaskCompletionSource taskCompletionSourceCreate = Task.create();
        ArrayList arrayList = new ArrayList(list.size());
        Iterator<? extends ParseObject> it = list.iterator();
        while (it.hasNext()) {
            arrayList.add(it.next().taskQueue.getLock());
        }
        LockSet lockSet = new LockSet(arrayList);
        lockSet.lock();
        try {
            try {
                final Task<T> taskThen = continuation.then(taskCompletionSourceCreate.getTask());
                final ArrayList arrayList2 = new ArrayList();
                Iterator<? extends ParseObject> it2 = list.iterator();
                while (it2.hasNext()) {
                    it2.next().taskQueue.enqueue(new Continuation<Void, Task<T>>() { // from class: com.parse.ParseObject.2
                        /* JADX WARN: Can't rename method to resolve collision */
                        @Override // bolts.Continuation
                        public Task<T> then(Task<Void> task) throws Exception {
                            arrayList2.add(task);
                            return taskThen;
                        }
                    });
                }
                Task.whenAll(arrayList2).continueWith(new Continuation<Void, Void>() { // from class: com.parse.ParseObject.3
                    @Override // bolts.Continuation
                    public Void then(Task<Void> task) throws Exception {
                        taskCompletionSourceCreate.setResult(null);
                        return null;
                    }
                });
                return taskThen;
            } catch (RuntimeException e) {
                throw e;
            } catch (Exception e2) {
                throw new RuntimeException(e2);
            }
        } finally {
            lockSet.unlock();
        }
    }

    static <T extends ParseObject> T from(State state) {
        T t = (T) createWithoutData(state.className(), state.objectId());
        synchronized (t.mutex) {
            if (!state.isComplete()) {
                state = t.getState().newBuilder().apply(state).build();
            }
            t.setState(state);
        }
        return t;
    }

    static <T extends ParseObject> T fromJSON(JSONObject jSONObject, String str, boolean z) {
        return (T) fromJSON(jSONObject, str, z, ParseDecoder.get());
    }

    static <T extends ParseObject> T fromJSON(JSONObject jSONObject, String str, boolean z, ParseDecoder parseDecoder) {
        String strOptString = jSONObject.optString(KEY_CLASS_NAME, str);
        if (strOptString == null) {
            return null;
        }
        T t = (T) createWithoutData(strOptString, jSONObject.optString(KEY_OBJECT_ID, null));
        t.setState(t.mergeFromServer(t.getState(), jSONObject, parseDecoder, z));
        return t;
    }

    static <T extends ParseObject> T fromJSONPayload(JSONObject jSONObject, ParseDecoder parseDecoder) {
        String strOptString = jSONObject.optString(KEY_CLASS_NAME);
        if (strOptString == null || ParseTextUtils.isEmpty(strOptString)) {
            return null;
        }
        T t = (T) createWithoutData(strOptString, jSONObject.optString(KEY_OBJECT_ID, null));
        t.build(jSONObject, parseDecoder);
        return t;
    }

    State.Init<?> newStateBuilder(String str) {
        return new State.Builder(str);
    }

    State getState() {
        State state;
        synchronized (this.mutex) {
            state = this.state;
        }
        return state;
    }

    void setState(State state) {
        synchronized (this.mutex) {
            setState(state, true);
        }
    }

    private void setState(State state, boolean z) {
        synchronized (this.mutex) {
            String strObjectId = this.state.objectId();
            String strObjectId2 = state.objectId();
            this.state = state;
            if (z && !ParseTextUtils.equals(strObjectId, strObjectId2)) {
                notifyObjectIdChanged(strObjectId, strObjectId2);
            }
            rebuildEstimatedData();
        }
    }

    public String getClassName() {
        String strClassName;
        synchronized (this.mutex) {
            strClassName = this.state.className();
        }
        return strClassName;
    }

    public Date getUpdatedAt() {
        long jUpdatedAt = getState().updatedAt();
        if (jUpdatedAt > 0) {
            return new Date(jUpdatedAt);
        }
        return null;
    }

    public Date getCreatedAt() {
        long jCreatedAt = getState().createdAt();
        if (jCreatedAt > 0) {
            return new Date(jCreatedAt);
        }
        return null;
    }

    public Set<String> keySet() {
        Set<String> setUnmodifiableSet;
        synchronized (this.mutex) {
            setUnmodifiableSet = Collections.unmodifiableSet(this.estimatedData.keySet());
        }
        return setUnmodifiableSet;
    }

    void copyChangesFrom(ParseObject parseObject) {
        synchronized (this.mutex) {
            ParseOperationSet first = parseObject.operationSetQueue.getFirst();
            for (String str : first.keySet()) {
                performOperation(str, first.get(str));
            }
        }
    }

    void mergeFromObject(ParseObject parseObject) {
        synchronized (this.mutex) {
            if (this == parseObject) {
                return;
            }
            setState(parseObject.getState().newBuilder().build(), false);
        }
    }

    public void revert(String str) {
        synchronized (this.mutex) {
            if (isDirty(str)) {
                currentOperations().remove(str);
                rebuildEstimatedData();
            }
        }
    }

    public void revert() {
        synchronized (this.mutex) {
            if (isDirty()) {
                currentOperations().clear();
                rebuildEstimatedData();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Map<String, ParseObject> collectFetchedObjects() {
        final HashMap map = new HashMap();
        new ParseTraverser() { // from class: com.parse.ParseObject.4
            @Override // com.parse.ParseTraverser
            protected boolean visit(Object obj) {
                if (!(obj instanceof ParseObject)) {
                    return true;
                }
                ParseObject parseObject = (ParseObject) obj;
                State state = parseObject.getState();
                if (state.objectId() == null || !state.isComplete()) {
                    return true;
                }
                map.put(state.objectId(), parseObject);
                return true;
            }
        }.traverse(this.estimatedData);
        return map;
    }

    void build(JSONObject jSONObject, ParseDecoder parseDecoder) {
        try {
            State.Builder builderIsComplete = new State.Builder(this.state).isComplete(true);
            builderIsComplete.clear();
            Iterator<String> itKeys = jSONObject.keys();
            while (itKeys.hasNext()) {
                String next = itKeys.next();
                if (!next.equals(KEY_CLASS_NAME)) {
                    if (next.equals(KEY_OBJECT_ID)) {
                        builderIsComplete.objectId(jSONObject.getString(next));
                    } else if (next.equals(KEY_CREATED_AT)) {
                        builderIsComplete.createdAt(ParseDateFormat.getInstance().parse(jSONObject.getString(next)));
                    } else if (next.equals(KEY_UPDATED_AT)) {
                        builderIsComplete.updatedAt(ParseDateFormat.getInstance().parse(jSONObject.getString(next)));
                    } else {
                        Object objDecode = parseDecoder.decode(jSONObject.get(next));
                        if (objDecode instanceof ParseFieldOperation) {
                            performOperation(next, (ParseFieldOperation) objDecode);
                        } else {
                            put(next, objDecode);
                        }
                    }
                }
            }
            setState(builderIsComplete.build());
        } catch (JSONException e) {
            throw new RuntimeException(e);
        }
    }

    State mergeFromServer(State state, JSONObject jSONObject, ParseDecoder parseDecoder, boolean z) {
        try {
            State.Init initNewBuilder = state.newBuilder();
            if (z) {
                initNewBuilder.clear();
            }
            initNewBuilder.isComplete(state.isComplete() || z);
            Iterator<String> itKeys = jSONObject.keys();
            while (itKeys.hasNext()) {
                String next = itKeys.next();
                if (!next.equals("__type") && !next.equals(KEY_CLASS_NAME)) {
                    if (next.equals(KEY_OBJECT_ID)) {
                        initNewBuilder.objectId(jSONObject.getString(next));
                    } else if (next.equals(KEY_CREATED_AT)) {
                        initNewBuilder.createdAt(ParseDateFormat.getInstance().parse(jSONObject.getString(next)));
                    } else if (next.equals(KEY_UPDATED_AT)) {
                        initNewBuilder.updatedAt(ParseDateFormat.getInstance().parse(jSONObject.getString(next)));
                    } else if (next.equals(KEY_ACL)) {
                        initNewBuilder.put(KEY_ACL, ParseACL.createACLFromJSONObject(jSONObject.getJSONObject(next), parseDecoder));
                    } else {
                        initNewBuilder.put(next, parseDecoder.decode(jSONObject.get(next)));
                    }
                }
            }
            return initNewBuilder.build();
        } catch (JSONException e) {
            throw new RuntimeException(e);
        }
    }

    JSONObject toRest(ParseEncoder parseEncoder) {
        State state;
        ArrayList arrayList;
        synchronized (this.mutex) {
            state = getState();
            int size = this.operationSetQueue.size();
            arrayList = new ArrayList(size);
            for (int i = 0; i < size; i++) {
                arrayList.add(new ParseOperationSet(this.operationSetQueue.get(i)));
            }
        }
        return toRest(state, arrayList, parseEncoder);
    }

    JSONObject toRest(State state, List<ParseOperationSet> list, ParseEncoder parseEncoder) {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put(KEY_CLASS_NAME, state.className());
            if (state.objectId() != null) {
                jSONObject.put(KEY_OBJECT_ID, state.objectId());
            }
            if (state.createdAt() > 0) {
                jSONObject.put(KEY_CREATED_AT, ParseDateFormat.getInstance().format(new Date(state.createdAt())));
            }
            if (state.updatedAt() > 0) {
                jSONObject.put(KEY_UPDATED_AT, ParseDateFormat.getInstance().format(new Date(state.updatedAt())));
            }
            for (String str : state.keySet()) {
                jSONObject.put(str, parseEncoder.encode(state.get(str)));
            }
            jSONObject.put(KEY_COMPLETE, state.isComplete());
            jSONObject.put(KEY_IS_DELETING_EVENTUALLY, this.isDeletingEventually);
            JSONArray jSONArray = new JSONArray();
            Iterator<ParseOperationSet> it = list.iterator();
            while (it.hasNext()) {
                jSONArray.put(it.next().toRest(parseEncoder));
            }
            jSONObject.put(KEY_OPERATIONS, jSONArray);
            return jSONObject;
        } catch (JSONException unused) {
            throw new RuntimeException("could not serialize object to JSON");
        }
    }

    void mergeREST(State state, JSONObject jSONObject, ParseDecoder parseDecoder) {
        ArrayList arrayList = new ArrayList();
        synchronized (this.mutex) {
            try {
                boolean z = jSONObject.getBoolean(KEY_COMPLETE);
                this.isDeletingEventually = ParseJSONUtils.getInt(jSONObject, Arrays.asList(KEY_IS_DELETING_EVENTUALLY, KEY_IS_DELETING_EVENTUALLY_OLD));
                JSONArray jSONArray = jSONObject.getJSONArray(KEY_OPERATIONS);
                ParseOperationSet parseOperationSetCurrentOperations = currentOperations();
                this.operationSetQueue.clear();
                ParseOperationSet parseOperationSet = null;
                for (int i = 0; i < jSONArray.length(); i++) {
                    ParseOperationSet parseOperationSetFromRest = ParseOperationSet.fromRest(jSONArray.getJSONObject(i), parseDecoder);
                    if (parseOperationSetFromRest.isSaveEventually()) {
                        if (parseOperationSet != null) {
                            this.operationSetQueue.add(parseOperationSet);
                            parseOperationSet = null;
                        }
                        arrayList.add(parseOperationSetFromRest);
                        this.operationSetQueue.add(parseOperationSetFromRest);
                    } else {
                        if (parseOperationSet != null) {
                            parseOperationSetFromRest.mergeFrom(parseOperationSet);
                        }
                        parseOperationSet = parseOperationSetFromRest;
                    }
                }
                if (parseOperationSet != null) {
                    this.operationSetQueue.add(parseOperationSet);
                }
                currentOperations().mergeFrom(parseOperationSetCurrentOperations);
                if (state.updatedAt() >= 0) {
                    if (jSONObject.has(KEY_UPDATED_AT)) {
                        if (new Date(state.updatedAt()).compareTo(ParseDateFormat.getInstance().parse(jSONObject.getString(KEY_UPDATED_AT))) < 0) {
                        }
                    }
                }
                setState(mergeFromServer(state, ParseJSONUtils.create(jSONObject, Arrays.asList(KEY_COMPLETE, KEY_IS_DELETING_EVENTUALLY, KEY_IS_DELETING_EVENTUALLY_OLD, KEY_OPERATIONS)), parseDecoder, z));
            } catch (JSONException e) {
                throw new RuntimeException(e);
            }
        }
        Iterator it = arrayList.iterator();
        while (it.hasNext()) {
            enqueueSaveEventuallyOperationAsync((ParseOperationSet) it.next());
        }
    }

    private boolean hasDirtyChildren() {
        boolean z;
        synchronized (this.mutex) {
            ArrayList arrayList = new ArrayList();
            collectDirtyChildren(this.estimatedData, arrayList, null);
            z = arrayList.size() > 0;
        }
        return z;
    }

    public boolean isDirty() {
        return isDirty(true);
    }

    boolean isDirty(boolean z) {
        boolean z2;
        synchronized (this.mutex) {
            z2 = this.isDeleted || getObjectId() == null || hasChanges() || (z && hasDirtyChildren());
        }
        return z2;
    }

    boolean hasChanges() {
        boolean z;
        synchronized (this.mutex) {
            z = currentOperations().size() > 0;
        }
        return z;
    }

    boolean hasOutstandingOperations() {
        boolean z;
        synchronized (this.mutex) {
            z = true;
            if (this.operationSetQueue.size() <= 1) {
                z = false;
            }
        }
        return z;
    }

    public boolean isDirty(String str) {
        boolean zContainsKey;
        synchronized (this.mutex) {
            zContainsKey = currentOperations().containsKey(str);
        }
        return zContainsKey;
    }

    public String getObjectId() {
        String strObjectId;
        synchronized (this.mutex) {
            strObjectId = this.state.objectId();
        }
        return strObjectId;
    }

    public void setObjectId(String str) {
        synchronized (this.mutex) {
            String strObjectId = this.state.objectId();
            if (ParseTextUtils.equals(strObjectId, str)) {
                return;
            }
            this.state = this.state.newBuilder().objectId(str).build();
            notifyObjectIdChanged(strObjectId, str);
        }
    }

    String getOrCreateLocalId() {
        String str;
        synchronized (this.mutex) {
            if (this.localId == null) {
                if (this.state.objectId() != null) {
                    throw new IllegalStateException("Attempted to get a localId for an object with an objectId.");
                }
                this.localId = getLocalIdManager().createLocalId();
            }
            str = this.localId;
        }
        return str;
    }

    private void notifyObjectIdChanged(String str, String str2) {
        synchronized (this.mutex) {
            OfflineStore localDatastore = Parse.getLocalDatastore();
            if (localDatastore != null) {
                localDatastore.updateObjectId(this, str, str2);
            }
            if (this.localId != null) {
                getLocalIdManager().setObjectId(this.localId, str2);
                this.localId = null;
            }
        }
    }

    private ParseRESTObjectCommand currentSaveEventuallyCommand(ParseOperationSet parseOperationSet, ParseEncoder parseEncoder, String str) throws ParseException {
        State state = getState();
        ParseRESTObjectCommand parseRESTObjectCommandSaveObjectCommand = ParseRESTObjectCommand.saveObjectCommand(state, toJSONObjectForSaving(state, parseOperationSet, parseEncoder), str);
        parseRESTObjectCommandSaveObjectCommand.enableRetrying();
        return parseRESTObjectCommandSaveObjectCommand;
    }

    <T extends State> JSONObject toJSONObjectForSaving(T t, ParseOperationSet parseOperationSet, ParseEncoder parseEncoder) {
        JSONObject jSONObject = new JSONObject();
        try {
            for (String str : parseOperationSet.keySet()) {
                jSONObject.put(str, parseEncoder.encode((ParseFieldOperation) parseOperationSet.get(str)));
            }
            if (t.objectId() != null) {
                jSONObject.put(KEY_OBJECT_ID, t.objectId());
            }
            return jSONObject;
        } catch (JSONException unused) {
            throw new RuntimeException("could not serialize object to JSON");
        }
    }

    Task<Void> handleSaveResultAsync(JSONObject jSONObject, ParseOperationSet parseOperationSet) {
        State stateBuild;
        if (jSONObject != null) {
            synchronized (this.mutex) {
                stateBuild = ParseObjectCoder.get().decode(getState().newBuilder().clear(), jSONObject, new KnownParseObjectDecoder(collectFetchedObjects())).isComplete(false).build();
            }
        } else {
            stateBuild = null;
        }
        return handleSaveResultAsync(stateBuild, parseOperationSet);
    }

    Task<Void> handleSaveResultAsync(final State state, final ParseOperationSet parseOperationSet) {
        Task<Void> taskForResult = Task.forResult(null);
        boolean z = state != null;
        synchronized (this.mutex) {
            LinkedList<ParseOperationSet> linkedList = this.operationSetQueue;
            ListIterator<ParseOperationSet> listIterator = linkedList.listIterator(linkedList.indexOf(parseOperationSet));
            listIterator.next();
            listIterator.remove();
            if (!z) {
                listIterator.next().mergeFrom(parseOperationSet);
                return taskForResult;
            }
            final OfflineStore localDatastore = Parse.getLocalDatastore();
            if (localDatastore != null) {
                taskForResult = taskForResult.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.5
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<Void> then(Task<Void> task) throws Exception {
                        return localDatastore.fetchLocallyAsync(ParseObject.this).makeVoid();
                    }
                });
            }
            Task taskContinueWith = taskForResult.continueWith(new Continuation<Void, Void>() { // from class: com.parse.ParseObject.6
                @Override // bolts.Continuation
                public Void then(Task<Void> task) throws Exception {
                    State stateBuild;
                    synchronized (ParseObject.this.mutex) {
                        if (state.isComplete()) {
                            stateBuild = state;
                        } else {
                            stateBuild = ParseObject.this.getState().newBuilder().apply(parseOperationSet).apply(state).build();
                        }
                        ParseObject.this.setState(stateBuild);
                    }
                    return null;
                }
            });
            if (localDatastore != null) {
                taskContinueWith = taskContinueWith.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.7
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<Void> then(Task<Void> task) throws Exception {
                        return localDatastore.updateDataForObjectAsync(ParseObject.this);
                    }
                });
            }
            return taskContinueWith.onSuccess(new Continuation<Void, Void>() { // from class: com.parse.ParseObject.8
                @Override // bolts.Continuation
                public Void then(Task<Void> task) throws Exception {
                    ParseObject.this.saveEvent.invoke(ParseObject.this, null);
                    return null;
                }
            });
        }
    }

    ParseOperationSet startSave() {
        ParseOperationSet parseOperationSetCurrentOperations;
        synchronized (this.mutex) {
            parseOperationSetCurrentOperations = currentOperations();
            this.operationSetQueue.addLast(new ParseOperationSet());
        }
        return parseOperationSetCurrentOperations;
    }

    public final void save() throws ParseException {
        ParseTaskUtils.wait(saveInBackground());
    }

    public final Task<Void> saveInBackground() {
        return ParseUser.getCurrentUserAsync().onSuccessTask(new Continuation<ParseUser, Task<String>>() { // from class: com.parse.ParseObject.10
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<String> then(Task<ParseUser> task) throws Exception {
                ParseUser result = task.getResult();
                if (result == null) {
                    return Task.forResult(null);
                }
                if (!result.isLazy()) {
                    return Task.forResult(result.getSessionToken());
                }
                if (ParseObject.this.isDataAvailable(ParseObject.KEY_ACL)) {
                    final ParseACL acl = ParseObject.this.getACL(false);
                    if (acl == null) {
                        return Task.forResult(null);
                    }
                    final ParseUser unresolvedUser = acl.getUnresolvedUser();
                    if (unresolvedUser == null || !unresolvedUser.isCurrentUser()) {
                        return Task.forResult(null);
                    }
                    return unresolvedUser.saveAsync(null).onSuccess(new Continuation<Void, String>() { // from class: com.parse.ParseObject.10.1
                        @Override // bolts.Continuation
                        public String then(Task<Void> task2) throws Exception {
                            if (acl.hasUnresolvedUser()) {
                                throw new IllegalStateException("ACL has an unresolved ParseUser. Save or sign up before attempting to serialize the ACL.");
                            }
                            return unresolvedUser.getSessionToken();
                        }
                    });
                }
                return Task.forResult(null);
            }
        }).onSuccessTask(new Continuation<String, Task<Void>>() { // from class: com.parse.ParseObject.9
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<String> task) throws Exception {
                return ParseObject.this.saveAsync(task.getResult());
            }
        });
    }

    Task<Void> saveAsync(final String str) {
        return this.taskQueue.enqueue(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.11
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseObject.this.saveAsync(str, task);
            }
        });
    }

    Task<Void> saveAsync(final String str, Task<Void> task) {
        final ParseOperationSet parseOperationSetStartSave;
        Task<Void> taskDeepSaveAsync;
        if (!isDirty()) {
            return Task.forResult(null);
        }
        synchronized (this.mutex) {
            updateBeforeSave();
            validateSave();
            parseOperationSetStartSave = startSave();
        }
        synchronized (this.mutex) {
            taskDeepSaveAsync = deepSaveAsync(this.estimatedData, str);
        }
        return taskDeepSaveAsync.onSuccessTask(TaskQueue.waitFor(task)).onSuccessTask(new Continuation<Void, Task<State>>() { // from class: com.parse.ParseObject.13
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<State> then(Task<Void> task2) throws Exception {
                return ParseObject.getObjectController().saveAsync(ParseObject.this.getState(), parseOperationSetStartSave, str, new KnownParseObjectDecoder(ParseObject.this.collectFetchedObjects()));
            }
        }).continueWithTask(new Continuation<State, Task<Void>>() { // from class: com.parse.ParseObject.12
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(final Task<State> task2) throws Exception {
                return ParseObject.this.handleSaveResultAsync(task2.getResult(), parseOperationSetStartSave).continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.12.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<Void> then(Task<Void> task3) throws Exception {
                        return (task3.isFaulted() || task3.isCancelled()) ? task3 : task2.makeVoid();
                    }
                });
            }
        });
    }

    Task<JSONObject> saveAsync(ParseHttpClient parseHttpClient, ParseOperationSet parseOperationSet, String str) throws ParseException {
        return currentSaveEventuallyCommand(parseOperationSet, PointerEncoder.get(), str).executeAsync(parseHttpClient);
    }

    public final void saveInBackground(SaveCallback saveCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(saveInBackground(), saveCallback);
    }

    public final void saveEventually(SaveCallback saveCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(saveEventually(), saveCallback);
    }

    public final Task<Void> saveEventually() {
        final ParseOperationSet parseOperationSetStartSave;
        ParseRESTObjectCommand parseRESTObjectCommandCurrentSaveEventuallyCommand;
        if (!isDirty()) {
            Parse.getEventuallyQueue().fakeObjectUpdate();
            return Task.forResult(null);
        }
        synchronized (this.mutex) {
            updateBeforeSave();
            try {
                validateSaveEventually();
                ArrayList arrayList = new ArrayList();
                collectDirtyChildren(this.estimatedData, arrayList, null);
                String orCreateLocalId = getObjectId() == null ? getOrCreateLocalId() : null;
                parseOperationSetStartSave = startSave();
                parseOperationSetStartSave.setIsSaveEventually(true);
                try {
                    parseRESTObjectCommandCurrentSaveEventuallyCommand = currentSaveEventuallyCommand(parseOperationSetStartSave, PointerOrLocalIdEncoder.get(), ParseUser.getCurrentSessionToken());
                    parseRESTObjectCommandCurrentSaveEventuallyCommand.setLocalId(orCreateLocalId);
                    parseRESTObjectCommandCurrentSaveEventuallyCommand.setOperationSetUUID(parseOperationSetStartSave.getUUID());
                    parseRESTObjectCommandCurrentSaveEventuallyCommand.retainLocalIds();
                    Iterator it = arrayList.iterator();
                    while (it.hasNext()) {
                        ((ParseObject) it.next()).saveEventually();
                    }
                } catch (ParseException e) {
                    throw new IllegalStateException("Unable to saveEventually.", e);
                }
            } catch (ParseException e2) {
                return Task.forError(e2);
            }
        }
        Task<JSONObject> taskEnqueueEventuallyAsync = Parse.getEventuallyQueue().enqueueEventuallyAsync(parseRESTObjectCommandCurrentSaveEventuallyCommand, this);
        enqueueSaveEventuallyOperationAsync(parseOperationSetStartSave);
        parseRESTObjectCommandCurrentSaveEventuallyCommand.releaseLocalIds();
        if (Parse.isLocalDatastoreEnabled()) {
            return taskEnqueueEventuallyAsync.makeVoid();
        }
        return taskEnqueueEventuallyAsync.onSuccessTask(new Continuation<JSONObject, Task<Void>>() { // from class: com.parse.ParseObject.14
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<JSONObject> task) throws Exception {
                return ParseObject.this.handleSaveEventuallyResultAsync(task.getResult(), parseOperationSetStartSave);
            }
        });
    }

    private Task<Void> enqueueSaveEventuallyOperationAsync(final ParseOperationSet parseOperationSet) {
        if (!parseOperationSet.isSaveEventually()) {
            throw new IllegalStateException("This should only be used to enqueue saveEventually operation sets");
        }
        return this.taskQueue.enqueue(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.15
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return task.continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.15.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<Void> then(Task<Void> task2) throws Exception {
                        return Parse.getEventuallyQueue().waitForOperationSetAndEventuallyPin(parseOperationSet, null).makeVoid();
                    }
                });
            }
        });
    }

    Task<Void> handleSaveEventuallyResultAsync(JSONObject jSONObject, ParseOperationSet parseOperationSet) {
        final boolean z = jSONObject != null;
        return handleSaveResultAsync(jSONObject, parseOperationSet).onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.16
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                if (z) {
                    Parse.getEventuallyQueue().notifyTestHelper(5);
                }
                return task;
            }
        });
    }

    public final void deleteEventually(DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(deleteEventually(), deleteCallback);
    }

    public final Task<Void> deleteEventually() {
        Task<JSONObject> taskEnqueueEventuallyAsync;
        synchronized (this.mutex) {
            validateDelete();
            this.isDeletingEventually++;
            String orCreateLocalId = getObjectId() == null ? getOrCreateLocalId() : null;
            ParseRESTObjectCommand parseRESTObjectCommandDeleteObjectCommand = ParseRESTObjectCommand.deleteObjectCommand(getState(), ParseUser.getCurrentSessionToken());
            parseRESTObjectCommandDeleteObjectCommand.enableRetrying();
            parseRESTObjectCommandDeleteObjectCommand.setLocalId(orCreateLocalId);
            taskEnqueueEventuallyAsync = Parse.getEventuallyQueue().enqueueEventuallyAsync(parseRESTObjectCommandDeleteObjectCommand, this);
        }
        if (Parse.isLocalDatastoreEnabled()) {
            return taskEnqueueEventuallyAsync.makeVoid();
        }
        return taskEnqueueEventuallyAsync.onSuccessTask(new Continuation<JSONObject, Task<Void>>() { // from class: com.parse.ParseObject.17
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<JSONObject> task) throws Exception {
                return ParseObject.this.handleDeleteEventuallyResultAsync();
            }
        });
    }

    Task<Void> handleDeleteEventuallyResultAsync() {
        synchronized (this.mutex) {
            this.isDeletingEventually--;
        }
        return handleDeleteResultAsync().onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.18
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                Parse.getEventuallyQueue().notifyTestHelper(6);
                return task;
            }
        });
    }

    Task<Void> handleFetchResultAsync(final State state) {
        Task taskForResult = Task.forResult(null);
        final OfflineStore localDatastore = Parse.getLocalDatastore();
        if (localDatastore != null) {
            taskForResult = taskForResult.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.20
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(Task<Void> task) throws Exception {
                    return localDatastore.fetchLocallyAsync(ParseObject.this).makeVoid();
                }
            }).continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.19
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(Task<Void> task) throws Exception {
                    if ((task.getError() instanceof ParseException) && ((ParseException) task.getError()).getCode() == 120) {
                        return null;
                    }
                    return task;
                }
            });
        }
        Task<Void> taskOnSuccessTask = taskForResult.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.21
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                State stateBuild;
                synchronized (ParseObject.this.mutex) {
                    if (state.isComplete()) {
                        stateBuild = state;
                    } else {
                        stateBuild = ParseObject.this.getState().newBuilder().apply(state).build();
                    }
                    ParseObject.this.setState(stateBuild);
                }
                return null;
            }
        });
        return localDatastore != null ? taskOnSuccessTask.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.23
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return localDatastore.updateDataForObjectAsync(ParseObject.this);
            }
        }).continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.22
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                if ((task.getError() instanceof ParseException) && ((ParseException) task.getError()).getCode() == 120) {
                    return null;
                }
                return task;
            }
        }) : taskOnSuccessTask;
    }

    @Deprecated
    public final void refresh() throws ParseException {
        fetch();
    }

    @Deprecated
    public final void refreshInBackground(RefreshCallback refreshCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(fetchInBackground(), refreshCallback);
    }

    public <T extends ParseObject> T fetch() throws ParseException {
        return (T) ParseTaskUtils.wait(fetchInBackground());
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    public <T extends ParseObject> Task<T> fetchAsync(final String str, Task<Void> task) {
        return task.onSuccessTask(new Continuation<Void, Task<State>>() { // from class: com.parse.ParseObject.26
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<State> then(Task<Void> task2) throws Exception {
                State state;
                Map mapCollectFetchedObjects;
                synchronized (ParseObject.this.mutex) {
                    state = ParseObject.this.getState();
                    mapCollectFetchedObjects = ParseObject.this.collectFetchedObjects();
                }
                return ParseObject.getObjectController().fetchAsync(state, str, new KnownParseObjectDecoder(mapCollectFetchedObjects));
            }
        }).onSuccessTask(new Continuation<State, Task<Void>>() { // from class: com.parse.ParseObject.25
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<State> task2) throws Exception {
                return ParseObject.this.handleFetchResultAsync(task2.getResult());
            }
        }).onSuccess(new Continuation<Void, T>() { // from class: com.parse.ParseObject.24
            /* JADX WARN: Incorrect return type in method signature: (Lbolts/Task<Ljava/lang/Void;>;)TT; */
            @Override // bolts.Continuation
            public ParseObject then(Task<Void> task2) throws Exception {
                return ParseObject.this;
            }
        });
    }

    public final <T extends ParseObject> Task<T> fetchInBackground() {
        return (Task<T>) ParseUser.getCurrentSessionTokenAsync().onSuccessTask(new Continuation<String, Task<T>>() { // from class: com.parse.ParseObject.27
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<T> then(Task<String> task) throws Exception {
                final String result = task.getResult();
                return ParseObject.this.taskQueue.enqueue(new Continuation<Void, Task<T>>() { // from class: com.parse.ParseObject.27.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<T> then(Task<Void> task2) throws Exception {
                        return ParseObject.this.fetchAsync(result, task2);
                    }
                });
            }
        });
    }

    public final <T extends ParseObject> void fetchInBackground(GetCallback<T> getCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(fetchInBackground(), getCallback);
    }

    public final <T extends ParseObject> Task<T> fetchIfNeededInBackground() {
        if (isDataAvailable()) {
            return Task.forResult(this);
        }
        return (Task<T>) ParseUser.getCurrentSessionTokenAsync().onSuccessTask(new Continuation<String, Task<T>>() { // from class: com.parse.ParseObject.28
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<T> then(Task<String> task) throws Exception {
                final String result = task.getResult();
                return ParseObject.this.taskQueue.enqueue(new Continuation<Void, Task<T>>() { // from class: com.parse.ParseObject.28.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<T> then(Task<Void> task2) throws Exception {
                        if (ParseObject.this.isDataAvailable()) {
                            return Task.forResult(ParseObject.this);
                        }
                        return ParseObject.this.fetchAsync(result, task2);
                    }
                });
            }
        });
    }

    public <T extends ParseObject> T fetchIfNeeded() throws ParseException {
        return (T) ParseTaskUtils.wait(fetchIfNeededInBackground());
    }

    public final <T extends ParseObject> void fetchIfNeededInBackground(GetCallback<T> getCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(fetchIfNeededInBackground(), getCallback);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Task<Void> deleteAsync(final String str, Task<Void> task) {
        validateDelete();
        return task.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.30
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task2) throws Exception {
                if (ParseObject.this.state.objectId() == null) {
                    return task2.cast();
                }
                return ParseObject.this.deleteAsync(str);
            }
        }).onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.29
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task2) throws Exception {
                return ParseObject.this.handleDeleteResultAsync();
            }
        });
    }

    Task<Void> deleteAsync(String str) throws ParseException {
        return getObjectController().deleteAsync(getState(), str);
    }

    Task<Void> handleDeleteResultAsync() {
        Task<Void> taskForResult = Task.forResult(null);
        synchronized (this.mutex) {
            this.isDeleted = true;
        }
        final OfflineStore localDatastore = Parse.getLocalDatastore();
        return localDatastore != null ? taskForResult.continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.31
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                synchronized (ParseObject.this.mutex) {
                    if (ParseObject.this.isDeleted) {
                        localDatastore.unregisterObject(ParseObject.this);
                        return localDatastore.deleteDataForObjectAsync(ParseObject.this);
                    }
                    return localDatastore.updateDataForObjectAsync(ParseObject.this);
                }
            }
        }) : taskForResult;
    }

    public final Task<Void> deleteInBackground() {
        return ParseUser.getCurrentSessionTokenAsync().onSuccessTask(new Continuation<String, Task<Void>>() { // from class: com.parse.ParseObject.32
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<String> task) throws Exception {
                final String result = task.getResult();
                return ParseObject.this.taskQueue.enqueue(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.32.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<Void> then(Task<Void> task2) throws Exception {
                        return ParseObject.this.deleteAsync(result, task2);
                    }
                });
            }
        });
    }

    public final void delete() throws ParseException {
        ParseTaskUtils.wait(deleteInBackground());
    }

    public final void deleteInBackground(DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(deleteInBackground(), deleteCallback);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static <T extends ParseObject> Task<Void> deleteAllAsync(List<T> list, final String str) {
        if (list.size() == 0) {
            return Task.forResult(null);
        }
        int size = list.size();
        final ArrayList arrayList = new ArrayList(size);
        HashSet hashSet = new HashSet();
        for (int i = 0; i < size; i++) {
            T t = list.get(i);
            if (!hashSet.contains(t.getObjectId())) {
                hashSet.add(t.getObjectId());
                arrayList.add(t);
            }
        }
        return enqueueForAll(arrayList, new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.33
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseObject.deleteAllAsync(arrayList, str, task);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static <T extends ParseObject> Task<Void> deleteAllAsync(final List<T> list, final String str, Task<Void> task) {
        return task.continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.34
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task2) throws Exception {
                int size = list.size();
                ArrayList arrayList = new ArrayList(size);
                for (int i = 0; i < size; i++) {
                    ParseObject parseObject = (ParseObject) list.get(i);
                    parseObject.validateDelete();
                    arrayList.add(parseObject.getState());
                }
                List<Task<Void>> listDeleteAllAsync = ParseObject.getObjectController().deleteAllAsync(arrayList, str);
                ArrayList arrayList2 = new ArrayList(size);
                for (int i2 = 0; i2 < size; i2++) {
                    Task<Void> task3 = listDeleteAllAsync.get(i2);
                    final ParseObject parseObject2 = (ParseObject) list.get(i2);
                    arrayList2.add(task3.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.34.1
                        /* JADX WARN: Can't rename method to resolve collision */
                        @Override // bolts.Continuation
                        public Task<Void> then(final Task<Void> task4) throws Exception {
                            return parseObject2.handleDeleteResultAsync().continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.34.1.1
                                /* JADX WARN: Can't rename method to resolve collision */
                                @Override // bolts.Continuation
                                public Task<Void> then(Task<Void> task5) throws Exception {
                                    return task4;
                                }
                            });
                        }
                    }));
                }
                return Task.whenAll(arrayList2);
            }
        });
    }

    public static <T extends ParseObject> void deleteAll(List<T> list) throws ParseException {
        ParseTaskUtils.wait(deleteAllInBackground(list));
    }

    public static <T extends ParseObject> void deleteAllInBackground(List<T> list, DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(deleteAllInBackground(list), deleteCallback);
    }

    public static <T extends ParseObject> Task<Void> deleteAllInBackground(final List<T> list) {
        return ParseUser.getCurrentSessionTokenAsync().onSuccessTask(new Continuation<String, Task<Void>>() { // from class: com.parse.ParseObject.35
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<String> task) throws Exception {
                return ParseObject.deleteAllAsync(list, task.getResult());
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void collectDirtyChildren(Object obj, final Collection<ParseObject> collection, final Collection<ParseFile> collection2, final Set<ParseObject> set, final Set<ParseObject> set2) {
        new ParseTraverser() { // from class: com.parse.ParseObject.36
            @Override // com.parse.ParseTraverser
            protected boolean visit(Object obj2) {
                HashSet hashSet;
                if (obj2 instanceof ParseFile) {
                    if (collection2 == null) {
                        return true;
                    }
                    ParseFile parseFile = (ParseFile) obj2;
                    if (parseFile.getUrl() == null) {
                        collection2.add(parseFile);
                    }
                    return true;
                }
                if (!(obj2 instanceof ParseObject) || collection == null) {
                    return true;
                }
                ParseObject parseObject = (ParseObject) obj2;
                Set set3 = set;
                Set set4 = set2;
                if (parseObject.getObjectId() != null) {
                    hashSet = new HashSet();
                } else {
                    if (set4.contains(parseObject)) {
                        throw new RuntimeException("Found a circular dependency while saving.");
                    }
                    HashSet hashSet2 = new HashSet(set4);
                    hashSet2.add(parseObject);
                    hashSet = hashSet2;
                }
                if (set3.contains(parseObject)) {
                    return true;
                }
                HashSet hashSet3 = new HashSet(set3);
                hashSet3.add(parseObject);
                ParseObject.collectDirtyChildren(parseObject.estimatedData, collection, collection2, hashSet3, hashSet);
                if (parseObject.isDirty(false)) {
                    collection.add(parseObject);
                }
                return true;
            }
        }.setYieldRoot(true).traverse(obj);
    }

    private static void collectDirtyChildren(Object obj, Collection<ParseObject> collection, Collection<ParseFile> collection2) {
        collectDirtyChildren(obj, collection, collection2, new HashSet(), new HashSet());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean canBeSerialized() {
        boolean zBooleanValue;
        synchronized (this.mutex) {
            final Capture capture = new Capture(true);
            new ParseTraverser() { // from class: com.parse.ParseObject.37
                @Override // com.parse.ParseTraverser
                protected boolean visit(Object obj) {
                    if ((obj instanceof ParseFile) && ((ParseFile) obj).isDirty()) {
                        capture.set(false);
                    }
                    if ((obj instanceof ParseObject) && ((ParseObject) obj).getObjectId() == null) {
                        capture.set(false);
                    }
                    return ((Boolean) capture.get()).booleanValue();
                }
            }.setYieldRoot(false).setTraverseParseObjects(true).traverse(this);
            zBooleanValue = ((Boolean) capture.get()).booleanValue();
        }
        return zBooleanValue;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static Task<Void> deepSaveAsync(Object obj, final String str) {
        HashSet<ParseObject> hashSet = new HashSet();
        HashSet hashSet2 = new HashSet();
        collectDirtyChildren(obj, hashSet, hashSet2);
        HashSet hashSet3 = new HashSet();
        for (ParseObject parseObject : hashSet) {
            if (parseObject instanceof ParseUser) {
                ParseUser parseUser = (ParseUser) parseObject;
                if (parseUser.isLazy()) {
                    hashSet3.add(parseUser);
                }
            }
        }
        hashSet.removeAll(hashSet3);
        final AtomicBoolean atomicBoolean = new AtomicBoolean(false);
        ArrayList arrayList = new ArrayList();
        Iterator it = hashSet2.iterator();
        while (it.hasNext()) {
            arrayList.add(((ParseFile) it.next()).saveAsync(str, null, null));
        }
        Task taskContinueWith = Task.whenAll(arrayList).continueWith(new Continuation<Void, Void>() { // from class: com.parse.ParseObject.38
            @Override // bolts.Continuation
            public Void then(Task<Void> task) throws Exception {
                atomicBoolean.set(true);
                return null;
            }
        });
        final AtomicBoolean atomicBoolean2 = new AtomicBoolean(false);
        ArrayList arrayList2 = new ArrayList();
        Iterator it2 = hashSet3.iterator();
        while (it2.hasNext()) {
            arrayList2.add(((ParseUser) it2.next()).saveAsync(str));
        }
        Task taskContinueWith2 = Task.whenAll(arrayList2).continueWith(new Continuation<Void, Void>() { // from class: com.parse.ParseObject.39
            @Override // bolts.Continuation
            public Void then(Task<Void> task) throws Exception {
                atomicBoolean2.set(true);
                return null;
            }
        });
        final Capture capture = new Capture(hashSet);
        return Task.whenAll(Arrays.asList(taskContinueWith, taskContinueWith2, Task.forResult(null).continueWhile(new Callable<Boolean>() { // from class: com.parse.ParseObject.40
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // java.util.concurrent.Callable
            public Boolean call() throws Exception {
                return Boolean.valueOf(((Set) capture.get()).size() > 0);
            }
        }, new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.41
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                final ArrayList arrayList3 = new ArrayList();
                HashSet hashSet4 = new HashSet();
                for (ParseObject parseObject2 : (Set) capture.get()) {
                    if (parseObject2.canBeSerialized()) {
                        arrayList3.add(parseObject2);
                    } else {
                        hashSet4.add(parseObject2);
                    }
                }
                capture.set(hashSet4);
                if (arrayList3.size() == 0 && atomicBoolean.get() && atomicBoolean2.get()) {
                    throw new RuntimeException("Unable to save a ParseObject with a relation to a cycle.");
                }
                if (arrayList3.size() == 0) {
                    return Task.forResult(null);
                }
                return ParseObject.enqueueForAll(arrayList3, new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.41.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<Void> then(Task<Void> task2) throws Exception {
                        return ParseObject.saveAllAsync(arrayList3, str, task2);
                    }
                });
            }
        })));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static <T extends ParseObject> Task<Void> saveAllAsync(final List<T> list, final String str, Task<Void> task) {
        return task.continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.42
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task2) throws Exception {
                int size = list.size();
                ArrayList arrayList = new ArrayList(size);
                ArrayList arrayList2 = new ArrayList(size);
                ArrayList arrayList3 = new ArrayList(size);
                for (int i = 0; i < size; i++) {
                    ParseObject parseObject = (ParseObject) list.get(i);
                    parseObject.updateBeforeSave();
                    parseObject.validateSave();
                    arrayList.add(parseObject.getState());
                    arrayList2.add(parseObject.startSave());
                    arrayList3.add(new KnownParseObjectDecoder(parseObject.collectFetchedObjects()));
                }
                List<Task<State>> listSaveAllAsync = ParseObject.getObjectController().saveAllAsync(arrayList, arrayList2, str, arrayList3);
                ArrayList arrayList4 = new ArrayList(size);
                for (int i2 = 0; i2 < size; i2++) {
                    Task<State> task3 = listSaveAllAsync.get(i2);
                    final ParseObject parseObject2 = (ParseObject) list.get(i2);
                    final ParseOperationSet parseOperationSet = (ParseOperationSet) arrayList2.get(i2);
                    arrayList4.add(task3.continueWithTask(new Continuation<State, Task<Void>>() { // from class: com.parse.ParseObject.42.1
                        /* JADX WARN: Can't rename method to resolve collision */
                        @Override // bolts.Continuation
                        public Task<Void> then(final Task<State> task4) throws Exception {
                            return parseObject2.handleSaveResultAsync(task4.getResult(), parseOperationSet).continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.42.1.1
                                /* JADX WARN: Can't rename method to resolve collision */
                                @Override // bolts.Continuation
                                public Task<Void> then(Task<Void> task5) throws Exception {
                                    return (task5.isFaulted() || task5.isCancelled()) ? task5 : task4.makeVoid();
                                }
                            });
                        }
                    }));
                }
                return Task.whenAll(arrayList4);
            }
        });
    }

    public static <T extends ParseObject> void saveAll(List<T> list) throws ParseException {
        ParseTaskUtils.wait(saveAllInBackground(list));
    }

    public static <T extends ParseObject> void saveAllInBackground(List<T> list, SaveCallback saveCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(saveAllInBackground(list), saveCallback);
    }

    public static <T extends ParseObject> Task<Void> saveAllInBackground(final List<T> list) {
        return ParseUser.getCurrentUserAsync().onSuccessTask(new Continuation<ParseUser, Task<String>>() { // from class: com.parse.ParseObject.44
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<String> then(Task<ParseUser> task) throws Exception {
                final ParseACL acl;
                final ParseUser unresolvedUser;
                ParseUser result = task.getResult();
                if (result == null) {
                    return Task.forResult(null);
                }
                if (!result.isLazy()) {
                    return Task.forResult(result.getSessionToken());
                }
                for (ParseObject parseObject : list) {
                    if (parseObject.isDataAvailable(ParseObject.KEY_ACL) && (acl = parseObject.getACL(false)) != null && (unresolvedUser = acl.getUnresolvedUser()) != null && unresolvedUser.isCurrentUser()) {
                        return unresolvedUser.saveAsync(null).onSuccess(new Continuation<Void, String>() { // from class: com.parse.ParseObject.44.1
                            @Override // bolts.Continuation
                            public String then(Task<Void> task2) throws Exception {
                                if (acl.hasUnresolvedUser()) {
                                    throw new IllegalStateException("ACL has an unresolved ParseUser. Save or sign up before attempting to serialize the ACL.");
                                }
                                return unresolvedUser.getSessionToken();
                            }
                        });
                    }
                }
                return Task.forResult(null);
            }
        }).onSuccessTask(new Continuation<String, Task<Void>>() { // from class: com.parse.ParseObject.43
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<String> task) throws Exception {
                return ParseObject.deepSaveAsync(list, task.getResult());
            }
        });
    }

    public static <T extends ParseObject> Task<List<T>> fetchAllIfNeededInBackground(List<T> list) {
        return fetchAllAsync(list, true);
    }

    public static <T extends ParseObject> List<T> fetchAllIfNeeded(List<T> list) throws ParseException {
        return (List) ParseTaskUtils.wait(fetchAllIfNeededInBackground(list));
    }

    public static <T extends ParseObject> void fetchAllIfNeededInBackground(List<T> list, FindCallback<T> findCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(fetchAllIfNeededInBackground(list), findCallback);
    }

    private static <T extends ParseObject> Task<List<T>> fetchAllAsync(final List<T> list, final boolean z) {
        return (Task<List<T>>) ParseUser.getCurrentUserAsync().onSuccessTask(new Continuation<ParseUser, Task<List<T>>>() { // from class: com.parse.ParseObject.45
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<List<T>> then(Task<ParseUser> task) throws Exception {
                final ParseUser result = task.getResult();
                return ParseObject.enqueueForAll(list, new Continuation<Void, Task<List<T>>>() { // from class: com.parse.ParseObject.45.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<List<T>> then(Task<Void> task2) throws Exception {
                        return ParseObject.fetchAllAsync(list, result, z, task2);
                    }
                });
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static <T extends ParseObject> Task<List<T>> fetchAllAsync(final List<T> list, final ParseUser parseUser, final boolean z, Task<Void> task) {
        if (list.size() == 0) {
            return Task.forResult(list);
        }
        ArrayList arrayList = new ArrayList();
        String className = null;
        for (T t : list) {
            if (!z || !t.isDataAvailable()) {
                if (className != null && !t.getClassName().equals(className)) {
                    throw new IllegalArgumentException("All objects should have the same class");
                }
                className = t.getClassName();
                if (t.getObjectId() != null) {
                    arrayList.add(t.getObjectId());
                } else if (!z) {
                    throw new IllegalArgumentException("All objects must exist on the server");
                }
            }
        }
        if (arrayList.size() == 0) {
            return Task.forResult(list);
        }
        final ParseQuery<T> parseQueryWhereContainedIn = ParseQuery.getQuery(className).whereContainedIn(KEY_OBJECT_ID, arrayList);
        return task.continueWithTask(new Continuation<Void, Task<List<T>>>() { // from class: com.parse.ParseObject.47
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<List<T>> then(Task<Void> task2) throws Exception {
                ParseQuery parseQuery = parseQueryWhereContainedIn;
                return parseQuery.findAsync(parseQuery.getBuilder().build(), parseUser, null);
            }
        }).onSuccess(new Continuation<List<T>, List<T>>() { // from class: com.parse.ParseObject.46
            @Override // bolts.Continuation
            public List<T> then(Task<List<T>> task2) throws Exception {
                HashMap map = new HashMap();
                for (T t2 : task2.getResult()) {
                    map.put(t2.getObjectId(), t2);
                }
                for (ParseObject parseObject : list) {
                    if (!z || !parseObject.isDataAvailable()) {
                        ParseObject parseObject2 = (ParseObject) map.get(parseObject.getObjectId());
                        if (parseObject2 == null) {
                            throw new ParseException(101, "Object id " + parseObject.getObjectId() + " does not exist");
                        }
                        if (!Parse.isLocalDatastoreEnabled()) {
                            parseObject.mergeFromObject(parseObject2);
                        }
                    }
                }
                return list;
            }
        });
    }

    public static <T extends ParseObject> Task<List<T>> fetchAllInBackground(List<T> list) {
        return fetchAllAsync(list, false);
    }

    public static <T extends ParseObject> List<T> fetchAll(List<T> list) throws ParseException {
        return (List) ParseTaskUtils.wait(fetchAllInBackground(list));
    }

    public static <T extends ParseObject> void fetchAllInBackground(List<T> list, FindCallback<T> findCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(fetchAllInBackground(list), findCallback);
    }

    private ParseOperationSet currentOperations() {
        ParseOperationSet last;
        synchronized (this.mutex) {
            last = this.operationSetQueue.getLast();
        }
        return last;
    }

    private void applyOperations(ParseOperationSet parseOperationSet, Map<String, Object> map) {
        for (String str : parseOperationSet.keySet()) {
            Object objApply = parseOperationSet.get(str).apply(map.get(str), str);
            if (objApply != null) {
                map.put(str, objApply);
            } else {
                map.remove(str);
            }
        }
    }

    private void rebuildEstimatedData() {
        synchronized (this.mutex) {
            this.estimatedData.clear();
            for (String str : this.state.keySet()) {
                this.estimatedData.put(str, this.state.get(str));
            }
            Iterator<ParseOperationSet> it = this.operationSetQueue.iterator();
            while (it.hasNext()) {
                applyOperations(it.next(), this.estimatedData);
            }
        }
    }

    void performOperation(String str, ParseFieldOperation parseFieldOperation) {
        synchronized (this.mutex) {
            Object objApply = parseFieldOperation.apply(this.estimatedData.get(str), str);
            if (objApply != null) {
                this.estimatedData.put(str, objApply);
            } else {
                this.estimatedData.remove(str);
            }
            currentOperations().put(str, parseFieldOperation.mergeWithPrevious(currentOperations().get(str)));
        }
    }

    public void put(String str, Object obj) {
        checkKeyIsMutable(str);
        performPut(str, obj);
    }

    void performPut(String str, Object obj) {
        if (str == null) {
            throw new IllegalArgumentException("key may not be null.");
        }
        if (obj == null) {
            throw new IllegalArgumentException("value may not be null.");
        }
        if (!ParseEncoder.isValidType(obj)) {
            throw new IllegalArgumentException("invalid type for value: " + obj.getClass().toString());
        }
        performOperation(str, new ParseSetOperation(obj));
    }

    public boolean has(String str) {
        return containsKey(str);
    }

    public void increment(String str) {
        increment(str, 1);
    }

    public void increment(String str, Number number) {
        performOperation(str, new ParseIncrementOperation(number));
    }

    public void add(String str, Object obj) {
        addAll(str, Arrays.asList(obj));
    }

    public void addAll(String str, Collection<?> collection) {
        performOperation(str, new ParseAddOperation(collection));
    }

    public void addUnique(String str, Object obj) {
        addAllUnique(str, Arrays.asList(obj));
    }

    public void addAllUnique(String str, Collection<?> collection) {
        performOperation(str, new ParseAddUniqueOperation(collection));
    }

    public void remove(String str) {
        checkKeyIsMutable(str);
        performRemove(str);
    }

    void performRemove(String str) {
        synchronized (this.mutex) {
            if (get(str) != null) {
                performOperation(str, ParseDeleteOperation.getInstance());
            }
        }
    }

    public void removeAll(String str, Collection<?> collection) {
        checkKeyIsMutable(str);
        performOperation(str, new ParseRemoveOperation(collection));
    }

    private void checkKeyIsMutable(String str) {
        if (isKeyMutable(str)) {
            return;
        }
        throw new IllegalArgumentException("Cannot modify `" + str + "` property of an " + getClassName() + " object.");
    }

    public boolean containsKey(String str) {
        boolean zContainsKey;
        synchronized (this.mutex) {
            zContainsKey = this.estimatedData.containsKey(str);
        }
        return zContainsKey;
    }

    public String getString(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object obj = this.estimatedData.get(str);
            if (!(obj instanceof String)) {
                return null;
            }
            return (String) obj;
        }
    }

    public byte[] getBytes(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object obj = this.estimatedData.get(str);
            if (!(obj instanceof byte[])) {
                return null;
            }
            return (byte[]) obj;
        }
    }

    public Number getNumber(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object obj = this.estimatedData.get(str);
            if (!(obj instanceof Number)) {
                return null;
            }
            return (Number) obj;
        }
    }

    public JSONArray getJSONArray(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object objEncode = this.estimatedData.get(str);
            if (objEncode instanceof List) {
                objEncode = PointerOrLocalIdEncoder.get().encode(objEncode);
                put(str, objEncode);
            }
            if (!(objEncode instanceof JSONArray)) {
                return null;
            }
            return (JSONArray) objEncode;
        }
    }

    public <T> List<T> getList(String str) {
        synchronized (this.mutex) {
            Object objConvertJSONArrayToList = this.estimatedData.get(str);
            if (objConvertJSONArrayToList instanceof JSONArray) {
                objConvertJSONArrayToList = ParseDecoder.get().convertJSONArrayToList((JSONArray) objConvertJSONArrayToList);
                put(str, objConvertJSONArrayToList);
            }
            if (!(objConvertJSONArrayToList instanceof List)) {
                return null;
            }
            return (List) objConvertJSONArrayToList;
        }
    }

    public <V> Map<String, V> getMap(String str) {
        synchronized (this.mutex) {
            Object objConvertJSONObjectToMap = this.estimatedData.get(str);
            if (objConvertJSONObjectToMap instanceof JSONObject) {
                objConvertJSONObjectToMap = ParseDecoder.get().convertJSONObjectToMap((JSONObject) objConvertJSONObjectToMap);
                put(str, objConvertJSONObjectToMap);
            }
            if (!(objConvertJSONObjectToMap instanceof Map)) {
                return null;
            }
            return (Map) objConvertJSONObjectToMap;
        }
    }

    public JSONObject getJSONObject(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object objEncode = this.estimatedData.get(str);
            if (objEncode instanceof Map) {
                objEncode = PointerOrLocalIdEncoder.get().encode(objEncode);
                put(str, objEncode);
            }
            if (!(objEncode instanceof JSONObject)) {
                return null;
            }
            return (JSONObject) objEncode;
        }
    }

    public int getInt(String str) {
        Number number = getNumber(str);
        if (number == null) {
            return 0;
        }
        return number.intValue();
    }

    public double getDouble(String str) {
        Number number = getNumber(str);
        if (number == null) {
            return 0.0d;
        }
        return number.doubleValue();
    }

    public long getLong(String str) {
        Number number = getNumber(str);
        if (number == null) {
            return 0L;
        }
        return number.longValue();
    }

    public boolean getBoolean(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object obj = this.estimatedData.get(str);
            if (!(obj instanceof Boolean)) {
                return false;
            }
            return ((Boolean) obj).booleanValue();
        }
    }

    public Date getDate(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object obj = this.estimatedData.get(str);
            if (!(obj instanceof Date)) {
                return null;
            }
            return (Date) obj;
        }
    }

    public ParseObject getParseObject(String str) {
        Object obj = get(str);
        if (obj instanceof ParseObject) {
            return (ParseObject) obj;
        }
        return null;
    }

    public ParseUser getParseUser(String str) {
        Object obj = get(str);
        if (obj instanceof ParseUser) {
            return (ParseUser) obj;
        }
        return null;
    }

    public ParseFile getParseFile(String str) {
        Object obj = get(str);
        if (obj instanceof ParseFile) {
            return (ParseFile) obj;
        }
        return null;
    }

    public ParseGeoPoint getParseGeoPoint(String str) {
        synchronized (this.mutex) {
            checkGetAccess(str);
            Object obj = this.estimatedData.get(str);
            if (!(obj instanceof ParseGeoPoint)) {
                return null;
            }
            return (ParseGeoPoint) obj;
        }
    }

    public ParseACL getACL() {
        return getACL(true);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public ParseACL getACL(boolean z) {
        synchronized (this.mutex) {
            checkGetAccess(KEY_ACL);
            Object obj = this.estimatedData.get(KEY_ACL);
            if (obj == null) {
                return null;
            }
            if (!(obj instanceof ParseACL)) {
                throw new RuntimeException("only ACLs can be stored in the ACL key");
            }
            if (z && ((ParseACL) obj).isShared()) {
                ParseACL parseACLCopy = ((ParseACL) obj).copy();
                this.estimatedData.put(KEY_ACL, parseACLCopy);
                return parseACLCopy;
            }
            return (ParseACL) obj;
        }
    }

    public void setACL(ParseACL parseACL) {
        put(KEY_ACL, parseACL);
    }

    public boolean isDataAvailable() {
        boolean zIsComplete;
        synchronized (this.mutex) {
            zIsComplete = this.state.isComplete();
        }
        return zIsComplete;
    }

    boolean isDataAvailable(String str) {
        boolean z;
        synchronized (this.mutex) {
            z = isDataAvailable() || this.estimatedData.containsKey(str);
        }
        return z;
    }

    public <T extends ParseObject> ParseRelation<T> getRelation(String str) {
        synchronized (this.mutex) {
            Object obj = this.estimatedData.get(str);
            if (obj instanceof ParseRelation) {
                ParseRelation<T> parseRelation = (ParseRelation) obj;
                parseRelation.ensureParentAndKey(this, str);
                return parseRelation;
            }
            ParseRelation<T> parseRelation2 = new ParseRelation<>(this, str);
            this.estimatedData.put(str, parseRelation2);
            return parseRelation2;
        }
    }

    public Object get(String str) {
        synchronized (this.mutex) {
            if (str.equals(KEY_ACL)) {
                return getACL();
            }
            checkGetAccess(str);
            Object obj = this.estimatedData.get(str);
            if (obj instanceof ParseRelation) {
                ((ParseRelation) obj).ensureParentAndKey(this, str);
            }
            return obj;
        }
    }

    private void checkGetAccess(String str) {
        if (isDataAvailable(str)) {
            return;
        }
        throw new IllegalStateException("ParseObject has no data for '" + str + "'. Call fetchIfNeeded() to get the data.");
    }

    public boolean hasSameId(ParseObject parseObject) {
        boolean z;
        synchronized (this.mutex) {
            z = getClassName() != null && getObjectId() != null && getClassName().equals(parseObject.getClassName()) && getObjectId().equals(parseObject.getObjectId());
        }
        return z;
    }

    void registerSaveListener(GetCallback<ParseObject> getCallback) {
        synchronized (this.mutex) {
            this.saveEvent.subscribe(getCallback);
        }
    }

    void unregisterSaveListener(GetCallback<ParseObject> getCallback) {
        synchronized (this.mutex) {
            this.saveEvent.unsubscribe(getCallback);
        }
    }

    static String getClassName(Class<? extends ParseObject> cls) {
        Map<Class<? extends ParseObject>, String> map = classNames;
        String str = map.get(cls);
        if (str != null) {
            return str;
        }
        ParseClassName parseClassName = (ParseClassName) cls.getAnnotation(ParseClassName.class);
        if (parseClassName == null) {
            return null;
        }
        String strValue = parseClassName.value();
        map.put(cls, strValue);
        return strValue;
    }

    void setDefaultValues() {
        if (!needsDefaultACL() || ParseACL.getDefaultACL() == null) {
            return;
        }
        setACL(ParseACL.getDefaultACL());
    }

    static void registerParseSubclasses() {
        registerSubclass(ParseUser.class);
        registerSubclass(ParseRole.class);
        registerSubclass(ParseInstallation.class);
        registerSubclass(ParseSession.class);
        registerSubclass(ParsePin.class);
        registerSubclass(EventuallyPin.class);
    }

    static void unregisterParseSubclasses() {
        unregisterSubclass((Class<? extends ParseObject>) ParseUser.class);
        unregisterSubclass((Class<? extends ParseObject>) ParseRole.class);
        unregisterSubclass((Class<? extends ParseObject>) ParseInstallation.class);
        unregisterSubclass((Class<? extends ParseObject>) ParseSession.class);
        unregisterSubclass((Class<? extends ParseObject>) ParsePin.class);
        unregisterSubclass((Class<? extends ParseObject>) EventuallyPin.class);
    }

    public static <T extends ParseObject> void pinAllInBackground(String str, List<T> list, SaveCallback saveCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(pinAllInBackground(str, list), saveCallback);
    }

    public static <T extends ParseObject> Task<Void> pinAllInBackground(String str, List<T> list) {
        return pinAllInBackground(str, (List) list, true);
    }

    private static <T extends ParseObject> Task<Void> pinAllInBackground(final String str, final List<T> list, final boolean z) {
        if (!Parse.isLocalDatastoreEnabled()) {
            throw new IllegalStateException("Method requires Local Datastore. Please refer to `Parse#enableLocalDatastore(Context)`.");
        }
        Task taskForResult = Task.forResult(null);
        Iterator<T> it = list.iterator();
        while (it.hasNext()) {
            taskForResult = taskForResult.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.48
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(Task<Void> task) throws Exception {
                    if (ParseObject.this.isDataAvailable(ParseObject.KEY_ACL)) {
                        ParseACL acl = ParseObject.this.getACL(false);
                        if (acl == null) {
                            return Task.forResult(null);
                        }
                        ParseUser unresolvedUser = acl.getUnresolvedUser();
                        if (unresolvedUser == null || !unresolvedUser.isCurrentUser()) {
                            return Task.forResult(null);
                        }
                        return ParseUser.pinCurrentUserIfNeededAsync(unresolvedUser);
                    }
                    return Task.forResult(null);
                }
            });
        }
        return taskForResult.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.50
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                OfflineStore localDatastore = Parse.getLocalDatastore();
                String str2 = str;
                if (str2 == null) {
                    str2 = ParseObject.DEFAULT_PIN;
                }
                return localDatastore.pinAllObjectsAsync(str2, list, z);
            }
        }).onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseObject.49
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                if ("_currentUser".equals(str)) {
                    return task;
                }
                for (ParseObject parseObject : list) {
                    if (parseObject instanceof ParseUser) {
                        ParseUser parseUser = (ParseUser) parseObject;
                        if (parseUser.isCurrentUser()) {
                            return ParseUser.pinCurrentUserIfNeededAsync(parseUser);
                        }
                    }
                }
                return task;
            }
        });
    }

    public static <T extends ParseObject> void pinAll(String str, List<T> list) throws ParseException {
        ParseTaskUtils.wait(pinAllInBackground(str, list));
    }

    public static <T extends ParseObject> void pinAllInBackground(List<T> list, SaveCallback saveCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(pinAllInBackground(DEFAULT_PIN, list), saveCallback);
    }

    public static <T extends ParseObject> Task<Void> pinAllInBackground(List<T> list) {
        return pinAllInBackground(DEFAULT_PIN, list);
    }

    public static <T extends ParseObject> void pinAll(List<T> list) throws ParseException {
        ParseTaskUtils.wait(pinAllInBackground(DEFAULT_PIN, list));
    }

    public static <T extends ParseObject> void unpinAllInBackground(String str, List<T> list, DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(unpinAllInBackground(str, list), deleteCallback);
    }

    public static <T extends ParseObject> Task<Void> unpinAllInBackground(String str, List<T> list) {
        if (!Parse.isLocalDatastoreEnabled()) {
            throw new IllegalStateException("Method requires Local Datastore. Please refer to `Parse#enableLocalDatastore(Context)`.");
        }
        if (str == null) {
            str = DEFAULT_PIN;
        }
        return Parse.getLocalDatastore().unpinAllObjectsAsync(str, list);
    }

    public static <T extends ParseObject> void unpinAll(String str, List<T> list) throws ParseException {
        ParseTaskUtils.wait(unpinAllInBackground(str, list));
    }

    public static <T extends ParseObject> void unpinAllInBackground(List<T> list, DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(unpinAllInBackground(DEFAULT_PIN, list), deleteCallback);
    }

    public static <T extends ParseObject> Task<Void> unpinAllInBackground(List<T> list) {
        return unpinAllInBackground(DEFAULT_PIN, list);
    }

    public static <T extends ParseObject> void unpinAll(List<T> list) throws ParseException {
        ParseTaskUtils.wait(unpinAllInBackground(DEFAULT_PIN, list));
    }

    public static void unpinAllInBackground(String str, DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(unpinAllInBackground(str), deleteCallback);
    }

    public static Task<Void> unpinAllInBackground(String str) {
        if (!Parse.isLocalDatastoreEnabled()) {
            throw new IllegalStateException("Method requires Local Datastore. Please refer to `Parse#enableLocalDatastore(Context)`.");
        }
        if (str == null) {
            str = DEFAULT_PIN;
        }
        return Parse.getLocalDatastore().unpinAllObjectsAsync(str);
    }

    public static void unpinAll(String str) throws ParseException {
        ParseTaskUtils.wait(unpinAllInBackground(str));
    }

    public static void unpinAllInBackground(DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(unpinAllInBackground(), deleteCallback);
    }

    public static Task<Void> unpinAllInBackground() {
        return unpinAllInBackground(DEFAULT_PIN);
    }

    public static void unpinAll() throws ParseException {
        ParseTaskUtils.wait(unpinAllInBackground());
    }

    <T extends ParseObject> Task<T> fetchFromLocalDatastoreAsync() {
        if (!Parse.isLocalDatastoreEnabled()) {
            throw new IllegalStateException("Method requires Local Datastore. Please refer to `Parse#enableLocalDatastore(Context)`.");
        }
        return Parse.getLocalDatastore().fetchLocallyAsync(this);
    }

    public <T extends ParseObject> void fetchFromLocalDatastoreInBackground(GetCallback<T> getCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(fetchFromLocalDatastoreAsync(), getCallback);
    }

    public void fetchFromLocalDatastore() throws ParseException {
        ParseTaskUtils.wait(fetchFromLocalDatastoreAsync());
    }

    public void pinInBackground(String str, SaveCallback saveCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(pinInBackground(str), saveCallback);
    }

    public Task<Void> pinInBackground(String str) {
        return pinAllInBackground(str, Collections.singletonList(this));
    }

    Task<Void> pinInBackground(String str, boolean z) {
        return pinAllInBackground(str, Collections.singletonList(this), z);
    }

    public void pin(String str) throws ParseException {
        ParseTaskUtils.wait(pinInBackground(str));
    }

    public void pinInBackground(SaveCallback saveCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(pinInBackground(), saveCallback);
    }

    public Task<Void> pinInBackground() {
        return pinAllInBackground(DEFAULT_PIN, Arrays.asList(this));
    }

    public void pin() throws ParseException {
        ParseTaskUtils.wait(pinInBackground());
    }

    public void unpinInBackground(String str, DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(unpinInBackground(str), deleteCallback);
    }

    public Task<Void> unpinInBackground(String str) {
        return unpinAllInBackground(str, Arrays.asList(this));
    }

    public void unpin(String str) throws ParseException {
        ParseTaskUtils.wait(unpinInBackground(str));
    }

    public void unpinInBackground(DeleteCallback deleteCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(unpinInBackground(), deleteCallback);
    }

    public Task<Void> unpinInBackground() {
        return unpinAllInBackground(DEFAULT_PIN, Arrays.asList(this));
    }

    public void unpin() throws ParseException {
        ParseTaskUtils.wait(unpinInBackground());
    }
}
