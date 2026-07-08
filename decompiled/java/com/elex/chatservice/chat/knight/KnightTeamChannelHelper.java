package com.elex.chatservice.chat.knight;

import android.text.TextUtils;
import com.elex.chatservice.chat.knight.model.KnightRooms;
import com.elex.chatservice.chat.knight.model.MemberInfo;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.RoomInfoPush;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.JsonUtils;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: loaded from: classes.dex */
public class KnightTeamChannelHelper {
    private final ChatChannel channel;
    private KnightTeamMember member;

    public KnightTeamChannelHelper(ChatChannel chatChannel) {
        this.channel = chatChannel;
    }

    public void setTeamMember(String str) {
        this.member = (KnightTeamMember) JsonUtils.fromJson(str, KnightTeamMember.class);
    }

    public void setTeamMember(KnightRooms knightRooms) {
        KnightTeamMember knightTeamMember = new KnightTeamMember(knightRooms);
        this.member = knightTeamMember;
        this.channel.isMember = knightTeamMember.containsMember(UserManager.getInstance().getCurrentUserId());
    }

    public void setTeamMember(RoomInfoPush roomInfoPush) {
        KnightTeamMember knightTeamMember = new KnightTeamMember(roomInfoPush);
        this.member = knightTeamMember;
        this.channel.isMember = knightTeamMember.containsMember(UserManager.getInstance().getCurrentUserId());
    }

    public String getTeamMember() {
        return JsonUtils.toJson(this.member);
    }

    public String[] getTeamReceiveUserArray() {
        String currentUserId = UserManager.getInstance().getCurrentUserId();
        if (this.member != null && !TextUtils.isEmpty(currentUserId)) {
            if (this.member.team1Members.containsKey(currentUserId)) {
                return (String[]) this.member.team1Members.keySet().toArray(new String[this.member.team1Members.size()]);
            }
            if (this.member.team2Members.containsKey(currentUserId)) {
                return (String[]) this.member.team2Members.keySet().toArray(new String[this.member.team2Members.size()]);
            }
        }
        return new String[0];
    }

    private static class KnightTeamMember {
        private final Map<String, MemberInfo> team1Members;
        private final Map<String, MemberInfo> team2Members;

        public KnightTeamMember() {
            this.team1Members = new ConcurrentHashMap();
            this.team2Members = new ConcurrentHashMap();
        }

        public KnightTeamMember(KnightRooms knightRooms) {
            ConcurrentHashMap concurrentHashMap = new ConcurrentHashMap();
            this.team1Members = concurrentHashMap;
            ConcurrentHashMap concurrentHashMap2 = new ConcurrentHashMap();
            this.team2Members = concurrentHashMap2;
            concurrentHashMap.putAll(knightRooms.getTeam1Members());
            concurrentHashMap2.putAll(knightRooms.getTeam2Members());
        }

        public KnightTeamMember(RoomInfoPush roomInfoPush) {
            ConcurrentHashMap concurrentHashMap = new ConcurrentHashMap();
            this.team1Members = concurrentHashMap;
            ConcurrentHashMap concurrentHashMap2 = new ConcurrentHashMap();
            this.team2Members = concurrentHashMap2;
            concurrentHashMap.putAll(roomInfoPush.getTeam1Members());
            concurrentHashMap2.putAll(roomInfoPush.getTeam2Members());
        }

        public boolean containsMember(String str) {
            if (TextUtils.isEmpty(str)) {
                return false;
            }
            return this.team1Members.containsKey(str) || this.team2Members.containsKey(str);
        }
    }
}
