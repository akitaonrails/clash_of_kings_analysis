package sfs2x.client.requests.game;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.exceptions.SFSException;
import java.util.ArrayList;
import java.util.List;
import sfs2x.client.ISmartFox;
import sfs2x.client.entities.Room;
import sfs2x.client.exceptions.SFSValidationException;
import sfs2x.client.requests.BaseRequest;

/* JADX INFO: loaded from: classes7.dex */
public class JoinRoomInvitationRequest extends BaseRequest {
    private static final String KEY_AS_SPECT = "as";
    private static final String KEY_EXPIRY_SECONDS = "es";
    private static final String KEY_INVITED_NAMES = "in";
    private static final String KEY_OPTIONAL_PARAMS = "op";
    private static final String KEY_ROOM_ID = "r";
    private boolean asSpectator;
    private int expirySeconds;
    private List<String> invitedUserNames;
    private ISFSObject params;
    private Room targetRoom;

    public JoinRoomInvitationRequest(Room room, List<String> list) {
        this(room, list, null, 30, false);
    }

    public JoinRoomInvitationRequest(Room room, List<String> list, ISFSObject iSFSObject, int i) {
        this(room, list, iSFSObject, i, false);
    }

    public JoinRoomInvitationRequest(Room room, List<String> list, ISFSObject iSFSObject, int i, boolean z) {
        super(304);
        this.targetRoom = room;
        this.invitedUserNames = list;
        this.params = iSFSObject;
        this.expirySeconds = i;
        this.asSpectator = z;
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        ArrayList arrayList = new ArrayList();
        if (this.targetRoom == null) {
            arrayList.add("Missing target room");
        } else {
            List<String> list = this.invitedUserNames;
            if (list == null || list.size() < 1) {
                arrayList.add("No invitees list provided");
            }
        }
        if (!arrayList.isEmpty()) {
            throw new SFSValidationException("JoinRoomInvitationRequest request error", arrayList);
        }
    }

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) throws SFSException {
        this.sfso.putInt("r", this.targetRoom.getId());
        this.sfso.putUtfStringArray(KEY_INVITED_NAMES, this.invitedUserNames);
        this.sfso.putSFSObject(KEY_OPTIONAL_PARAMS, this.params);
        this.sfso.putInt("es", this.expirySeconds);
        this.sfso.putBool(KEY_AS_SPECT, this.asSpectator);
    }
}
