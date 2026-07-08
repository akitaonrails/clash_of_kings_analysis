package com.google.android.gms.tagmanager;

import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteException;
import android.util.Log;
import com.elex.chatservice.model.db.DBDefinition;
import com.google.android.gms.common.util.Clock;
import com.google.android.gms.common.util.DefaultClock;
import com.google.android.gms.internal.gtm.zzgb;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import org.apache.http.cookie.ClientCookie;

/* JADX INFO: compiled from: com.google.android.gms:play-services-tagmanager-v4-impl@@18.0.2 */
/* JADX INFO: loaded from: classes5.dex */
final class zzbd implements zzaw {
    private static final String zza = String.format("CREATE TABLE IF NOT EXISTS %s ( '%s' INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, '%s' STRING NOT NULL, '%s' BLOB NOT NULL, '%s' INTEGER NOT NULL);", "datalayer", DBDefinition.MAIL_ID, "key", "value", ClientCookie.EXPIRES_ATTR);
    private final Executor zzb;
    private final Context zzc;
    private final zzbb zzd;
    private final Clock zze;

    public zzbd(Context context) {
        Clock defaultClock = DefaultClock.getInstance();
        ExecutorService executorServiceZza = zzgb.zza().zza(2);
        this.zzc = context;
        this.zze = defaultClock;
        this.zzb = executorServiceZza;
        this.zzd = new zzbb(this, context, "google_tagmanager.db");
    }

    static /* bridge */ /* synthetic */ List zzf(zzbd zzbdVar) {
        ObjectInputStream objectInputStream;
        try {
            zzbdVar.zzk(zzbdVar.zze.currentTimeMillis());
            SQLiteDatabase sQLiteDatabaseZzi = zzbdVar.zzi("Error opening database for loadSerialized.");
            ArrayList<zzbc> arrayList = new ArrayList();
            if (sQLiteDatabaseZzi != null) {
                Cursor cursorQuery = sQLiteDatabaseZzi.query("datalayer", new String[]{"key", "value"}, null, null, null, null, DBDefinition.MAIL_ID, null);
                while (cursorQuery.moveToNext()) {
                    try {
                        arrayList.add(new zzbc(cursorQuery.getString(0), cursorQuery.getBlob(1)));
                    } finally {
                        cursorQuery.close();
                    }
                }
            }
            ArrayList arrayList2 = new ArrayList();
            for (zzbc zzbcVar : arrayList) {
                String str = zzbcVar.zza;
                ByteArrayInputStream byteArrayInputStream = new ByteArrayInputStream(zzbcVar.zzb);
                ObjectInputStream objectInputStream2 = null;
                object = null;
                object = null;
                object = null;
                Object object = null;
                try {
                    objectInputStream = new ObjectInputStream(byteArrayInputStream);
                } catch (IOException unused) {
                    objectInputStream = null;
                } catch (ClassNotFoundException unused2) {
                    objectInputStream = null;
                } catch (Throwable th) {
                    th = th;
                }
                try {
                    object = objectInputStream.readObject();
                    try {
                        objectInputStream.close();
                    } catch (IOException unused3) {
                    }
                } catch (IOException unused4) {
                    if (objectInputStream != null) {
                        objectInputStream.close();
                    }
                } catch (ClassNotFoundException unused5) {
                    if (objectInputStream != null) {
                        objectInputStream.close();
                    }
                } catch (Throwable th2) {
                    th = th2;
                    objectInputStream2 = objectInputStream;
                    if (objectInputStream2 != null) {
                        try {
                            objectInputStream2.close();
                        } catch (IOException unused6) {
                            throw th;
                        }
                    }
                    byteArrayInputStream.close();
                    throw th;
                }
                byteArrayInputStream.close();
                arrayList2.add(new zzat(str, object));
            }
            return arrayList2;
        } finally {
            zzbdVar.zzj();
        }
    }

    static /* synthetic */ void zzg(zzbd zzbdVar, String str) {
        SQLiteDatabase sQLiteDatabaseZzi = zzbdVar.zzi("Error opening database for clearKeysWithPrefix.");
        try {
            if (sQLiteDatabaseZzi == null) {
                return;
            }
            zzdg.zzb.zzd("Cleared " + sQLiteDatabaseZzi.delete("datalayer", "key = ? OR key LIKE ?", new String[]{str, str + ".%"}) + " items");
        } catch (SQLiteException e) {
            Log.w("GoogleTagManager", "Error deleting entries with key prefix: " + str + " (" + e.toString() + ").");
        } finally {
            zzbdVar.zzj();
        }
    }

    private final SQLiteDatabase zzi(String str) {
        try {
            return this.zzd.getWritableDatabase();
        } catch (SQLiteException unused) {
            Log.w("GoogleTagManager", str);
            return null;
        }
    }

    private final void zzj() {
        try {
            this.zzd.close();
        } catch (SQLiteException unused) {
        }
    }

