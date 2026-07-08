package com.bi.demo.bean;

import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public interface NormalDataDao {
    void delNormalDataEntity(NormalDataEntity entity);

    List<NormalDataEntity> getAllNormalDataEntity();

    NormalDataEntity getNormalDataEntity(String recordTime);

    List<NormalDataEntity> getNormalDataEntitys(int count);

    List<Long> putNormalDataEntity(NormalDataEntity... entitys);

    int updateNormalDataEntity(NormalDataEntity entity);
}
