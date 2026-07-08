package com.parse;

import bolts.Continuation;
import bolts.Task;
import com.parse.ParseObject;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.List;
import java.util.Map;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
@ParseClassName("_User")
public class ParseUser extends ParseObject {
    private static final String KEY_EMAIL = "email";
    private static final String KEY_PASSWORD = "password";
    private static final String KEY_USERNAME = "username";
    private static boolean autoUserEnabled;
    private boolean isCurrentUser = false;
    private static final String KEY_SESSION_TOKEN = "sessionToken";
    private static final String KEY_AUTH_DATA = "authData";
    private static final List<String> READ_ONLY_KEYS = Collections.unmodifiableList(Arrays.asList(KEY_SESSION_TOKEN, KEY_AUTH_DATA));
    private static final Object isAutoUserEnabledMutex = new Object();

    @Override // com.parse.ParseObject
    boolean needsDefaultACL() {
        return false;
    }

    public static ParseQuery<ParseUser> getQuery() {
        return ParseQuery.getQuery(ParseUser.class);
    }

    static ParseUserController getUserController() {
        return ParseCorePlugins.getInstance().getUserController();
    }

    static ParseCurrentUserController getCurrentUserController() {
        return ParseCorePlugins.getInstance().getCurrentUserController();
    }

    static ParseAuthenticationManager getAuthenticationManager() {
        return ParseCorePlugins.getInstance().getAuthenticationManager();
    }

    static class State extends ParseObject.State {
        private final boolean isNew;

        static class Builder extends ParseObject.State.Init<Builder> {
            private boolean isNew;

            /* JADX INFO: Access modifiers changed from: package-private */
            @Override // com.parse.ParseObject.State.Init
            public Builder self() {
                return this;
            }

            public Builder() {
                super("_User");
            }

            Builder(State state) {
                super(state);
                this.isNew = state.isNew();
            }

            @Override // com.parse.ParseObject.State.Init
            public State build() {
                return new State(this);
            }

            @Override // com.parse.ParseObject.State.Init
            public Builder apply(ParseObject.State state) {
                isNew(((State) state).isNew());
                return (Builder) super.apply(state);
            }

            public Builder sessionToken(String str) {
                return put(ParseUser.KEY_SESSION_TOKEN, str);
            }

            public Builder authData(Map<String, Map<String, String>> map) {
                return put(ParseUser.KEY_AUTH_DATA, map);
            }

            public Builder putAuthData(String str, Map<String, String> map) {
                Map map2 = (Map) this.serverData.get(ParseUser.KEY_AUTH_DATA);
                if (map2 == null) {
                    map2 = new HashMap();
                }
                map2.put(str, map);
                this.serverData.put(ParseUser.KEY_AUTH_DATA, map2);
                return this;
            }

            public Builder isNew(boolean z) {
                this.isNew = z;
                return this;
            }
        }

        private State(Builder builder) {
            super(builder);
            this.isNew = builder.isNew;
        }

        @Override // com.parse.ParseObject.State
        public Builder newBuilder() {
            return new Builder(this);
        }

        public String sessionToken() {
            return (String) get(ParseUser.KEY_SESSION_TOKEN);
        }

        public Map<String, Map<String, String>> authData() {
            Map<String, Map<String, String>> map = (Map) get(ParseUser.KEY_AUTH_DATA);
            return map == null ? new HashMap() : map;
        }

        public boolean isNew() {
            return this.isNew;
        }
    }

