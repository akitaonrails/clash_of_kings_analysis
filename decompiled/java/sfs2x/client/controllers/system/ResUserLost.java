package sfs2x.client.controllers.system;

import java.util.HashMap;
import java.util.List;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.User;

/* JADX INFO: loaded from: classes7.dex */
public class ResUserLost implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        User userById = iSmartFox.getUserManager().getUserById(iMessage.getContent().getInt("u").intValue());
        if (userById != null) {
            List<Room> userRooms = iSmartFox.getRoomManager().getUserRooms(userById);
            iSmartFox.getRoomManager().removeUser(userById);
            iSmartFox.getUserManager().removeUser(userById);
            for (Room room : userRooms) {
                HashMap map = new HashMap();
                map.put("user", userById);
                map.put("room", room);
                iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.USER_EXIT_ROOM, map));
            }
        }
    }
}
