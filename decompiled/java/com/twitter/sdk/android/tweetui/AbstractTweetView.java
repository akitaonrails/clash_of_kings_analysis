package com.twitter.sdk.android.tweetui;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.squareup.picasso.Picasso;
import com.twitter.sdk.android.core.IntentUtils;
import com.twitter.sdk.android.core.Twitter;
import com.twitter.sdk.android.core.internal.UserUtils;
import com.twitter.sdk.android.core.internal.VineCardUtils;
import com.twitter.sdk.android.core.internal.scribe.ScribeItem;
import com.twitter.sdk.android.core.models.Card;
import com.twitter.sdk.android.core.models.ImageValue;
import com.twitter.sdk.android.core.models.MediaEntity;
import com.twitter.sdk.android.core.models.Tweet;
import com.twitter.sdk.android.tweetui.internal.AspectRatioFrameLayout;
import com.twitter.sdk.android.tweetui.internal.MediaBadgeView;
import com.twitter.sdk.android.tweetui.internal.SpanClickHandler;
import com.twitter.sdk.android.tweetui.internal.TweetMediaUtils;
import com.twitter.sdk.android.tweetui.internal.TweetMediaView;
import java.text.DateFormat;
import java.util.Collections;
import java.util.Date;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
abstract class AbstractTweetView extends RelativeLayout {
    static final double DEFAULT_ASPECT_RATIO = 1.7777777777777777d;
    static final int DEFAULT_STYLE = R.style.tw__TweetLightStyle;
    static final String EMPTY_STRING = "";
    static final long INVALID_ID = -1;
    static final double MEDIA_BG_DARK_OPACITY = 0.12d;
    static final double MEDIA_BG_LIGHT_OPACITY = 0.08d;
    static final double SECONDARY_TEXT_COLOR_DARK_OPACITY = 0.35d;
    static final double SECONDARY_TEXT_COLOR_LIGHT_OPACITY = 0.4d;
    static final String TAG = "TweetUi";
    int actionColor;
    int actionHighlightColor;
    TextView contentView;
    final DependencyProvider dependencyProvider;
    TextView fullNameView;
    private LinkClickListener linkClickListener;
    MediaBadgeView mediaBadgeView;
    int mediaBgColor;
    AspectRatioFrameLayout mediaContainer;
    private Uri permalinkUri;
    int photoErrorResId;
    int primaryTextColor;
    TextView screenNameView;
    int secondaryTextColor;
    int styleResId;
    Tweet tweet;
    boolean tweetActionsEnabled;
    TweetLinkClickListener tweetLinkClickListener;
    TweetMediaClickListener tweetMediaClickListener;
    TweetMediaView tweetMediaView;

    protected abstract double getAspectRatioForPhotoEntity(int i);

    abstract int getLayout();

    abstract String getViewTypeName();

    AbstractTweetView(Context context, AttributeSet attributeSet, int i, DependencyProvider dependencyProvider) {
        super(context, attributeSet, i);
        this.dependencyProvider = dependencyProvider;
        inflateView(context);
        findSubviews();
    }

    private void inflateView(Context context) {
        LayoutInflater.from(context).inflate(getLayout(), (ViewGroup) this, true);
    }

    boolean isTweetUiEnabled() {
        if (isInEditMode()) {
            return false;
        }
        try {
            this.dependencyProvider.getTweetUi();
            return true;
        } catch (IllegalStateException e) {
            Twitter.getLogger().e(TAG, e.getMessage());
            setEnabled(false);
            return false;
        }
    }

    void findSubviews() {
        this.fullNameView = (TextView) findViewById(R.id.tw__tweet_author_full_name);
        this.screenNameView = (TextView) findViewById(R.id.tw__tweet_author_screen_name);
        this.mediaContainer = (AspectRatioFrameLayout) findViewById(R.id.tw__aspect_ratio_media_container);
        this.tweetMediaView = (TweetMediaView) findViewById(R.id.tweet_media_view);
        this.contentView = (TextView) findViewById(R.id.tw__tweet_text);
        this.mediaBadgeView = (MediaBadgeView) findViewById(R.id.tw__tweet_media_badge);
    }

    public long getTweetId() {
        Tweet tweet = this.tweet;
        if (tweet == null) {
            return -1L;
        }
        return tweet.id;
    }

    public void setTweet(Tweet tweet) {
        this.tweet = tweet;
        render();
    }

    public Tweet getTweet() {
        return this.tweet;
    }

    public void setTweetMediaClickListener(TweetMediaClickListener tweetMediaClickListener) {
        this.tweetMediaClickListener = tweetMediaClickListener;
        this.tweetMediaView.setTweetMediaClickListener(tweetMediaClickListener);
    }

