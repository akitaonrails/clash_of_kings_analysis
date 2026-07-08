package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSBuddyEvent;
import sfs2x.client.entities.Buddy;
import sfs2x.client.entities.variables.ReservedBuddyVariables;
import sfs2x.client.entities.variables.SFSBuddyVariable;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.requests.buddylist.GoOnlineRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResGoOnline implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            String utfString = content.getUtfString("bn");
            Buddy buddyByName = iSmartFox.getBuddyManager().getBuddyByName(utfString);
            boolean zEquals = utfString.equals(iSmartFox.getMySelf().getName());
            byte bByteValue = content.getByte(GoOnlineRequest.KEY_ONLINE).byteValue();
            boolean myOnlineState = true;
            boolean z = bByteValue == 0;
            if (zEquals) {
                if (iSmartFox.getBuddyManager().getMyOnlineState() != z) {
                    iSmartFox.getLogger().warn("Unexpected: MyOnlineState is not in synch with the server. Resynching: " + z);
                    iSmartFox.getBuddyManager().setMyOnlineState(z);
                }
            } else if (buddyByName != null) {
                buddyByName.setId(content.getInt(GoOnlineRequest.KEY_BUDDY_ID).intValue());
                buddyByName.setVariable(new SFSBuddyVariable(ReservedBuddyVariables.BV_ONLINE, Boolean.valueOf(z)));
                if (bByteValue == 2) {
                    buddyByName.clearVolatileVariables();
                }
                myOnlineState = iSmartFox.getBuddyManager().getMyOnlineState();
            } else {
                iSmartFox.getLogger().warn("GoOnline error, buddy not found: " + utfString + ", in local BuddyList.");
                return;
            }
            if (myOnlineState) {
                map.put("buddy", buddyByName);
                map.put("isItMe", Boolean.valueOf(zEquals));
                iSmartFox.dispatchEvent(new SFSBuddyEvent(SFSBuddyEvent.BUDDY_ONLINE_STATE_UPDATE, map));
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
