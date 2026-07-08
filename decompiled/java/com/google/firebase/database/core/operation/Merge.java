package com.google.firebase.database.core.operation;

import com.google.firebase.database.core.CompoundWrite;
import com.google.firebase.database.core.Path;
import com.google.firebase.database.core.operation.Operation;
import com.google.firebase.database.snapshot.ChildKey;

/* JADX INFO: loaded from: classes5.dex */
public class Merge extends Operation {
    private final CompoundWrite children;

    public Merge(OperationSource operationSource, Path path, CompoundWrite compoundWrite) {
        super(Operation.OperationType.Merge, operationSource, path);
        this.children = compoundWrite;
    }

    public CompoundWrite getChildren() {
        return this.children;
    }

    @Override // com.google.firebase.database.core.operation.Operation
    public Operation operationForChild(ChildKey childKey) {
        if (this.path.isEmpty()) {
            CompoundWrite compoundWriteChildCompoundWrite = this.children.childCompoundWrite(new Path(childKey));
            if (compoundWriteChildCompoundWrite.isEmpty()) {
                return null;
            }
            if (compoundWriteChildCompoundWrite.rootWrite() != null) {
                return new Overwrite(this.source, Path.getEmptyPath(), compoundWriteChildCompoundWrite.rootWrite());
            }
            return new Merge(this.source, Path.getEmptyPath(), compoundWriteChildCompoundWrite);
        }
        if (this.path.getFront().equals(childKey)) {
            return new Merge(this.source, this.path.popFront(), this.children);
        }
        return null;
    }

    public String toString() {
        return String.format("Merge { path=%s, source=%s, children=%s }", getPath(), getSource(), this.children);
    }
}
