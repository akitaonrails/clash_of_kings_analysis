package com.elex.chatservice.chat.knight;

import android.text.TextUtils;

/* JADX INFO: loaded from: classes.dex */
public class KnightTeamHelper {
    private static final String KNIGHT_TEAM_SUFFIX = "14_";

    public static boolean isKnightTeam(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return str.startsWith(KNIGHT_TEAM_SUFFIX);
    }

    public static String getKnightTeamRoomId(String str) {
        return KNIGHT_TEAM_SUFFIX + str;
    }

    public static String getKnightTeamChannelId(String str) {
        return (TextUtils.isEmpty(str) || !str.startsWith(KNIGHT_TEAM_SUFFIX)) ? str : str.substring(3);
    }
}
