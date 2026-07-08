package net.sf.json.filters;

import net.sf.json.util.PropertyFilter;

/* JADX INFO: loaded from: classes6.dex */
public class OrPropertyFilter implements PropertyFilter {
    private PropertyFilter filter1;
    private PropertyFilter filter2;

    public OrPropertyFilter(PropertyFilter propertyFilter, PropertyFilter propertyFilter2) {
        this.filter1 = propertyFilter;
        this.filter2 = propertyFilter2;
    }

    @Override // net.sf.json.util.PropertyFilter
    public boolean apply(Object obj, String str, Object obj2) {
        PropertyFilter propertyFilter = this.filter1;
        if (propertyFilter != null && propertyFilter.apply(obj, str, obj2)) {
            return true;
        }
        PropertyFilter propertyFilter2 = this.filter2;
        return propertyFilter2 != null && propertyFilter2.apply(obj, str, obj2);
    }
}
