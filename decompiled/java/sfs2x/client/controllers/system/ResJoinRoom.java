package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.SFSRoom;
import sfs2x.client.entities.User;
import sfs2x.client.entities.managers.IRoomManager;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.requests.JoinRoomRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResJoinRoom implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        IRoomManager roomManager = iSmartFox.getRoomManager();
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        iSmartFox.setJoining(false);
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            ISFSArray sFSArray = content.getSFSArray("r");
            ISFSArray sFSArray2 = content.getSFSArray(JoinRoomRequest.KEY_USER_LIST);
            Room roomFromSFSArray = SFSRoom.fromSFSArray(sFSArray);
            roomFromSFSArray.setRoomManager(iSmartFox.getRoomManager());
            Room roomReplaceRoom = roomManager.replaceRoom(roomFromSFSArray, roomManager.containsGroup(roomFromSFSArray.getGroupId()));
            for (int i = 0; i < sFSArray2.size(); i++) {
                ISFSArray sFSArray3 = sFSArray2.getSFSArray(i);
                User orCreateUser = systemController.getOrCreateUser(sFSArray3, true, roomReplaceRoom);
                orCreateUser.setPlayerId(sFSArray3.getShort(3).shortValue(), roomReplaceRoom);
                roomReplaceRoom.addUser(orCreateUser);
            }
            roomReplaceRoom.setJoined(true);
            iSmartFox.setLastJoinedRoom(roomReplaceRoom);
            map.put("room", roomReplaceRoom);
            iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_JOIN, map));
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_JOIN_ERROR, map));
    }
}
