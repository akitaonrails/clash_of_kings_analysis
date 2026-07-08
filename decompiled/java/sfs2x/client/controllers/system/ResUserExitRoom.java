package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.User;

/* JADX INFO: loaded from: classes7.dex */
public class ResUserExitRoom implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        int iIntValue = content.getInt("r").intValue();
        int iIntValue2 = content.getInt("u").intValue();
        Room roomById = iSmartFox.getRoomManager().getRoomById(iIntValue);
        User userById = iSmartFox.getUserManager().getUserById(iIntValue2);
        if (roomById != null && userById != null) {
            roomById.removeUser(userById);
            iSmartFox.getUserManager().removeUser(userById);
            if (userById.isItMe() && roomById.isJoined()) {
                roomById.setJoined(false);
                if (iSmartFox.getJoinedRooms().size() == 0) {
                    iSmartFox.setLastJoinedRoom(null);
                }
                if (!roomById.isManaged()) {
                    iSmartFox.getRoomManager().removeRoom(roomById);
                }
            }
            map.put("user", userById);
            map.put("room", roomById);
            iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.USER_EXIT_ROOM, map));
            return;
        }
        iSmartFox.getLogger().warn("Failed to handle UserExit event. Room: " + roomById + ", User: " + userById);
    }
}
