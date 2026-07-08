package sfs2x.client.entities.match;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.SFSArray;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes7.dex */
public class MatchExpression {
    private IMatcher condition;
    private LogicOperator logicOp;
    private MatchExpression next;
    private MatchExpression parent;
    private Object value;
    private String varName;

    protected MatchExpression(String str, IMatcher iMatcher, Object obj, LogicOperator logicOperator, MatchExpression matchExpression) {
        this(str, iMatcher, obj);
        this.logicOp = logicOperator;
        this.parent = matchExpression;
    }

    public MatchExpression(String str, IMatcher iMatcher, Object obj) {
        this.varName = str;
        this.condition = iMatcher;
        this.value = obj;
    }

    public MatchExpression and(String str, IMatcher iMatcher, Object obj) {
        MatchExpression matchExpression = new MatchExpression(str, iMatcher, obj, LogicOperator.AND, this);
        this.next = matchExpression;
        return matchExpression;
    }

    public MatchExpression or(String str, IMatcher iMatcher, Object obj) {
        MatchExpression matchExpression = new MatchExpression(str, iMatcher, obj, LogicOperator.OR, this);
        this.next = matchExpression;
        return matchExpression;
    }

    public String getVarName() {
        return this.varName;
    }

    public IMatcher getCondition() {
        return this.condition;
    }

    public Object getValue() {
        return this.value;
    }

    public LogicOperator getLogicOp() {
        return this.logicOp;
    }

    public boolean hasNext() {
        return this.next != null;
    }

    public MatchExpression getNext() {
        return this.next;
    }

    public MatchExpression rewind() {
        MatchExpression matchExpression = this;
        while (true) {
            MatchExpression matchExpression2 = matchExpression.parent;
            if (matchExpression2 == null) {
                return matchExpression;
            }
            matchExpression = matchExpression2;
        }
    }

    public String asString() {
        StringBuilder sb = new StringBuilder();
        if (this.logicOp != null) {
            sb.append(" ");
            sb.append(this.logicOp.getId());
            sb.append(" ");
        }
        sb.append("(");
        sb.append(this.varName);
        sb.append(" ");
        sb.append(this.condition.getSymbol());
        sb.append(" ");
        Object obj = this.value;
        if (obj instanceof String) {
            obj = JSONUtils.SINGLE_QUOTE + this.value + JSONUtils.SINGLE_QUOTE;
        }
        sb.append(obj);
        sb.append(")");
        return sb.toString();
    }

    public String toString() {
        MatchExpression matchExpressionRewind = rewind();
        StringBuilder sb = new StringBuilder(matchExpressionRewind.asString());
        while (matchExpressionRewind.hasNext()) {
            matchExpressionRewind = matchExpressionRewind.next;
            sb.append(matchExpressionRewind.asString());
        }
        return sb.toString();
    }

    public ISFSArray toSFSArray() {
        MatchExpression matchExpressionRewind = rewind();
        SFSArray sFSArray = new SFSArray();
        sFSArray.addSFSArray(matchExpressionRewind.expressionAsSFSArray());
        while (matchExpressionRewind.hasNext()) {
            matchExpressionRewind = matchExpressionRewind.next;
            sFSArray.addSFSArray(matchExpressionRewind.expressionAsSFSArray());
        }
        return sFSArray;
    }

    private ISFSArray expressionAsSFSArray() {
        SFSArray sFSArray = new SFSArray();
        LogicOperator logicOperator = this.logicOp;
        if (logicOperator != null) {
            sFSArray.addUtfString(logicOperator.getId());
        } else {
            sFSArray.addNull();
        }
        sFSArray.addUtfString(this.varName);
        sFSArray.addByte((byte) this.condition.getType());
        sFSArray.addUtfString(this.condition.getSymbol());
        if (this.condition.getType() == 0) {
            sFSArray.addBool(((Boolean) this.value).booleanValue());
        } else if (this.condition.getType() == 1) {
            Object obj = this.value;
            if (obj instanceof Integer) {
                sFSArray.addDouble(((Integer) obj).doubleValue());
            } else if (obj instanceof Double) {
                sFSArray.addDouble(((Double) obj).doubleValue());
            } else {
                sFSArray.addDouble(((Double) obj).doubleValue());
            }
        } else {
            sFSArray.addUtfString(this.value.toString());
        }
        return sFSArray;
    }
}
