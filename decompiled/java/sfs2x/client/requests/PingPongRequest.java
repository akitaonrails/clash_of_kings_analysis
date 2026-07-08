package sfs2x.client.requests;

import com.smartfoxserver.v2.exceptions.SFSException;
import sfs2x.client.ISmartFox;
import sfs2x.client.exceptions.SFSValidationException;

/* JADX INFO: loaded from: classes7.dex */
public class PingPongRequest extends BaseRequest {
    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) throws SFSException {
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
    }

    public PingPongRequest() {
        super(29);
    }
}
