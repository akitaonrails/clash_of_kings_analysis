package com.google.firebase.database.core.view.filter;

import com.google.firebase.database.core.Path;
import com.google.firebase.database.core.view.QueryParams;
import com.google.firebase.database.core.view.filter.NodeFilter;
import com.google.firebase.database.snapshot.ChildKey;
import com.google.firebase.database.snapshot.EmptyNode;
import com.google.firebase.database.snapshot.Index;
import com.google.firebase.database.snapshot.IndexedNode;
import com.google.firebase.database.snapshot.NamedNode;
import com.google.firebase.database.snapshot.Node;
import com.google.firebase.database.snapshot.PriorityUtilities;

/* JADX INFO: loaded from: classes5.dex */
public class RangedFilter implements NodeFilter {
    private final NamedNode endPost;
    private final Index index;
    private final IndexedFilter indexedFilter;
    private final NamedNode startPost;

    @Override // com.google.firebase.database.core.view.filter.NodeFilter
    public boolean filtersNodes() {
        return true;
    }

    @Override // com.google.firebase.database.core.view.filter.NodeFilter
    public IndexedNode updatePriority(IndexedNode indexedNode, Node node) {
        return indexedNode;
    }

    public RangedFilter(QueryParams queryParams) {
        this.indexedFilter = new IndexedFilter(queryParams.getIndex());
        this.index = queryParams.getIndex();
        this.startPost = getStartPost(queryParams);
        this.endPost = getEndPost(queryParams);
    }

    public NamedNode getStartPost() {
        return this.startPost;
    }

    public NamedNode getEndPost() {
        return this.endPost;
    }

    private static NamedNode getStartPost(QueryParams queryParams) {
        if (queryParams.hasStart()) {
            return queryParams.getIndex().makePost(queryParams.getIndexStartName(), queryParams.getIndexStartValue());
        }
        return queryParams.getIndex().minPost();
    }

    private static NamedNode getEndPost(QueryParams queryParams) {
        if (queryParams.hasEnd()) {
            return queryParams.getIndex().makePost(queryParams.getIndexEndName(), queryParams.getIndexEndValue());
        }
        return queryParams.getIndex().maxPost();
    }

    public boolean matches(NamedNode namedNode) {
        return this.index.compare(getStartPost(), namedNode) <= 0 && this.index.compare(namedNode, getEndPost()) <= 0;
    }

    @Override // com.google.firebase.database.core.view.filter.NodeFilter
    public IndexedNode updateChild(IndexedNode indexedNode, ChildKey childKey, Node node, Path path, NodeFilter.CompleteChildSource completeChildSource, ChildChangeAccumulator childChangeAccumulator) {
        if (!matches(new NamedNode(childKey, node))) {
            node = EmptyNode.Empty();
        }
        return this.indexedFilter.updateChild(indexedNode, childKey, node, path, completeChildSource, childChangeAccumulator);
    }

    @Override // com.google.firebase.database.core.view.filter.NodeFilter
    public IndexedNode updateFullNode(IndexedNode indexedNode, IndexedNode indexedNode2, ChildChangeAccumulator childChangeAccumulator) {
        IndexedNode indexedNodeFrom;
        if (indexedNode2.getNode().isLeafNode()) {
            indexedNodeFrom = IndexedNode.from(EmptyNode.Empty(), this.index);
        } else {
            IndexedNode indexedNodeUpdatePriority = indexedNode2.updatePriority(PriorityUtilities.NullPriority());
            for (NamedNode namedNode : indexedNode2) {
                if (!matches(namedNode)) {
                    indexedNodeUpdatePriority = indexedNodeUpdatePriority.updateChild(namedNode.getName(), EmptyNode.Empty());
                }
            }
            indexedNodeFrom = indexedNodeUpdatePriority;
        }
        return this.indexedFilter.updateFullNode(indexedNode, indexedNodeFrom, childChangeAccumulator);
    }

    @Override // com.google.firebase.database.core.view.filter.NodeFilter
    public NodeFilter getIndexedFilter() {
        return this.indexedFilter;
    }

    @Override // com.google.firebase.database.core.view.filter.NodeFilter
    public Index getIndex() {
        return this.index;
    }
}
