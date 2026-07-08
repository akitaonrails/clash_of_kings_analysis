package net.aihelp.core.util.elva.aiml;

import java.util.Arrays;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.List;
import org.slf4j.Marker;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Aiml implements AIMLElement {
    private final List<Category> categories;
    private final Topic defaultTopic;
    private final List<Topic> topics;
    private String version;

    public Aiml(Attributes attributes) {
        Topic topic = new Topic(Marker.ANY_MARKER, new Category[0]);
        this.defaultTopic = topic;
        this.topics = new LinkedList(Arrays.asList(topic));
        this.categories = new LinkedList();
        this.version = attributes.getValue(0);
    }

    public Aiml(Category... categoryArr) {
        Topic topic = new Topic(Marker.ANY_MARKER, new Category[0]);
        this.defaultTopic = topic;
        this.topics = new LinkedList(Arrays.asList(topic));
        LinkedList linkedList = new LinkedList();
        this.categories = linkedList;
        linkedList.addAll(Arrays.asList(categoryArr));
    }

    @Override // net.aihelp.core.util.elva.aiml.AIMLElement
    public void appendChild(AIMLElement aIMLElement) {
        if (aIMLElement instanceof Category) {
            Category category = (Category) aIMLElement;
            category.setTopic(this.defaultTopic);
            this.defaultTopic.appendChild(category);
            this.categories.add(category);
            return;
        }
        try {
            Topic topic = (Topic) aIMLElement;
            this.topics.add(topic);
            this.categories.addAll(topic.categories());
        } catch (Exception unused) {
        }
    }

    @Override // net.aihelp.core.util.elva.aiml.AIMLElement
    public void appendChildren(List<AIMLElement> list) {
        Iterator<AIMLElement> it = list.iterator();
        while (it.hasNext()) {
            appendChild(it.next());
        }
    }

    public List<Category> children() {
        return this.categories;
    }

    public boolean equals(Object obj) {
        if (obj == null || !(obj instanceof Aiml)) {
            return false;
        }
        return this.categories.equals(((Aiml) obj).categories);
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

    public String getVersion() {
        return this.version;
    }
}
