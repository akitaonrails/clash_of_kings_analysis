package sfs2x.client.util;

/* JADX INFO: loaded from: classes7.dex */
public class ConfigData {
    private String bboxHost;
    private String zone;
    private String host = "127.0.0.1";
    private int port = 9933;
    private String udpHost = "127.0.0.1";
    private int udpPort = 9933;
    private boolean debug = false;
    private int httpPort = 8080;
    private boolean useBBox = true;
    private int httpsPort = 8443;
    private int bboxPollingRate = 700;

    public boolean isDebug() {
        return this.debug;
    }

    public void setDebug(boolean z) {
        this.debug = z;
    }

    public String getHost() {
        return this.host;
    }

    public void setHost(String str) {
        this.host = str;
    }

    public int getPort() {
        return this.port;
    }

    public void setPort(int i) {
        this.port = i;
    }

    public String getUdpHost() {
        return this.udpHost;
    }

    public void setUdpHost(String str) {
        this.udpHost = str;
    }

    public int getUdpPort() {
        return this.udpPort;
    }

    public void setUdpPort(int i) {
        this.udpPort = i;
    }

    public boolean isUseBBox() {
        return this.useBBox;
    }

    public void setUseBBox(boolean z) {
        this.useBBox = z;
    }

    public String getBboxHost() {
        return this.bboxHost;
    }

    public void setBboxHost(String str) {
        this.bboxHost = str;
    }

    public int getBboxPollingRate() {
        return this.bboxPollingRate;
    }

    public void setBboxPollingRate(int i) {
        this.bboxPollingRate = i;
    }

    public int getHttpPort() {
        return this.httpPort;
    }

    public void setHttpPort(int i) {
        this.httpPort = i;
    }

    public String getZone() {
        return this.zone;
    }

    public void setZone(String str) {
        this.zone = str;
    }

    public int getHttpsPort() {
        return this.httpsPort;
    }

    public void setHttpsPort(int i) {
        this.httpsPort = i;
    }
}
