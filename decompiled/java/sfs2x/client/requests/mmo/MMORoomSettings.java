package sfs2x.client.requests.mmo;

import sfs2x.client.entities.data.Vec3D;
import sfs2x.client.requests.RoomSettings;

/* JADX INFO: loaded from: classes7.dex */
public class MMORoomSettings extends RoomSettings {
    private Vec3D defaultAOI;
    private MapLimits mapLimits;
    private int proximityListUpdateMillis;
    private boolean sendAOIEntryPoint;
    private int userMaxLimboSeconds;

    public MMORoomSettings(String str) {
        super(str);
        this.userMaxLimboSeconds = 50;
        this.proximityListUpdateMillis = 250;
        this.sendAOIEntryPoint = true;
    }

    public Vec3D getDefaultAOI() {
        return this.defaultAOI;
    }

    public void setDefaultAOI(Vec3D vec3D) {
        this.defaultAOI = vec3D;
    }

    public MapLimits getMapLimits() {
        return this.mapLimits;
    }

    public void setMapLimits(MapLimits mapLimits) {
        this.mapLimits = mapLimits;
    }

    public int getUserMaxLimboSeconds() {
        return this.userMaxLimboSeconds;
    }

    public void setUserMaxLimboSeconds(int i) {
        this.userMaxLimboSeconds = i;
    }

    public int getProximityListUpdateMillis() {
        return this.proximityListUpdateMillis;
    }

    public void setProximityListUpdateMillis(int i) {
        this.proximityListUpdateMillis = i;
    }

    public boolean isSendAOIEntryPoint() {
        return this.sendAOIEntryPoint;
    }

    public void setSendAOIEntryPoint(boolean z) {
        this.sendAOIEntryPoint = z;
    }
}
