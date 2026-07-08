package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.ArrayList;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSBuddyEvent;
import sfs2x.client.entities.Buddy;
import sfs2x.client.entities.variables.BuddyVariable;
import sfs2x.client.entities.variables.SFSBuddyVariable;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.requests.buddylist.SetBuddyVariablesRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResSetBuddyVariables implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        boolean myOnlineState;
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            String utfString = content.getUtfString("bn");
            ISFSArray sFSArray = content.getSFSArray(SetBuddyVariablesRequest.KEY_BUDDY_VARS);
            Buddy buddyByName = iSmartFox.getBuddyManager().getBuddyByName(utfString);
            boolean zEquals = utfString.equals(iSmartFox.getMySelf().getName());
            ArrayList arrayList = new ArrayList();
            ArrayList arrayList2 = new ArrayList();
            for (int i = 0; i < sFSArray.size(); i++) {
                BuddyVariable buddyVariableFromSFSArray = SFSBuddyVariable.fromSFSArray(sFSArray.getSFSArray(i));
                arrayList2.add(buddyVariableFromSFSArray);
                arrayList.add(buddyVariableFromSFSArray.getName());
            }
            if (zEquals) {
                iSmartFox.getBuddyManager().setMyVariables(arrayList2);
                myOnlineState = true;
            } else {
                if (buddyByName == null) {
                    return;
                }
                buddyByName.setVariables(arrayList2);
                myOnlineState = iSmartFox.getBuddyManager().getMyOnlineState();
            }
            if (myOnlineState) {
                map.put("isItMe", Boolean.valueOf(zEquals));
                map.put("changedVars", arrayList);
                map.put("buddy", buddyByName);
                iSmartFox.dispatchEvent(new SFSBuddyEvent(SFSBuddyEvent.BUDDY_VARIABLES_UPDATE, map));
                return;
            }
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSBuddyEvent(SFSBuddyEvent.BUDDY_ERROR, map));
    }
}
