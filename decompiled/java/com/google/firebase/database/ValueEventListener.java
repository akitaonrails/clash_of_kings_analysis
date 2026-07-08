package com.google.firebase.database;

/* JADX INFO: loaded from: classes5.dex */
public interface ValueEventListener {
    void onCancelled(DatabaseError databaseError);

    void onDataChange(DataSnapshot dataSnapshot);
}
