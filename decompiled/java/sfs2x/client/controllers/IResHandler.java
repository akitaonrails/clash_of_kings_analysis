package sfs2x.client.controllers;

import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.IMessage;

/* JADX INFO: loaded from: classes7.dex */
public interface IResHandler {
    void handleResponse(ISmartFox iSmartFox, SystemController systemController, IMessage iMessage) throws Exception;
}
