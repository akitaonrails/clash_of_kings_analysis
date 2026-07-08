package sfs2x.client.requests.game;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import java.util.ArrayList;
import sfs2x.client.ISmartFox;
import sfs2x.client.entities.invitation.Invitation;
import sfs2x.client.exceptions.SFSValidationException;
import sfs2x.client.requests.BaseRequest;

/* JADX INFO: loaded from: classes7.dex */
public class InvitationReplyRequest extends BaseRequest {
    public static final String KEY_INVITATION_ID = "i";
    public static final String KEY_INVITATION_PARAMS = "p";
    public static final String KEY_INVITATION_REPLY = "r";
    private Invitation invitation;
    private ISFSObject params;
    private int reply;

    public InvitationReplyRequest(Invitation invitation, int i, ISFSObject iSFSObject) {
        super(301);
        this.invitation = invitation;
        this.reply = i;
        this.params = iSFSObject;
    }

    public InvitationReplyRequest(Invitation invitation, int i) {
        this(invitation, i, null);
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        ArrayList arrayList = new ArrayList();
        if (this.invitation == null) {
            arrayList.add("Missing invitation object");
        }
        if (!arrayList.isEmpty()) {
            throw new SFSValidationException("InvitationReply request error", arrayList);
        }
    }

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
        this.sfso.putInt("i", this.invitation.getId());
        this.sfso.putByte("r", (byte) this.reply);
        if (this.params != null) {
            this.sfso.putSFSObject("p", this.params);
        }
    }
}
