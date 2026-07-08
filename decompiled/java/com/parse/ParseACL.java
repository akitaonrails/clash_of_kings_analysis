package com.parse;

import java.lang.ref.WeakReference;
import java.util.HashMap;
import java.util.Map;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class ParseACL {
    private static final String KEY_ROLE_PREFIX = "role:";
    private static final String PUBLIC_KEY = "*";
    private static final String UNRESOLVED_KEY = "*unresolved";
    private static final String UNRESOLVED_USER_JSON_KEY = "unresolvedUser";
    private Map<String, Permissions> permissionsById;
    private boolean shared;
    private ParseUser unresolvedUser;

    private static class Permissions {
        private static final String READ_PERMISSION = "read";
        private static final String WRITE_PERMISSION = "write";
        private final boolean readPermission;
        private final boolean writePermission;

        Permissions(boolean z, boolean z2) {
            this.readPermission = z;
            this.writePermission = z2;
        }

        Permissions(Permissions permissions) {
            this.readPermission = permissions.readPermission;
            this.writePermission = permissions.writePermission;
        }

        JSONObject toJSONObject() {
            JSONObject jSONObject = new JSONObject();
            try {
                if (this.readPermission) {
                    jSONObject.put(READ_PERMISSION, true);
                }
                if (this.writePermission) {
                    jSONObject.put(WRITE_PERMISSION, true);
                }
                return jSONObject;
            } catch (JSONException e) {
                throw new RuntimeException(e);
            }
        }

        boolean getReadPermission() {
            return this.readPermission;
        }

        boolean getWritePermission() {
            return this.writePermission;
        }

        static Permissions createPermissionsFromJSONObject(JSONObject jSONObject) {
            return new Permissions(jSONObject.optBoolean(READ_PERMISSION, false), jSONObject.optBoolean(WRITE_PERMISSION, false));
        }
    }

    private static ParseDefaultACLController getDefaultACLController() {
        return ParseCorePlugins.getInstance().getDefaultACLController();
    }

    public static void setDefaultACL(ParseACL parseACL, boolean z) {
        getDefaultACLController().set(parseACL, z);
    }

    static ParseACL getDefaultACL() {
        return getDefaultACLController().get();
    }

    public ParseACL() {
        this.permissionsById = new HashMap();
    }

    ParseACL copy() {
        ParseACL parseACL = new ParseACL();
        for (String str : this.permissionsById.keySet()) {
            parseACL.permissionsById.put(str, new Permissions(this.permissionsById.get(str)));
        }
        parseACL.unresolvedUser = this.unresolvedUser;
        ParseUser parseUser = this.unresolvedUser;
        if (parseUser != null) {
            parseUser.registerSaveListener(new UserResolutionListener(parseACL));
        }
        return parseACL;
    }

    boolean isShared() {
        return this.shared;
    }

    void setShared(boolean z) {
        this.shared = z;
    }

    JSONObject toJSONObject(ParseEncoder parseEncoder) {
        JSONObject jSONObject = new JSONObject();
        try {
            for (String str : this.permissionsById.keySet()) {
                jSONObject.put(str, this.permissionsById.get(str).toJSONObject());
            }
            ParseUser parseUser = this.unresolvedUser;
            if (parseUser != null) {
                jSONObject.put(UNRESOLVED_USER_JSON_KEY, parseEncoder.encode(parseUser));
            }
            return jSONObject;
        } catch (JSONException e) {
            throw new RuntimeException(e);
        }
    }

    static ParseACL createACLFromJSONObject(JSONObject jSONObject, ParseDecoder parseDecoder) {
        ParseACL parseACL = new ParseACL();
        for (String str : ParseJSONUtils.keys(jSONObject)) {
            if (str.equals(UNRESOLVED_USER_JSON_KEY)) {
                try {
                    parseACL.unresolvedUser = (ParseUser) parseDecoder.decode(jSONObject.getJSONObject(str));
                } catch (JSONException e) {
                    throw new RuntimeException(e);
                }
            } else {
                try {
                    parseACL.permissionsById.put(str, Permissions.createPermissionsFromJSONObject(jSONObject.getJSONObject(str)));
                } catch (JSONException e2) {
                    throw new RuntimeException("could not decode ACL: " + e2.getMessage());
                }
            }
        }
        return parseACL;
    }

    public ParseACL(ParseUser parseUser) {
        this();
        setReadAccess(parseUser, true);
        setWriteAccess(parseUser, true);
    }

    void resolveUser(ParseUser parseUser) {
        if (parseUser != this.unresolvedUser) {
            return;
        }
        if (this.permissionsById.containsKey(UNRESOLVED_KEY)) {
            this.permissionsById.put(parseUser.getObjectId(), this.permissionsById.get(UNRESOLVED_KEY));
            this.permissionsById.remove(UNRESOLVED_KEY);
        }
        this.unresolvedUser = null;
    }

    boolean hasUnresolvedUser() {
        return this.unresolvedUser != null;
    }

    ParseUser getUnresolvedUser() {
        return this.unresolvedUser;
    }

    private void setPermissionsIfNonEmpty(String str, boolean z, boolean z2) {
        if (!z && !z2) {
            this.permissionsById.remove(str);
        } else {
            this.permissionsById.put(str, new Permissions(z, z2));
        }
    }

    public void setPublicReadAccess(boolean z) {
        setReadAccess("*", z);
    }

    public boolean getPublicReadAccess() {
        return getReadAccess("*");
    }

    public void setPublicWriteAccess(boolean z) {
        setWriteAccess("*", z);
    }

    public boolean getPublicWriteAccess() {
        return getWriteAccess("*");
    }

    public void setReadAccess(String str, boolean z) {
        if (str == null) {
            throw new IllegalArgumentException("cannot setReadAccess for null userId");
        }
        setPermissionsIfNonEmpty(str, z, getWriteAccess(str));
    }

    public boolean getReadAccess(String str) {
        if (str == null) {
            throw new IllegalArgumentException("cannot getReadAccess for null userId");
        }
        Permissions permissions = this.permissionsById.get(str);
        return permissions != null && permissions.getReadPermission();
    }

    public void setWriteAccess(String str, boolean z) {
        if (str == null) {
            throw new IllegalArgumentException("cannot setWriteAccess for null userId");
        }
        setPermissionsIfNonEmpty(str, getReadAccess(str), z);
    }

    public boolean getWriteAccess(String str) {
        if (str == null) {
            throw new IllegalArgumentException("cannot getWriteAccess for null userId");
        }
        Permissions permissions = this.permissionsById.get(str);
        return permissions != null && permissions.getWritePermission();
    }

    public void setReadAccess(ParseUser parseUser, boolean z) {
        if (parseUser.getObjectId() == null) {
            if (parseUser.isLazy()) {
                setUnresolvedReadAccess(parseUser, z);
                return;
            }
            throw new IllegalArgumentException("cannot setReadAccess for a user with null id");
        }
        setReadAccess(parseUser.getObjectId(), z);
    }

    private void setUnresolvedReadAccess(ParseUser parseUser, boolean z) {
        prepareUnresolvedUser(parseUser);
        setReadAccess(UNRESOLVED_KEY, z);
    }

    private void setUnresolvedWriteAccess(ParseUser parseUser, boolean z) {
        prepareUnresolvedUser(parseUser);
        setWriteAccess(UNRESOLVED_KEY, z);
    }

    private void prepareUnresolvedUser(ParseUser parseUser) {
        if (this.unresolvedUser != parseUser) {
            this.permissionsById.remove(UNRESOLVED_KEY);
            this.unresolvedUser = parseUser;
            parseUser.registerSaveListener(new UserResolutionListener(this));
        }
    }

    public boolean getReadAccess(ParseUser parseUser) {
        if (parseUser == this.unresolvedUser) {
            return getReadAccess(UNRESOLVED_KEY);
        }
        if (parseUser.isLazy()) {
            return false;
        }
        if (parseUser.getObjectId() == null) {
            throw new IllegalArgumentException("cannot getReadAccess for a user with null id");
        }
        return getReadAccess(parseUser.getObjectId());
    }

    public void setWriteAccess(ParseUser parseUser, boolean z) {
        if (parseUser.getObjectId() == null) {
            if (parseUser.isLazy()) {
                setUnresolvedWriteAccess(parseUser, z);
                return;
            }
            throw new IllegalArgumentException("cannot setWriteAccess for a user with null id");
        }
        setWriteAccess(parseUser.getObjectId(), z);
    }

    public boolean getWriteAccess(ParseUser parseUser) {
        if (parseUser == this.unresolvedUser) {
            return getWriteAccess(UNRESOLVED_KEY);
        }
        if (parseUser.isLazy()) {
            return false;
        }
        if (parseUser.getObjectId() == null) {
            throw new IllegalArgumentException("cannot getWriteAccess for a user with null id");
        }
        return getWriteAccess(parseUser.getObjectId());
    }

    public boolean getRoleReadAccess(String str) {
        return getReadAccess(KEY_ROLE_PREFIX + str);
    }

    public void setRoleReadAccess(String str, boolean z) {
        setReadAccess(KEY_ROLE_PREFIX + str, z);
    }

    public boolean getRoleWriteAccess(String str) {
        return getWriteAccess(KEY_ROLE_PREFIX + str);
    }

    public void setRoleWriteAccess(String str, boolean z) {
        setWriteAccess(KEY_ROLE_PREFIX + str, z);
    }

    private static void validateRoleState(ParseRole parseRole) {
        if (parseRole == null || parseRole.getObjectId() == null) {
            throw new IllegalArgumentException("Roles must be saved to the server before they can be used in an ACL.");
        }
    }

    public boolean getRoleReadAccess(ParseRole parseRole) {
        validateRoleState(parseRole);
        return getRoleReadAccess(parseRole.getName());
    }

    public void setRoleReadAccess(ParseRole parseRole, boolean z) {
        validateRoleState(parseRole);
        setRoleReadAccess(parseRole.getName(), z);
    }

    public boolean getRoleWriteAccess(ParseRole parseRole) {
        validateRoleState(parseRole);
        return getRoleWriteAccess(parseRole.getName());
    }

    public void setRoleWriteAccess(ParseRole parseRole, boolean z) {
        validateRoleState(parseRole);
        setRoleWriteAccess(parseRole.getName(), z);
    }

    private static class UserResolutionListener implements GetCallback<ParseObject> {
        private final WeakReference<ParseACL> parent;

        public UserResolutionListener(ParseACL parseACL) {
            this.parent = new WeakReference<>(parseACL);
        }

        @Override // com.parse.ParseCallback2
        public void done(ParseObject parseObject, ParseException parseException) {
            try {
                ParseACL parseACL = this.parent.get();
                if (parseACL != null) {
                    parseACL.resolveUser((ParseUser) parseObject);
                }
            } finally {
                parseObject.unregisterSaveListener(this);
            }
        }
    }

    Map<String, Permissions> getPermissionsById() {
        return this.permissionsById;
    }
}
