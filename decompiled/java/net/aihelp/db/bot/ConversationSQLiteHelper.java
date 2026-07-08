package net.aihelp.db.bot;

import android.content.Context;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import net.aihelp.config.AIHelpContext;
import net.aihelp.core.db.BaseSQLiteHelper;
import net.aihelp.core.db.DropAndCreateDatabaseHelper;
import net.aihelp.core.db.IDatabaseContract;
import net.aihelp.core.db.IMigrateContract;
import net.aihelp.db.bot.tables.ElvaBotTable;

/* JADX INFO: loaded from: classes6.dex */
public class ConversationSQLiteHelper extends BaseSQLiteHelper {
    private static final String CREATE_ELVA_TABLE = "CREATE TABLE elva_bot (_id INTEGER PRIMARY KEY AUTOINCREMENT, uid TEXT NOT NULL, app_id TEXT NOT NULL, app_server TEXT NOT NULL, time_stamp INTEGER UNIQUE,raw_response TEXT NOT NULL);";

    private ConversationSQLiteHelper(Context context, IDatabaseContract iDatabaseContract) {
        super(context, iDatabaseContract);
    }

    public static ConversationSQLiteHelper getInstance() {
        return LazyHolder.INSTANCE;
    }

    private static class LazyHolder {
        static final ConversationSQLiteHelper INSTANCE = new ConversationSQLiteHelper(AIHelpContext.getInstance().getContext().getApplicationContext(), new IDatabaseContract() { // from class: net.aihelp.db.bot.ConversationSQLiteHelper.LazyHolder.1
            @Override // net.aihelp.core.db.IDatabaseContract
            public int getDatabaseVersion() {
                return 1;
            }

            @Override // net.aihelp.core.db.IDatabaseContract
            public String getDatabaseName() {
                return "ConversationDatabase";
            }

            @Override // net.aihelp.core.db.IDatabaseContract
            public List<String> getCreateTableQueries() {
                return Collections.singletonList(ConversationSQLiteHelper.CREATE_ELVA_TABLE);
            }

            @Override // net.aihelp.core.db.IDatabaseContract
            public List<IMigrateContract> getMigratorsForUpgrade(int i) {
                ArrayList arrayList = new ArrayList();
                arrayList.add(new DropAndCreateDatabaseHelper(this));
                return arrayList;
            }

            @Override // net.aihelp.core.db.IDatabaseContract
            public List<String> getTableNames() {
                return Collections.singletonList(ElvaBotTable.TABLE_NAME);
            }

            @Override // net.aihelp.core.db.IDatabaseContract
            public String getTag() {
                return "AIHelp_DB_CONVERSATION";
            }
        });

        private LazyHolder() {
        }
    }
}
