package com.elex.chatservice.model;

import android.content.Context;
import com.elex.chatservice.controller.DanmuManager;
import com.elex.chatservice.danmu.controller.IDanmakuView;
import com.elex.chatservice.danmu.model.BaseDanmaku;
import com.elex.chatservice.danmu.model.android.Danmakus;
import com.elex.chatservice.danmu.parser.BaseDanmakuParser;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class DragonDanmuParser extends BaseDanmakuParser {
    private Context context;
    private IDanmakuView mDanmakuView;

    public DragonDanmuParser(IDanmakuView iDanmakuView, Context context) {
        this.mDanmakuView = iDanmakuView;
        this.context = context;
    }

    @Override // com.elex.chatservice.danmu.parser.BaseDanmakuParser
    public Danmakus parse() {
        List<DanmuInfo> danmuData = DanmuManager.getInstance().getDanmuData();
        if (danmuData == null) {
            return null;
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "size", Integer.valueOf(danmuData.size()));
        Danmakus danmakus = new Danmakus();
        for (DanmuInfo danmuInfo : danmuData) {
            if (danmuInfo != null) {
                BaseDanmaku baseDanmakuCreateDanmaku = this.mContext.mDanmakuFactory.createDanmaku(1, this.mContext);
                IDanmakuView iDanmakuView = this.mDanmakuView;
                if (iDanmakuView != null) {
                    baseDanmakuCreateDanmaku.setTime(iDanmakuView.getCurrentTime() + 1000);
                }
                if (this.context != null) {
                    baseDanmakuCreateDanmaku.textSize = ScaleUtil.sp2px(r5, 18.0f);
                    baseDanmakuCreateDanmaku.padding = ScaleUtil.dip2px(this.context, 5.0f);
                } else {
                    baseDanmakuCreateDanmaku.textSize = (int) ((getDisplayer().getDensity() * 18.0f) + 0.5f);
                    baseDanmakuCreateDanmaku.padding = (int) ((getDisplayer().getDensity() * 5.0f) + 0.5f);
                }
                baseDanmakuCreateDanmaku.textColor = danmuInfo.getColor();
                baseDanmakuCreateDanmaku.text = danmuInfo.getText();
                baseDanmakuCreateDanmaku.priority = (byte) 1;
                baseDanmakuCreateDanmaku.isLive = true;
                if (danmuInfo.isSelf()) {
                    baseDanmakuCreateDanmaku.borderColor = -16711936;
                }
                danmakus.addItem(baseDanmakuCreateDanmaku);
            }
        }
        return danmakus;
    }
}
