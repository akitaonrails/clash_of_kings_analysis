package com.elex.chatservice.view.misc.messenger.Animation;

import android.view.animation.Interpolator;
import com.elex.chatservice.view.misc.messenger.Animation.Animator10;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public final class AnimatorSet10 extends Animator10 {
    private ArrayList<Animator10> mPlayingSet = new ArrayList<>();
    private HashMap<Animator10, Node> mNodeMap = new HashMap<>();
    private ArrayList<Node> mNodes = new ArrayList<>();
    private ArrayList<Node> mSortedNodes = new ArrayList<>();
    private boolean mNeedsSort = true;
    private AnimatorSetListener mSetListener = null;
    boolean mTerminated = false;
    private boolean mStarted = false;
    private long mStartDelay = 0;
    private ValueAnimator mDelayAnim = null;
    private long mDuration = -1;
    private Interpolator mInterpolator = null;

    public void playTogether(Animator10... animator10Arr) {
        if (animator10Arr != null) {
            this.mNeedsSort = true;
            Builder builderPlay = play(animator10Arr[0]);
            for (int i = 1; i < animator10Arr.length; i++) {
                builderPlay.with(animator10Arr[i]);
            }
        }
    }

    public void playTogether(Collection<Animator10> collection) {
        if (collection == null || collection.size() <= 0) {
            return;
        }
        this.mNeedsSort = true;
        Builder builderPlay = null;
        for (Animator10 animator10 : collection) {
            if (builderPlay == null) {
                builderPlay = play(animator10);
            } else {
                builderPlay.with(animator10);
            }
        }
    }

    public void playSequentially(Animator10... animator10Arr) {
        if (animator10Arr != null) {
            this.mNeedsSort = true;
            int i = 0;
            if (animator10Arr.length == 1) {
                play(animator10Arr[0]);
                return;
            }
            while (i < animator10Arr.length - 1) {
                Builder builderPlay = play(animator10Arr[i]);
                i++;
                builderPlay.before(animator10Arr[i]);
            }
        }
    }

    public void playSequentially(List<Animator10> list) {
        if (list == null || list.size() <= 0) {
            return;
        }
        this.mNeedsSort = true;
        int i = 0;
        if (list.size() == 1) {
            play(list.get(0));
            return;
        }
        while (i < list.size() - 1) {
            Builder builderPlay = play(list.get(i));
            i++;
            builderPlay.before(list.get(i));
        }
    }

    public ArrayList<Animator10> getChildAnimations() {
        ArrayList<Animator10> arrayList = new ArrayList<>();
        Iterator<Node> it = this.mNodes.iterator();
        while (it.hasNext()) {
            arrayList.add(it.next().animation);
        }
        return arrayList;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setTarget(Object obj) {
        Iterator<Node> it = this.mNodes.iterator();
        while (it.hasNext()) {
            Animator10 animator10 = it.next().animation;
            if (animator10 instanceof AnimatorSet10) {
                animator10.setTarget(obj);
            } else if (animator10 instanceof ObjectAnimator10) {
                animator10.setTarget(obj);
            }
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setInterpolator(Interpolator interpolator) {
        this.mInterpolator = interpolator;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public Interpolator getInterpolator() {
        return this.mInterpolator;
    }

    public Builder play(Animator10 animator10) {
        if (animator10 == null) {
            return null;
        }
        this.mNeedsSort = true;
        return new Builder(animator10);
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void cancel() {
        ArrayList arrayList;
        this.mTerminated = true;
        if (isStarted()) {
            if (this.mListeners != null) {
                arrayList = (ArrayList) this.mListeners.clone();
                Iterator it = arrayList.iterator();
                while (it.hasNext()) {
                    ((Animator10.AnimatorListener) it.next()).onAnimationCancel(this);
                }
            } else {
                arrayList = null;
            }
            ValueAnimator valueAnimator = this.mDelayAnim;
            if (valueAnimator != null && valueAnimator.isRunning()) {
                this.mDelayAnim.cancel();
            } else if (this.mSortedNodes.size() > 0) {
                Iterator<Node> it2 = this.mSortedNodes.iterator();
                while (it2.hasNext()) {
                    it2.next().animation.cancel();
                }
            }
            if (arrayList != null) {
                Iterator it3 = arrayList.iterator();
                while (it3.hasNext()) {
                    ((Animator10.AnimatorListener) it3.next()).onAnimationEnd(this);
                }
            }
            this.mStarted = false;
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void end() {
        this.mTerminated = true;
        if (isStarted()) {
            if (this.mSortedNodes.size() != this.mNodes.size()) {
                sortNodes();
                for (Node node : this.mSortedNodes) {
                    if (this.mSetListener == null) {
                        this.mSetListener = new AnimatorSetListener(this);
                    }
                    node.animation.addListener(this.mSetListener);
                }
            }
            ValueAnimator valueAnimator = this.mDelayAnim;
            if (valueAnimator != null) {
                valueAnimator.cancel();
            }
            if (this.mSortedNodes.size() > 0) {
                Iterator<Node> it = this.mSortedNodes.iterator();
                while (it.hasNext()) {
                    it.next().animation.end();
                }
            }
            if (this.mListeners != null) {
                Iterator it2 = ((ArrayList) this.mListeners.clone()).iterator();
                while (it2.hasNext()) {
                    ((Animator10.AnimatorListener) it2.next()).onAnimationEnd(this);
                }
            }
            this.mStarted = false;
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public boolean isRunning() {
        Iterator<Node> it = this.mNodes.iterator();
        while (it.hasNext()) {
            if (it.next().animation.isRunning()) {
                return true;
            }
        }
        return false;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public boolean isStarted() {
        return this.mStarted;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public long getStartDelay() {
        return this.mStartDelay;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setStartDelay(long j) {
        this.mStartDelay = j;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public long getDuration() {
        return this.mDuration;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public AnimatorSet10 setDuration(long j) {
        if (j < 0) {
            throw new IllegalArgumentException("duration must be a value of zero or greater");
        }
        this.mDuration = j;
        return this;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setupStartValues() {
        Iterator<Node> it = this.mNodes.iterator();
        while (it.hasNext()) {
            it.next().animation.setupStartValues();
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setupEndValues() {
        Iterator<Node> it = this.mNodes.iterator();
        while (it.hasNext()) {
            it.next().animation.setupEndValues();
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void pause() {
        boolean z = this.mPaused;
        super.pause();
        if (z || !this.mPaused) {
            return;
        }
        ValueAnimator valueAnimator = this.mDelayAnim;
        if (valueAnimator != null) {
            valueAnimator.pause();
            return;
        }
        Iterator<Node> it = this.mNodes.iterator();
        while (it.hasNext()) {
            it.next().animation.pause();
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void resume() {
        boolean z = this.mPaused;
        super.resume();
        if (!z || this.mPaused) {
            return;
        }
        ValueAnimator valueAnimator = this.mDelayAnim;
        if (valueAnimator != null) {
            valueAnimator.resume();
            return;
        }
        Iterator<Node> it = this.mNodes.iterator();
        while (it.hasNext()) {
            it.next().animation.resume();
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void start() {
        this.mTerminated = false;
        this.mStarted = true;
        this.mPaused = false;
        if (this.mDuration >= 0) {
            Iterator<Node> it = this.mNodes.iterator();
            while (it.hasNext()) {
                it.next().animation.setDuration(this.mDuration);
            }
        }
        if (this.mInterpolator != null) {
            Iterator<Node> it2 = this.mNodes.iterator();
            while (it2.hasNext()) {
                it2.next().animation.setInterpolator(this.mInterpolator);
            }
        }
        sortNodes();
        this.mSortedNodes.size();
        for (Node node : this.mSortedNodes) {
            ArrayList<Animator10.AnimatorListener> listeners = node.animation.getListeners();
            if (listeners != null && listeners.size() > 0) {
                for (Animator10.AnimatorListener animatorListener : new ArrayList(listeners)) {
                    if ((animatorListener instanceof DependencyListener) || (animatorListener instanceof AnimatorSetListener)) {
                        node.animation.removeListener(animatorListener);
                    }
                }
            }
        }
        final ArrayList<Node> arrayList = new ArrayList();
        for (Node node2 : this.mSortedNodes) {
            if (this.mSetListener == null) {
                this.mSetListener = new AnimatorSetListener(this);
            }
            if (node2.dependencies == null || node2.dependencies.size() == 0) {
                arrayList.add(node2);
            } else {
                int size = node2.dependencies.size();
                for (int i = 0; i < size; i++) {
                    Dependency dependency = node2.dependencies.get(i);
                    dependency.node.animation.addListener(new DependencyListener(this, node2, dependency.rule));
                }
                node2.tmpDependencies = (ArrayList) node2.dependencies.clone();
            }
            node2.animation.addListener(this.mSetListener);
        }
        if (this.mStartDelay <= 0) {
            for (Node node3 : arrayList) {
                node3.animation.start();
                this.mPlayingSet.add(node3.animation);
            }
        } else {
            ValueAnimator valueAnimatorOfFloat = ValueAnimator.ofFloat(0.0f, 1.0f);
            this.mDelayAnim = valueAnimatorOfFloat;
            valueAnimatorOfFloat.setDuration(this.mStartDelay);
            this.mDelayAnim.addListener(new AnimatorListenerAdapter10() { // from class: com.elex.chatservice.view.misc.messenger.Animation.AnimatorSet10.1
                boolean canceled = false;

                @Override // com.elex.chatservice.view.misc.messenger.Animation.AnimatorListenerAdapter10, com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
                public void onAnimationCancel(Animator10 animator10) {
                    this.canceled = true;
                }

                @Override // com.elex.chatservice.view.misc.messenger.Animation.AnimatorListenerAdapter10, com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
                public void onAnimationEnd(Animator10 animator10) {
                    if (!this.canceled) {
                        arrayList.size();
                        for (Node node4 : arrayList) {
                            node4.animation.start();
                            AnimatorSet10.this.mPlayingSet.add(node4.animation);
                        }
                    }
                    AnimatorSet10.this.mDelayAnim = null;
                }
            });
            this.mDelayAnim.start();
        }
        if (this.mListeners != null) {
            ArrayList arrayList2 = (ArrayList) this.mListeners.clone();
            arrayList2.size();
            Iterator it3 = arrayList2.iterator();
            while (it3.hasNext()) {
                ((Animator10.AnimatorListener) it3.next()).onAnimationStart(this);
            }
        }
        if (this.mNodes.size() == 0 && this.mStartDelay == 0) {
            this.mStarted = false;
            if (this.mListeners != null) {
                ArrayList arrayList3 = (ArrayList) this.mListeners.clone();
                arrayList3.size();
                Iterator it4 = arrayList3.iterator();
                while (it4.hasNext()) {
                    ((Animator10.AnimatorListener) it4.next()).onAnimationEnd(this);
                }
            }
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    /* JADX INFO: renamed from: clone */
    public AnimatorSet10 mo321clone() {
        AnimatorSet10 animatorSet10 = (AnimatorSet10) super.mo321clone();
        animatorSet10.mNeedsSort = true;
        animatorSet10.mTerminated = false;
        animatorSet10.mStarted = false;
        animatorSet10.mPlayingSet = new ArrayList<>();
        animatorSet10.mNodeMap = new HashMap<>();
        animatorSet10.mNodes = new ArrayList<>();
        animatorSet10.mSortedNodes = new ArrayList<>();
        HashMap map = new HashMap();
        for (Node node : this.mNodes) {
            Node nodeM322clone = node.m322clone();
            map.put(node, nodeM322clone);
            animatorSet10.mNodes.add(nodeM322clone);
            animatorSet10.mNodeMap.put(nodeM322clone.animation, nodeM322clone);
            ArrayList arrayList = null;
            nodeM322clone.dependencies = null;
            nodeM322clone.tmpDependencies = null;
            nodeM322clone.nodeDependents = null;
            nodeM322clone.nodeDependencies = null;
            ArrayList<Animator10.AnimatorListener> listeners = nodeM322clone.animation.getListeners();
            if (listeners != null) {
                for (Animator10.AnimatorListener animatorListener : listeners) {
                    if (animatorListener instanceof AnimatorSetListener) {
                        if (arrayList == null) {
                            arrayList = new ArrayList();
                        }
                        arrayList.add(animatorListener);
                    }
                }
                if (arrayList != null) {
                    Iterator it = arrayList.iterator();
                    while (it.hasNext()) {
                        listeners.remove((Animator10.AnimatorListener) it.next());
                    }
                }
            }
        }
        for (Node node2 : this.mNodes) {
            Node node3 = (Node) map.get(node2);
            if (node2.dependencies != null) {
                for (Dependency dependency : node2.dependencies) {
                    node3.addDependency(new Dependency((Node) map.get(dependency.node), dependency.rule));
                }
            }
        }
        return animatorSet10;
    }

    private static class DependencyListener implements Animator10.AnimatorListener {
        private AnimatorSet10 mAnimatorSet;
        private Node mNode;
        private int mRule;

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationCancel(Animator10 animator10) {
        }

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationRepeat(Animator10 animator10) {
        }

        public DependencyListener(AnimatorSet10 animatorSet10, Node node, int i) {
            this.mAnimatorSet = animatorSet10;
            this.mNode = node;
            this.mRule = i;
        }

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationEnd(Animator10 animator10) {
            if (this.mRule == 1) {
                startIfReady(animator10);
            }
        }

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationStart(Animator10 animator10) {
            if (this.mRule == 0) {
                startIfReady(animator10);
            }
        }

        private void startIfReady(Animator10 animator10) {
            Dependency dependency;
            if (this.mAnimatorSet.mTerminated) {
                return;
            }
            int size = this.mNode.tmpDependencies.size();
            int i = 0;
            while (true) {
                if (i >= size) {
                    dependency = null;
                    break;
                }
                dependency = this.mNode.tmpDependencies.get(i);
                if (dependency.rule == this.mRule && dependency.node.animation == animator10) {
                    animator10.removeListener(this);
                    break;
                }
                i++;
            }
            this.mNode.tmpDependencies.remove(dependency);
            if (this.mNode.tmpDependencies.size() == 0) {
                this.mNode.animation.start();
                this.mAnimatorSet.mPlayingSet.add(this.mNode.animation);
            }
        }
    }

    private class AnimatorSetListener implements Animator10.AnimatorListener {
        private AnimatorSet10 mAnimatorSet;

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationRepeat(Animator10 animator10) {
        }

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationStart(Animator10 animator10) {
        }

        AnimatorSetListener(AnimatorSet10 animatorSet10) {
            this.mAnimatorSet = animatorSet10;
        }

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationCancel(Animator10 animator10) {
            if (AnimatorSet10.this.mTerminated || AnimatorSet10.this.mPlayingSet.size() != 0 || AnimatorSet10.this.mListeners == null) {
                return;
            }
            AnimatorSet10.this.mListeners.size();
            Iterator<Animator10.AnimatorListener> it = AnimatorSet10.this.mListeners.iterator();
            while (it.hasNext()) {
                it.next().onAnimationCancel(this.mAnimatorSet);
            }
        }

        @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10.AnimatorListener
        public void onAnimationEnd(Animator10 animator10) {
            animator10.removeListener(this);
            AnimatorSet10.this.mPlayingSet.remove(animator10);
            ((Node) this.mAnimatorSet.mNodeMap.get(animator10)).done = true;
            if (AnimatorSet10.this.mTerminated) {
                return;
            }
            ArrayList arrayList = this.mAnimatorSet.mSortedNodes;
            arrayList.size();
            Iterator it = arrayList.iterator();
            while (it.hasNext()) {
                if (!((Node) it.next()).done) {
                    return;
                }
            }
            if (AnimatorSet10.this.mListeners != null) {
                ArrayList arrayList2 = (ArrayList) AnimatorSet10.this.mListeners.clone();
                arrayList2.size();
                Iterator it2 = arrayList2.iterator();
                while (it2.hasNext()) {
                    ((Animator10.AnimatorListener) it2.next()).onAnimationEnd(this.mAnimatorSet);
                }
            }
            this.mAnimatorSet.mStarted = false;
            this.mAnimatorSet.mPaused = false;
        }
    }

    private void sortNodes() {
        if (this.mNeedsSort) {
            this.mSortedNodes.clear();
            ArrayList<Node> arrayList = new ArrayList();
            this.mNodes.size();
            for (Node node : this.mNodes) {
                if (node.dependencies == null || node.dependencies.size() == 0) {
                    arrayList.add(node);
                }
            }
            ArrayList arrayList2 = new ArrayList();
            while (arrayList.size() > 0) {
                arrayList.size();
                for (Node node2 : arrayList) {
                    this.mSortedNodes.add(node2);
                    if (node2.nodeDependents != null) {
                        int size = node2.nodeDependents.size();
                        for (int i = 0; i < size; i++) {
                            Node node3 = node2.nodeDependents.get(i);
                            node3.nodeDependencies.remove(node2);
                            if (node3.nodeDependencies.size() == 0) {
                                arrayList2.add(node3);
                            }
                        }
                    }
                }
                arrayList.clear();
                arrayList.addAll(arrayList2);
                arrayList2.clear();
            }
            this.mNeedsSort = false;
            if (this.mSortedNodes.size() != this.mNodes.size()) {
                throw new IllegalStateException("Circular dependencies cannot exist in AnimatorSet");
            }
            return;
        }
        this.mNodes.size();
        for (Node node4 : this.mNodes) {
            if (node4.dependencies != null && node4.dependencies.size() > 0) {
                int size2 = node4.dependencies.size();
                for (int i2 = 0; i2 < size2; i2++) {
                    Dependency dependency = node4.dependencies.get(i2);
                    if (node4.nodeDependencies == null) {
                        node4.nodeDependencies = new ArrayList<>();
                    }
                    if (!node4.nodeDependencies.contains(dependency.node)) {
                        node4.nodeDependencies.add(dependency.node);
                    }
                }
            }
            node4.done = false;
        }
    }

    private static class Dependency {
        static final int AFTER = 1;
        static final int WITH = 0;
        public Node node;
        public int rule;

        public Dependency(Node node, int i) {
            this.node = node;
            this.rule = i;
        }
    }

    private static class Node implements Cloneable {
        public Animator10 animation;
        public ArrayList<Dependency> dependencies = null;
        public ArrayList<Dependency> tmpDependencies = null;
        public ArrayList<Node> nodeDependencies = null;
        public ArrayList<Node> nodeDependents = null;
        public boolean done = false;

        public Node(Animator10 animator10) {
            this.animation = animator10;
        }

        public void addDependency(Dependency dependency) {
            if (this.dependencies == null) {
                this.dependencies = new ArrayList<>();
                this.nodeDependencies = new ArrayList<>();
            }
            this.dependencies.add(dependency);
            if (!this.nodeDependencies.contains(dependency.node)) {
                this.nodeDependencies.add(dependency.node);
            }
            Node node = dependency.node;
            if (node.nodeDependents == null) {
                node.nodeDependents = new ArrayList<>();
            }
            node.nodeDependents.add(this);
        }

        /* JADX INFO: renamed from: clone, reason: merged with bridge method [inline-methods] */
        public Node m322clone() {
            try {
                Node node = (Node) super.clone();
                node.animation = this.animation.mo321clone();
                return node;
            } catch (CloneNotSupportedException unused) {
                throw new AssertionError();
            }
        }
    }

    public class Builder {
        private Node mCurrentNode;

        Builder(Animator10 animator10) {
            Node node = (Node) AnimatorSet10.this.mNodeMap.get(animator10);
            this.mCurrentNode = node;
            if (node == null) {
                this.mCurrentNode = new Node(animator10);
                AnimatorSet10.this.mNodeMap.put(animator10, this.mCurrentNode);
                AnimatorSet10.this.mNodes.add(this.mCurrentNode);
            }
        }

        public Builder with(Animator10 animator10) {
            Node node = (Node) AnimatorSet10.this.mNodeMap.get(animator10);
            if (node == null) {
                node = new Node(animator10);
                AnimatorSet10.this.mNodeMap.put(animator10, node);
                AnimatorSet10.this.mNodes.add(node);
            }
            node.addDependency(new Dependency(this.mCurrentNode, 0));
            return this;
        }

        public Builder before(Animator10 animator10) {
            Node node = (Node) AnimatorSet10.this.mNodeMap.get(animator10);
            if (node == null) {
                node = new Node(animator10);
                AnimatorSet10.this.mNodeMap.put(animator10, node);
                AnimatorSet10.this.mNodes.add(node);
            }
            node.addDependency(new Dependency(this.mCurrentNode, 1));
            return this;
        }

        public Builder after(Animator10 animator10) {
            Node node = (Node) AnimatorSet10.this.mNodeMap.get(animator10);
            if (node == null) {
                node = new Node(animator10);
                AnimatorSet10.this.mNodeMap.put(animator10, node);
                AnimatorSet10.this.mNodes.add(node);
            }
            this.mCurrentNode.addDependency(new Dependency(node, 1));
            return this;
        }

        public Builder after(long j) {
            ValueAnimator valueAnimatorOfFloat = ValueAnimator.ofFloat(0.0f, 1.0f);
            valueAnimatorOfFloat.setDuration(j);
            after(valueAnimatorOfFloat);
            return this;
        }
    }
}
