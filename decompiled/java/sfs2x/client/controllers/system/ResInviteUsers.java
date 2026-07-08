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
import sfs2x.client.entities.invitation.SFSInvitation;

/* JADX INFO: loaded from: classes7.dex */
public class ResInviteUsers implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        User userFromSFSArray;
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (content.containsKey("ui")) {
            userFromSFSArray = iSmartFox.getUserManager().getUserById(content.getInt("ui").intValue());
        } else {
            userFromSFSArray = SFSUser.fromSFSArray(content.getSFSArray("u"));
        }
        short sShortValue = content.getShort("t").shortValue();
        int iIntValue = content.getInt("ii").intValue();
        SFSInvitation sFSInvitation = new SFSInvitation(userFromSFSArray, iSmartFox.getMySelf(), sShortValue, content.getSFSObject("p"));
        sFSInvitation.setId(iIntValue);
        map.put(SFSEvent.INVITATION, sFSInvitation);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.INVITATION, map));
    }
}
