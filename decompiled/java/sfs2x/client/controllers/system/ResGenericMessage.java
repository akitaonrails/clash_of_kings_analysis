package sfs2x.client.controllers.system;

import com.google.android.gcm.GCMConstants;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.exceptions.SFSException;
import java.util.HashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.controllers.IResHandler;
import sfs2x.client.controllers.SystemController;
import sfs2x.client.core.SFSBuddyEvent;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.entities.Buddy;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.SFSUser;
import sfs2x.client.entities.User;
import sfs2x.client.requests.GenericMessageRequest;

/* JADX INFO: loaded from: classes7.dex */
public class ResGenericMessage implements IResHandler {
    private ISmartFox sfs;

    @Override // sfs2x.client.controllers.IResHandler
    public void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception {
        this.sfs = iSmartFox;
        ISFSObject content = iMessage.getContent();
        byte bByteValue = content.getByte("t").byteValue();
        if (bByteValue == 0) {
            handlePublicMessage(content);
            return;
        }
        if (bByteValue == 1) {
            handlePrivateMessage(content);
            return;
        }
        if (bByteValue == 5) {
            handleBuddyMessage(content);
            return;
        }
        if (bByteValue == 2) {
            handleModMessage(content);
        } else if (bByteValue == 3) {
            handleAdminMessage(content);
        } else if (bByteValue == 4) {
            handleObjectMessage(content);
        }
    }

    private void handlePublicMessage(ISFSObject iSFSObject) {
        HashMap map = new HashMap();
        int iIntValue = iSFSObject.getInt("r").intValue();
        Room roomById = this.sfs.getRoomManager().getRoomById(iIntValue);
        if (roomById != null) {
            map.put("room", roomById);
            map.put(GCMConstants.EXTRA_SENDER, this.sfs.getUserManager().getUserById(iSFSObject.getInt("u").intValue()));
            map.put("message", iSFSObject.getUtfString("m"));
            map.put("data", iSFSObject.getSFSObject("p"));
            this.sfs.dispatchEvent(new SFSEvent(SFSEvent.PUBLIC_MESSAGE, map));
            return;
        }
        this.sfs.getLogger().warn("Unexpected, PublicMessage target room doesn't exist. RoomId: " + iIntValue);
    }

    private void handlePrivateMessage(ISFSObject iSFSObject) throws SFSException {
        HashMap map = new HashMap();
        User userById = this.sfs.getUserManager().getUserById(iSFSObject.getInt("u").intValue());
        if (userById == null) {
            if (!iSFSObject.containsKey(GenericMessageRequest.KEY_SENDER_DATA)) {
                this.sfs.getLogger().warn("Unexpected. Private message has no Sender details!");
                return;
            }
            userById = SFSUser.fromSFSArray(iSFSObject.getSFSArray(GenericMessageRequest.KEY_SENDER_DATA));
        }
        map.put(GCMConstants.EXTRA_SENDER, userById);
        map.put("message", iSFSObject.getUtfString("m"));
        map.put("data", iSFSObject.getSFSObject("p"));
        this.sfs.dispatchEvent(new SFSEvent(SFSEvent.PRIVATE_MESSAGE, map));
    }

    private void handleBuddyMessage(ISFSObject iSFSObject) {
        HashMap map = new HashMap();
        int iIntValue = iSFSObject.getInt("u").intValue();
        Buddy buddyById = this.sfs.getBuddyManager().getBuddyById(iIntValue);
        map.put("isItMe", Boolean.valueOf(this.sfs.getMySelf().getId() == iIntValue));
        map.put("buddy", buddyById);
        map.put("message", iSFSObject.getUtfString("m"));
        map.put("data", iSFSObject.getSFSObject("p"));
        this.sfs.dispatchEvent(new SFSBuddyEvent(SFSBuddyEvent.BUDDY_MESSAGE, map));
    }

    private void handleModMessage(ISFSObject iSFSObject) throws SFSException {
        handleModMessage(iSFSObject, SFSEvent.MODERATOR_MESSAGE);
    }

    private void handleAdminMessage(ISFSObject iSFSObject) throws SFSException {
        handleModMessage(iSFSObject, SFSEvent.ADMIN_MESSAGE);
    }

    private void handleModMessage(ISFSObject iSFSObject, String str) throws SFSException {
        HashMap map = new HashMap();
        map.put(GCMConstants.EXTRA_SENDER, SFSUser.fromSFSArray(iSFSObject.getSFSArray(GenericMessageRequest.KEY_SENDER_DATA)));
        map.put("message", iSFSObject.getUtfString("m"));
        map.put("data", iSFSObject.getSFSObject("p"));
        this.sfs.dispatchEvent(new SFSEvent(str, map));
    }

    private void handleObjectMessage(ISFSObject iSFSObject) {
        HashMap map = new HashMap();
        map.put(GCMConstants.EXTRA_SENDER, this.sfs.getUserManager().getUserById(iSFSObject.getInt("u").intValue()));
        map.put("message", iSFSObject.getSFSObject("p"));
        this.sfs.dispatchEvent(new SFSEvent(SFSEvent.OBJECT_MESSAGE, map));
    }
}
