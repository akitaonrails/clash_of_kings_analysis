package net.aihelp.core.db;

import android.content.Context;
import android.database.sqlite.SQLiteDatabase;
import java.util.Iterator;
import java.util.List;
import net.aihelp.utils.ListUtil;

/* JADX INFO: loaded from: classes6.dex */
public class BaseSQLiteHelper extends LocaleIgnoredOpenHelper {
    private IDatabaseContract contract;
    private IDbMigrationListener listener;

    public interface IDbMigrationListener {
        void onDbMigrationFailed(MigrationType migrationType, String str);

        void onDbMigrationSuccess(MigrationType migrationType, String str);
    }

    public enum MigrationType {
        UPGRADE,
        DOWNGRADE
    }

    public BaseSQLiteHelper(Context context, IDatabaseContract iDatabaseContract) {
        super(context, iDatabaseContract.getDatabaseName(), null, iDatabaseContract.getDatabaseVersion());
        this.contract = iDatabaseContract;
    }

    public void setListener(IDbMigrationListener iDbMigrationListener) {
        this.listener = iDbMigrationListener;
    }

    @Override // android.database.sqlite.SQLiteOpenHelper
    public void onCreate(SQLiteDatabase sQLiteDatabase) {
        try {
            sQLiteDatabase.beginTransaction();
            createAllTables(sQLiteDatabase);
            sQLiteDatabase.setTransactionSuccessful();
            try {
                if (sQLiteDatabase.inTransaction()) {
                    sQLiteDatabase.endTransaction();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        } catch (Throwable th) {
            try {
                if (sQLiteDatabase.inTransaction()) {
                    sQLiteDatabase.endTransaction();
                }
            } catch (Exception e2) {
                e2.printStackTrace();
            }
            throw th;
        }
    }

    @Override // android.database.sqlite.SQLiteOpenHelper
    public void onUpgrade(SQLiteDatabase sQLiteDatabase, int i, int i2) {
        List<IMigrateContract> migratorsForUpgrade = this.contract.getMigratorsForUpgrade(i);
        if (ListUtil.isListEmpty(migratorsForUpgrade)) {
            return;
        }
        boolean zMigrate = migrate(sQLiteDatabase, migratorsForUpgrade, i);
        IDbMigrationListener iDbMigrationListener = this.listener;
        if (iDbMigrationListener != null) {
            if (zMigrate) {
                iDbMigrationListener.onDbMigrationSuccess(MigrationType.UPGRADE, this.contract.getDatabaseName());
            } else {
                iDbMigrationListener.onDbMigrationFailed(MigrationType.UPGRADE, this.contract.getDatabaseName());
            }
        }
    }

    @Override // android.database.sqlite.SQLiteOpenHelper
    public void onDowngrade(SQLiteDatabase sQLiteDatabase, int i, int i2) {
        boolean zDropAndCreateAllTables = dropAndCreateAllTables(sQLiteDatabase, true);
        IDbMigrationListener iDbMigrationListener = this.listener;
        if (iDbMigrationListener != null) {
            if (zDropAndCreateAllTables) {
                iDbMigrationListener.onDbMigrationSuccess(MigrationType.DOWNGRADE, this.contract.getDatabaseName());
            } else {
                iDbMigrationListener.onDbMigrationFailed(MigrationType.DOWNGRADE, this.contract.getDatabaseName());
            }
        }
    }

    private boolean dropAndCreateAllTables(SQLiteDatabase sQLiteDatabase, boolean z) {
        try {
            if (!sQLiteDatabase.isOpen()) {
                return true;
            }
            try {
                sQLiteDatabase.beginTransaction();
                dropAllTables(sQLiteDatabase);
                createAllTables(sQLiteDatabase);
                sQLiteDatabase.setTransactionSuccessful();
                return true;
            } catch (Exception e) {
                if (z) {
                    throw e;
                }
                try {
                    if (!sQLiteDatabase.inTransaction()) {
                        return false;
                    }
                    sQLiteDatabase.endTransaction();
                    return false;
                } catch (Exception e2) {
                    e2.printStackTrace();
                    return false;
                }
            }
        } finally {
            try {
                if (sQLiteDatabase.inTransaction()) {
                    sQLiteDatabase.endTransaction();
                }
            } catch (Exception e3) {
                e3.printStackTrace();
            }
        }
    }

    public boolean dropAndCreateAllTables(SQLiteDatabase sQLiteDatabase) {
        return dropAndCreateAllTables(sQLiteDatabase, false);
    }

    private void dropAllTables(SQLiteDatabase sQLiteDatabase) {
        Iterator<String> it = this.contract.getTableNames().iterator();
        while (it.hasNext()) {
            sQLiteDatabase.execSQL("DROP TABLE IF EXISTS " + it.next());
        }
    }

    private void createAllTables(SQLiteDatabase sQLiteDatabase) {
        Iterator<String> it = this.contract.getCreateTableQueries().iterator();
        while (it.hasNext()) {
            sQLiteDatabase.execSQL(it.next());
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:31:0x004c  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private boolean migrate(android.database.sqlite.SQLiteDatabase r2, java.util.List<net.aihelp.core.db.IMigrateContract> r3, int r4) {
        /*
            r1 = this;
            r4 = 1
            r2.beginTransaction()     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L3b
            java.util.Iterator r3 = r3.iterator()     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L3b
        L8:
            boolean r0 = r3.hasNext()     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L3b
            if (r0 == 0) goto L18
            java.lang.Object r0 = r3.next()     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L3b
            net.aihelp.core.db.IMigrateContract r0 = (net.aihelp.core.db.IMigrateContract) r0     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L3b
            r0.migrate(r2)     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L3b
            goto L8
        L18:
            r2.setTransactionSuccessful()     // Catch: java.lang.Throwable -> L2b java.lang.Exception -> L3b
            boolean r3 = r2.inTransaction()     // Catch: java.lang.Exception -> L25
            if (r3 == 0) goto L29
            r2.endTransaction()     // Catch: java.lang.Exception -> L25
            goto L29
        L25:
            r3 = move-exception
            r3.printStackTrace()
        L29:
            r3 = 1
            goto L4a
        L2b:
            r3 = move-exception
            boolean r4 = r2.inTransaction()     // Catch: java.lang.Exception -> L36
            if (r4 == 0) goto L3a
            r2.endTransaction()     // Catch: java.lang.Exception -> L36
            goto L3a
        L36:
            r2 = move-exception
            r2.printStackTrace()
        L3a:
            throw r3
        L3b:
            boolean r3 = r2.inTransaction()     // Catch: java.lang.Exception -> L45
            if (r3 == 0) goto L49
            r2.endTransaction()     // Catch: java.lang.Exception -> L45
            goto L49
        L45:
            r3 = move-exception
            r3.printStackTrace()
        L49:
            r3 = 0
        L4a:
            if (r3 != 0) goto L4f
            r1.dropAndCreateAllTables(r2, r4)
        L4f:
            return r3
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.core.db.BaseSQLiteHelper.migrate(android.database.sqlite.SQLiteDatabase, java.util.List, int):boolean");
    }

    public synchronized void clearDatabase() {
        try {
            dropAndCreateAllTables(getWritableDatabase());
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
