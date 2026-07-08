package sfs2x.client.controllers.system;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.SFSUser;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.requests.LoginRequest;
import sfs2x.client.util.SFSErrorCodes;

/* JADX INFO: loaded from: classes7.dex */
public class ResLogin implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        String utfString;
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        if (!content.containsKey(BaseRequest.KEY_ERROR_CODE)) {
            systemController.populateRoomList(content.getSFSArray("rl"));
            iSmartFox.setMySelf(new SFSUser(content.getInt("id").intValue(), content.getUtfString(LoginRequest.KEY_USER_NAME), true));
            iSmartFox.getMySelf().setUserManager(iSmartFox.getUserManager());
            iSmartFox.getMySelf().setPrivilegeId(content.getShort(LoginRequest.KEY_PRIVILEGE_ID).shortValue());
            iSmartFox.getUserManager().addUser(iSmartFox.getMySelf());
            iSmartFox.setReconnectionSeconds(content.getShort("rs").shortValue());
            iSmartFox.getMySelf().setPrivilegeId(content.getShort(LoginRequest.KEY_PRIVILEGE_ID).shortValue());
            ISFSObject sFSObject = content.getSFSObject("p");
            if (sFSObject != null && (utfString = sFSObject.getUtfString("_sid")) != null) {
                iSmartFox.setNodeId(utfString);
            }
            map.put("zone", content.getUtfString("zn"));
            map.put("user", iSmartFox.getMySelf());
            map.put("data", content.getSFSObject("p"));
            SFSEvent sFSEvent = new SFSEvent("login", map);
            iSmartFox.handleLogin(sFSEvent);
            iSmartFox.dispatchEvent(sFSEvent);
            return;
        }
        Short sh = content.getShort(BaseRequest.KEY_ERROR_CODE);
        map.put("errorMessage", SFSErrorCodes.getErrorMessage(sh.shortValue(), content.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS).toArray()));
        map.put("errorCode", sh);
        iSmartFox.dispatchEvent(new SFSEvent(SFSEvent.LOGIN_ERROR, map));
    }
}
