package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Room;

/* JADX INFO: loaded from: classes7.dex */
public class ResUserCountChange implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        Room roomById = iSmartFox.getRoomManager().getRoomById(content.getInt("r").intValue());
        if (roomById != null) {
            short sShortValue = content.getShort("uc").shortValue();
            short sShortValue2 = content.containsKey("sc") ? content.getShort("sc").shortValue() : (short) 0;
            roomById.setUserCount(sShortValue);
            roomById.setSpectatorCount(sShortValue2);
            map.put("room", roomById);
            map.put("uCount", Integer.valueOf(sShortValue));
            map.put("sCount", Integer.valueOf(sShortValue2));
            iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.USER_COUNT_CHANGE, map));
        }
    }
}
