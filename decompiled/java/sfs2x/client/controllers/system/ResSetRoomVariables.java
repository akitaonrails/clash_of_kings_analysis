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
import sfs2x.client.entities.variables.RoomVariable;
import sfs2x.client.entities.variables.SFSRoomVariable;

/* JADX INFO: loaded from: classes7.dex */
public class ResSetRoomVariables implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        int iIntValue = content.getInt("r").intValue();
        ISFSArray sFSArray = content.getSFSArray("vl");
        Room roomById = iSmartFox.getRoomManager().getRoomById(iIntValue);
        ArrayList arrayList = new ArrayList();
        if (roomById != null) {
            for (int i = 0; i < sFSArray.size(); i++) {
                RoomVariable roomVariableFromSFSArray = SFSRoomVariable.fromSFSArray(sFSArray.getSFSArray(i));
                roomById.setVariable(roomVariableFromSFSArray);
                arrayList.add(roomVariableFromSFSArray.getName());
            }
            map.put("changedVars", arrayList);
            map.put("room", roomById);
            iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.ROOM_VARIABLES_UPDATE, map));
            return;
        }
        iSmartFox.getLogger().warn("RoomVariablesUpdate, unknown Room id = " + iIntValue);
    }
}
