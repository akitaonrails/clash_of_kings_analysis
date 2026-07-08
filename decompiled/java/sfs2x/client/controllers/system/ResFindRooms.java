package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.ArrayList;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.SFSRoom;

/* JADX INFO: loaded from: classes7.dex */
public class ResFindRooms implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        ISFSArray sFSArray = content.getSFSArray("fr");
        ArrayList arrayList = new ArrayList();
        for (int i = 0; i < sFSArray.size(); i++) {
            Room roomFromSFSArray = SFSRoom.fromSFSArray(sFSArray.getSFSArray(i));
            Room roomById = iSmartFox.getRoomManager().getRoomById(roomFromSFSArray.getId());
            if (roomById != null) {
                roomFromSFSArray.setJoined(roomById.isJoined());
            }
            arrayList.add(roomFromSFSArray);
        }
        map.put("rooms", arrayList);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_FIND_RESULT, map));
    }
}
