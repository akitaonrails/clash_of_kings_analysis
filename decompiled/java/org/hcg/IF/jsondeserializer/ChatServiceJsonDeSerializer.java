package org.hcg.IF.jsondeserializer;

import android.util.Log;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONArray;
import com.alibaba.fastjson.JSONException;
import com.alibaba.fastjson.JSONObject;
import com.alibaba.fastjson.parser.Feature;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.amazonaws.services.s3.internal.Constants;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.SharePreferenceUtil;
import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.entities.data.SFSArray;
import com.smartfoxserver.v2.entities.data.SFSDataType;
import com.smartfoxserver.v2.entities.data.SFSDataWrapper;
import com.smartfoxserver.v2.entities.data.SFSObject;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.hcg.IF.chatservicereflect.MailGetNewData;

/* JADX INFO: loaded from: classes7.dex */
public class ChatServiceJsonDeSerializer {
    private static ChatServiceJsonDeSerializer instance = new ChatServiceJsonDeSerializer();

    public static ChatServiceJsonDeSerializer getInstance() {
        return instance;
    }

    private ChatServiceJsonDeSerializer() {
    }

    public SFSObject newFromJsonData(String str) {
        return (SFSObject) getInstance().json2object(str);
    }

    public SFSArray newArrayFromJsonData(String str) {
        return (SFSArray) getInstance().json2Array(str);
    }

    public void flattenObject(Map map, SFSObject sFSObject) {
        for (Map.Entry<String, SFSDataWrapper> entry : sFSObject) {
            String key = entry.getKey();
            SFSDataWrapper value = entry.getValue();
            if (value.getTypeId() == SFSDataType.SFS_OBJECT) {
                HashMap map2 = new HashMap();
                map.put(key, map2);
                flattenObject(map2, (SFSObject) value.getObject());
            } else if (value.getTypeId() == SFSDataType.SFS_ARRAY) {
                ArrayList arrayList = new ArrayList();
                map.put(key, arrayList);
                flattenArray(arrayList, (SFSArray) value.getObject());
            } else {
                map.put(key, value.getObject());
            }
        }
    }

    public void flattenArray(List list, SFSArray sFSArray) {
        for (SFSDataWrapper sFSDataWrapper : sFSArray) {
            if (sFSDataWrapper.getTypeId() == SFSDataType.SFS_OBJECT) {
                HashMap map = new HashMap();
                list.add(map);
                flattenObject(map, (SFSObject) sFSDataWrapper.getObject());
            } else if (sFSDataWrapper.getTypeId() == SFSDataType.SFS_ARRAY) {
                ArrayList arrayList = new ArrayList();
                list.add(arrayList);
                flattenArray(arrayList, (SFSArray) sFSDataWrapper.getObject());
            } else {
                list.add(sFSDataWrapper.getObject());
            }
        }
    }

