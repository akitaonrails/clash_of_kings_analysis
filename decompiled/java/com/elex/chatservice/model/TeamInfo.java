package com.elex.chatservice.model;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.util.MathUtil;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class TeamInfo {
    private static final String TAG = "TeamInfo";
    private String banner;
    private int kingdom;
    private String name;
    private boolean teamMode;
    private String uid;
    private String uuid;

    public boolean isTeamMode() {
        return this.teamMode;
    }

    public String getUuid() {
        return this.uuid;
    }

    public String getBanner() {
        return this.banner;
    }

    public String getName() {
        return this.name;
    }

    public String getUid() {
        return this.uid;
    }

    public int getKingdom() {
        return this.kingdom;
    }

    public static TeamInfo parse(Map<String, Object> map) {
        TeamInfo teamInfo = new TeamInfo();
        try {
            if (map.containsKey("teamMode")) {
                boolean z = true;
                if (MathUtil.parseInt(map.get("teamMode").toString()) != 1) {
                    z = false;
                }
                teamInfo.teamMode = z;
            }
            if (map.containsKey("teamUuid")) {
                teamInfo.uuid = map.get("teamUuid").toString();
            }
            if (map.containsKey("teamBanner")) {
                teamInfo.banner = map.get("teamBanner").toString();
            }
            if (map.containsKey("teamName")) {
                teamInfo.name = map.get("teamName").toString();
            }
            if (map.containsKey("teamUid")) {
                teamInfo.uid = map.get("teamUid").toString();
            }
            if (map.containsKey("teamKingdom")) {
                teamInfo.kingdom = MathUtil.parseInt(map.get("teamKingdom").toString());
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "parse err:", e);
        }
        return teamInfo;
    }
}
