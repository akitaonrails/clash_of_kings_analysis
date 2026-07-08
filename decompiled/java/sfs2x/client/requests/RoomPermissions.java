package sfs2x.client.requests;

/* JADX INFO: loaded from: classes7.dex */
public class RoomPermissions {
    private boolean allowNameChange;
    private boolean allowPasswordStateChange;
    private boolean allowPublicMessages;
    private boolean allowResizing;

    public boolean getAllowNameChange() {
        return this.allowNameChange;
    }

    public void setAllowNameChange(boolean z) {
        this.allowNameChange = z;
    }

    public boolean getAllowPasswordStateChange() {
        return this.allowPasswordStateChange;
    }

    public void setAllowPasswordStateChange(boolean z) {
        this.allowPasswordStateChange = z;
    }

    public boolean getAllowPublicMessages() {
        return this.allowPublicMessages;
    }

    public void setAllowPublicMessages(boolean z) {
        this.allowPublicMessages = z;
    }

    public boolean getAllowResizing() {
        return this.allowResizing;
    }

    public void setAllowResizing(boolean z) {
        this.allowResizing = z;
    }
}
