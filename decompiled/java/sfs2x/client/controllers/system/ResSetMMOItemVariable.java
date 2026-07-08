package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import java.util.LinkedList;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.IMMOItem;
import sfs2x.client.entities.MMORoom;
import sfs2x.client.entities.variables.IMMOItemVariable;
import sfs2x.client.entities.variables.MMOItemVariable;

/* JADX INFO: loaded from: classes7.dex */
public class ResSetMMOItemVariable implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        IMMOItem mMOItem;
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        int iIntValue = content.getInt("r").intValue();
        int iIntValue2 = content.getInt("i").intValue();
        ISFSArray sFSArray = content.getSFSArray("v");
        MMORoom mMORoom = (MMORoom) iSmartFox.getRoomManager().getRoomById(iIntValue);
        LinkedList linkedList = new LinkedList();
        if (mMORoom == null || (mMOItem = mMORoom.getMMOItem(iIntValue2)) == null) {
            return;
        }
        for (int i = 0; i < sFSArray.size(); i++) {
            IMMOItemVariable iMMOItemVariableFromSFSArray = MMOItemVariable.fromSFSArray(sFSArray.getSFSArray(i));
            mMOItem.setVariable(iMMOItemVariableFromSFSArray);
            linkedList.add(iMMOItemVariableFromSFSArray.getName());
        }
        map.put("changedVars", linkedList);
        map.put("mmoItem", mMOItem);
        map.put("room", mMORoom);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.MMOITEM_VARIABLES_UPDATE, map));
    }
}
