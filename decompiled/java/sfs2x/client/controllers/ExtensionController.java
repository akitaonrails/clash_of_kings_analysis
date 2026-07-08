package sfs2x.client.controllers;

import com.facebook.internal.NativeProtocol;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.BaseController;
import sfs2x.client.bitswarm.BitSwarmClient;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.core.SFSEvent;

/* JADX INFO: loaded from: classes7.dex */
public class ExtensionController extends BaseController {
    public static final String KEY_CMD = "c";
    public static final String KEY_PARAMS = "p";
    public static final String KEY_ROOM = "r";
    private BitSwarmClient bitSwarm;
    private ISmartFox sfs;

    public ExtensionController(ISmartFox iSmartFox) {
        this.sfs = iSmartFox;
    }

    public ExtensionController(BitSwarmClient bitSwarmClient) {
        this.bitSwarm = bitSwarmClient;
        this.sfs = bitSwarmClient.getSfs();
    }

    @Override // sfs2x.client.bitswarm.BaseController, sfs2x.client.bitswarm.IController
    public void handleMessage(IMessage iMessage) {
        if (this.sfs.isDebug()) {
            this.log.info(iMessage.toString());
        }
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        map.put("cmd", content.getUtfString("c"));
        map.put(NativeProtocol.WEB_DIALOG_PARAMS, content.getSFSObject("p"));
        if (content.containsKey("r")) {
            Integer num = content.getInt("r");
            int iIntValue = num.intValue();
            map.put("sourceRoom", num);
            map.put("room", this.sfs.getRoomManager().getRoomById(iIntValue));
        }
        if (iMessage.isUDP()) {
            map.put("packetId", Long.valueOf(iMessage.getPacketId()));
        }
        this.sfs.dispatchEvent(new SFSEvent(SFSEvent.EXTENSION_RESPONSE, map));
    }
}
