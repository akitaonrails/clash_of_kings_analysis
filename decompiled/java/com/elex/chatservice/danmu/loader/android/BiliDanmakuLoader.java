package com.elex.chatservice.danmu.loader.android;

import com.elex.chatservice.danmu.loader.ILoader;
import com.elex.chatservice.danmu.loader.IllegalDataException;
import com.elex.chatservice.danmu.parser.android.AndroidFileSource;
import java.io.InputStream;

/* JADX INFO: loaded from: classes3.dex */
public class BiliDanmakuLoader implements ILoader {
    private static BiliDanmakuLoader _instance;
    private AndroidFileSource dataSource;

    private BiliDanmakuLoader() {
    }

    public static BiliDanmakuLoader instance() {
        if (_instance == null) {
            _instance = new BiliDanmakuLoader();
        }
        return _instance;
    }

    @Override // com.elex.chatservice.danmu.loader.ILoader
    public void load(String str) throws IllegalDataException {
        try {
            this.dataSource = new AndroidFileSource(str);
        } catch (Exception e) {
            throw new IllegalDataException(e);
        }
    }

    @Override // com.elex.chatservice.danmu.loader.ILoader
    public void load(InputStream inputStream) {
        this.dataSource = new AndroidFileSource(inputStream);
    }

    @Override // com.elex.chatservice.danmu.loader.ILoader
    public AndroidFileSource getDataSource() {
        return this.dataSource;
    }
}
