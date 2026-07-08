package com.twitter.sdk.android.tweetui;

import android.os.Handler;
import android.os.Looper;
import com.google.gson.Gson;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.twitter.sdk.android.core.Callback;
import com.twitter.sdk.android.core.Result;
import com.twitter.sdk.android.core.Twitter;
import com.twitter.sdk.android.core.TwitterException;
import com.twitter.sdk.android.core.internal.scribe.ScribeItem;
import com.twitter.sdk.android.core.models.Tweet;
import com.twitter.sdk.android.tweetui.TimelineDelegate;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;

/* JADX INFO: loaded from: classes3.dex */
class FilterTimelineDelegate extends TimelineDelegate<Tweet> {
    static final String TOTAL_APPLIED_FILTERS_JSON_PROP = "total_filters";
    static final String TWEETS_COUNT_JSON_PROP = "tweet_count";
    static final String TWEETS_FILTERED_JSON_PROP = "tweets_filtered";
    final Gson gson;
    final TimelineFilter timelineFilter;
    final TweetUi tweetUi;

    public FilterTimelineDelegate(Timeline<Tweet> timeline, TimelineFilter timelineFilter) {
        super(timeline);
        this.gson = new Gson();
        this.timelineFilter = timelineFilter;
        this.tweetUi = TweetUi.getInstance();
    }

    @Override // com.twitter.sdk.android.tweetui.TimelineDelegate
    public void refresh(Callback<TimelineResult<Tweet>> callback) {
        this.timelineStateHolder.resetCursors();
        loadNext(this.timelineStateHolder.positionForNext(), new TimelineFilterCallback(new TimelineDelegate.RefreshCallback(callback, this.timelineStateHolder), this.timelineFilter));
    }

    @Override // com.twitter.sdk.android.tweetui.TimelineDelegate
    public void next(Callback<TimelineResult<Tweet>> callback) {
        loadNext(this.timelineStateHolder.positionForNext(), new TimelineFilterCallback(new TimelineDelegate.NextCallback(callback, this.timelineStateHolder), this.timelineFilter));
    }

    @Override // com.twitter.sdk.android.tweetui.TimelineDelegate
    public void previous() {
        loadPrevious(this.timelineStateHolder.positionForPrevious(), new TimelineFilterCallback(new TimelineDelegate.PreviousCallback(this.timelineStateHolder), this.timelineFilter));
    }

    class TimelineFilterCallback extends Callback<TimelineResult<Tweet>> {
        final TimelineDelegate<Tweet>.DefaultCallback callback;
        final TimelineFilter timelineFilter;
        final Handler handler = new Handler(Looper.getMainLooper());
        final ExecutorService executorService = Twitter.getInstance().getExecutorService();

        TimelineFilterCallback(TimelineDelegate<Tweet>.DefaultCallback defaultCallback, TimelineFilter timelineFilter) {
            this.callback = defaultCallback;
            this.timelineFilter = timelineFilter;
        }

        @Override // com.twitter.sdk.android.core.Callback
        public void success(final Result<TimelineResult<Tweet>> result) {
            this.executorService.execute(new Runnable() { // from class: com.twitter.sdk.android.tweetui.FilterTimelineDelegate.TimelineFilterCallback.1
                /* JADX WARN: Multi-variable type inference failed */
                /* JADX WARN: Type inference fix 'apply assigned field type' failed
                java.lang.UnsupportedOperationException: ArgType.getObject(), call class: class jadx.core.dex.instructions.args.ArgType$UnknownArg
                	at jadx.core.dex.instructions.args.ArgType.getObject(ArgType.java:593)
                	at jadx.core.dex.attributes.nodes.ClassTypeVarsAttr.getTypeVarsMapFor(ClassTypeVarsAttr.java:35)
                	at jadx.core.dex.nodes.utils.TypeUtils.replaceClassGenerics(TypeUtils.java:177)
                	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.insertExplicitUseCast(FixTypesVisitor.java:397)
                	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.tryFieldTypeWithNewCasts(FixTypesVisitor.java:359)
                	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.applyFieldType(FixTypesVisitor.java:309)
                	at jadx.core.dex.visitors.typeinference.FixTypesVisitor.visit(FixTypesVisitor.java:94)
                 */
                @Override // java.lang.Runnable
                public void run() {
                    List<Tweet> listFilter = TimelineFilterCallback.this.timelineFilter.filter(((TimelineResult) result.data).items);
                    final TimelineResult<Tweet> timelineResultBuildTimelineResult = TimelineFilterCallback.this.buildTimelineResult(((TimelineResult) result.data).timelineCursor, listFilter);
                    TimelineFilterCallback.this.handler.post(new Runnable() { // from class: com.twitter.sdk.android.tweetui.FilterTimelineDelegate.TimelineFilterCallback.1.1
                        @Override // java.lang.Runnable
                        public void run() {
                            TimelineFilterCallback.this.callback.success(new Result<>(timelineResultBuildTimelineResult, result.response));
                        }
                    });
                    FilterTimelineDelegate.this.scribeFilteredTimeline(((TimelineResult) result.data).items, listFilter);
                }
            });
        }

        @Override // com.twitter.sdk.android.core.Callback
        public void failure(TwitterException twitterException) {
            TimelineDelegate<Tweet>.DefaultCallback defaultCallback = this.callback;
            if (defaultCallback != null) {
                defaultCallback.failure(twitterException);
            }
        }

        TimelineResult<Tweet> buildTimelineResult(TimelineCursor timelineCursor, List<Tweet> list) {
            return new TimelineResult<>(timelineCursor, list);
        }
    }

    void scribeFilteredTimeline(List<Tweet> list, List<Tweet> list2) {
        int size = list.size();
        ScribeItem scribeItemFromMessage = ScribeItem.fromMessage(getJsonMessage(size, size - list2.size(), this.timelineFilter.totalFilters()));
        ArrayList arrayList = new ArrayList();
        arrayList.add(scribeItemFromMessage);
        this.tweetUi.scribe(ScribeConstants.getTfwClientFilterTimelineNamespace(TweetTimelineListAdapter.getTimelineType(this.timeline)), arrayList);
    }

    private String getJsonMessage(int i, int i2, int i3) {
        JsonObject jsonObject = new JsonObject();
        jsonObject.addProperty(TWEETS_COUNT_JSON_PROP, Integer.valueOf(i));
        jsonObject.addProperty(TWEETS_FILTERED_JSON_PROP, Integer.valueOf(i - i2));
        jsonObject.addProperty(TOTAL_APPLIED_FILTERS_JSON_PROP, Integer.valueOf(i3));
        return this.gson.toJson((JsonElement) jsonObject);
    }
}
