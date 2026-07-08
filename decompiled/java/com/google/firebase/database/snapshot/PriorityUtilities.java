package com.google.firebase.database.snapshot;

import com.google.firebase.database.DatabaseException;
import com.google.firebase.database.core.Path;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes5.dex */
public class PriorityUtilities {
    public static Node NullPriority() {
        return EmptyNode.Empty();
    }

    public static boolean isValidPriority(Node node) {
        return node.getPriority().isEmpty() && (node.isEmpty() || (node instanceof DoubleNode) || (node instanceof StringNode) || (node instanceof DeferredValueNode));
    }

    public static Node parsePriority(Object obj) {
        return parsePriority(null, obj);
    }

    public static Node parsePriority(Path path, Object obj) {
        String str;
        Node nodeNodeFromJSON = NodeUtilities.NodeFromJSON(obj);
        if (nodeNodeFromJSON instanceof LongNode) {
            nodeNodeFromJSON = new DoubleNode(Double.valueOf(((Long) nodeNodeFromJSON.getValue()).longValue()), NullPriority());
        }
        if (isValidPriority(nodeNodeFromJSON)) {
            return nodeNodeFromJSON;
        }
        StringBuilder sb = new StringBuilder();
        if (path != null) {
            str = "Path '" + path + JSONUtils.SINGLE_QUOTE;
        } else {
            str = "Node";
        }
        sb.append(str);
        sb.append(" contains invalid priority: Must be a string, double, ServerValue, or null");
        throw new DatabaseException(sb.toString());
    }
}
