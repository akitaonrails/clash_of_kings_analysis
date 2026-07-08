package sfs2x.client.requests;

import java.util.ArrayList;
import sfs2x.client.ISmartFox;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.match.MatchExpression;
import sfs2x.client.exceptions.SFSValidationException;

/* JADX INFO: loaded from: classes7.dex */
public class FindUsersRequest extends BaseRequest {
    public static final String KEY_EXPRESSION = "e";
    public static final String KEY_FILTERED_USERS = "fu";
    public static final String KEY_GROUP = "g";
    public static final String KEY_LIMIT = "l";
    public static final String KEY_ROOM = "r";
    private short limit;
    private MatchExpression matchExpr;
    private Object target;

    public FindUsersRequest(MatchExpression matchExpression, Object obj, short s) {
        super(28);
        this.limit = s;
        this.target = obj;
        this.matchExpr = matchExpression;
    }

    public FindUsersRequest(MatchExpression matchExpression) {
        this(matchExpression, null, (short) 0);
    }

    public FindUsersRequest(MatchExpression matchExpression, Object obj) {
        this(matchExpression, obj, (short) 0);
    }

    @Override // sfs2x.client.requests.IRequest
    public void validate(ISmartFox iSmartFox) throws SFSValidationException {
        ArrayList arrayList = new ArrayList();
        if (this.matchExpr == null) {
            arrayList.add("Missing Match Expression");
        }
        if (arrayList.size() > 0) {
            throw new SFSValidationException("FindUsers request error", arrayList);
        }
    }

    @Override // sfs2x.client.requests.IRequest
    public void execute(ISmartFox iSmartFox) {
        this.sfso.putSFSArray("e", this.matchExpr.toSFSArray());
        Object obj = this.target;
        if (obj != null) {
            if (obj instanceof Room) {
                this.sfso.putInt("r", ((Room) this.target).getId());
            } else if (obj instanceof String) {
                this.sfso.putUtfString("g", (String) this.target);
            }
        }
        if (this.limit > 0) {
            this.sfso.putShort("l", this.limit);
        }
    }
}
