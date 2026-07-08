package net.aihelp.core.util.elva.aiml;

import java.util.Arrays;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.List;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Topic implements AIMLElement {
    private List<Category> categories = new LinkedList();
    private String name;

    public Topic(Attributes attributes) {
        name(attributes.getValue(0));
    }

    public Topic(String str, Category... categoryArr) {
        name(str);
        this.categories.addAll(Arrays.asList(categoryArr));
    }

    @Override // net.aihelp.core.util.elva.aiml.AIMLElement
    public void appendChild(AIMLElement aIMLElement) {
        Category category = (Category) aIMLElement;
        category.setTopic(this);
        this.categories.add(category);
    }

    @Override // net.aihelp.core.util.elva.aiml.AIMLElement
    public void appendChildren(List<AIMLElement> list) {
        Iterator<AIMLElement> it = list.iterator();
        while (it.hasNext()) {
            appendChild(it.next());
        }
    }

    public List<Category> categories() {
        return this.categories;
    }

    public String[] elements() {
        return this.name.split(" ");
    }

    public boolean equals(Object obj) {
        if (obj == null || !(obj instanceof Topic)) {
            return false;
        }
        Topic topic = (Topic) obj;
        return this.name.equals(topic.name) && this.categories.equals(topic.categories);
    }

    public String toString() {
        StringBuilder sb = new StringBuilder();
        Iterator<Category> it = this.categories.iterator();
        while (it.hasNext()) {
            sb.append(it.next());
            sb.append('\n');
        }
        return sb.toString();
    }

    private void name(String str) {
        this.name = str.trim();
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }
}
