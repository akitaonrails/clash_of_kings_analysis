package com.elex.chatservice.danmu.loader;

import com.elex.chatservice.danmu.parser.IDataSource;
import java.io.InputStream;

/* JADX INFO: loaded from: classes3.dex */
public interface ILoader {
    IDataSource<?> getDataSource();

    void load(InputStream inputStream) throws IllegalDataException;

    void load(String str) throws IllegalDataException;
}
