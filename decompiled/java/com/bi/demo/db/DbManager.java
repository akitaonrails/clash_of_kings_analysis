package com.bi.demo.db;

import android.content.Context;
import android.util.Log;
import com.bi.demo.bean.CacheDataDao;
import com.bi.demo.bean.CacheDataEntity;
import com.bi.demo.bean.NormalDataDao;
import com.bi.demo.bean.NormalDataEntity;
import com.bi.demo.mode.Config;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/* JADX INFO: loaded from: classes.dex */
public class DbManager {
    private static final String TAG = "BISDK.DbManager";
    private static ExecutorService dbService = Executors.newFixedThreadPool(4);
    public static DbManager manager;
    private CacheDataDao cacheDataDao;
    private int maxCount = 2000;
    private NormalDataDao normalDataDao;
    private int nowCount;

    static /* synthetic */ int access$004(DbManager dbManager) {
        int i = dbManager.nowCount + 1;
        dbManager.nowCount = i;
        return i;
    }

    static /* synthetic */ int access$006(DbManager dbManager) {
        int i = dbManager.nowCount - 1;
        dbManager.nowCount = i;
        return i;
    }

    static /* synthetic */ int access$020(DbManager dbManager, int i) {
        int i2 = dbManager.nowCount - i;
        dbManager.nowCount = i2;
        return i2;
    }

    public static DbManager getManager(Context activity) {
        if (manager == null) {
            synchronized (DbManager.class) {
                manager = new DbManager(activity);
            }
        }
        return manager;
    }

    private DbManager(Context activity) {
        this.nowCount = 0;
        this.normalDataDao = null;
        this.cacheDataDao = CacheDatabase.getDatabase(activity.getApplicationContext()).getCacheDataDao();
        this.normalDataDao = NormalDatabase.getDatabase(activity.getApplicationContext()).getNormalDataDao();
        this.nowCount = 0;
    }

    public synchronized void putNormalData(final NormalDataEntity normalData) {
        dbService.submit(new Runnable() { // from class: com.bi.demo.db.DbManager.1
            @Override // java.lang.Runnable
            public void run() {
                if (DbManager.this.nowCount <= DbManager.this.maxCount) {
                    try {
                        DbManager.access$004(DbManager.this);
                        DbManager.this.normalDataDao.putNormalDataEntity(normalData);
                        if (Config.debug) {
                            Log.i(DbManager.TAG, "nowCount:" + DbManager.this.nowCount);
                        }
                    } catch (Exception e) {
                        Log.e(DbManager.TAG, e.getMessage());
                    }
                }
            }
        });
    }

    public synchronized List<NormalDataEntity> getNormalDataList(final int count) throws ExecutionException, InterruptedException {
        return (List) dbService.submit(new Callable<List<NormalDataEntity>>() { // from class: com.bi.demo.db.DbManager.2
            @Override // java.util.concurrent.Callable
            public List<NormalDataEntity> call() throws Exception {
                ArrayList arrayList = new ArrayList();
                try {
                    return DbManager.this.normalDataDao.getNormalDataEntitys(count);
                } catch (Exception e) {
                    Log.e("BISDK DbManager", e.getMessage());
                    e.printStackTrace();
                    return arrayList;
                }
            }
        }).get();
    }

    public synchronized NormalDataEntity getNormalData(final String time) throws ExecutionException, InterruptedException {
        return (NormalDataEntity) dbService.submit(new Callable<NormalDataEntity>() { // from class: com.bi.demo.db.DbManager.3
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // java.util.concurrent.Callable
            public NormalDataEntity call() throws Exception {
                try {
                    NormalDataEntity normalDataEntity = DbManager.this.normalDataDao.getNormalDataEntity(time);
                    if (normalDataEntity != null) {
                        return normalDataEntity;
                    }
                    return null;
                } catch (Exception e) {
                    Log.e(DbManager.TAG, e.getMessage());
                    return null;
                }
            }
        }).get();
    }

    public synchronized void deleteNormalData(final NormalDataEntity data) {
        dbService.submit(new Runnable() { // from class: com.bi.demo.db.DbManager.4
            @Override // java.lang.Runnable
            public void run() {
                try {
                    DbManager.access$006(DbManager.this);
                    if (Config.debug) {
                        Log.i(DbManager.TAG, "nowCount:" + DbManager.this.nowCount);
                    }
                    DbManager.this.normalDataDao.delNormalDataEntity(data);
                } catch (Exception e) {
                    Log.e(DbManager.TAG, e.getMessage());
                }
            }
        });
    }

    public synchronized void deleteNormalDataList(final List<NormalDataEntity> list) {
        dbService.submit(new Runnable() { // from class: com.bi.demo.db.DbManager.5
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (DbManager.this.nowCount >= list.size()) {
                        DbManager.access$020(DbManager.this, list.size());
                    } else {
                        DbManager.this.nowCount = 0;
                    }
                    if (Config.debug) {
                        Log.i(DbManager.TAG, "deleteNormalDataList nowCount:" + DbManager.this.nowCount);
                    }
                    List list2 = list;
                    if (list2 != null) {
                        Iterator it = list2.iterator();
                        while (it.hasNext()) {
                            DbManager.this.normalDataDao.delNormalDataEntity((NormalDataEntity) it.next());
                        }
                    }
                } catch (Exception e) {
                    Log.e(DbManager.TAG, e.getMessage());
                }
            }
        });
    }

    public synchronized void putCacheDataEnity(final CacheDataEntity cacheDataEntity) {
        dbService.submit(new Runnable() { // from class: com.bi.demo.db.DbManager.6
            @Override // java.lang.Runnable
            public void run() {
                try {
                    DbManager.this.cacheDataDao.putCacheDataEnity(cacheDataEntity);
                } catch (Exception e) {
                    Log.e(DbManager.TAG, e.getMessage());
                }
            }
        });
    }

    public synchronized CacheDataEntity getCacheDataEnity(final String cacheId) throws ExecutionException, InterruptedException {
        return (CacheDataEntity) dbService.submit(new Callable<CacheDataEntity>() { // from class: com.bi.demo.db.DbManager.7
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // java.util.concurrent.Callable
            public CacheDataEntity call() throws Exception {
                try {
                    return DbManager.this.cacheDataDao.getCacheDataEnity(cacheId);
                } catch (Exception e) {
                    Log.e(DbManager.TAG, e.getMessage());
                    return null;
                }
            }
        }).get();
    }
}
