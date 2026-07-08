package sfs2x.client.requests;

import com.smartfoxserver.v2.entities.data.ISFSObject;

/* JADX INFO: loaded from: classes7.dex */
public class AdminMessageRequest extends GenericMessageRequest {
    public AdminMessageRequest(String str, MessageRecipientMode messageRecipientMode, ISFSObject iSFSObject) {
        if (messageRecipientMode == null) {
            throw new IllegalArgumentException("RecipientMode cannot be null!");
        }
        this.type = 3;
        this.message = str;
        this.params = iSFSObject;
        this.recipient = messageRecipientMode.getTarget();
        this.sendMode = messageRecipientMode.getMode();
    }

    public AdminMessageRequest(String str, MessageRecipientMode messageRecipientMode) {
        this(str, messageRecipientMode, null);
    }
}
