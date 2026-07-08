package com.elex.chatservice.util;

import android.text.TextUtils;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserManager;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class RoomUtils {
    public static int getSecond(long j) {
        return String.valueOf(j).length() > 10 ? (int) (j / 1000) : (int) j;
    }

    public static String getMsgStr(int i, String str, String str2) {
        String[] strArrSplit;
        StringBuffer stringBuffer = new StringBuffer();
        if (TextUtils.isEmpty(str2)) {
            return "";
        }
        if (str2.contains(",")) {
            strArrSplit = str2.split(",");
        } else if (str2.contains(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR)) {
            strArrSplit = str2.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
        } else {
            strArrSplit = new String[]{str2};
        }
        String userNameStr = UserManager.getInstance().getUserNameStr(new String[]{str});
        switch (i) {
            case 101:
            case 102:
                List<String> uidArrExcludeSender = getUidArrExcludeSender(strArrSplit, str);
                stringBuffer.append(LanguageManager.getLangByKey(LanguageKeys.KEY_JOIN_GROUP, userNameStr, UserManager.getInstance().getUserNameStr((String[]) uidArrExcludeSender.toArray(new String[uidArrExcludeSender.size()]))));
                break;
            case 103:
                stringBuffer.append(LanguageManager.getLangByKey(LanguageKeys.KEY_REMOVE_GROUP, userNameStr, UserManager.getInstance().getUserNameStr(strArrSplit)));
                break;
            case 104:
                stringBuffer.append(userNameStr).append(LanguageManager.getLangByKey("105344"));
                break;
            case 105:
                stringBuffer.append(LanguageManager.getLangByKey(LanguageKeys.KEY_RENAME_GROUP, userNameStr, str2));
                break;
        }
        return stringBuffer.toString();
    }

    private static List<String> getUidArrExcludeSender(String[] strArr, String str) {
        ArrayList arrayList = new ArrayList();
        if (strArr == null) {
            return arrayList;
        }
        for (String str2 : strArr) {
            if (!TextUtils.isEmpty(str2) && !str2.equals(str)) {
                arrayList.add(str2);
            }
        }
        return arrayList;
    }

    public static ArrayList<String> getUidArr(String str) {
        String[] strArrSplit;
        ArrayList<String> arrayList = new ArrayList<>();
        if (TextUtils.isEmpty(str)) {
            return arrayList;
        }
        if (str.contains(",")) {
            strArrSplit = str.split(",");
        } else if (str.contains(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR)) {
            strArrSplit = str.split(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
        } else {
            strArrSplit = new String[]{str};
        }
        if (strArrSplit != null && strArrSplit.length > 0) {
            for (String str2 : strArrSplit) {
                arrayList.add(str2);
            }
        }
        return arrayList;
    }

    public static ArrayList<String> addUidsToArr(ArrayList<String> arrayList, ArrayList<String> arrayList2) {
        if (arrayList == null || arrayList2 == null) {
            return new ArrayList<>();
        }
        for (int i = 0; i < arrayList2.size(); i++) {
            if (!TextUtils.isEmpty(arrayList2.get(i)) && !arrayList.contains(arrayList2.get(i))) {
                arrayList.add(arrayList2.get(i));
            }
        }
        return arrayList;
    }

    public static ArrayList<String> removeUidsFromArr(ArrayList<String> arrayList, ArrayList<String> arrayList2) {
        if (arrayList == null || arrayList2 == null) {
            return new ArrayList<>();
        }
        int size = arrayList2.size();
        while (true) {
            size--;
            if (size <= -1) {
                return arrayList;
            }
            if (!TextUtils.isEmpty(arrayList2.get(size)) && arrayList.contains(arrayList2.get(size))) {
                arrayList.remove(arrayList2.get(size));
            }
        }
    }

    public static ArrayList<String> removeDuplicate(ArrayList<String> arrayList) {
        ArrayList<String> arrayList2 = new ArrayList<>();
        if (arrayList != null && arrayList.size() != 0) {
            arrayList2.addAll(new HashSet(arrayList));
        }
        return arrayList2;
    }
}
