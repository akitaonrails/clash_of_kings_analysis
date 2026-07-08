package net.aihelp.core.util.elva;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import net.aihelp.core.util.elva.text.Sentence;

/* JADX INFO: loaded from: classes6.dex */
public class Match implements Serializable {
    private static final long serialVersionUID = 8;
    private ElvaBot callback;
    private Sentence input;
    private String[] matchPath;
    private final Map<Section, List<String>> sections;
    private Sentence that;
    private Sentence topic;

    public enum Section {
        PATTERN,
        THAT,
        TOPIC
    }

    public Match() {
        HashMap map = new HashMap();
        this.sections = map;
        map.put(Section.PATTERN, new ArrayList(2));
        map.put(Section.THAT, new ArrayList(2));
        map.put(Section.TOPIC, new ArrayList(2));
    }

    public Match(ElvaBot elvaBot, Sentence sentence, Sentence sentence2, Sentence sentence3) {
        HashMap map = new HashMap();
        this.sections = map;
        map.put(Section.PATTERN, new ArrayList(2));
        map.put(Section.THAT, new ArrayList(2));
        map.put(Section.TOPIC, new ArrayList(2));
        this.callback = elvaBot;
        this.input = sentence;
        this.that = sentence2;
        this.topic = sentence3;
        setUpMatchPath(sentence.normalized(), sentence2.normalized(), sentence3.normalized());
    }

    public Match(Sentence sentence) {
        this(null, sentence, Sentence.ASTERISK, Sentence.ASTERISK);
    }

    private void appendWildcard(List<String> list, Sentence sentence, int i, int i2) {
        if (i == i2) {
            list.add(0, "");
            return;
        }
        try {
            list.add(0, sentence.original(i, i2));
        } catch (Exception e) {
            throw new RuntimeException("Source: {\"" + sentence.getOriginal() + "\", \"" + sentence.getNormalized() + "\"}\nBegin Index: " + i + "\nEnd Index: " + i2, e);
        }
    }

    private void setUpMatchPath(String[] strArr, String[] strArr2, String[] strArr3) {
        int length = strArr.length;
        int length2 = strArr2.length;
        int length3 = strArr3.length;
        int i = length + 1;
        int i2 = i + length2;
        int i3 = i2 + 1;
        String[] strArr4 = new String[i3 + length3];
        this.matchPath = strArr4;
        strArr4[length] = "<THAT>";
        strArr4[i2] = "<TOPIC>";
        System.arraycopy(strArr, 0, strArr4, 0, length);
        System.arraycopy(strArr2, 0, this.matchPath, i, length2);
        System.arraycopy(strArr3, 0, this.matchPath, i3, length3);
    }

    public void appendWildcard(int i, int i2) {
        int length = this.input.length();
        if (i <= length) {
            appendWildcard(this.sections.get(Section.PATTERN), this.input, i, i2);
            return;
        }
        int i3 = length + 1;
        int i4 = i - i3;
        int i5 = i2 - i3;
        int length2 = this.that.length();
        if (i4 <= length2) {
            appendWildcard(this.sections.get(Section.THAT), this.that, i4, i5);
            return;
        }
        int i6 = length2 + 1;
        int i7 = i4 - i6;
        int i8 = i5 - i6;
        if (i7 < this.topic.length()) {
            appendWildcard(this.sections.get(Section.TOPIC), this.topic, i7, i8);
        }
    }

    public String wildcard(Section section, int i) {
        return this.sections.get(section).get(i - 1);
    }

    public ElvaBot getCallback() {
        return this.callback;
    }

    public void setCallback(ElvaBot elvaBot) {
        this.callback = elvaBot;
    }

    public String[] getMatchPath() {
        return this.matchPath;
    }

    public String getMatchPath(int i) {
        return this.matchPath[i];
    }

    public int getMatchPathLength() {
        return this.matchPath.length;
    }
}
