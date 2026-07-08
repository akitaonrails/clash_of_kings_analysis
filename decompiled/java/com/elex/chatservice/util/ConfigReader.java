package com.elex.chatservice.util;

import com.elex.chatservice.model.LanguageItem;
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class ConfigReader {
    private ArrayList<LanguageItem> items;
    private Map<String, Map<String, List<String>>> map = null;
    private String currentSection = null;

    public ConfigReader(String str) {
        init();
        try {
            read(new BufferedReader(new FileReader(str)));
        } catch (IOException e) {
            e.printStackTrace();
            throw new RuntimeException("IO Exception:" + e);
        }
    }

    public ConfigReader(InputStream inputStream) {
        init();
        try {
            read(new BufferedReader(new InputStreamReader(inputStream)));
        } catch (IOException e) {
            e.printStackTrace();
            throw new RuntimeException("IO Exception:" + e);
        }
    }

    private void init() {
        this.map = new HashMap();
        this.items = new ArrayList<>();
        this.currentSection = "default";
        addSection(this.map, "default");
    }

    private void read(BufferedReader bufferedReader) throws IOException {
        while (true) {
            String line = bufferedReader.readLine();
            if (line == null) {
                return;
            } else {
                parseLine(line);
            }
        }
    }

    private void parseLine(String str) {
        String strTrim = str.trim();
        if (strTrim.matches("^\\#.*$")) {
            return;
        }
        if (strTrim.matches("^\\[\\S+\\]$")) {
            addSection(this.map, strTrim.replaceFirst("^\\[(\\S+)\\]$", "$1"));
        } else if (strTrim.matches("^\\S+=.*$")) {
            int iIndexOf = strTrim.indexOf("=");
            addKeyValue(this.map, this.currentSection, strTrim.substring(0, iIndexOf).trim(), strTrim.substring(iIndexOf + 1).trim());
        }
    }

    private void addKeyValue(Map<String, Map<String, List<String>>> map, String str, String str2, String str3) {
        if (map.containsKey(str)) {
            Map<String, List<String>> map2 = map.get(str);
            if (!map2.containsKey(str2)) {
                ArrayList arrayList = new ArrayList();
                arrayList.add(str3);
                map2.put(str2, arrayList);
                this.items.add(new LanguageItem(str2, str3));
                return;
            }
            map2.get(str2).add(str3);
        }
    }

    private void addSection(Map<String, Map<String, List<String>>> map, String str) {
        if (map.containsKey(str)) {
            return;
        }
        this.currentSection = str;
        map.put(str, new HashMap());
    }

    public List<String> getValue(String str, String str2) {
        if (this.map.containsKey(str) && getSection(str).containsKey(str2)) {
            return getSection(str).get(str2);
        }
        return null;
    }

    public Map<String, List<String>> getSection(String str) {
        if (this.map.containsKey(str)) {
            return this.map.get(str);
        }
        return null;
    }

    public Map<String, List<String>> getAllSection() {
        HashMap map = new HashMap();
        Iterator<Map.Entry<String, Map<String, List<String>>>> it = this.map.entrySet().iterator();
        while (it.hasNext()) {
            try {
                for (Map.Entry<String, List<String>> entry : it.next().getValue().entrySet()) {
                    map.put(entry.getKey(), entry.getValue());
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return map;
    }

    public ArrayList<LanguageItem> getAllItems() {
        return this.items;
    }
}
