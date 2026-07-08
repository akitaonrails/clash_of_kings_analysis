package org.hcg.util;

import android.app.Activity;
import org.hcg.IF.IF;
import org.hcg.stac.empire.publish.IPublishChannel;

/* JADX INFO: loaded from: classes7.dex */
public class GameContext {
    private static IPublishChannel gamePublisher;

    public static Activity getActivityInstance() {
        return IF.getInstance();
    }

    public static IF getGameInstance() {
        return (IF) getActivityInstance();
    }

    public static IPublishChannel getGamePublisher() {
        if (gamePublisher == null) {
            gamePublisher = getGameInstance().getPublishImpl();
        }
        if (gamePublisher == null) {
            try {
                gamePublisher = (IPublishChannel) Class.forName("com.clash.of.publish.GlobalPublishImpl").newInstance();
            } catch (Exception unused) {
            }
        }
        IPublishChannel iPublishChannel = gamePublisher;
        if (iPublishChannel != null) {
            return iPublishChannel;
        }
        throw new RuntimeException("init-Publisher-failed..");
    }
}