    @Override // com.parse.ParseObject
    boolean isKeyMutable(String str) {
        return !READ_ONLY_KEYS.contains(str);
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    @Override // com.parse.ParseObject
    public State.Builder newStateBuilder(String str) {
        return new State.Builder();
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    @Override // com.parse.ParseObject
    public State getState() {
        return (State) super.getState();
    }

    boolean isLazy() {
        boolean z;
        synchronized (this.mutex) {
            z = getObjectId() == null && ParseAnonymousUtils.isLinked(this);
        }
        return z;
    }

    public boolean isAuthenticated() {
        boolean z;
        synchronized (this.mutex) {
            ParseUser currentUser = getCurrentUser();
            z = isLazy() || !(getState().sessionToken() == null || currentUser == null || !getObjectId().equals(currentUser.getObjectId()));
        }
        return z;
    }

    @Override // com.parse.ParseObject
    public void remove(String str) {
        if (KEY_USERNAME.equals(str)) {
            throw new IllegalArgumentException("Can't remove the username key.");
        }
        super.remove(str);
    }

    @Override // com.parse.ParseObject
    JSONObject toRest(ParseObject.State state, List<ParseOperationSet> list, ParseEncoder parseEncoder) {
        List<ParseOperationSet> linkedList = list;
        for (int i = 0; i < list.size(); i++) {
            ParseOperationSet parseOperationSet = list.get(i);
            if (parseOperationSet.containsKey(KEY_PASSWORD)) {
                if (linkedList == list) {
                    linkedList = new LinkedList<>(list);
                }
                ParseOperationSet parseOperationSet2 = new ParseOperationSet(parseOperationSet);
                parseOperationSet2.remove(KEY_PASSWORD);
                linkedList.set(i, parseOperationSet2);
            }
        }
        return super.toRest(state, linkedList, parseEncoder);
    }

    Task<Void> cleanUpAuthDataAsync() {
        ParseAuthenticationManager authenticationManager = getAuthenticationManager();
        synchronized (this.mutex) {
            Map<String, Map<String, String>> mapAuthData = getState().authData();
            if (mapAuthData.size() == 0) {
                return Task.forResult(null);
            }
            ArrayList arrayList = new ArrayList();
            Iterator<Map.Entry<String, Map<String, String>>> it = mapAuthData.entrySet().iterator();
            while (it.hasNext()) {
                Map.Entry<String, Map<String, String>> next = it.next();
                if (next.getValue() == null) {
                    it.remove();
                    arrayList.add(authenticationManager.restoreAuthenticationAsync(next.getKey(), null).makeVoid());
                }
            }
            setState(getState().newBuilder().authData(mapAuthData).build());
            return Task.whenAll(arrayList);
        }
    }

    @Override // com.parse.ParseObject
    Task<Void> handleSaveResultAsync(ParseObject.State state, ParseOperationSet parseOperationSet) {
        if (state != null) {
            parseOperationSet.remove(KEY_PASSWORD);
        }
        return super.handleSaveResultAsync(state, parseOperationSet);
    }

    @Override // com.parse.ParseObject
    void validateSaveEventually() throws ParseException {
        if (isDirty(KEY_PASSWORD)) {
            throw new ParseException(-1, "Unable to saveEventually on a ParseUser with dirty password");
        }
    }

    boolean isCurrentUser() {
        boolean z;
        synchronized (this.mutex) {
            z = this.isCurrentUser;
        }
        return z;
    }

    void setIsCurrentUser(boolean z) {
        synchronized (this.mutex) {
            this.isCurrentUser = z;
        }
    }

    public String getSessionToken() {
        return getState().sessionToken();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Task<Void> setSessionTokenInBackground(String str) {
        synchronized (this.mutex) {
            State state = getState();
            if (str.equals(state.sessionToken())) {
                return Task.forResult(null);
            }
            setState(state.newBuilder().sessionToken(str).build());
            return saveCurrentUserAsync(this);
        }
    }

    Map<String, Map<String, String>> getAuthData() {
        Map<String, Map<String, String>> map;
        synchronized (this.mutex) {
            map = getMap(KEY_AUTH_DATA);
            if (map == null) {
                map = new HashMap<>();
            }
        }
        return map;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Map<String, String> getAuthData(String str) {
        return getAuthData().get(str);
    }

    void putAuthData(String str, Map<String, String> map) {
        synchronized (this.mutex) {
            Map<String, Map<String, String>> authData = getAuthData();
            authData.put(str, map);
            performPut(KEY_AUTH_DATA, authData);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void removeAuthData(String str) {
        synchronized (this.mutex) {
            Map<String, Map<String, String>> authData = getAuthData();
            authData.remove(str);
            performPut(KEY_AUTH_DATA, authData);
        }
    }

    public void setUsername(String str) {
        put(KEY_USERNAME, str);
    }

    public String getUsername() {
        return getString(KEY_USERNAME);
    }

    public void setPassword(String str) {
        put(KEY_PASSWORD, str);
    }

    String getPassword() {
        return getString(KEY_PASSWORD);
    }

    public void setEmail(String str) {
        put("email", str);
    }

    public String getEmail() {
        return getString("email");
    }

    public boolean isNew() {
        return getState().isNew();
    }

    @Override // com.parse.ParseObject
    public void put(String str, Object obj) {
        synchronized (this.mutex) {
            if (KEY_USERNAME.equals(str)) {
                stripAnonymity();
            }
            super.put(str, obj);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stripAnonymity() {
        synchronized (this.mutex) {
            if (ParseAnonymousUtils.isLinked(this)) {
                if (getObjectId() != null) {
                    putAuthData("anonymous", null);
                } else {
                    removeAuthData("anonymous");
                }
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void restoreAnonymity(Map<String, String> map) {
        synchronized (this.mutex) {
            if (map != null) {
                putAuthData("anonymous", map);
            }
        }
    }

    @Override // com.parse.ParseObject
    void validateSave() {
        ParseUser currentUser;
        synchronized (this.mutex) {
            if (getObjectId() == null) {
                throw new IllegalArgumentException("Cannot save a ParseUser until it has been signed up. Call signUp first.");
            }
            if (!isAuthenticated() && isDirty() && !isCurrentUser()) {
                if (Parse.isLocalDatastoreEnabled() || (currentUser = getCurrentUser()) == null || !getObjectId().equals(currentUser.getObjectId())) {
                    throw new IllegalArgumentException("Cannot save a ParseUser that is not authenticated.");
                }
            }
        }
    }

    @Override // com.parse.ParseObject
    Task<Void> saveAsync(String str, Task<Void> task) {
        return saveAsync(str, isLazy(), task);
    }

    Task<Void> saveAsync(String str, boolean z, Task<Void> task) {
        Task<Void> taskSaveAsync;
        if (z) {
            taskSaveAsync = resolveLazinessAsync(task);
        } else {
            taskSaveAsync = super.saveAsync(str, task);
        }
        return isCurrentUser() ? taskSaveAsync.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task2) throws Exception {
                return ParseUser.this.cleanUpAuthDataAsync();
            }
        }).onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task2) throws Exception {
                return ParseUser.saveCurrentUserAsync(ParseUser.this);
            }
        }) : taskSaveAsync;
    }

    @Override // com.parse.ParseObject
    void setState(ParseObject.State state) {
        if (isCurrentUser() && getSessionToken() != null && state.get(KEY_SESSION_TOKEN) == null) {
            state = state.newBuilder().put(KEY_SESSION_TOKEN, getSessionToken()).build();
        }
        super.setState(state);
    }

    @Override // com.parse.ParseObject
    void validateDelete() {
        synchronized (this.mutex) {
            super.validateDelete();
            if (!isAuthenticated() && isDirty()) {
                throw new IllegalArgumentException("Cannot delete a ParseUser that is not authenticated.");
            }
        }
    }

    @Override // com.parse.ParseObject
    public ParseUser fetch() throws ParseException {
        return (ParseUser) super.fetch();
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    @Override // com.parse.ParseObject
    public <T extends ParseObject> Task<T> fetchAsync(String str, Task<Void> task) {
        if (isLazy()) {
            return Task.forResult(this);
        }
        Task<T> taskFetchAsync = super.fetchAsync(str, task);
        return isCurrentUser() ? taskFetchAsync.onSuccessTask(new Continuation<T, Task<Void>>() { // from class: com.parse.ParseUser.5
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<T> task2) throws Exception {
                return ParseUser.this.cleanUpAuthDataAsync();
            }
        }).onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.4
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task2) throws Exception {
                return ParseUser.saveCurrentUserAsync(ParseUser.this);
            }
        }).onSuccess(new Continuation<Void, T>() { // from class: com.parse.ParseUser.3
            /* JADX WARN: Incorrect return type in method signature: (Lbolts/Task<Ljava/lang/Void;>;)TT; */
            @Override // bolts.Continuation
            public ParseObject then(Task<Void> task2) throws Exception {
                return ParseUser.this;
            }
        }) : taskFetchAsync;
    }

    public Task<Void> signUpInBackground() {
        return this.taskQueue.enqueue(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.6
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseUser.this.signUpAsync(task);
            }
        });
    }

