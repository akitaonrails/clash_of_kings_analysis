package sfs2x.client.entities.invitation;

/* JADX INFO: loaded from: classes7.dex */
public class InvitationReply {
    public static final int ACCEPT = 0;
    public static final int EXPIRED = 255;
    public static final int REFUSE = 1;

    private InvitationReply() {
        throw new UnsupportedOperationException("This class can't be instantiated");
    }

    public static String fromCode(int i) {
        if (i == 0) {
            return "ACCEPTED";
        }
        if (i == 1) {
            return "REFUSED";
        }
        if (i == 255) {
            return "EXPIRED";
        }
        return "UNKNOWN";
    }
}
