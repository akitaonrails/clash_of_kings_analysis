package com.elex.timeline.view;

import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public interface IDataChangeList<T> {
    void OnFailed();

    void OnSuccess(ArrayList<T> arrayList);
}
