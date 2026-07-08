package com.ksyun.ks3.model.acl;

import java.util.HashSet;

/* JADX INFO: loaded from: classes5.dex */
public class AccessControlList {
    private HashSet<Grant> grants = new HashSet<>();

    public HashSet<Grant> getGrants() {
        return this.grants;
    }

    public void setGrants(HashSet<Grant> hashSet) {
        this.grants = hashSet;
    }

    public void addGrant(Grant grant) {
        this.grants.add(grant);
    }

    public void addGrant(Grantee grantee, Permission permission) {
        Grant grant = new Grant();
        grant.setGrantee(grantee);
        grant.setPermission(permission);
        addGrant(grant);
    }

    public String toString() {
        return this.grants.toString();
    }
}
