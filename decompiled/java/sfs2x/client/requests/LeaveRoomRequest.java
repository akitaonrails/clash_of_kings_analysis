package sfs2x.client.requests;

import java.util.ArrayList;
import sfs2x.client.ISmartFox;
import sfs2x.client.entities.Room;
import sfs2x.client.exceptions.SFSValidationException;

/* JADX INFO: loaded from: classes7.dex */
public class LeaveRoomRequest extends BaseRequest {
    public static final String KEY_ROOM_ID = "r";
    private Room room;

    public LeaveRoomRequest(Room room) {
        super(14);
        this.room = room;
    }

    public LeaveRoomRequest() {
        this(null);
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        ArrayList arrayList = new ArrayList();
        if (iSmartFox.getJoinedRooms().size() < 1) {
            arrayList.add("You are not joined in any rooms");
        }
        if (!arrayList.isEmpty()) {
            throw new SFSValidationException("LeaveRoom request error", arrayList);
        }
    }

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
        if (this.room != null) {
            this.sfso.putInt("r", this.room.getId());
        }
    }
}
