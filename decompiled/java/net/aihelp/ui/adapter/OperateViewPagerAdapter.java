package net.aihelp.ui.adapter;

import android.os.Bundle;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentActivity;
import androidx.viewpager2.adapter.FragmentStateAdapter;
import java.util.List;
import net.aihelp.common.IntentValues;
import net.aihelp.data.model.op.OperateSection;
import net.aihelp.ui.cs.ConversationFragment;
import net.aihelp.ui.cs.ElvaBotFragment;
import net.aihelp.ui.op.OperateListFragment;

/* JADX INFO: loaded from: classes6.dex */
public class OperateViewPagerAdapter extends FragmentStateAdapter {
    private Bundle bundle;
    private ElvaBotFragment elvaBotFragment;
    private List<OperateSection> sectionList;

    public OperateViewPagerAdapter(Fragment fragment, Bundle bundle, List<OperateSection> list) {
        super(fragment);
        this.bundle = bundle;
        this.sectionList = list;
    }

    public OperateViewPagerAdapter(FragmentActivity fragmentActivity, Bundle bundle, List<OperateSection> list) {
        super(fragmentActivity);
        this.bundle = bundle;
        this.sectionList = list;
    }

    @Override // androidx.viewpager2.adapter.FragmentStateAdapter
    public Fragment createFragment(int i) {
        if (i == getItemCount() - 1) {
            boolean z = this.bundle.getBoolean(IntentValues.HUMAN_EMBEDDED_IN_OPERATION);
            ElvaBotFragment elvaBotFragmentNewInstance = ElvaBotFragment.newInstance(this.bundle);
            this.elvaBotFragment = elvaBotFragmentNewInstance;
            return z ? ConversationFragment.newInstance(this.bundle) : elvaBotFragmentNewInstance;
        }
        this.bundle.putString(IntentValues.OPERATE_SECTION_ID, this.sectionList.get(i).getId());
        return OperateListFragment.getInstance(this.bundle);
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public int getItemCount() {
        List<OperateSection> list = this.sectionList;
        if (list == null) {
            return 0;
        }
        return list.size() + 1;
    }

    public ElvaBotFragment getElvaBotFragment() {
        return this.elvaBotFragment;
    }
}
