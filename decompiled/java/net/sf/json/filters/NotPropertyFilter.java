package net.sf.json.filters;

import net.sf.json.util.PropertyFilter;

/* JADX INFO: loaded from: classes6.dex */
public class NotPropertyFilter implements PropertyFilter {
    private PropertyFilter filter;

    public NotPropertyFilter(PropertyFilter propertyFilter) {
        this.filter = propertyFilter;
    }

    @Override // net.sf.json.util.PropertyFilter
    public boolean apply(Object obj, String str, Object obj2) {
        if (this.filter != null) {
            return !r0.apply(obj, str, obj2);
        }
        return false;
    }
}
