package com.parse;

import android.content.Context;
import com.amazonaws.services.s3.model.InstructionFileId;
import java.io.File;
import java.io.FilenameFilter;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.io.UnsupportedEncodingException;
import java.util.Arrays;
import java.util.Comparator;
import java.util.Date;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseKeyValueCache {
    static final int DEFAULT_MAX_KEY_VALUE_CACHE_BYTES = 2097152;
    static final int DEFAULT_MAX_KEY_VALUE_CACHE_FILES = 1000;
    private static final String DIR_NAME = "ParseKeyValueCache";
    private static final Object MUTEX_IO = new Object();
    private static final String TAG = "ParseKeyValueCache";
    private static File directory = null;
    static int maxKeyValueCacheBytes = 2097152;
    static int maxKeyValueCacheFiles = 1000;

    ParseKeyValueCache() {
    }

    static void initialize(Context context) {
        initialize(new File(context.getCacheDir(), "ParseKeyValueCache"));
    }

    static void initialize(File file) {
        if (!file.isDirectory() && !file.mkdir()) {
            throw new RuntimeException("Could not create ParseKeyValueCache directory");
        }
        directory = file;
    }

    private static File getKeyValueCacheDir() {
        File file = directory;
        if (file == null || !file.exists()) {
            directory.mkdir();
        }
        return directory;
    }

    static int size() {
        File[] fileArrListFiles = getKeyValueCacheDir().listFiles();
        if (fileArrListFiles == null) {
            return 0;
        }
        return fileArrListFiles.length;
    }

    private static File getKeyValueCacheFile(String str) {
        final String str2 = InstructionFileId.DOT + str;
        File[] fileArrListFiles = getKeyValueCacheDir().listFiles(new FilenameFilter() { // from class: com.parse.ParseKeyValueCache.1
            @Override // java.io.FilenameFilter
            public boolean accept(File file, String str3) {
                return str3.endsWith(str2);
            }
        });
        if (fileArrListFiles == null || fileArrListFiles.length == 0) {
            return null;
        }
        return fileArrListFiles[0];
    }

    private static long getKeyValueCacheAge(File file) {
        String name = file.getName();
        try {
            return Long.parseLong(name.substring(0, name.indexOf(46)));
        } catch (NumberFormatException unused) {
            return 0L;
        }
    }

    private static File createKeyValueCacheFile(String str) {
        return new File(getKeyValueCacheDir(), String.valueOf(new Date().getTime()) + '.' + str);
    }

    static void clearKeyValueCacheDir() {
        synchronized (MUTEX_IO) {
            File keyValueCacheDir = getKeyValueCacheDir();
            if (keyValueCacheDir == null) {
                return;
            }
            File[] fileArrListFiles = keyValueCacheDir.listFiles();
            if (fileArrListFiles == null) {
                return;
            }
            for (File file : fileArrListFiles) {
                file.delete();
            }
        }
    }

    static void saveToKeyValueCache(String str, String str2) {
        synchronized (MUTEX_IO) {
            File keyValueCacheFile = getKeyValueCacheFile(str);
            if (keyValueCacheFile != null) {
                keyValueCacheFile.delete();
            }
            try {
                ParseFileUtils.writeByteArrayToFile(createKeyValueCacheFile(str), str2.getBytes("UTF-8"));
            } catch (UnsupportedEncodingException | IOException unused) {
            }
            File[] fileArrListFiles = getKeyValueCacheDir().listFiles();
            if (fileArrListFiles != null && fileArrListFiles.length != 0) {
                int length = fileArrListFiles.length;
                int length2 = 0;
                for (File file : fileArrListFiles) {
                    length2 = (int) (((long) length2) + file.length());
                }
                if (length > maxKeyValueCacheFiles || length2 > maxKeyValueCacheBytes) {
                    Arrays.sort(fileArrListFiles, new Comparator<File>() { // from class: com.parse.ParseKeyValueCache.2
                        @Override // java.util.Comparator
                        public int compare(File file2, File file3) {
                            int iCompareTo = Long.valueOf(file2.lastModified()).compareTo(Long.valueOf(file3.lastModified()));
                            return iCompareTo != 0 ? iCompareTo : file2.getName().compareTo(file3.getName());
                        }
                    });
                    for (File file2 : fileArrListFiles) {
                        length--;
                        length2 = (int) (((long) length2) - file2.length());
                        file2.delete();
                        if (length <= maxKeyValueCacheFiles && length2 <= maxKeyValueCacheBytes) {
                            break;
                        }
                    }
                }
            }
        }
    }

    static void clearFromKeyValueCache(String str) {
        synchronized (MUTEX_IO) {
            File keyValueCacheFile = getKeyValueCacheFile(str);
            if (keyValueCacheFile != null) {
                keyValueCacheFile.delete();
            }
        }
    }

    static String loadFromKeyValueCache(String str, long j) {
        synchronized (MUTEX_IO) {
            File keyValueCacheFile = getKeyValueCacheFile(str);
            if (keyValueCacheFile == null) {
                return null;
            }
            Date date = new Date();
            if (getKeyValueCacheAge(keyValueCacheFile) < Math.max(0L, date.getTime() - j)) {
                return null;
            }
            keyValueCacheFile.setLastModified(date.getTime());
            try {
                RandomAccessFile randomAccessFile = new RandomAccessFile(keyValueCacheFile, "r");
                byte[] bArr = new byte[(int) randomAccessFile.length()];
                randomAccessFile.readFully(bArr);
                randomAccessFile.close();
                return new String(bArr, "UTF-8");
            } catch (IOException e) {
                PLog.e("ParseKeyValueCache", "error reading from cache", e);
                return null;
            }
        }
    }

    static JSONObject jsonFromKeyValueCache(String str, long j) {
        String strLoadFromKeyValueCache = loadFromKeyValueCache(str, j);
        if (strLoadFromKeyValueCache == null) {
            return null;
        }
        try {
            return new JSONObject(strLoadFromKeyValueCache);
        } catch (JSONException e) {
            PLog.e("ParseKeyValueCache", "corrupted cache for " + str, e);
            clearFromKeyValueCache(str);
            return null;
        }
    }
}
