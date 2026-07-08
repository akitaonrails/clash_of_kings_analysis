package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Room;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.requests.ChangeRoomCapacityRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResChangeRoomCapacity implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            int iIntValue = content.getInt("r").intValue();
            Room roomById = iSmartFox.getRoomManager().getRoomById(iIntValue);
            if (roomById != null) {
                iSmartFox.getRoomManager().changeRoomCapacity(roomById, content.getInt("u").intValue(), content.getInt(ChangeRoomCapacityRequest.KEY_SPEC_SIZE).intValue());
                map.put("room", roomById);
                iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_CAPACITY_CHANGE, map));
                return;
            } else {
                iSmartFox.getLogger().warn("Room not found, ID:" + iIntValue + ", Room capacity change failed.");
                return;
            }
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_CAPACITY_CHANGE_ERROR, map));
    }
}
