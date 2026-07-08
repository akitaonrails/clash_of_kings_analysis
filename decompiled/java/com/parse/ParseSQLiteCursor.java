package com.parse;

import android.content.ContentResolver;
import android.database.CharArrayBuffer;
import android.database.ContentObserver;
import android.database.Cursor;
import android.database.DataSetObserver;
import android.net.Uri;
import android.os.Bundle;
import bolts.Task;
import java.util.concurrent.Callable;
import java.util.concurrent.Executor;

/* JADX INFO: loaded from: classes5.dex */
class ParseSQLiteCursor implements Cursor {
    private Cursor cursor;
    private Executor executor;

    public static Cursor create(Cursor cursor, Executor executor) {
        return cursor;
    }

    private ParseSQLiteCursor(Cursor cursor, Executor executor) {
        this.cursor = cursor;
        this.executor = executor;
    }

    @Override // android.database.Cursor
    public int getCount() {
        return this.cursor.getCount();
    }

    @Override // android.database.Cursor
    public int getPosition() {
        return this.cursor.getPosition();
    }

    @Override // android.database.Cursor
    public boolean move(int i) {
        return this.cursor.move(i);
    }

    @Override // android.database.Cursor
    public boolean moveToPosition(int i) {
        return this.cursor.moveToPosition(i);
    }

    @Override // android.database.Cursor
    public boolean moveToFirst() {
        return this.cursor.moveToFirst();
    }

    @Override // android.database.Cursor
    public boolean moveToLast() {
        return this.cursor.moveToLast();
    }

    @Override // android.database.Cursor
    public boolean moveToNext() {
        return this.cursor.moveToNext();
    }

    @Override // android.database.Cursor
    public boolean moveToPrevious() {
        return this.cursor.moveToPrevious();
    }

    @Override // android.database.Cursor
    public boolean isFirst() {
        return this.cursor.isFirst();
    }

    @Override // android.database.Cursor
    public boolean isLast() {
        return this.cursor.isLast();
    }

    @Override // android.database.Cursor
    public boolean isBeforeFirst() {
        return this.cursor.isBeforeFirst();
    }

    @Override // android.database.Cursor
    public boolean isAfterLast() {
        return this.cursor.isAfterLast();
    }

    @Override // android.database.Cursor
    public int getColumnIndex(String str) {
        return this.cursor.getColumnIndex(str);
    }

    @Override // android.database.Cursor
    public int getColumnIndexOrThrow(String str) throws IllegalArgumentException {
        return this.cursor.getColumnIndexOrThrow(str);
    }

    @Override // android.database.Cursor
    public String getColumnName(int i) {
        return this.cursor.getColumnName(i);
    }

    @Override // android.database.Cursor
    public String[] getColumnNames() {
        return this.cursor.getColumnNames();
    }

    @Override // android.database.Cursor
    public int getColumnCount() {
        return this.cursor.getColumnCount();
    }

    @Override // android.database.Cursor
    public byte[] getBlob(int i) {
        return this.cursor.getBlob(i);
    }

    @Override // android.database.Cursor
    public String getString(int i) {
        return this.cursor.getString(i);
    }

    @Override // android.database.Cursor
    public void copyStringToBuffer(int i, CharArrayBuffer charArrayBuffer) {
        this.cursor.copyStringToBuffer(i, charArrayBuffer);
    }

    @Override // android.database.Cursor
    public short getShort(int i) {
        return this.cursor.getShort(i);
    }

    @Override // android.database.Cursor
    public int getInt(int i) {
        return this.cursor.getInt(i);
    }

    @Override // android.database.Cursor
    public long getLong(int i) {
        return this.cursor.getLong(i);
    }

    @Override // android.database.Cursor
    public float getFloat(int i) {
        return this.cursor.getFloat(i);
    }

    @Override // android.database.Cursor
    public double getDouble(int i) {
        return this.cursor.getDouble(i);
    }

    @Override // android.database.Cursor
    public int getType(int i) {
        return this.cursor.getType(i);
    }

    @Override // android.database.Cursor
    public boolean isNull(int i) {
        return this.cursor.isNull(i);
    }

    @Override // android.database.Cursor
    @Deprecated
    public void deactivate() {
        this.cursor.deactivate();
    }

    @Override // android.database.Cursor
    @Deprecated
    public boolean requery() {
        return this.cursor.requery();
    }

    @Override // android.database.Cursor, java.io.Closeable, java.lang.AutoCloseable
    public void close() {
        Task.call(new Callable<Void>() { // from class: com.parse.ParseSQLiteCursor.1
            @Override // java.util.concurrent.Callable
            public Void call() throws Exception {
                ParseSQLiteCursor.this.cursor.close();
                return null;
            }
        }, this.executor);
    }

    @Override // android.database.Cursor
    public boolean isClosed() {
        return this.cursor.isClosed();
    }

    @Override // android.database.Cursor
    public void registerContentObserver(ContentObserver contentObserver) {
        this.cursor.registerContentObserver(contentObserver);
    }

    @Override // android.database.Cursor
    public void unregisterContentObserver(ContentObserver contentObserver) {
        this.cursor.unregisterContentObserver(contentObserver);
    }

    @Override // android.database.Cursor
    public void registerDataSetObserver(DataSetObserver dataSetObserver) {
        this.cursor.registerDataSetObserver(dataSetObserver);
    }

    @Override // android.database.Cursor
    public void unregisterDataSetObserver(DataSetObserver dataSetObserver) {
        this.cursor.unregisterDataSetObserver(dataSetObserver);
    }

    @Override // android.database.Cursor
    public void setNotificationUri(ContentResolver contentResolver, Uri uri) {
        this.cursor.setNotificationUri(contentResolver, uri);
    }

    @Override // android.database.Cursor
    public Uri getNotificationUri() {
        return this.cursor.getNotificationUri();
    }

    @Override // android.database.Cursor
    public boolean getWantsAllOnMoveCalls() {
        return this.cursor.getWantsAllOnMoveCalls();
    }

    @Override // android.database.Cursor
    public Bundle getExtras() {
        return this.cursor.getExtras();
    }

    @Override // android.database.Cursor
    public Bundle respond(Bundle bundle) {
        return this.cursor.respond(bundle);
    }
}
