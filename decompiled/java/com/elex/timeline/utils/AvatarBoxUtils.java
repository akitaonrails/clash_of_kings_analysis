package com.elex.timeline.utils;

import android.app.Activity;
import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import android.widget.ImageView;
import com.bumptech.glide.Glide;
import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.model.HeadBox;
import com.google.firebase.database.DataSnapshot;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class AvatarBoxUtils {
    private static final String AVATAR_BOX_URL = "https://asset.cok.chat/%s/forum/image/%s";
    private static final String BOX_CHOICE_KEY = "preSelectBg";
    private static final String BOX_LIST_KEY = "list";
    private static final String TAG = "AvatarBoxUtils";
    private static String sBoxChoicePath;

    public static List<HeadBox> wrap(DataSnapshot dataSnapshot) {
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists()) {
                    LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf((int) dataSnapshot.getChildrenCount()));
                    ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                            if (BOX_CHOICE_KEY.equals(dataSnapshot2.getKey())) {
                                sBoxChoicePath = (String) dataSnapshot2.getValue(String.class);
                            }
                            if (BOX_LIST_KEY.equals(dataSnapshot2.getKey())) {
                                for (DataSnapshot dataSnapshot3 : dataSnapshot2.getChildren()) {
                                    if (dataSnapshot3 != null && dataSnapshot3.getValue() != null) {
                                        String key = dataSnapshot3.getKey();
                                        HeadBox headBox = (HeadBox) GsonUtil.fromJson(dataSnapshot3, HeadBox.class);
                                        if (headBox != null) {
                                            headBox.setBoxId(key);
                                            arrayList.add(headBox);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Collections.sort(arrayList, new HeadBoxComparator());
                    return arrayList;
                }
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
                return new ArrayList();
            }
        }
        throw new IllegalArgumentException("DataSnapshot is null or not exist!!!");
    }

    public static HashMap<String, String> wrapUserAvatarBoxs(String str, DataSnapshot dataSnapshot) {
        HashMap<String, String> map = new HashMap<>();
        if (dataSnapshot != null && dataSnapshot.exists()) {
            LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf((int) dataSnapshot.getChildrenCount()));
            for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                if (dataSnapshot2 != null && !TextUtils.isEmpty(dataSnapshot2.getKey())) {
                    map.put(dataSnapshot2.getKey(), str);
                }
            }
        }
        return map;
    }

    public static List<HeadBox> merger(List<HeadBox> list, HashMap<String, String> map) {
        if (list == null || list.isEmpty()) {
            return list;
        }
        ArrayList arrayList = new ArrayList(list.size());
        Iterator<HeadBox> it = list.iterator();
        while (it.hasNext()) {
            HeadBox next = it.next();
            if (next.isFree() || (map != null && map.containsKey(next.getBoxId()))) {
                next.setLock(false);
                arrayList.add(next);
                it.remove();
            }
        }
        ArrayList arrayList2 = new ArrayList(list.size());
        Collections.sort(arrayList, new HeadBoxComparator());
        Collections.sort(list, new HeadBoxComparator());
        arrayList2.addAll(arrayList);
        arrayList2.addAll(list);
        return arrayList2;
    }

    private static String getAvatarBoxUrl(Context context, String str) {
        return context.getPackageName().contains("inner") ? String.format(AVATAR_BOX_URL, FirebaseManager.APP_ID_TEST, str) : String.format(AVATAR_BOX_URL, FirebaseManager.APP_ID, str);
    }

    public static String getBoxChoicePath() {
        return sBoxChoicePath;
    }

    public static void load(Context context, ImageView imageView, String str) {
        if (context != null) {
            try {
                if ((context instanceof Activity) && ((Activity) context).isFinishing()) {
                    return;
                }
                Glide.with(context).load(getAvatarBoxUrl(context, str)).into(imageView);
            } catch (Exception e) {
                Log.e(TAG, "load error:", e);
            }
        }
    }

    private static class HeadBoxComparator implements Comparator<HeadBox> {
        private HeadBoxComparator() {
        }

        @Override // java.util.Comparator
        public int compare(HeadBox headBox, HeadBox headBox2) {
            if (headBox == null) {
                return headBox2 == null ? 0 : 1;
            }
            if (headBox2 == null) {
                return -1;
            }
            return headBox.getShowOrder() - headBox2.getShowOrder();
        }
    }
}
