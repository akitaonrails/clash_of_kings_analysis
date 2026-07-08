package com.amazon.identity.auth.device.dataobject;

import android.content.ContentValues;
import android.content.Context;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.amazon.identity.auth.device.datastore.AbstractDataSource;
import com.amazon.identity.auth.device.datastore.EncryptionException;
import com.amazon.identity.auth.map.device.utils.MAPLog;

/* JADX INFO: loaded from: classes.dex */
public abstract class AbstractDataObject {
    public static final int NON_EXISTENT_ROW = -1;
    private long rowId = -1;
    private String TAG = "AbstractDataObject";

    public abstract boolean equals(Object obj);

    public abstract <K extends AbstractDataObject> AbstractDataSource<K> getDataSource(Context context);

    public abstract ContentValues getValuesForInsert(Context context) throws EncryptionException;

    public long getRowId() {
        return this.rowId;
    }

    public void setRowId(long j) {
        this.rowId = j;
    }

    public long insert(Context context) {
        return getDataSource(context).insertRow(this, context);
    }

    public boolean update(Context context) {
        try {
            return getDataSource(context).updateRow(getRowId(), getValuesForInsert(context));
        } catch (EncryptionException e) {
            MAPLog.e(this.TAG, "Update failed", e);
            return false;
        }
    }

    public boolean insertOrUpdate(Context context) {
        if (getRowId() == -1) {
            return insert(context) != -1;
        }
        return update(context);
    }

    public boolean delete(Context context) {
        boolean zDeleteRow = getDataSource(context).deleteRow(getRowId());
        if (zDeleteRow) {
            setRowId(-1L);
        }
        return zDeleteRow;
    }

    public String toString() {
        try {
            return "rowid = " + getRowId() + AESEncryptionHelper.SEPARATOR + getValuesForInsert(null).toString();
        } catch (EncryptionException unused) {
            return "rowid = " + getRowId() + " | toString failed";
        }
    }

    protected boolean areObjectsEqual(Object obj, Object obj2) {
        if (obj == null || obj2 == null) {
            return false;
        }
        return obj.equals(obj2);
    }
}