    public void setTweetLinkClickListener(TweetLinkClickListener tweetLinkClickListener) {
        this.tweetLinkClickListener = tweetLinkClickListener;
    }

    void render() {
        Tweet displayTweet = TweetUtils.getDisplayTweet(this.tweet);
        setName(displayTweet);
        setScreenName(displayTweet);
        setTweetMedia(displayTweet);
        setText(displayTweet);
        setContentDescription(displayTweet);
        if (TweetUtils.isTweetResolvable(this.tweet)) {
            setPermalinkUri(this.tweet.user.screenName, Long.valueOf(getTweetId()));
        } else {
            this.permalinkUri = null;
        }
        setPermalinkLauncher();
        scribeImpression();
    }

    Uri getPermalinkUri() {
        return this.permalinkUri;
    }

    void setPermalinkUri(String str, Long l) {
        if (l.longValue() <= 0) {
            return;
        }
        this.permalinkUri = TweetUtils.getPermalink(str, l.longValue());
    }

    private void setPermalinkLauncher() {
        setOnClickListener(new PermalinkClickListener());
    }

    void launchPermalink() {
        if (IntentUtils.safeStartActivity(getContext(), new Intent("android.intent.action.VIEW", getPermalinkUri()))) {
            return;
        }
        Twitter.getLogger().e(TAG, "Activity cannot be found to open permalink URI");
    }

    void scribeImpression() {
        if (this.tweet != null) {
            this.dependencyProvider.getTweetScribeClient().impression(this.tweet, getViewTypeName(), this.tweetActionsEnabled);
        }
    }

    void scribePermalinkClick() {
        if (this.tweet != null) {
            this.dependencyProvider.getTweetScribeClient().click(this.tweet, getViewTypeName());
        }
    }

    void scribeCardImpression(Long l, Card card) {
        this.dependencyProvider.getVideoScribeClient().impression(ScribeItem.fromTweetCard(l.longValue(), card));
    }

    void scribeMediaEntityImpression(long j, MediaEntity mediaEntity) {
        this.dependencyProvider.getVideoScribeClient().impression(ScribeItem.fromMediaEntity(j, mediaEntity));
    }

    private void setName(Tweet tweet) {
        if (tweet != null && tweet.user != null) {
            this.fullNameView.setText(Utils.stringOrEmpty(tweet.user.name));
        } else {
            this.fullNameView.setText("");
        }
    }

    private void setScreenName(Tweet tweet) {
        if (tweet != null && tweet.user != null) {
            this.screenNameView.setText(UserUtils.formatScreenName(Utils.stringOrEmpty(tweet.user.screenName)));
        } else {
            this.screenNameView.setText("");
        }
    }

    private void setText(Tweet tweet) {
        this.contentView.setImportantForAccessibility(2);
        CharSequence charSequenceCharSeqOrEmpty = Utils.charSeqOrEmpty(getLinkifiedText(tweet));
        SpanClickHandler.enableClicksOnSpans(this.contentView);
        if (!TextUtils.isEmpty(charSequenceCharSeqOrEmpty)) {
            this.contentView.setText(charSequenceCharSeqOrEmpty);
            this.contentView.setVisibility(0);
        } else {
            this.contentView.setText("");
            this.contentView.setVisibility(8);
        }
    }

    final void setTweetMedia(Tweet tweet) {
        clearTweetMedia();
        if (tweet == null) {
            return;
        }
        if (tweet.card != null && VineCardUtils.isVine(tweet.card)) {
            Card card = tweet.card;
            ImageValue imageValue = VineCardUtils.getImageValue(card);
            String streamUrl = VineCardUtils.getStreamUrl(card);
            if (imageValue == null || TextUtils.isEmpty(streamUrl)) {
                return;
            }
            setViewsForMedia(getAspectRatio(imageValue));
            this.tweetMediaView.setVineCard(tweet);
            this.mediaBadgeView.setVisibility(0);
            this.mediaBadgeView.setCard(card);
            scribeCardImpression(Long.valueOf(tweet.id), card);
            return;
        }
        if (TweetMediaUtils.hasSupportedVideo(tweet)) {
            MediaEntity videoEntity = TweetMediaUtils.getVideoEntity(tweet);
            setViewsForMedia(getAspectRatio(videoEntity));
            this.tweetMediaView.setTweetMediaEntities(this.tweet, Collections.singletonList(videoEntity));
            this.mediaBadgeView.setVisibility(0);
            this.mediaBadgeView.setMediaEntity(videoEntity);
            scribeMediaEntityImpression(tweet.id, videoEntity);
            return;
        }
        if (TweetMediaUtils.hasPhoto(tweet)) {
            List<MediaEntity> photoEntities = TweetMediaUtils.getPhotoEntities(tweet);
            setViewsForMedia(getAspectRatioForPhotoEntity(photoEntities.size()));
            this.tweetMediaView.setTweetMediaEntities(tweet, photoEntities);
            this.mediaBadgeView.setVisibility(8);
        }
    }

