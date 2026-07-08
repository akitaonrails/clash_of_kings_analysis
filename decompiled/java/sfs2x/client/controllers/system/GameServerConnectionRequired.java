package sfs2x.client.controllers.system;

import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSClusterEvent;
import sfs2x.client.util.ConfigData;

/* JADX INFO: loaded from: classes7.dex */
public class GameServerConnectionRequired implements IResHandler {
    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        ISFSObject content = iMessage.getContent();
        HashMap map = new HashMap();
        content.getUtfString("id");
        String utfString = content.getUtfString("h");
        content.getInt("p").intValue();
        String utfString2 = content.getUtfString("at");
        String utfString3 = content.getUtfString("z");
        ConfigData configData = new ConfigData();
        configData.setHost(utfString);
        configData.setUdpHost(utfString);
        configData.setZone(utfString3);
        if (iSmartFox.getConfig() != null) {
            configData.setPort(iSmartFox.getConfig().getPort());
            configData.setUdpPort(iSmartFox.getConfig().getUdpPort());
        }
        map.put("configData", configData);
        map.put(Oauth2AccessToken.KEY_SCREEN_NAME, iSmartFox.getMySelf().getName());
        map.put("password", utfString2);
        iSmartFox.dispatchEvent(new SFSClusterEvent(SFSClusterEvent.CONNECTION_REQUIRED, map));
    }
}
