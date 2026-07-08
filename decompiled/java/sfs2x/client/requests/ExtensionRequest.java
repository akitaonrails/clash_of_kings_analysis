package sfs2x.client.requests;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.entities.data.SFSObject;
import java.util.ArrayList;
import sfs2x.client.ISmartFox;
import sfs2x.client.entities.Room;
import sfs2x.client.exceptions.SFSValidationException;
import sfs2x.client.util.SFSStringUtils;

/* JADX INFO: loaded from: classes7.dex */
public class ExtensionRequest extends BaseRequest {
    public static final String KEY_CMD = "c";
    public static final String KEY_PARAMS = "p";
    public static final String KEY_ROOM = "r";
    private String extCmd;
    private ISFSObject params;
    private Room room;
    private Boolean useUDP;

    public ExtensionRequest(String str, ISFSObject iSFSObject, Room room, boolean z) {
        super(13);
        this.targetController = 1;
        this.extCmd = str;
        this.params = iSFSObject;
        this.room = room;
        this.useUDP = Boolean.valueOf(z);
        if (this.params == null) {
            this.params = new SFSObject();
        }
    }

    public ExtensionRequest(String str, ISFSObject iSFSObject, Room room) {
        this(str, iSFSObject, room, false);
    }

    public ExtensionRequest(String str, ISFSObject iSFSObject) {
        this(str, iSFSObject, null, false);
    }

    public boolean getUseUDP() {
        return this.useUDP.booleanValue();
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        ArrayList arrayList = new ArrayList();
        if (SFSStringUtils.isEmptyOrNull(this.extCmd)) {
            arrayList.add("Missing extension command");
        }
        if (this.params == null) {
            arrayList.add("Missing extension parameters");
        }
        if (arrayList.size() > 0) {
            throw new SFSValidationException("ExtensionCall request error", arrayList);
        }
    }

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
        this.sfso.putUtfString("c", this.extCmd);
        ISFSObject iSFSObject = this.sfso;
        Room room = this.room;
        iSFSObject.putInt("r", room == null ? -1 : room.getId());
        this.sfso.putSFSObject("p", this.params);
    }
}