    private final void zzk(long j) {
        SQLiteDatabase sQLiteDatabaseZzi = zzi("Error opening database for deleteOlderThan.");
        if (sQLiteDatabaseZzi == null) {
            return;
        }
        try {
            zzdg.zzb.zzd("Deleted " + sQLiteDatabaseZzi.delete("datalayer", "expires <= ?", new String[]{Long.toString(j)}) + " expired items");
        } catch (SQLiteException unused) {
            Log.w("GoogleTagManager", "Error deleting old entries.");
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Removed duplicated region for block: B:25:0x004b A[Catch: all -> 0x0177, TRY_LEAVE, TryCatch #5 {all -> 0x0177, blocks: (B:4:0x0003, B:23:0x0046, B:25:0x004b, B:35:0x0093, B:60:0x0129, B:61:0x012c, B:46:0x00bb, B:48:0x00e4, B:51:0x00e8, B:53:0x00f0, B:54:0x010b, B:56:0x0111, B:62:0x012d, B:65:0x0138, B:66:0x013c, B:68:0x0142, B:15:0x0031, B:22:0x0042, B:76:0x0173, B:77:0x0176), top: B:90:0x0003, outer: #8, inners: #7 }] */
    /* JADX WARN: Removed duplicated region for block: B:35:0x0093 A[Catch: all -> 0x0177, PHI: r8
      0x0093: PHI (r8v13 android.database.Cursor) = (r8v12 android.database.Cursor), (r8v14 android.database.Cursor) binds: [B:44:0x00b8, B:34:0x0091] A[DONT_GENERATE, DONT_INLINE], TRY_ENTER, TRY_LEAVE, TryCatch #5 {all -> 0x0177, blocks: (B:4:0x0003, B:23:0x0046, B:25:0x004b, B:35:0x0093, B:60:0x0129, B:61:0x012c, B:46:0x00bb, B:48:0x00e4, B:51:0x00e8, B:53:0x00f0, B:54:0x010b, B:56:0x0111, B:62:0x012d, B:65:0x0138, B:66:0x013c, B:68:0x0142, B:15:0x0031, B:22:0x0042, B:76:0x0173, B:77:0x0176), top: B:90:0x0003, outer: #8, inners: #7 }] */
    /* JADX WARN: Removed duplicated region for block: B:60:0x0129 A[Catch: all -> 0x0177, TryCatch #5 {all -> 0x0177, blocks: (B:4:0x0003, B:23:0x0046, B:25:0x004b, B:35:0x0093, B:60:0x0129, B:61:0x012c, B:46:0x00bb, B:48:0x00e4, B:51:0x00e8, B:53:0x00f0, B:54:0x010b, B:56:0x0111, B:62:0x012d, B:65:0x0138, B:66:0x013c, B:68:0x0142, B:15:0x0031, B:22:0x0042, B:76:0x0173, B:77:0x0176), top: B:90:0x0003, outer: #8, inners: #7 }] */
    /* JADX WARN: Removed duplicated region for block: B:64:0x0137  */
    /* JADX WARN: Removed duplicated region for block: B:65:0x0138 A[Catch: all -> 0x0177, TryCatch #5 {all -> 0x0177, blocks: (B:4:0x0003, B:23:0x0046, B:25:0x004b, B:35:0x0093, B:60:0x0129, B:61:0x012c, B:46:0x00bb, B:48:0x00e4, B:51:0x00e8, B:53:0x00f0, B:54:0x010b, B:56:0x0111, B:62:0x012d, B:65:0x0138, B:66:0x013c, B:68:0x0142, B:15:0x0031, B:22:0x0042, B:76:0x0173, B:77:0x0176), top: B:90:0x0003, outer: #8, inners: #7 }] */
    /* JADX WARN: Removed duplicated region for block: B:76:0x0173 A[Catch: all -> 0x0177, TRY_ENTER, TryCatch #5 {all -> 0x0177, blocks: (B:4:0x0003, B:23:0x0046, B:25:0x004b, B:35:0x0093, B:60:0x0129, B:61:0x012c, B:46:0x00bb, B:48:0x00e4, B:51:0x00e8, B:53:0x00f0, B:54:0x010b, B:56:0x0111, B:62:0x012d, B:65:0x0138, B:66:0x013c, B:68:0x0142, B:15:0x0031, B:22:0x0042, B:76:0x0173, B:77:0x0176), top: B:90:0x0003, outer: #8, inners: #7 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final synchronized void zzl(java.util.List r19, long r20) {
        /*
            Method dump skipped, instruction units count: 383
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.tagmanager.zzbd.zzl(java.util.List, long):void");
    }

    @Override // com.google.android.gms.tagmanager.zzaw
    public final void zza(String str) {
        this.zzb.execute(new zzba(this, str));
    }

    @Override // com.google.android.gms.tagmanager.zzaw
    public final void zzb(zzav zzavVar) {
        this.zzb.execute(new zzaz(this, zzavVar));
    }

    @Override // com.google.android.gms.tagmanager.zzaw
    public final void zzc(List list, long j) throws Throwable {
        ObjectOutputStream objectOutputStream;
        ArrayList arrayList = new ArrayList();
        Iterator it = list.iterator();
        while (it.hasNext()) {
            zzat zzatVar = (zzat) it.next();
            String str = zzatVar.zza;
            Object obj = zzatVar.zzb;
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            ObjectOutputStream objectOutputStream2 = null;
            byteArray = null;
            byte[] byteArray = null;
            try {
                objectOutputStream = new ObjectOutputStream(byteArrayOutputStream);
                try {
                    objectOutputStream.writeObject(obj);
                    byteArray = byteArrayOutputStream.toByteArray();
                } catch (IOException unused) {
                    if (objectOutputStream != null) {
                    }
                    byteArrayOutputStream.close();
                    arrayList.add(new zzbc(str, byteArray));
                } catch (Throwable th) {
                    th = th;
                    objectOutputStream2 = objectOutputStream;
                    if (objectOutputStream2 != null) {
                        try {
                            objectOutputStream2.close();
                        } catch (IOException unused2) {
                            throw th;
                        }
                    }
                    byteArrayOutputStream.close();
                    throw th;
                }
            } catch (IOException unused3) {
                objectOutputStream = null;
            } catch (Throwable th2) {
                th = th2;
            }
            try {
                objectOutputStream.close();
                byteArrayOutputStream.close();
            } catch (IOException unused4) {
            }
            arrayList.add(new zzbc(str, byteArray));
        }
        this.zzb.execute(new zzay(this, arrayList, j));
    }
}
