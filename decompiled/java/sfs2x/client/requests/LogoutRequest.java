package sfs2x.client.requests;

import java.util.Collections;
import sfs2x.client.ISmartFox;
import sfs2x.client.exceptions.SFSValidationException;

/* JADX INFO: loaded from: classes7.dex */
public class LogoutRequest extends BaseRequest {
    public static final String KEY_ZONE_NAME = "zn";

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
    }

    public LogoutRequest() {
        super(2);
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        if (iSmartFox.getMySelf() == null) {
            throw new SFSValidationException("LogoutRequest Error", Collections.singletonList("You are not logged in a the moment!"));
        }
    }
}
