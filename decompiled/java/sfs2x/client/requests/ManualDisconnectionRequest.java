package sfs2x.client.requests;

import sfs2x.client.ISmartFox;
import sfs2x.client.exceptions.SFSValidationException;

/* JADX INFO: loaded from: classes7.dex */
public class ManualDisconnectionRequest extends BaseRequest {
    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
    }

    public ManualDisconnectionRequest() {
        super(26);
    }
}
