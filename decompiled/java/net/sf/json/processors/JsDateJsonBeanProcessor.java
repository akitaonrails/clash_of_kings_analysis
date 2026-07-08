package net.sf.json.processors;

import java.sql.Date;
import java.util.Calendar;
import net.sf.json.JSONObject;
import net.sf.json.JsonConfig;

/* JADX INFO: loaded from: classes6.dex */
public class JsDateJsonBeanProcessor implements JsonBeanProcessor {
    @Override // net.sf.json.processors.JsonBeanProcessor
    public JSONObject processBean(Object obj, JsonConfig jsonConfig) {
        if (obj instanceof Date) {
            obj = new java.util.Date(((Date) obj).getTime());
        }
        if (obj instanceof java.util.Date) {
            Calendar calendar = Calendar.getInstance();
            calendar.setTime((java.util.Date) obj);
            return new JSONObject().element("year", calendar.get(1)).element("month", calendar.get(2)).element("day", calendar.get(5)).element("hours", calendar.get(11)).element("minutes", calendar.get(12)).element("seconds", calendar.get(13)).element("milliseconds", calendar.get(14));
        }
        return new JSONObject(true);
    }
}