    Task<Void> signUpAsync(Task<Void> task) {
        String sessionToken;
        final ParseUser currentUser = getCurrentUser();
        synchronized (this.mutex) {
            if (currentUser != null) {
                try {
                    sessionToken = currentUser.getSessionToken();
                } catch (Throwable th) {
                    throw th;
                }
            } else {
                sessionToken = null;
            }
            if (ParseTextUtils.isEmpty(getUsername())) {
                return Task.forError(new IllegalArgumentException("Username cannot be missing or blank"));
            }
            if (ParseTextUtils.isEmpty(getPassword())) {
                return Task.forError(new IllegalArgumentException("Password cannot be missing or blank"));
            }
            if (getObjectId() != null) {
                Map<String, Map<String, String>> authData = getAuthData();
                if (authData.containsKey("anonymous") && authData.get("anonymous") == null) {
                    return saveAsync(sessionToken, task);
                }
                return Task.forError(new IllegalArgumentException("Cannot sign up a user that has already signed up."));
            }
            if (this.operationSetQueue.size() > 1) {
                return Task.forError(new IllegalArgumentException("Cannot sign up a user that is already signing up."));
            }
            if (currentUser == null || !ParseAnonymousUtils.isLinked(currentUser)) {
                return task.onSuccessTask(new AnonymousClass8(startSave(), sessionToken));
            }
            if (this == currentUser) {
                return Task.forError(new IllegalArgumentException("Attempt to merge currentUser with itself."));
            }
            boolean zIsLazy = currentUser.isLazy();
            final String username = currentUser.getUsername();
            final String password = currentUser.getPassword();
            final Map<String, String> authData2 = currentUser.getAuthData("anonymous");
            currentUser.copyChangesFrom(this);
            currentUser.setUsername(getUsername());
            currentUser.setPassword(getPassword());
            revert();
            return currentUser.saveAsync(sessionToken, zIsLazy, task).continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.7
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(Task<Void> task2) throws Exception {
                    if (task2.isCancelled() || task2.isFaulted()) {
                        synchronized (currentUser.mutex) {
                            String str = username;
                            if (str != null) {
                                currentUser.setUsername(str);
                            } else {
                                currentUser.revert(ParseUser.KEY_USERNAME);
                            }
                            String str2 = password;
                            if (str2 != null) {
                                currentUser.setPassword(str2);
                            } else {
                                currentUser.revert(ParseUser.KEY_PASSWORD);
                            }
                            currentUser.restoreAnonymity(authData2);
                        }
                        return task2;
                    }
                    currentUser.revert(ParseUser.KEY_PASSWORD);
                    ParseUser.this.revert(ParseUser.KEY_PASSWORD);
                    ParseUser.this.mergeFromObject(currentUser);
                    return ParseUser.saveCurrentUserAsync(ParseUser.this);
                }
            });
        }
    }

    /* JADX INFO: renamed from: com.parse.ParseUser$8, reason: invalid class name */
    class AnonymousClass8 implements Continuation<Void, Task<Void>> {
        final /* synthetic */ ParseOperationSet val$operations;
        final /* synthetic */ String val$sessionToken;

        AnonymousClass8(ParseOperationSet parseOperationSet, String str) {
            this.val$operations = parseOperationSet;
            this.val$sessionToken = str;
        }

        /* JADX WARN: Can't rename method to resolve collision */
        @Override // bolts.Continuation
        public Task<Void> then(Task<Void> task) throws Exception {
            return ParseUser.getUserController().signUpAsync(ParseUser.this.getState(), this.val$operations, this.val$sessionToken).continueWithTask(new Continuation<State, Task<Void>>() { // from class: com.parse.ParseUser.8.1
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(final Task<State> task2) throws Exception {
                    return ParseUser.this.handleSaveResultAsync(task2.getResult(), AnonymousClass8.this.val$operations).continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.8.1.1
                        /* JADX WARN: Can't rename method to resolve collision */
                        @Override // bolts.Continuation
                        public Task<Void> then(Task<Void> task3) throws Exception {
                            if (!task2.isCancelled() && !task2.isFaulted()) {
                                return ParseUser.saveCurrentUserAsync(ParseUser.this);
                            }
                            return task2.makeVoid();
                        }
                    });
                }
            });
        }
    }

    public void signUp() throws ParseException {
        ParseTaskUtils.wait(signUpInBackground());
    }

    public void signUpInBackground(SignUpCallback signUpCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(signUpInBackground(), signUpCallback);
    }

    public static Task<ParseUser> logInInBackground(String str, String str2) {
        if (str == null) {
            throw new IllegalArgumentException("Must specify a username for the user to log in with");
        }
        if (str2 == null) {
            throw new IllegalArgumentException("Must specify a password for the user to log in with");
        }
        return getUserController().logInAsync(str, str2).onSuccessTask(new Continuation<State, Task<ParseUser>>() { // from class: com.parse.ParseUser.9
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<ParseUser> then(Task<State> task) throws Exception {
                final ParseUser parseUser = (ParseUser) ParseObject.from(task.getResult());
                return ParseUser.saveCurrentUserAsync(parseUser).onSuccess(new Continuation<Void, ParseUser>() { // from class: com.parse.ParseUser.9.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public ParseUser then(Task<Void> task2) throws Exception {
                        return parseUser;
                    }
                });
            }
        });
    }

    public static ParseUser logIn(String str, String str2) throws ParseException {
        return (ParseUser) ParseTaskUtils.wait(logInInBackground(str, str2));
    }

    public static void logInInBackground(String str, String str2, LogInCallback logInCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(logInInBackground(str, str2), logInCallback);
    }

    public static Task<ParseUser> becomeInBackground(String str) {
        if (str == null) {
            throw new IllegalArgumentException("Must specify a sessionToken for the user to log in with");
        }
        return getUserController().getUserAsync(str).onSuccessTask(new Continuation<State, Task<ParseUser>>() { // from class: com.parse.ParseUser.10
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<ParseUser> then(Task<State> task) throws Exception {
                final ParseUser parseUser = (ParseUser) ParseObject.from(task.getResult());
                return ParseUser.saveCurrentUserAsync(parseUser).onSuccess(new Continuation<Void, ParseUser>() { // from class: com.parse.ParseUser.10.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public ParseUser then(Task<Void> task2) throws Exception {
                        return parseUser;
                    }
                });
            }
        });
    }

    public static ParseUser become(String str) throws ParseException {
        return (ParseUser) ParseTaskUtils.wait(becomeInBackground(str));
    }

    public static void becomeInBackground(String str, LogInCallback logInCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(becomeInBackground(str), logInCallback);
    }

    static Task<ParseUser> getCurrentUserAsync() {
        return getCurrentUserController().getAsync();
    }

    public static ParseUser getCurrentUser() {
        return getCurrentUser(isAutomaticUserEnabled());
    }

    private static ParseUser getCurrentUser(boolean z) {
        try {
            return (ParseUser) ParseTaskUtils.wait(getCurrentUserController().getAsync(z));
        } catch (ParseException unused) {
            return null;
        }
    }

    static String getCurrentSessionToken() {
        ParseUser currentUser = getCurrentUser();
        if (currentUser != null) {
            return currentUser.getSessionToken();
        }
        return null;
    }

    static Task<String> getCurrentSessionTokenAsync() {
        return getCurrentUserController().getCurrentSessionTokenAsync();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static Task<Void> saveCurrentUserAsync(ParseUser parseUser) {
        return getCurrentUserController().setAsync(parseUser);
    }

    static Task<Void> pinCurrentUserIfNeededAsync(ParseUser parseUser) {
        if (!Parse.isLocalDatastoreEnabled()) {
            throw new IllegalStateException("Method requires Local Datastore. Please refer to `Parse#enableLocalDatastore(Context)`.");
        }
        return getCurrentUserController().setIfNeededAsync(parseUser);
    }

    public static Task<Void> logOutInBackground() {
        return getCurrentUserController().logOutAsync();
    }

    public static void logOutInBackground(LogOutCallback logOutCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(logOutInBackground(), logOutCallback);
    }

    public static void logOut() {
        try {
            ParseTaskUtils.wait(logOutInBackground());
        } catch (ParseException unused) {
        }
    }

    Task<Void> logOutAsync() {
        return logOutAsync(true);
    }

    Task<Void> logOutAsync(boolean z) {
        String strSessionToken;
        ParseAuthenticationManager authenticationManager = getAuthenticationManager();
        ArrayList arrayList = new ArrayList();
        synchronized (this.mutex) {
            strSessionToken = getState().sessionToken();
            Iterator<Map.Entry<String, Map<String, String>>> it = getAuthData().entrySet().iterator();
            while (it.hasNext()) {
                arrayList.add(authenticationManager.deauthenticateAsync(it.next().getKey()));
            }
            State stateBuild = getState().newBuilder().sessionToken(null).isNew(false).build();
            this.isCurrentUser = false;
            setState(stateBuild);
        }
        if (z) {
            arrayList.add(ParseSession.revokeAsync(strSessionToken));
        }
        return Task.whenAll(arrayList);
    }

    public static Task<Void> requestPasswordResetInBackground(String str) {
        return getUserController().requestPasswordResetAsync(str);
    }

    public static void requestPasswordReset(String str) throws ParseException {
        ParseTaskUtils.wait(requestPasswordResetInBackground(str));
    }

    public static void requestPasswordResetInBackground(String str, RequestPasswordResetCallback requestPasswordResetCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(requestPasswordResetInBackground(str), requestPasswordResetCallback);
    }

    @Override // com.parse.ParseObject
    public ParseUser fetchIfNeeded() throws ParseException {
        return (ParseUser) super.fetchIfNeeded();
    }

    public static void registerAuthenticationCallback(String str, AuthenticationCallback authenticationCallback) {
        getAuthenticationManager().register(str, authenticationCallback);
    }

    public static Task<ParseUser> logInWithInBackground(final String str, final Map<String, String> map) {
        if (str == null) {
            throw new IllegalArgumentException("Invalid authType: null");
        }
        return getCurrentUserAsync().onSuccessTask(new AnonymousClass12(str, map, new Continuation<Void, Task<ParseUser>>() { // from class: com.parse.ParseUser.11
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<ParseUser> then(Task<Void> task) throws Exception {
                return ParseUser.getUserController().logInAsync(str, map).onSuccessTask(new Continuation<State, Task<ParseUser>>() { // from class: com.parse.ParseUser.11.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<ParseUser> then(Task<State> task2) throws Exception {
                        final ParseUser parseUser = (ParseUser) ParseObject.from(task2.getResult());
                        return ParseUser.saveCurrentUserAsync(parseUser).onSuccess(new Continuation<Void, ParseUser>() { // from class: com.parse.ParseUser.11.1.1
                            /* JADX WARN: Can't rename method to resolve collision */
                            @Override // bolts.Continuation
                            public ParseUser then(Task<Void> task3) throws Exception {
                                return parseUser;
                            }
                        });
                    }
                });
            }
        }));
    }

    /* JADX INFO: renamed from: com.parse.ParseUser$12, reason: invalid class name */
    static class AnonymousClass12 implements Continuation<ParseUser, Task<ParseUser>> {
        final /* synthetic */ Map val$authData;
        final /* synthetic */ String val$authType;
        final /* synthetic */ Continuation val$logInWithTask;

        AnonymousClass12(String str, Map map, Continuation continuation) {
            this.val$authType = str;
            this.val$authData = map;
            this.val$logInWithTask = continuation;
        }

        /* JADX WARN: Can't rename method to resolve collision */
        @Override // bolts.Continuation
        public Task<ParseUser> then(Task<ParseUser> task) throws Exception {
            final ParseUser result = task.getResult();
            if (result != null) {
                synchronized (result.mutex) {
                    if (ParseAnonymousUtils.isLinked(result)) {
                        if (result.isLazy()) {
                            final Map authData = result.getAuthData("anonymous");
                            return result.taskQueue.enqueue(new Continuation<Void, Task<ParseUser>>() { // from class: com.parse.ParseUser.12.1
                                /* JADX WARN: Can't rename method to resolve collision */
                                @Override // bolts.Continuation
                                public Task<ParseUser> then(Task<Void> task2) throws Exception {
                                    return task2.continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.12.1.2
                                        /* JADX WARN: Can't rename method to resolve collision */
                                        @Override // bolts.Continuation
                                        public Task<Void> then(Task<Void> task3) throws Exception {
                                            Task<Void> taskResolveLazinessAsync;
                                            synchronized (result.mutex) {
                                                result.stripAnonymity();
                                                result.putAuthData(AnonymousClass12.this.val$authType, AnonymousClass12.this.val$authData);
                                                taskResolveLazinessAsync = result.resolveLazinessAsync(task3);
                                            }
                                            return taskResolveLazinessAsync;
                                        }
                                    }).continueWithTask(new Continuation<Void, Task<ParseUser>>() { // from class: com.parse.ParseUser.12.1.1
                                        /* JADX WARN: Can't rename method to resolve collision */
                                        @Override // bolts.Continuation
                                        public Task<ParseUser> then(Task<Void> task3) throws Exception {
                                            synchronized (result.mutex) {
                                                if (task3.isFaulted()) {
                                                    result.removeAuthData(AnonymousClass12.this.val$authType);
                                                    result.restoreAnonymity(authData);
                                                    return Task.forError(task3.getError());
                                                }
                                                if (task3.isCancelled()) {
                                                    return Task.cancelled();
                                                }
                                                return Task.forResult(result);
                                            }
                                        }
                                    });
                                }
                            });
                        }
                        return result.linkWithInBackground(this.val$authType, this.val$authData).continueWithTask(new Continuation<Void, Task<ParseUser>>() { // from class: com.parse.ParseUser.12.2
                            /* JADX WARN: Can't rename method to resolve collision */
                            @Override // bolts.Continuation
                            public Task<ParseUser> then(Task<Void> task2) throws Exception {
                                if (task2.isFaulted()) {
                                    Exception error = task2.getError();
                                    if ((error instanceof ParseException) && ((ParseException) error).getCode() == 208) {
                                        return Task.forResult(null).continueWithTask(AnonymousClass12.this.val$logInWithTask);
                                    }
                                }
                                if (task2.isCancelled()) {
                                    return Task.cancelled();
                                }
                                return Task.forResult(result);
                            }
                        });
                    }
                }
            }
            return Task.forResult(null).continueWithTask(this.val$logInWithTask);
        }
    }

    public boolean isLinked(String str) {
        Map<String, Map<String, String>> authData = getAuthData();
        return authData.containsKey(str) && authData.get(str) != null;
    }

    Task<Void> synchronizeAllAuthDataAsync() {
        synchronized (this.mutex) {
            if (!isCurrentUser()) {
                return Task.forResult(null);
            }
            Map<String, Map<String, String>> authData = getAuthData();
            ArrayList arrayList = new ArrayList(authData.size());
            Iterator<String> it = authData.keySet().iterator();
            while (it.hasNext()) {
                arrayList.add(synchronizeAuthDataAsync(it.next()));
            }
            return Task.whenAll(arrayList);
        }
    }

    Task<Void> synchronizeAuthDataAsync(String str) {
        synchronized (this.mutex) {
            if (!isCurrentUser()) {
                return Task.forResult(null);
            }
            return synchronizeAuthDataAsync(getAuthenticationManager(), str, getAuthData(str));
        }
    }

    private Task<Void> synchronizeAuthDataAsync(ParseAuthenticationManager parseAuthenticationManager, final String str, Map<String, String> map) {
        return parseAuthenticationManager.restoreAuthenticationAsync(str, map).continueWithTask(new Continuation<Boolean, Task<Void>>() { // from class: com.parse.ParseUser.13
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Boolean> task) throws Exception {
                if (task.isFaulted() || !task.getResult().booleanValue()) {
                    return ParseUser.this.unlinkFromInBackground(str);
                }
                return task.makeVoid();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Task<Void> linkWithAsync(final String str, Map<String, String> map, Task<Void> task, String str2) {
        Task taskContinueWithTask;
        synchronized (this.mutex) {
            boolean zIsLazy = isLazy();
            final Map<String, String> authData = getAuthData("anonymous");
            stripAnonymity();
            putAuthData(str, map);
            taskContinueWithTask = saveAsync(str2, zIsLazy, task).continueWithTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.14
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(Task<Void> task2) throws Exception {
                    synchronized (ParseUser.this.mutex) {
                        if (!task2.isFaulted() && !task2.isCancelled()) {
                            return ParseUser.this.synchronizeAuthDataAsync(str);
                        }
                        ParseUser.this.restoreAnonymity(authData);
                        return task2;
                    }
                }
            });
        }
        return taskContinueWithTask;
    }

    private Task<Void> linkWithAsync(final String str, final Map<String, String> map, final String str2) {
        return this.taskQueue.enqueue(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.15
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseUser.this.linkWithAsync(str, map, task, str2);
            }
        });
    }

    public Task<Void> linkWithInBackground(String str, Map<String, String> map) {
        if (str == null) {
            throw new IllegalArgumentException("Invalid authType: null");
        }
        return linkWithAsync(str, map, getSessionToken());
    }

    public Task<Void> unlinkFromInBackground(String str) {
        if (str == null) {
            return Task.forResult(null);
        }
        synchronized (this.mutex) {
            if (!getAuthData().containsKey(str)) {
                return Task.forResult(null);
            }
            putAuthData(str, null);
            return saveInBackground();
        }
    }

    Task<Void> resolveLazinessAsync(Task<Void> task) {
        synchronized (this.mutex) {
            if (getAuthData().size() == 0) {
                return signUpAsync(task);
            }
            final ParseOperationSet parseOperationSetStartSave = startSave();
            return task.onSuccessTask(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.16
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(Task<Void> task2) throws Exception {
                    return ParseUser.getUserController().logInAsync(ParseUser.this.getState(), parseOperationSetStartSave).onSuccessTask(new Continuation<State, Task<Void>>() { // from class: com.parse.ParseUser.16.1
                        /* JADX WARN: Can't rename method to resolve collision */
                        @Override // bolts.Continuation
                        public Task<Void> then(Task<State> task3) throws Exception {
                            Task taskOnSuccess;
                            final State result = task3.getResult();
                            if (Parse.isLocalDatastoreEnabled() && !result.isNew()) {
                                taskOnSuccess = Task.forResult(result);
                            } else {
                                taskOnSuccess = ParseUser.this.handleSaveResultAsync(result, parseOperationSetStartSave).onSuccess(new Continuation<Void, State>() { // from class: com.parse.ParseUser.16.1.1
                                    /* JADX WARN: Can't rename method to resolve collision */
                                    @Override // bolts.Continuation
                                    public State then(Task<Void> task4) throws Exception {
                                        return result;
                                    }
                                });
                            }
                            return taskOnSuccess.onSuccessTask(new Continuation<State, Task<Void>>() { // from class: com.parse.ParseUser.16.1.2
                                /* JADX WARN: Can't rename method to resolve collision */
                                @Override // bolts.Continuation
                                public Task<Void> then(Task<State> task4) throws Exception {
                                    State result2 = task4.getResult();
                                    if (!result2.isNew()) {
                                        return ParseUser.saveCurrentUserAsync((ParseUser) ParseObject.from(result2));
                                    }
                                    return task4.makeVoid();
                                }
                            });
                        }
                    });
                }
            });
        }
    }

    @Override // com.parse.ParseObject
    <T extends ParseObject> Task<T> fetchFromLocalDatastoreAsync() {
        if (isLazy()) {
            return Task.forResult(this);
        }
        return super.fetchFromLocalDatastoreAsync();
    }

    public static void enableAutomaticUser() {
        synchronized (isAutoUserEnabledMutex) {
            autoUserEnabled = true;
        }
    }

    static void disableAutomaticUser() {
        synchronized (isAutoUserEnabledMutex) {
            autoUserEnabled = false;
        }
    }

    static boolean isAutomaticUserEnabled() {
        boolean z;
        synchronized (isAutoUserEnabledMutex) {
            z = autoUserEnabled;
        }
        return z;
    }

    public static Task<Void> enableRevocableSessionInBackground() {
        ParseCorePlugins.getInstance().registerUserController(new NetworkUserController(ParsePlugins.get().restClient(), true));
        return getCurrentUserController().getAsync(false).onSuccessTask(new Continuation<ParseUser, Task<Void>>() { // from class: com.parse.ParseUser.17
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<ParseUser> task) throws Exception {
                ParseUser result = task.getResult();
                if (result == null) {
                    return Task.forResult(null);
                }
                return result.upgradeToRevocableSessionAsync();
            }
        });
    }

    Task<Void> upgradeToRevocableSessionAsync() {
        return this.taskQueue.enqueue(new Continuation<Void, Task<Void>>() { // from class: com.parse.ParseUser.18
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<Void> task) throws Exception {
                return ParseUser.this.upgradeToRevocableSessionAsync(task);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Task<Void> upgradeToRevocableSessionAsync(Task<Void> task) {
        final String sessionToken = getSessionToken();
        return task.continueWithTask(new Continuation<Void, Task<String>>() { // from class: com.parse.ParseUser.20
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<String> then(Task<Void> task2) throws Exception {
                return ParseSession.upgradeToRevocableSessionAsync(sessionToken);
            }
        }).onSuccessTask(new Continuation<String, Task<Void>>() { // from class: com.parse.ParseUser.19
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Void> then(Task<String> task2) throws Exception {
                return ParseUser.this.setSessionTokenInBackground(task2.getResult());
            }
        });
    }
}