    void setViewsForMedia(double d) {
        this.mediaContainer.setVisibility(0);
        this.mediaContainer.setAspectRatio(d);
        this.tweetMediaView.setVisibility(0);
    }

    protected double getAspectRatio(MediaEntity mediaEntity) {
        return (mediaEntity == null || mediaEntity.sizes == null || mediaEntity.sizes.medium == null || mediaEntity.sizes.medium.w == 0 || mediaEntity.sizes.medium.h == 0) ? DEFAULT_ASPECT_RATIO : ((double) mediaEntity.sizes.medium.w) / ((double) mediaEntity.sizes.medium.h);
    }

    protected double getAspectRatio(ImageValue imageValue) {
        return (imageValue == null || imageValue.width == 0 || imageValue.height == 0) ? DEFAULT_ASPECT_RATIO : ((double) imageValue.width) / ((double) imageValue.height);
    }

    protected void clearTweetMedia() {
        this.mediaContainer.setVisibility(8);
    }

    protected CharSequence getLinkifiedText(Tweet tweet) {
        FormattedTweetText tweetText = this.dependencyProvider.getTweetUi().getTweetRepository().formatTweetText(tweet);
        if (tweetText == null) {
            return null;
        }
        return TweetTextLinkifier.linkifyUrls(tweetText, getLinkClickListener(), this.actionColor, this.actionHighlightColor, TweetUtils.showQuoteTweet(tweet), tweet.card != null && VineCardUtils.isVine(tweet.card));
    }

    void setContentDescription(Tweet tweet) {
        if (!TweetUtils.isTweetResolvable(tweet)) {
            setContentDescription(getResources().getString(R.string.tw__loading_tweet));
            return;
        }
        FormattedTweetText tweetText = this.dependencyProvider.getTweetUi().getTweetRepository().formatTweetText(tweet);
        String str = tweetText != null ? tweetText.text : null;
        long jApiTimeToLong = TweetDateUtils.apiTimeToLong(tweet.createdAt);
        setContentDescription(getResources().getString(R.string.tw__tweet_content_description, Utils.stringOrEmpty(tweet.user.name), Utils.stringOrEmpty(str), Utils.stringOrEmpty(jApiTimeToLong != -1 ? DateFormat.getDateInstance().format(new Date(jApiTimeToLong)) : null)));
    }

    protected LinkClickListener getLinkClickListener() {
        if (this.linkClickListener == null) {
            this.linkClickListener = new LinkClickListener() { // from class: com.twitter.sdk.android.tweetui.AbstractTweetView.1
                @Override // com.twitter.sdk.android.tweetui.LinkClickListener
                public void onUrlClicked(String str) {
                    if (TextUtils.isEmpty(str)) {
                        return;
                    }
                    if (AbstractTweetView.this.tweetLinkClickListener != null) {
                        AbstractTweetView.this.tweetLinkClickListener.onLinkClick(AbstractTweetView.this.tweet, str);
                        return;
                    }
                    if (IntentUtils.safeStartActivity(AbstractTweetView.this.getContext(), new Intent("android.intent.action.VIEW", Uri.parse(str)))) {
                        return;
                    }
                    Twitter.getLogger().e(AbstractTweetView.TAG, "Activity cannot be found to open URL");
                }
            };
        }
        return this.linkClickListener;
    }

    class PermalinkClickListener implements View.OnClickListener {
        PermalinkClickListener() {
        }

        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            if (AbstractTweetView.this.getPermalinkUri() == null) {
                return;
            }
            AbstractTweetView.this.scribePermalinkClick();
            AbstractTweetView.this.launchPermalink();
        }
    }

    static class DependencyProvider {
        TweetScribeClient tweetScribeClient;
        VideoScribeClient videoScribeClient;

        DependencyProvider() {
        }

        TweetUi getTweetUi() {
            return TweetUi.getInstance();
        }

        TweetScribeClient getTweetScribeClient() {
            if (this.tweetScribeClient == null) {
                this.tweetScribeClient = new TweetScribeClientImpl(getTweetUi());
            }
            return this.tweetScribeClient;
        }

        VideoScribeClient getVideoScribeClient() {
            if (this.videoScribeClient == null) {
                this.videoScribeClient = new VideoScribeClientImpl(getTweetUi());
            }
            return this.videoScribeClient;
        }

        Picasso getImageLoader() {
            return TweetUi.getInstance().getImageLoader();
        }
    }
}
