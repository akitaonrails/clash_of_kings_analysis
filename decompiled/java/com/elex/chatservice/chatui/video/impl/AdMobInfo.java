package com.elex.chatservice.chatui.video.impl;

import android.text.TextUtils;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.chatui.log.SDKLog;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;

/* JADX INFO: loaded from: classes.dex */
public class AdMobInfo {
    private static final String TAG = "AdMobInfo";
    protected int duration;
    protected int height;
    protected String name;
    protected int width;

    public boolean isLandscape() {
        return this.width > this.height;
    }

    public int getDuration() {
        return this.duration;
    }

    public String toString() {
        return "AdMobInfo{name='" + this.name + "', width=" + this.width + ", height=" + this.height + ", duration=" + this.duration + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
    }

    public static AdMobInfo parse(String str) {
        int i;
        int iLastIndexOf;
        String[] strArrSplit;
        AdMobInfo adMobInfo = new AdMobInfo();
        try {
            if (TextUtils.isEmpty(str)) {
                return adMobInfo;
            }
            int length = str.length();
            int iLastIndexOf2 = str.lastIndexOf("/");
            if (iLastIndexOf2 >= 0 && iLastIndexOf2 <= (i = length - 1) && (iLastIndexOf = str.lastIndexOf(InstructionFileId.DOT)) >= 0 && iLastIndexOf <= i && iLastIndexOf >= iLastIndexOf2) {
                String strSubstring = str.substring(iLastIndexOf2 + 1, iLastIndexOf);
                if (!TextUtils.isEmpty(strSubstring) && (strArrSplit = strSubstring.split("&")) != null && strArrSplit.length != 0) {
                    for (String str2 : strArrSplit) {
                        String[] strArrSplit2 = str2.split("=");
                        if (strArrSplit2 != null && strArrSplit2.length == 2) {
                            if ("name".equals(strArrSplit2[0])) {
                                adMobInfo.name = strArrSplit2[1];
                            } else if (ViewHierarchyConstants.DIMENSION_WIDTH_KEY.equals(strArrSplit2[0])) {
                                adMobInfo.width = Integer.parseInt(strArrSplit2[1]);
                            } else if (ViewHierarchyConstants.DIMENSION_HEIGHT_KEY.equals(strArrSplit2[0])) {
                                adMobInfo.height = Integer.parseInt(strArrSplit2[1]);
                            } else if ("duration".equals(strArrSplit2[0])) {
                                adMobInfo.duration = Integer.parseInt(strArrSplit2[1]);
                            }
                        }
                    }
                    SDKLog.d(TAG, "parse info:" + adMobInfo);
                }
            }
            return adMobInfo;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse err:", e);
        }
        return adMobInfo;
    }
}
