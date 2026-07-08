package org.jdom.filter;

/* JADX INFO: loaded from: classes7.dex */
final class AndFilter extends AbstractFilter {
    private static final String CVS_ID = "@(#) $RCSfile: AndFilter.java,v $ $Revision: 1.4 $ $Date: 2007/11/10 05:29:00 $";
    private Filter left;
    private Filter right;

    public AndFilter(Filter filter, Filter filter2) {
        if (filter == null || filter2 == null) {
            throw new IllegalArgumentException("null filter not allowed");
        }
        this.left = filter;
        this.right = filter2;
    }

    @Override // org.jdom.filter.Filter
    public boolean matches(Object obj) {
        return this.left.matches(obj) && this.right.matches(obj);
    }

    public boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof AndFilter)) {
            return false;
        }
        AndFilter andFilter = (AndFilter) obj;
        return (this.left.equals(andFilter.left) && this.right.equals(andFilter.right)) || (this.left.equals(andFilter.right) && this.right.equals(andFilter.left));
    }

    public int hashCode() {
        return (this.left.hashCode() * 31) + this.right.hashCode();
    }

    public String toString() {
        return new StringBuffer(64).append("[AndFilter: ").append(this.left.toString()).append(",\n            ").append(this.right.toString()).append("]").toString();
    }
}
