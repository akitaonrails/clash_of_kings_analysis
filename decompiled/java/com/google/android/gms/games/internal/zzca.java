package com.google.android.gms.games.internal;

import android.os.Bundle;
import android.os.Parcel;
import android.os.RemoteException;
import com.google.android.gms.common.data.DataHolder;
import com.google.android.gms.drive.Contents;
import com.google.android.gms.fitness.FitnessStatusCodes;
import com.google.android.gms.games.GamesActivityResultCodes;
import com.google.android.gms.games.video.VideoCapabilities;
import com.google.android.gms.nearby.connection.ConnectionsStatusCodes;
import com.google.firebase.FirebaseError;

/* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
/* JADX INFO: loaded from: classes3.dex */
public abstract class zzca extends com.google.android.gms.internal.games.zzb implements zzcb {
    public zzca() {
        super("com.google.android.gms.games.internal.IGamesCallbacks");
    }

    @Override // com.google.android.gms.internal.games.zzb
    protected final boolean zza(int i, Parcel parcel, Parcel parcel2, int i2) throws RemoteException {
        if (i == 6001 || i == 6002) {
            parcel.readString();
            com.google.android.gms.internal.games.zzc.zzb(parcel);
        } else if (i == 12011) {
            DataHolder dataHolder = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
            com.google.android.gms.internal.games.zzc.zzb(parcel);
            zzf(dataHolder);
        } else if (i == 12012) {
            int i3 = parcel.readInt();
            String string = parcel.readString();
            com.google.android.gms.internal.games.zzc.zzb(parcel);
            zzr(i3, string);
        } else if (i == 13001) {
            com.google.android.gms.internal.games.zzc.zzb(parcel);
        } else if (i == 13002) {
            parcel.readInt();
            com.google.android.gms.internal.games.zzc.zzb(parcel);
        } else if (i == 19001) {
            int i4 = parcel.readInt();
            VideoCapabilities videoCapabilities = (VideoCapabilities) com.google.android.gms.internal.games.zzc.zza(parcel, VideoCapabilities.CREATOR);
            com.google.android.gms.internal.games.zzc.zzb(parcel);
            zzv(i4, videoCapabilities);
        } else if (i != 19002) {
            switch (i) {
                case FitnessStatusCodes.CONFLICTING_DATA_TYPE /* 5001 */:
                    parcel.readInt();
                    parcel.readString();
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    break;
                case FitnessStatusCodes.INCONSISTENT_DATA_TYPE /* 5002 */:
                    DataHolder dataHolder2 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzc(dataHolder2);
                    break;
                case FitnessStatusCodes.DATA_TYPE_NOT_FOUND /* 5003 */:
                    int i5 = parcel.readInt();
                    String string2 = parcel.readString();
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzb(i5, string2);
                    break;
                case FitnessStatusCodes.APP_MISMATCH /* 5004 */:
                    DataHolder dataHolder3 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzj(dataHolder3);
                    break;
                case FitnessStatusCodes.UNKNOWN_AUTH_ERROR /* 5005 */:
                    DataHolder dataHolder4 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    DataHolder dataHolder5 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzi(dataHolder4, dataHolder5);
                    break;
                case FitnessStatusCodes.MISSING_BLE_PERMISSION /* 5006 */:
                    DataHolder dataHolder6 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzn(dataHolder6);
                    break;
                case FitnessStatusCodes.UNSUPPORTED_PLATFORM /* 5007 */:
                    DataHolder dataHolder7 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzm(dataHolder7);
                    break;
                case FitnessStatusCodes.TRANSIENT_ERROR /* 5008 */:
                    DataHolder dataHolder8 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzg(dataHolder8);
                    break;
                case FitnessStatusCodes.EQUIVALENT_SESSION_ENDED /* 5009 */:
                    DataHolder dataHolder9 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    zzh(dataHolder9);
                    break;
                case FitnessStatusCodes.APP_NOT_FIT_ENABLED /* 5010 */:
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    break;
                case FitnessStatusCodes.API_EXCEPTION /* 5011 */:
                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                    break;
                default:
                    switch (i) {
                        case 5016:
                            zzo();
                            break;
                        case 5017:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.DATA_SOURCE_NOT_FOUND /* 5018 */:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.DATASET_TIMESTAMP_INCONSISTENT_WITH_UPDATE_TIME_RANGE /* 5019 */:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.INVALID_SESSION_TIMESTAMPS /* 5020 */:
                            parcel.readInt();
                            parcel.readString();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.INVALID_DATA_POINT /* 5021 */:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.INVALID_TIMESTAMP /* 5022 */:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.DATA_TYPE_NOT_ALLOWED_FOR_API /* 5023 */:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.REQUIRES_APP_WHITELISTING /* 5024 */:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.INVALID_PERMISSION /* 5025 */:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.ACCESS_BLOCKED /* 5026 */:
                            parcel.createStringArray();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case FitnessStatusCodes.INVALID_ACTIVITY_TYPE /* 5027 */:
                            parcel.createStringArray();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5028:
                            parcel.createStringArray();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5029:
                            parcel.createStringArray();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5030:
                            parcel.createStringArray();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5031:
                            parcel.createStringArray();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5032:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5033:
                            parcel.readInt();
                            parcel.readInt();
                            parcel.readString();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5034:
                            parcel.readInt();
                            parcel.readString();
                            com.google.android.gms.internal.games.zzc.zzg(parcel);
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5035:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5036:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5037:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5038:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5039:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 5040:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 9001:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 11001:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 12001:
                            DataHolder dataHolder10 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            zzt(dataHolder10);
                            break;
                        case 14001:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 15001:
                            DataHolder dataHolder11 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            zzl(dataHolder11);
                            break;
                        case FirebaseError.ERROR_CUSTOM_TOKEN_MISMATCH /* 17002 */:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 19008:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 19009:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 19010:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20001:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20002:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20003:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20004:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20005:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20006:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20007:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20008:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20009:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20012:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 20019:
                            int i6 = parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            zzd(i6);
                            break;
                        case 20020:
                            int i7 = parcel.readInt();
                            Bundle bundle = (Bundle) com.google.android.gms.internal.games.zzc.zza(parcel, Bundle.CREATOR);
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            zze(i7, bundle);
                            break;
                        case 23001:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 23002:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 23003:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 23004:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 23005:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 24002:
                            com.google.android.gms.internal.games.zzc.zzg(parcel);
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 25002:
                            parcel.readString();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 25003:
                            parcel.readString();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 25004:
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        case 25005:
                            parcel.readInt();
                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                            break;
                        default:
                            switch (i) {
                                case 8001:
                                    DataHolder dataHolder12 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    zzk(dataHolder12);
                                    break;
                                case 8002:
                                    parcel.readInt();
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case 8003:
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case ConnectionsStatusCodes.STATUS_CONNECTION_REJECTED /* 8004 */:
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case ConnectionsStatusCodes.STATUS_NOT_CONNECTED_TO_ENDPOINT /* 8005 */:
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case 8006:
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case 8007:
                                    parcel.readInt();
                                    parcel.readString();
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case ConnectionsStatusCodes.STATUS_ALREADY_HAVE_ACTIVE_STRATEGY /* 8008 */:
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case ConnectionsStatusCodes.STATUS_OUT_OF_ORDER_API_CALL /* 8009 */:
                                    parcel.readString();
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                case 8010:
                                    parcel.readString();
                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                    break;
                                default:
                                    switch (i) {
                                        case 10001:
                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                            break;
                                        case 10002:
                                            parcel.readString();
                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                            break;
                                        case GamesActivityResultCodes.RESULT_LICENSE_FAILED /* 10003 */:
                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                            break;
                                        case GamesActivityResultCodes.RESULT_APP_MISCONFIGURED /* 10004 */:
                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                            break;
                                        case 10005:
                                            parcel.readInt();
                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                            break;
                                        case GamesActivityResultCodes.RESULT_NETWORK_FAILURE /* 10006 */:
                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                            break;
                                        default:
                                            switch (i) {
                                                case 12004:
                                                    DataHolder dataHolder13 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                                                    Contents contents = (Contents) com.google.android.gms.internal.games.zzc.zza(parcel, Contents.CREATOR);
                                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                    zzs(dataHolder13, contents);
                                                    break;
                                                case 12005:
                                                    DataHolder dataHolder14 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                    zzp(dataHolder14);
                                                    break;
                                                case 12006:
                                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                    break;
                                                case 12007:
                                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                    break;
                                                case 12008:
                                                    com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                    break;
                                                default:
                                                    switch (i) {
                                                        case 12014:
                                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                            break;
                                                        case 12015:
                                                            parcel.readInt();
                                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                            break;
                                                        case 12016:
                                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                            break;
                                                        case 12017:
                                                            DataHolder dataHolder15 = (DataHolder) com.google.android.gms.internal.games.zzc.zza(parcel, DataHolder.CREATOR);
                                                            String string3 = parcel.readString();
                                                            Contents contents2 = (Contents) com.google.android.gms.internal.games.zzc.zza(parcel, Contents.CREATOR);
                                                            Contents contents3 = (Contents) com.google.android.gms.internal.games.zzc.zza(parcel, Contents.CREATOR);
                                                            Contents contents4 = (Contents) com.google.android.gms.internal.games.zzc.zza(parcel, Contents.CREATOR);
                                                            com.google.android.gms.internal.games.zzc.zzb(parcel);
                                                            zzq(dataHolder15, string3, contents2, contents3, contents4);
                                                            break;
                                                        default:
                                                            return false;
                                                    }
                                                    break;
                                            }
                                            break;
                                    }
                                    break;
                            }
                            break;
                    }
                    break;
            }
        } else {
            int i8 = parcel.readInt();
            boolean zZzg = com.google.android.gms.internal.games.zzc.zzg(parcel);
            com.google.android.gms.internal.games.zzc.zzb(parcel);
            zzu(i8, zZzg);
        }
        parcel2.writeNoException();
        return true;
    }
}
