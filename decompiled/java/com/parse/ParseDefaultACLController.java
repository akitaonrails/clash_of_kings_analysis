package com.parse;

import java.lang.ref.WeakReference;

/* JADX INFO: loaded from: classes5.dex */
class ParseDefaultACLController {
    ParseACL defaultACL;
    boolean defaultACLUsesCurrentUser;
    ParseACL defaultACLWithCurrentUser;
    WeakReference<ParseUser> lastCurrentUser;

    ParseDefaultACLController() {
    }

    public void set(ParseACL parseACL, boolean z) {
        this.defaultACLWithCurrentUser = null;
        this.lastCurrentUser = null;
        if (parseACL != null) {
            ParseACL parseACLCopy = parseACL.copy();
            parseACLCopy.setShared(true);
            this.defaultACL = parseACLCopy;
            this.defaultACLUsesCurrentUser = z;
            return;
        }
        this.defaultACL = null;
    }

    public ParseACL get() {
        ParseUser currentUser;
        if (this.defaultACLUsesCurrentUser && this.defaultACL != null && (currentUser = ParseUser.getCurrentUser()) != null) {
            WeakReference<ParseUser> weakReference = this.lastCurrentUser;
            if ((weakReference != null ? weakReference.get() : null) != currentUser) {
                ParseACL parseACLCopy = this.defaultACL.copy();
                parseACLCopy.setShared(true);
                parseACLCopy.setReadAccess(currentUser, true);
                parseACLCopy.setWriteAccess(currentUser, true);
                this.defaultACLWithCurrentUser = parseACLCopy;
                this.lastCurrentUser = new WeakReference<>(currentUser);
            }
            return this.defaultACLWithCurrentUser;
        }
        return this.defaultACL;
    }
}
