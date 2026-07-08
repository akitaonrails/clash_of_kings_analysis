package sfs2x.client.util;

import java.io.File;
import java.util.HashMap;
import org.cocos2dx.lib.Cocos2dxEditBoxDialog;
import org.jdom.Document;
import org.jdom.Element;
import org.jdom.input.SAXBuilder;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import sfs2x.client.core.EventDispatcher;
import sfs2x.client.core.SFSEvent;

/* JADX INFO: loaded from: classes7.dex */
public class ConfigLoader {
    private EventDispatcher dispatcher = new EventDispatcher(this);
    private Document xmldoc;

    public EventDispatcher getDispatcher() {
        return this.dispatcher;
    }

    public void loadConfig(String str) {
        try {
            this.xmldoc = new SAXBuilder(false).build(new File(str));
            tryParse();
        } catch (Exception e) {
            e.printStackTrace();
            onConfigLoadFailure("Error loading config file: " + e.getMessage());
        }
    }

    private void tryParse() {
        Logger logger = LoggerFactory.getLogger(getClass());
        ConfigData configData = new ConfigData();
        try {
            Element rootElement = this.xmldoc.getRootElement();
            if (rootElement.getChild("ip") == null || rootElement.getChild("ip").getText().equals("")) {
                logger.error("Required config node missing: ip");
            }
            if (rootElement.getChild("port") == null || rootElement.getChild("port").getText().equals("")) {
                logger.error("Required config node missing: port");
            }
            if (rootElement.getChild("udpIp") == null || rootElement.getChild("udpIp").getText().equals("")) {
                logger.error("Required config node missing: udpIp");
            }
            if (rootElement.getChild("udpPort") == null || rootElement.getChild("udpPort").getText().equals("")) {
                logger.error("Required config node missing: udpPort");
            }
            if (rootElement.getChild("zone") == null || rootElement.getChild("zone").getText().equals("")) {
                logger.error("Required config node missing: zone");
            }
            configData.setHost(rootElement.getChild("ip").getText());
            configData.setPort(Integer.valueOf(rootElement.getChild("port").getText()).intValue());
            configData.setUdpHost(rootElement.getChild("udpIp").getText());
            configData.setUdpPort(Integer.valueOf(rootElement.getChild("udpPort").getText()).intValue());
            configData.setZone(rootElement.getChild("zone").getText());
            if (rootElement.getChild(Cocos2dxEditBoxDialog.TAG) != null && !rootElement.getChild(Cocos2dxEditBoxDialog.TAG).getText().equals("")) {
                configData.setDebug(rootElement.getChild(Cocos2dxEditBoxDialog.TAG).getText().toLowerCase().equals("true"));
            }
            if (rootElement.getChild("useBlueBox") != null && !rootElement.getChild("useBlueBox").getText().equals("")) {
                configData.setUseBBox(rootElement.getChild("useBlueBox").getText().toLowerCase().equals("true"));
            }
            if (rootElement.getChild("httpPort") != null && !rootElement.getChild("httpPort").getText().equals("")) {
                configData.setHttpPort(Integer.valueOf(rootElement.getChild("httpPort").getText()).intValue());
            }
            if (rootElement.getChild("httpsPort") != null && !rootElement.getChild("httpsPort").getText().equals("")) {
                configData.setHttpsPort(Integer.valueOf(rootElement.getChild("httpsPort").getText()).intValue());
            }
            if (rootElement.getChild("blueBoxPollingRate") != null && !rootElement.getChild("blueBoxPollingRate").getText().equals("")) {
                configData.setBboxPollingRate(Integer.valueOf(rootElement.getChild("blueBoxPollingRate").getText()).intValue());
            }
            HashMap map = new HashMap();
            map.put("cfg", configData);
            this.dispatcher.dispatchEvent(new SFSEvent(SFSEvent.CONFIG_LOAD_SUCCESS, map));
        } catch (Exception e) {
            e.printStackTrace();
            onConfigLoadFailure("Error parsing config file: " + e.getMessage() + " " + e.getStackTrace());
        }
    }

    private void onConfigLoadFailure(String str) {
        HashMap map = new HashMap();
        map.put("message", str);
        this.dispatcher.dispatchEvent(new SFSEvent(SFSEvent.CONFIG_LOAD_FAILURE, map));
    }
}
