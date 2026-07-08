package skin.support.load;

import android.content.Context;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import skin.support.utils.SkinConstants;
import skin.support.utils.SkinFileUtils;

/* JADX INFO: loaded from: classes7.dex */
public class SkinAssetsLoader extends SkinSDCardLoader {
    @Override // skin.support.load.SkinSDCardLoader, skin.support.SkinCompatManager.SkinLoaderStrategy
    public float getDimen(Context context, String str, int i) {
        return 0.0f;
    }

    @Override // skin.support.load.SkinSDCardLoader, skin.support.SkinCompatManager.SkinLoaderStrategy
    public String getTargetResourceEntryName(Context context, String str, int i) {
        return null;
    }

    @Override // skin.support.SkinCompatManager.SkinLoaderStrategy
    public int getType() {
        return 0;
    }

    @Override // skin.support.load.SkinSDCardLoader
    protected String getSkinPath(Context context, String str) {
        return copySkinFromAssets(context, str);
    }

    private String copySkinFromAssets(Context context, String str) {
        InputStream inputStreamOpen;
        FileOutputStream fileOutputStream;
        byte[] bArr;
        String absolutePath = new File(SkinFileUtils.getSkinDir(context), str).getAbsolutePath();
        try {
            inputStreamOpen = context.getAssets().open(SkinConstants.SKIN_DEPLOY_PATH + File.separator + str);
            fileOutputStream = new FileOutputStream(absolutePath);
            bArr = new byte[1024];
        } catch (IOException e) {
            e.printStackTrace();
        }
        while (true) {
            int i = inputStreamOpen.read(bArr);
            if (i == -1) {
                break;
            }
            fileOutputStream.write(bArr, 0, i);
            return absolutePath;
        }
        fileOutputStream.close();
        inputStreamOpen.close();
        return absolutePath;
    }
}
