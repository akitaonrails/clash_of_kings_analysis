package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.SFSUser;
import sfs2x.client.entities.User;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResInvitationReply implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        User userFromSFSArray;
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            if (content.containsKey("ui")) {
                userFromSFSArray = iSmartFox.getUserManager().getUserById(content.getInt("ui").intValue());
            } else {
                userFromSFSArray = SFSUser.fromSFSArray(content.getSFSArray("u"));
            }
            byte bByteValue = content.getByte("ri").byteValue();
            ISFSObject sFSObject = content.getSFSObject("p");
            map.put("invitee", userFromSFSArray);
            map.put("reply", Integer.valueOf(bByteValue));
            map.put("data", sFSObject);
            iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.INVITATION_REPLY, map));
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.INVITATION_REPLY_ERROR, map));
    }
}
