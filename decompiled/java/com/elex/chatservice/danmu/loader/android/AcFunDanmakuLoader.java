package com.elex.chatservice.danmu.loader.android;

import android.net.Uri;
import com.elex.chatservice.danmu.loader.ILoader;
import com.elex.chatservice.danmu.loader.IllegalDataException;
import com.elex.chatservice.danmu.parser.android.JSONSource;
import java.io.InputStream;

/* JADX INFO: loaded from: classes3.dex */
public class AcFunDanmakuLoader implements ILoader {
    private static volatile AcFunDanmakuLoader instance;
    private JSONSource dataSource;

    private AcFunDanmakuLoader() {
    }

    public static ILoader instance() {
        if (instance == null) {
            synchronized (AcFunDanmakuLoader.class) {
                if (instance == null) {
                    instance = new AcFunDanmakuLoader();
                }
            }
        }
        return instance;
    }

    @Override // com.elex.chatservice.danmu.loader.ILoader
    public JSONSource getDataSource() {
        return this.dataSource;
    }

    @Override // com.elex.chatservice.danmu.loader.ILoader
    public void load(String str) throws IllegalDataException {
        try {
            this.dataSource = new JSONSource(Uri.parse(str));
        } catch (Exception e) {
            throw new IllegalDataException(e);
        }
    }

    @Override // com.elex.chatservice.danmu.loader.ILoader
    public void load(InputStream inputStream) throws IllegalDataException {
        try {
            this.dataSource = new JSONSource(inputStream);
        } catch (Exception e) {
            throw new IllegalDataException(e);
        }
    }
}
