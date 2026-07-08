package sfs2x.client.controllers.system;

import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSEvent;

/* JADX INFO: loaded from: classes7.dex */
public class ResHandshake implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        HashMap map = new HashMap();
        map.put("message", iMessage.getContent());
        SFSEvent sFSEvent = new SFSEvent(SFSEvent.HANDSHAKE, map);
        iSmartFox.handleHandShake(sFSEvent);
        iSmartFox.dispatchEvent(sFSEvent);
    }
}
