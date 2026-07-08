package sfs2x.client.requests.game;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import sfs2x.client.entities.match.MatchExpression;
import sfs2x.client.requests.RoomSettings;

/* JADX INFO: loaded from: classes7.dex */
public class SFSGameSettings extends RoomSettings {
    private int invitationExpiryTime;
    private ISFSObject invitationParams;
    private List<?> invitedPlayers;
    private boolean isPublic;
    private boolean leaveJoinedLastRoom;
    private int minPlayersToStartGame;
    private boolean notifyGameStarted;
    private MatchExpression playerMatchExpression;
    private List<String> searchableRooms;
    private MatchExpression spectatorMatchExpression;

    public SFSGameSettings(String str) {
        super(str);
        this.isPublic = true;
        this.minPlayersToStartGame = 2;
        this.invitationExpiryTime = 15;
        this.leaveJoinedLastRoom = true;
        this.invitedPlayers = new ArrayList();
        this.searchableRooms = new ArrayList();
    }

    public boolean isPublic() {
        return this.isPublic;
    }

    public int getMinPlayersToStartGame() {
        return this.minPlayersToStartGame;
    }

    public List<?> getInvitedPlayers() {
        return Collections.unmodifiableList(this.invitedPlayers);
    }

    public List<String> getSearchableRooms() {
        return Collections.unmodifiableList(this.searchableRooms);
    }

    public int getInvitationExpiryTime() {
        return this.invitationExpiryTime;
    }

    public boolean getLeaveLastJoinedRoom() {
        return this.leaveJoinedLastRoom;
    }

    public boolean getNotifyGameStarted() {
        return this.notifyGameStarted;
    }

    public MatchExpression getPlayerMatchExpression() {
        return this.playerMatchExpression;
    }

    public MatchExpression getSpectatorMatchExpression() {
        return this.spectatorMatchExpression;
    }

    public ISFSObject getInvitationParams() {
        return this.invitationParams;
    }

    public void setPublic(boolean z) {
        this.isPublic = z;
    }

    public void setMinPlayersToStartGame(int i) {
        this.minPlayersToStartGame = i;
    }

    public void setInvitedPlayers(List<?> list) {
        this.invitedPlayers = new ArrayList(list);
    }

    public void setSearchableRooms(List<String> list) {
        this.searchableRooms = new ArrayList(list);
    }

    public void setInvitationExpiryTime(int i) {
        this.invitationExpiryTime = i;
    }

    public void setLeaveLastJoinedRoom(boolean z) {
        this.leaveJoinedLastRoom = z;
    }

    public void setNotifyGameStarted(boolean z) {
        this.notifyGameStarted = z;
    }

    public void setPlayerMatchExpression(MatchExpression matchExpression) {
        this.playerMatchExpression = matchExpression;
    }

    public void setSpectatorMatchExpression(MatchExpression matchExpression) {
        this.spectatorMatchExpression = matchExpression;
    }

    public void setInvitationParams(ISFSObject iSFSObject) {
        this.invitationParams = iSFSObject;
    }
}