    public ISFSObject json2object(String str) {
        if (str.length() < 2) {
            throw new IllegalStateException("Can't decode SFSObject. JSON String is too short. Len: " + str.length());
        }
        try {
            return decodeSFSObject(JSONObject.parseObject(str));
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public String object2json(SFSObject sFSObject) {
        HashMap map = new HashMap();
        flattenObject(map, sFSObject);
        return JSON.toJSONString(map);
    }

    public MailGetNewData parseByte(byte[] bArr) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        try {
            MailGetNewData mailGetNewData = (MailGetNewData) JSONObject.parseObject(bArr, MailGetNewData.class, new Feature[0]);
            if (mailGetNewData != null) {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "getNewMail", mailGetNewData.toString());
            }
            return mailGetNewData;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public void parseObject(SFSObject sFSObject) {
        if (sFSObject == null) {
            return;
        }
        try {
            MailGetNewData mailGetNewData = (MailGetNewData) JSONObject.parseObject(object2json(sFSObject), MailGetNewData.class);
            if (mailGetNewData != null) {
                boolean zIsMore = mailGetNewData.isMore();
                String lastUid = mailGetNewData.getLastUid();
                List<MailData> msg = mailGetNewData.getMsg();
                Log.w("mail_run", "parseObject mailList " + mailGetNewData.getMsg().size() + "  :hasMore " + zIsMore + "  : latestUid :" + mailGetNewData.getLastUid());
                if (msg != null && msg.size() != 0) {
                    String str = msg.get(msg.size() - 1).getUid() + AESEncryptionHelper.SEPARATOR + String.valueOf(msg.get(msg.size() - 1).getCreateTime()) + "|80";
                    String currentUserId = UserManager.getInstance().getCurrentUserId();
                    if (currentUserId == null || currentUserId.equals("")) {
                        Log.w("mail_run", "currentuid 为空 ");
                    } else {
                        Log.w("mail_run", "currentuid  " + currentUserId);
                        SharePreferenceUtil.setPreferenceString(ChatServiceController.hostActivity, currentUserId + SharePreferenceUtil.MAIL_UPODATE_DATA, str);
                    }
                }
                MailManager.getInstance().onGetMutiMailData(zIsMore, lastUid, msg);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        } catch (Exception e2) {
            e2.printStackTrace();
        }
    }

    public ISFSArray json2Array(String str) {
        if (str.length() < 2) {
            throw new IllegalStateException("Can't decode SFSObject. JSON String is too short. Len: " + str.length());
        }
        try {
            return decodeSFSArray(JSONObject.parseArray(str));
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    private ISFSObject decodeSFSObject(JSONObject jSONObject) {
        SFSObject sFSObjectNewInstance = SFSObject.newInstance();
        for (String str : jSONObject.keySet()) {
            SFSDataWrapper sFSDataWrapperDecodeJsonObject = decodeJsonObject(jSONObject.get(str));
            if (sFSDataWrapperDecodeJsonObject != null) {
                sFSObjectNewInstance.put(str, sFSDataWrapperDecodeJsonObject);
            } else {
                throw new IllegalStateException("(json2sfsobj) Could not decode value for key: " + ((Object) str));
            }
        }
        return sFSObjectNewInstance;
    }

    private SFSDataWrapper decodeJsonObject(Object obj) {
        if (obj instanceof Integer) {
            return new SFSDataWrapper(SFSDataType.INT, obj);
        }
        if (obj instanceof Long) {
            return new SFSDataWrapper(SFSDataType.LONG, obj);
        }
        if (obj instanceof Double) {
            return new SFSDataWrapper(SFSDataType.DOUBLE, obj);
        }
        if (obj instanceof Boolean) {
            return new SFSDataWrapper(SFSDataType.BOOL, obj);
        }
        if (obj instanceof String) {
            return new SFSDataWrapper(SFSDataType.UTF_STRING, obj);
        }
        if (obj instanceof JSONObject) {
            JSONObject jSONObject = (JSONObject) obj;
            if (jSONObject == null) {
                return new SFSDataWrapper(SFSDataType.NULL, obj);
            }
            return new SFSDataWrapper(SFSDataType.SFS_OBJECT, decodeSFSObject(jSONObject));
        }
        if (obj instanceof JSONArray) {
            return new SFSDataWrapper(SFSDataType.SFS_ARRAY, decodeSFSArray((JSONArray) obj));
        }
        throw new IllegalArgumentException(String.format("Unrecognized DataType while converting JSONObject 2 SFSObject. Object: %s, Type: %s", obj, obj != null ? obj.getClass() : Constants.NULL_VERSION_ID));
    }

    private ISFSArray decodeSFSArray(JSONArray jSONArray) {
        SFSArray sFSArrayNewInstance = SFSArray.newInstance();
        for (Object obj : jSONArray) {
            SFSDataWrapper sFSDataWrapperDecodeJsonObject = decodeJsonObject(obj);
            if (sFSDataWrapperDecodeJsonObject != null) {
                sFSArrayNewInstance.add(sFSDataWrapperDecodeJsonObject);
            } else {
                throw new IllegalStateException("(json2sfarray) Could not decode value for object: " + obj);
            }
        }
        return sFSArrayNewInstance;
    }
}
