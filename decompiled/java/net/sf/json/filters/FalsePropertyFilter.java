package net.sf.json.filters;

import net.sf.json.util.PropertyFilter;

/* JADX INFO: loaded from: classes6.dex */
public class FalsePropertyFilter implements PropertyFilter {
    @Override // net.sf.json.util.PropertyFilter
    public boolean apply(Object obj, String str, Object obj2) {
        return false;
    }
}
