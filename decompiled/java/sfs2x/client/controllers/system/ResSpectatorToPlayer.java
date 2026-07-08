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
public class ResSpectatorToPlayer implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            int iIntValue = content.getInt("r").intValue();
            int iIntValue2 = content.getInt("u").intValue();
            short sShortValue = content.getShort("p").shortValue();
            User userById = iSmartFox.getUserManager().getUserById(iIntValue2);
            Room roomById = iSmartFox.getRoomManager().getRoomById(iIntValue);
            if (roomById == null) {
                iSmartFox.getLogger().warn("Room not found, ID:" + iIntValue + ", SpectatorToPlayer failed.");
                return;
            }
            if (userById != null) {
                if (userById.isJoinedInRoom(roomById)) {
                    userById.setPlayerId(sShortValue, roomById);
                    map.put("room", roomById);
                    map.put("user", userById);
                    map.put("playerId", Integer.valueOf(sShortValue));
                    iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.SPECTATOR_TO_PLAYER, map));
                    return;
                }
                iSmartFox.getLogger().warn("User: " + userById + " not joined in Room: " + roomById + ", SpectatorToPlayer failed.");
                return;
            }
            iSmartFox.getLogger().warn("User not found, ID:" + iIntValue2 + ", SpectatorToPlayer failed.");
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.SPECTATOR_TO_PLAYER_ERROR, map));
    }
}
