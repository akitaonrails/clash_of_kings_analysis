package net.minidev.json.parser;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import net.minidev.json.JSONArray;
import net.minidev.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public interface ContainerFactory {
    public static final ContainerFactory FACTORY_SIMPLE = new ContainerFactory() { // from class: net.minidev.json.parser.ContainerFactory.1
        @Override // net.minidev.json.parser.ContainerFactory
        public Map<String, Object> createObjectContainer() {
            return new JSONObject();
        }

        @Override // net.minidev.json.parser.ContainerFactory
        public List<Object> createArrayContainer() {
            return new JSONArray();
        }
    };
    public static final ContainerFactory FACTORY_ORDERED = new ContainerFactory() { // from class: net.minidev.json.parser.ContainerFactory.2
        @Override // net.minidev.json.parser.ContainerFactory
        public Map<String, Object> createObjectContainer() {
            return new LinkedHashMap();
        }

        @Override // net.minidev.json.parser.ContainerFactory
        public List<Object> createArrayContainer() {
            return new JSONArray();
        }
    };

    List<Object> createArrayContainer();

    Map<String, Object> createObjectContainer();
}
