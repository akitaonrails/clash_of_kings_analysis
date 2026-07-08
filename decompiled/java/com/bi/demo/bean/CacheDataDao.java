package com.bi.demo.bean;

import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public interface CacheDataDao {
    void delCacheDataEnity(CacheDataEntity entity);

    CacheDataEntity getCacheDataEnity(String cacheId);

    List<Long> putCacheDataEnity(CacheDataEntity... entity);

    int updateCacheDataEnity(CacheDataEntity entity);
}
