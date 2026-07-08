package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSBuddyEvent;
import sfs2x.client.entities.Buddy;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResRemoveBuddy implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            String utfString = content.getUtfString("bn");
            Buddy buddyRemoveBuddyByName = iSmartFox.getBuddyManager().removeBuddyByName(utfString);
            if (buddyRemoveBuddyByName != null) {
                map.put("buddy", buddyRemoveBuddyByName);
                iSmartFox.dispatchEvent(new SFSBuddyEvent(SFSBuddyEvent.BUDDY_REMOVE, map));
                return;
            } else {
                iSmartFox.getLogger().warn("RemoveBuddy failed, buddy not found: " + utfString);
                return;
            }
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSBuddyEvent(SFSBuddyEvent.BUDDY_ERROR, map));
    }
}
