package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzajd {
    static final String[] zza = {"Blues", "Classic Rock", "Country", "Dance", "Disco", "Funk", "Grunge", "Hip-Hop", "Jazz", "Metal", "New Age", "Oldies", "Other", "Pop", "R&B", "Rap", "Reggae", "Rock", "Techno", "Industrial", "Alternative", "Ska", "Death Metal", "Pranks", "Soundtrack", "Euro-Techno", "Ambient", "Trip-Hop", "Vocal", "Jazz+Funk", "Fusion", "Trance", "Classical", "Instrumental", "Acid", "House", "Game", "Sound Clip", "Gospel", "Noise", "AlternRock", "Bass", "Soul", "Punk", "Space", "Meditative", "Instrumental Pop", "Instrumental Rock", "Ethnic", "Gothic", "Darkwave", "Techno-Industrial", "Electronic", "Pop-Folk", "Eurodance", "Dream", "Southern Rock", "Comedy", "Cult", "Gangsta", "Top 40", "Christian Rap", "Pop/Funk", "Jungle", "Native American", "Cabaret", "New Wave", "Psychadelic", "Rave", "Showtunes", "Trailer", "Lo-Fi", "Tribal", "Acid Punk", "Acid Jazz", "Polka", "Retro", "Musical", "Rock & Roll", "Hard Rock", "Folk", "Folk-Rock", "National Folk", "Swing", "Fast Fusion", "Bebob", "Latin", "Revival", "Celtic", "Bluegrass", "Avantgarde", "Gothic Rock", "Progressive Rock", "Psychedelic Rock", "Symphonic Rock", "Slow Rock", "Big Band", "Chorus", "Easy Listening", "Acoustic", "Humour", "Speech", "Chanson", "Opera", "Chamber Music", "Sonata", "Symphony", "Booty Bass", "Primus", "Porn Groove", "Satire", "Slow Jam", "Club", "Tango", "Samba", "Folklore", "Ballad", "Power Ballad", "Rhythmic Soul", "Freestyle", "Duet", "Punk Rock", "Drum Solo", "A capella", "Euro-House", "Dance Hall", "Goa", "Drum & Bass", "Club-House", "Hardcore", "Terror", "Indie", "BritPop", "Afro-Punk", "Polsk Punk", "Beat", "Christian Gangsta Rap", "Heavy Metal", "Black Metal", "Crossover", "Contemporary Christian", "Christian Rock", "Merengue", "Salsa", "Thrash Metal", "Anime", "Jpop", "Synthpop", "Abstract", "Art Rock", "Baroque", "Bhangra", "Big beat", "Breakbeat", "Chillout", "Downtempo", "Dub", "EBM", "Eclectic", "Electro", "Electroclash", "Emo", "Experimental", "Garage", "Global", "IDM", "Illbient", "Industro-Goth", "Jam Band", "Krautrock", "Leftfield", "Lounge", "Math Rock", "New Romantic", "Nu-Breakz", "Post-Punk", "Post-Rock", "Psytrance", "Shoegaze", "Space Rock", "Trop Rock", "World Music", "Neoclassical", "Audiobook", "Audio theatre", "Neue Deutsche Welle", "Podcast", "Indie-Rock", "G-Funk", "Dubstep", "Garage Rock", "Psybient"};
    public static final /* synthetic */ int zzb = 0;

    /* JADX WARN: Removed duplicated region for block: B:136:0x0267 A[Catch: all -> 0x01f9, TryCatch #0 {all -> 0x01f9, blocks: (B:9:0x0030, B:13:0x003a, B:16:0x0043, B:18:0x004f, B:21:0x005b, B:24:0x0068, B:27:0x0077, B:30:0x0084, B:33:0x0091, B:35:0x009b, B:43:0x00b4, B:44:0x00c5, B:45:0x00d8, B:48:0x00e4, B:51:0x00f1, B:54:0x00fe, B:57:0x010b, B:60:0x0118, B:63:0x0125, B:66:0x0132, B:69:0x013f, B:72:0x014c, B:75:0x015c, B:79:0x0170, B:81:0x0176, B:83:0x018b, B:84:0x0192, B:86:0x0199, B:91:0x01a4, B:96:0x01b0, B:136:0x0267, B:97:0x01c5, B:99:0x01cc, B:101:0x01d6, B:102:0x01ea, B:117:0x0219, B:120:0x0226, B:123:0x0232, B:126:0x023e, B:129:0x024a, B:132:0x0256, B:135:0x0260, B:137:0x027b, B:138:0x0282), top: B:143:0x0022 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static com.google.android.gms.internal.ads.zzbx zza(com.google.android.gms.internal.ads.zzfp r13) {
        /*
            Method dump skipped, instruction units count: 656
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzajd.zza(com.google.android.gms.internal.ads.zzfp):com.google.android.gms.internal.ads.zzbx");
    }

    private static int zzb(zzfp zzfpVar) {
        zzfpVar.zzL(4);
        if (zzfpVar.zzg() == 1684108385) {
            zzfpVar.zzL(8);
            return zzfpVar.zzm();
        }
        zzff.zzf("MetadataUtil", "Failed to parse uint8 attribute value");
        return -1;
    }

    private static zzagr zzc(int i, String str, zzfp zzfpVar, boolean z, boolean z2) {
        int iZzb = zzb(zzfpVar);
        if (z2) {
            iZzb = Math.min(1, iZzb);
        }
        if (iZzb >= 0) {
            return z ? new zzagz(str, null, zzgaa.zzm(Integer.toString(iZzb))) : new zzagk("und", str, Integer.toString(iZzb));
        }
        zzff.zzf("MetadataUtil", "Failed to parse uint8 attribute: ".concat(zzaio.zzf(i)));
        return null;
    }

    private static zzagz zzd(int i, String str, zzfp zzfpVar) {
        int iZzg = zzfpVar.zzg();
        if (zzfpVar.zzg() == 1684108385 && iZzg >= 22) {
            zzfpVar.zzL(10);
            int iZzq = zzfpVar.zzq();
            if (iZzq > 0) {
                StringBuilder sb = new StringBuilder();
                sb.append(iZzq);
                String string = sb.toString();
                int iZzq2 = zzfpVar.zzq();
                if (iZzq2 > 0) {
                    string = string + "/" + iZzq2;
                }
                return new zzagz(str, null, zzgaa.zzm(string));
            }
        }
        zzff.zzf("MetadataUtil", "Failed to parse index/count attribute: ".concat(zzaio.zzf(i)));
        return null;
    }

    private static zzagz zze(int i, String str, zzfp zzfpVar) {
        int iZzg = zzfpVar.zzg();
        if (zzfpVar.zzg() == 1684108385) {
            zzfpVar.zzL(8);
            return new zzagz(str, null, zzgaa.zzm(zzfpVar.zzz(iZzg - 16)));
        }
        zzff.zzf("MetadataUtil", "Failed to parse text attribute: ".concat(zzaio.zzf(i)));
        return null;
    }
}
