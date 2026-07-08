package sfs2x.client.entities.invitation;

import com.smartfoxserver.v2.entities.data.ISFSObject;
import sfs2x.client.entities.User;

/* JADX INFO: loaded from: classes7.dex */
public class SFSInvitation implements Invitation {
    protected int id;
    protected User invitee;
    protected User inviter;
    protected ISFSObject parameters;
    protected int secondsForAnswer;

    public SFSInvitation(User user, User user2, int i, ISFSObject iSFSObject) {
        this.inviter = user;
        this.invitee = user2;
        this.secondsForAnswer = i;
        this.parameters = iSFSObject;
    }

    public SFSInvitation(User user, User user2, int i) {
        this(user, user2, i, null);
    }

    public SFSInvitation(User user, User user2) {
        this(user, user2, 15, null);
    }

    @Override // sfs2x.client.entities.invitation.Invitation
    public int getId() {
        return this.id;
    }

    @Override // sfs2x.client.entities.invitation.Invitation
    public void setId(int i) {
        this.id = i;
    }

    @Override // sfs2x.client.entities.invitation.Invitation
    public User getInviter() {
        return this.inviter;
    }

    @Override // sfs2x.client.entities.invitation.Invitation
    public User getInvitee() {
        return this.invitee;
    }

    @Override // sfs2x.client.entities.invitation.Invitation
    public int getSecondsForAnswer() {
        return this.secondsForAnswer;
    }

    @Override // sfs2x.client.entities.invitation.Invitation
    public ISFSObject getParams() {
        return this.parameters;
    }

    public String toString() {
        return String.format("[id: %s, from: %s, TTA: %s]", Integer.valueOf(this.id), this.inviter, Integer.valueOf(this.secondsForAnswer));
    }
}
