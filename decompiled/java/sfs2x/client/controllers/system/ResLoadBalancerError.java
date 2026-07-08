package sfs2x.client.controllers.system;

import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSClusterEvent;

/* JADX INFO: loaded from: classes7.dex */
public class ResLoadBalancerError implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        iSmartFox.dispatchEvent(new SFSClusterEvent(SFSClusterEvent.LOAD_BALANCER_ERROR, new HashMap()));
    }
}
