package net.aihelp.core.util.elva;

import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import net.aihelp.core.util.elva.aiml.Category;
import org.slf4j.Marker;

/* JADX INFO: loaded from: classes6.dex */
public class Graphmaster {
    private Category category;
    private String name;
    private Graphmaster parent;
    private final Map<String, Graphmaster> children = new HashMap();
    private int size = 0;

    private Graphmaster(String str) {
        this.name = str;
    }

    public Graphmaster() {
    }

    public Graphmaster(List<Category> list) {
        append(list);
    }

    private void append(Category category, String[] strArr, int i) {
        Graphmaster graphmaster = this.children.get(strArr[i]);
        if (graphmaster == null) {
            graphmaster = new Graphmaster(strArr[i]);
            appendChild(graphmaster);
        }
        int i2 = i + 1;
        if (strArr.length <= i2) {
            graphmaster.category = category;
        } else {
            graphmaster.append(category, strArr, i2);
        }
    }

    private void appendChild(Graphmaster graphmaster) {
        this.children.put(graphmaster.name, graphmaster);
        graphmaster.parent = this;
    }

    private Graphmaster[] children(String str) {
        return new Graphmaster[]{this.children.get(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR), this.children.get(str), this.children.get(Marker.ANY_MARKER)};
    }

    private boolean isWildcard() {
        return EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR.equals(this.name) || Marker.ANY_MARKER.equals(this.name);
    }

    private Category match(Match match, int i) {
        if (isWildcard()) {
            return matchWildcard(match, i);
        }
        if (!this.name.equals(match.getMatchPath(i))) {
            return null;
        }
        int i2 = i + 1;
        if (match.getMatchPathLength() <= i2) {
            return this.category;
        }
        return matchChildren(match, i2);
    }

    private Category matchChildren(Match match, int i) {
        Graphmaster[] graphmasterArrChildren = children(match.getMatchPath(i));
        int length = graphmasterArrChildren.length;
        int i2 = 0;
        while (true) {
            if (i2 >= length) {
                return null;
            }
            Graphmaster graphmaster = graphmasterArrChildren[i2];
            Category categoryMatch = graphmaster != null ? graphmaster.match(match, i) : null;
            if (categoryMatch != null) {
                return categoryMatch;
            }
            i2++;
        }
    }

    private Category matchWildcard(Match match, int i) {
        int matchPathLength = match.getMatchPathLength();
        for (int i2 = i; i2 < matchPathLength; i2++) {
            Category categoryMatchChildren = matchChildren(match, i2);
            if (categoryMatchChildren != null) {
                match.appendWildcard(i, i2);
                return categoryMatchChildren;
            }
        }
        if (this.category != null) {
            match.appendWildcard(i, matchPathLength);
        }
        return this.category;
    }

    public void append(List<Category> list) {
        Iterator<Category> it = list.iterator();
        while (it.hasNext()) {
            append(it.next());
        }
    }

    public void append(Category category) {
        append(category, category.getMatchPath(), 0);
        this.size++;
    }

    public Category match(Match match) {
        return matchChildren(match, 0);
    }

    public int size() {
        return this.size;
    }
}
