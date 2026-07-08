package sfs2x.client.requests;

/* JADX INFO: loaded from: classes7.dex */
public class RoomEvents {
    private boolean allowUserEnter = false;
    private boolean allowUserExit = false;
    private boolean allowUserCountChange = false;
    private boolean allowUserVariablesUpdate = false;

    public boolean getAllowUserEnter() {
        return this.allowUserEnter;
    }

    public void setAllowUserEnter(boolean z) {
        this.allowUserEnter = z;
    }

    public boolean getAllowUserExit() {
        return this.allowUserExit;
    }

    public void setAllowUserExit(boolean z) {
        this.allowUserExit = z;
    }

    public boolean getAllowUserCountChange() {
        return this.allowUserCountChange;
    }

    public void setAllowUserCountChange(boolean z) {
        this.allowUserCountChange = z;
    }

    public boolean getAllowUserVariablesUpdate() {
        return this.allowUserVariablesUpdate;
    }

    public void setAllowUserVariablesUpdate(boolean z) {
        this.allowUserVariablesUpdate = z;
    }
}
