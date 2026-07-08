package com.google.android.gms.games.leaderboard;

import android.content.Intent;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.PendingResult;
import com.google.android.gms.common.api.Releasable;
import com.google.android.gms.common.api.Result;

/* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
/* JADX INFO: loaded from: classes3.dex */
@Deprecated
public interface Leaderboards {

    /* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
    @Deprecated
    public interface LeaderboardMetadataResult extends Result, Releasable {
        LeaderboardBuffer getLeaderboards();
    }

    /* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
    @Deprecated
    public interface LoadPlayerScoreResult extends Result {
        LeaderboardScore getScore();
    }

    /* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
    @Deprecated
    public interface LoadScoresResult extends Result, Releasable {
        Leaderboard getLeaderboard();

        LeaderboardScoreBuffer getScores();
    }

    /* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
    @Deprecated
    public interface SubmitScoreResult extends Result, Releasable {
        ScoreSubmissionData getScoreData();
    }

    Intent getAllLeaderboardsIntent(GoogleApiClient googleApiClient);

    Intent getLeaderboardIntent(GoogleApiClient googleApiClient, String str);

    Intent getLeaderboardIntent(GoogleApiClient googleApiClient, String str, int i);

    Intent getLeaderboardIntent(GoogleApiClient googleApiClient, String str, int i, int i2);

    PendingResult<LoadPlayerScoreResult> loadCurrentPlayerLeaderboardScore(GoogleApiClient googleApiClient, String str, int i, int i2);

    PendingResult<LeaderboardMetadataResult> loadLeaderboardMetadata(GoogleApiClient googleApiClient, String str, boolean z);

    PendingResult<LeaderboardMetadataResult> loadLeaderboardMetadata(GoogleApiClient googleApiClient, boolean z);

    PendingResult<LoadScoresResult> loadMoreScores(GoogleApiClient googleApiClient, LeaderboardScoreBuffer leaderboardScoreBuffer, int i, int i2);

    PendingResult<LoadScoresResult> loadPlayerCenteredScores(GoogleApiClient googleApiClient, String str, int i, int i2, int i3);

    PendingResult<LoadScoresResult> loadPlayerCenteredScores(GoogleApiClient googleApiClient, String str, int i, int i2, int i3, boolean z);

    PendingResult<LoadScoresResult> loadTopScores(GoogleApiClient googleApiClient, String str, int i, int i2, int i3);

    PendingResult<LoadScoresResult> loadTopScores(GoogleApiClient googleApiClient, String str, int i, int i2, int i3, boolean z);

    void submitScore(GoogleApiClient googleApiClient, String str, long j);

    void submitScore(GoogleApiClient googleApiClient, String str, long j, String str2);

    PendingResult<SubmitScoreResult> submitScoreImmediate(GoogleApiClient googleApiClient, String str, long j);

    PendingResult<SubmitScoreResult> submitScoreImmediate(GoogleApiClient googleApiClient, String str, long j, String str2);
}
