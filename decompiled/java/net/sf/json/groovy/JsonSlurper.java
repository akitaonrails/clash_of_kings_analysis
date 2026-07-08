package net.sf.json.groovy;

import groovy.lang.GroovyObjectSupport;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.Reader;
import java.net.URL;
import net.sf.json.JSON;
import net.sf.json.JSONSerializer;
import net.sf.json.JsonConfig;

/* JADX INFO: loaded from: classes6.dex */
public class JsonSlurper extends GroovyObjectSupport {
    private JsonConfig jsonConfig;

    public JsonSlurper() {
        this(new JsonConfig());
    }

    public JsonSlurper(JsonConfig jsonConfig) {
        this.jsonConfig = jsonConfig == null ? new JsonConfig() : jsonConfig;
    }

    public JSON parse(File file) throws IOException {
        return parse(new FileReader(file));
    }

    public JSON parse(URL url) throws IOException {
        return parse(url.openConnection().getInputStream());
    }

    public JSON parse(InputStream inputStream) throws IOException {
        return parse(new InputStreamReader(inputStream));
    }

    public JSON parse(String str) throws IOException {
        return parse(new URL(str));
    }

    public JSON parse(Reader reader) throws IOException {
        StringBuffer stringBuffer = new StringBuffer();
        BufferedReader bufferedReader = new BufferedReader(reader);
        while (true) {
            String line = bufferedReader.readLine();
            if (line != null) {
                stringBuffer.append(line).append("\n");
            } else {
                return parseText(stringBuffer.toString());
            }
        }
    }

    public JSON parseText(String str) {
        return JSONSerializer.toJSON((Object) str, this.jsonConfig);
    }
}
