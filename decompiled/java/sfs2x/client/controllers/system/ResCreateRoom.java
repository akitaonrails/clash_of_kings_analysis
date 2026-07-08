package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.SFSRoom;
import sfs2x.client.entities.managers.IRoomManager;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResCreateRoom implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            IRoomManager roomManager = iSmartFox.getRoomManager();
            Room roomFromSFSArray = SFSRoom.fromSFSArray(content.getSFSArray("r"));
            roomFromSFSArray.setRoomManager(iSmartFox.getRoomManager());
            roomManager.addRoom(roomFromSFSArray);
            map.put("room", roomFromSFSArray);
            iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_ADD, map));
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_CREATION_ERROR, map));
    }
}
