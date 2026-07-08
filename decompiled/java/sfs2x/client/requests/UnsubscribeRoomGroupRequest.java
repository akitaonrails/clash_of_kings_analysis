package sfs2x.client.requests;

import java.util.ArrayList;
import sfs2x.client.ISmartFox;
import sfs2x.client.exceptions.SFSValidationException;
import sfs2x.client.util.SFSStringUtils;

/* JADX INFO: loaded from: classes7.dex */
public class UnsubscribeRoomGroupRequest extends BaseRequest {
    public static final String KEY_GROUP_ID = "g";
    private String groupId;

    public UnsubscribeRoomGroupRequest(String str) {
        super(16);
        this.groupId = str;
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        ArrayList arrayList = new ArrayList();
        if (SFSStringUtils.isEmptyOrNull(this.groupId)) {
            arrayList.add("Invalid groupId. Must be a string with at least 1 character.");
        }
        if (!arrayList.isEmpty()) {
            throw new SFSValidationException("UnsubscribeGroup request error", arrayList);
        }
    }

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
        this.sfso.putUtfString("g", this.groupId);
    }
}
