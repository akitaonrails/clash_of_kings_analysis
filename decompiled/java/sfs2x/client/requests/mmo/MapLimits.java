package sfs2x.client.requests.mmo;

import sfs2x.client.entities.data.Vec3D;

/* JADX INFO: loaded from: classes7.dex */
public final class MapLimits {
    private Vec3D higherLimit;
    private Vec3D lowerLimit;

    public MapLimits(Vec3D vec3D, Vec3D vec3D2) {
        if (vec3D != null && vec3D2 != null) {
            this.lowerLimit = vec3D;
            this.higherLimit = vec3D2;
            return;
        }
        throw new IllegalArgumentException("Map Limits arguments must be both non null!");
    }

    public Vec3D getLowerLimit() {
        return this.lowerLimit;
    }

    public Vec3D getHigherLimit() {
        return this.higherLimit;
    }
}
