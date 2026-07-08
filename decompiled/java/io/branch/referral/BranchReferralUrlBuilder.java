package io.branch.referral;

import android.content.Context;
import io.branch.referral.Branch;
import java.util.List;

/* JADX INFO: loaded from: classes6.dex */
public class BranchReferralUrlBuilder extends BranchUrlBuilder<BranchReferralUrlBuilder> {
    @Override // io.branch.referral.BranchUrlBuilder
    public /* bridge */ /* synthetic */ BranchUrlBuilder addParameters(String str, Object obj) {
        return super.addParameters(str, obj);
    }

    @Override // io.branch.referral.BranchUrlBuilder
    public /* bridge */ /* synthetic */ BranchUrlBuilder addTag(String str) {
        return super.addTag(str);
    }

    @Override // io.branch.referral.BranchUrlBuilder
    public /* bridge */ /* synthetic */ BranchUrlBuilder addTags(List list) {
        return super.addTags(list);
    }

    @Override // io.branch.referral.BranchUrlBuilder
    public /* bridge */ /* synthetic */ BranchUrlBuilder setDefaultToLongUrl(boolean z) {
        return super.setDefaultToLongUrl(z);
    }

    public BranchReferralUrlBuilder(Context context, String str) {
        super(context);
        this.channel_ = str;
        this.type_ = 0;
        this.feature_ = Branch.FEATURE_TAG_REFERRAL;
    }

    public String getReferralUrl() {
        return super.getUrl();
    }

    public void generateReferralUrl(Branch.BranchLinkCreateListener branchLinkCreateListener) {
        super.generateUrlInternal(branchLinkCreateListener);
    }
}
