package org.cocos2dx.ext;

import java.util.HashMap;

/* JADX INFO: loaded from: classes7.dex */
public class GameSwitchConstants {
    public static final String ADJUST_SWITCH = "bi_adjust_open";
    public static final String ADJUST_SWITCH_ENABLE_THIRD_PARTY_SHARING = "bi_adjust_enable_third_party_sharing";
    public static final String CATAPPULT_PAYMENT_FIX = "catappult_payment_fix";
    static final HashMap<String, Boolean> GAME_DEFAULT;
    public static final String SOBOT_ENABLE = "use_zhichi_help";

    static {
        HashMap<String, Boolean> map = new HashMap<>();
        GAME_DEFAULT = map;
        map.put(ADJUST_SWITCH, false);
        map.put(ADJUST_SWITCH_ENABLE_THIRD_PARTY_SHARING, true);
        map.put(CATAPPULT_PAYMENT_FIX, false);
        map.put(SOBOT_ENABLE, true);
    }
}
