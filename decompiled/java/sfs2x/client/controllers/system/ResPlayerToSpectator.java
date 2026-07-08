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
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResPlayerToSpectator implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            int iIntValue = content.getInt("r").intValue();
            int iIntValue2 = content.getInt("u").intValue();
            User userById = iSmartFox.getUserManager().getUserById(iIntValue2);
            Room roomById = iSmartFox.getRoomManager().getRoomById(iIntValue);
            if (roomById == null) {
                iSmartFox.getLogger().warn("Room not found, ID:" + iIntValue + ", PlayerToSpectator failed.");
                return;
            }
            if (userById != null) {
                if (userById.isJoinedInRoom(roomById)) {
                    userById.setPlayerId(-1, roomById);
                    map.put("room", roomById);
                    map.put("user", userById);
                    iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.PLAYER_TO_SPECTATOR, map));
                    return;
                }
                iSmartFox.getLogger().warn("User: " + userById + " not joined in Room: " + roomById + ", PlayerToSpectator failed.");
                return;
            }
            iSmartFox.getLogger().warn("User not found, ID:" + iIntValue2 + ", PlayerToSpectator failed.");
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.PLAYER_TO_SPECTATOR_ERROR, map));
    }
}
