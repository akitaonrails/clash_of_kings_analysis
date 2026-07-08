package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResSubscribeRoomGroup implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            String utfString = content.getUtfString("g");
            ISFSArray sFSArray = content.getSFSArray("rl");
            if (iSmartFox.getRoomManager().containsGroup(utfString)) {
                iSmartFox.getLogger().warn("SubscribeGroup Error. Group:" + utfString + "already subscribed!");
            }
            iSmartFox.getRoomManager().addGroup(utfString);
            systemController.populateRoomList(sFSArray);
            map.put("groupId", utfString);
            map.put("newRooms", iSmartFox.getRoomManager().getRoomListFromGroup(utfString));
            iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_GROUP_SUBSCRIBE, map));
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_GROUP_SUBSCRIBE_ERROR, map));
    }
}
