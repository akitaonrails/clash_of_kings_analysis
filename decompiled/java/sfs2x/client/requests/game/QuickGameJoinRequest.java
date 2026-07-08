package sfs2x.client.requests.game;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import sfs2x.client.ISmartFox;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.match.MatchExpression;
import sfs2x.client.exceptions.SFSValidationException;
import sfs2x.client.requests.BaseRequest;

/* JADX INFO: loaded from: classes7.dex */
public class QuickGameJoinRequest extends BaseRequest {
    public static final String KEY_GROUP_LIST = "gl";
    public static final String KEY_MATCH_EXPRESSION = "me";
    public static final String KEY_ROOM_LIST = "rl";
    public static final String KEY_ROOM_TO_LEAVE = "tl";
    private static final int MAX_ROOMS = 32;
    private MatchExpression matchExpression;
    private Room roomToLeave;
    private List<?> whereToSearch;

    public QuickGameJoinRequest(MatchExpression matchExpression, List<?> list, Room room) {
        super(303);
        this.matchExpression = matchExpression;
        this.roomToLeave = room;
        this.whereToSearch = list;
    }

    public QuickGameJoinRequest(MatchExpression matchExpression, List<?> list) {
        this(matchExpression, list, null);
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        ArrayList arrayList = new ArrayList();
        List<?> list = this.whereToSearch;
        if (list == null || list.size() < 1) {
            arrayList.add("Missing whereToSearch parameter");
        } else if (this.whereToSearch.size() > 32) {
            arrayList.add("Too many Rooms specified in the whereToSearch parameter. Client limit is: 32");
        }
        if (!arrayList.isEmpty()) {
            throw new SFSValidationException("QuickJoinGame request error", arrayList);
        }
    }

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
        if (this.whereToSearch.get(0) instanceof Room) {
            ArrayList arrayList = new ArrayList();
            Iterator<?> it = this.whereToSearch.iterator();
            while (it.hasNext()) {
                arrayList.add(Integer.valueOf(((Room) it.next()).getId()));
            }
            this.sfso.putIntArray("rl", arrayList);
        } else {
            this.sfso.putUtfStringArray("gl", this.whereToSearch);
        }
        if (this.roomToLeave != null) {
            this.sfso.putInt("tl", this.roomToLeave.getId());
        }
        if (this.matchExpression != null) {
            this.sfso.putSFSArray("me", this.matchExpression.toSFSArray());
        }
    }
}
