package sfs2x.client.requests.cluster;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import sfs2x.client.requests.RoomSettings;

/* JADX INFO: loaded from: classes7.dex */
public class ClusterRoomSettings extends RoomSettings {
    private int invitationExpiryTime;
    private ISFSObject invitationParams;
    private List<?> invitedPlayers;
    private boolean isPublic;
    private int minPlayersToStartGame;
    private boolean notifyGameStarted;

    public ClusterRoomSettings(String str) {
        super(str);
        setGame(true);
        this.isPublic = true;
        this.minPlayersToStartGame = 2;
        this.invitationExpiryTime = 30;
        this.invitedPlayers = new ArrayList();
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

    public int getInvitationExpiryTime() {
        return this.invitationExpiryTime;
    }

    public boolean getNotifyGameStarted() {
        return this.notifyGameStarted;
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

    public void setInvitationExpiryTime(int i) {
        this.invitationExpiryTime = i;
    }

    public void setNotifyGameStarted(boolean z) {
        this.notifyGameStarted = z;
    }

    public void setInvitationParams(ISFSObject iSFSObject) {
        this.invitationParams = iSFSObject;
    }
}
