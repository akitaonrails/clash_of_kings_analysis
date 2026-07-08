package com.ksyun.ks3.model.acl;

import com.ksyun.ks3.model.Owner;
import java.util.HashSet;

/* JADX INFO: loaded from: classes5.dex */
public class AccessControlPolicy {
    private AccessControlList accessControlList = new AccessControlList();
    private Owner owner;

    public Owner getOwner() {
        return this.owner;
    }

    public void setOwner(Owner owner) {
        this.owner = owner;
    }

    public AccessControlList getAccessControlList() {
        return this.accessControlList;
    }

    public void setAccessControlList(AccessControlList accessControlList) {
        this.accessControlList = accessControlList;
    }

    public HashSet<Grant> getGrants() {
        return this.accessControlList.getGrants();
    }

    public void setGrants(HashSet<Grant> hashSet) {
        this.accessControlList.setGrants(hashSet);
    }

    public String toString() {
        return "AccessControlPolicy[accessControlList=" + this.accessControlList + ";owner=" + this.owner + "]";
    }
}
