package net.sf.json.filters;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import net.sf.json.util.PropertyFilter;

/* JADX INFO: loaded from: classes6.dex */
public class CompositePropertyFilter implements PropertyFilter {
    private List filters;

    public CompositePropertyFilter() {
        this(null);
    }

    public CompositePropertyFilter(List list) {
        this.filters = new ArrayList();
        if (list != null) {
            for (Object obj : list) {
                if (obj instanceof PropertyFilter) {
                    this.filters.add(obj);
                }
            }
        }
    }

    public void addPropertyFilter(PropertyFilter propertyFilter) {
        if (propertyFilter != null) {
            this.filters.add(propertyFilter);
        }
    }

    @Override // net.sf.json.util.PropertyFilter
    public boolean apply(Object obj, String str, Object obj2) {
        Iterator it = this.filters.iterator();
        while (it.hasNext()) {
            if (((PropertyFilter) it.next()).apply(obj, str, obj2)) {
                return true;
            }
        }
        return false;
    }

    public void removePropertyFilter(PropertyFilter propertyFilter) {
        if (propertyFilter != null) {
            this.filters.remove(propertyFilter);
        }
    }
}
