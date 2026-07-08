package net.aihelp.core.db;

import java.util.List;

/* JADX INFO: loaded from: classes6.dex */
public interface IDatabaseContract {
    List<String> getCreateTableQueries();

    String getDatabaseName();

    int getDatabaseVersion();

    List<IMigrateContract> getMigratorsForUpgrade(int i);

    List<String> getTableNames();

    String getTag();
}
