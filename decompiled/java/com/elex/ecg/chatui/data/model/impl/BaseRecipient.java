package com.elex.ecg.chatui.data.model.impl;

import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.IRecipient;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseRecipient<T> implements IRecipient {
    protected T recipient;

    public BaseRecipient(T t) {
        this.recipient = t;
    }

    @Override // com.elex.ecg.chatui.data.model.IRecipient
    public T getRecipient() {
        return this.recipient;
    }

    public static class Recipient extends BaseRecipient<String> {
        @Override // com.elex.ecg.chatui.data.model.IRecipient
        public String getRecipientId() {
            return null;
        }

        public Recipient(String str) {
            super(str);
        }

        @Override // com.elex.ecg.chatui.data.model.IRecipient
        public String getName() {
            return (String) this.recipient;
        }
    }

    public static class SingleRecipient extends BaseRecipient<IFriend> {
        public SingleRecipient(IFriend iFriend) {
            super(iFriend);
        }

        @Override // com.elex.ecg.chatui.data.model.IRecipient
        public String getName() {
            if (this.recipient == null) {
                return null;
            }
            return ((IFriend) this.recipient).getName();
        }

        @Override // com.elex.ecg.chatui.data.model.IRecipient
        public String getRecipientId() {
            if (this.recipient == null) {
                return null;
            }
            return ((IFriend) this.recipient).getFriendId();
        }
    }

    public static class GroupRecipient extends BaseRecipient<IGroup> {
        public GroupRecipient(IGroup iGroup) {
            super(iGroup);
        }

        @Override // com.elex.ecg.chatui.data.model.IRecipient
        public String getName() {
            if (this.recipient == null) {
                return null;
            }
            return ((IGroup) this.recipient).getName();
        }

        @Override // com.elex.ecg.chatui.data.model.IRecipient
        public String getRecipientId() {
            if (this.recipient == null) {
                return null;
            }
            return ((IGroup) this.recipient).getGroupId();
        }
    }
}
