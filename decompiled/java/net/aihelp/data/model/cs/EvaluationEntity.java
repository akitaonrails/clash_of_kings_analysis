package net.aihelp.data.model.cs;

import java.util.ArrayList;
import java.util.List;
import net.aihelp.core.net.json.GenericType;

/* JADX INFO: loaded from: classes6.dex */
public class EvaluationEntity {
    private String new_cov;
    private int detailStar = 3;
    private String like = "非常满意";
    private String dislike = "很不满意";
    private String tip = "请对我们的服务进行评价";

    @GenericType(DetailBean.class)
    private List<DetailBean> detail = new ArrayList();

    public String getNew_cov() {
        return this.new_cov;
    }

    public void setNew_cov(String str) {
        this.new_cov = str;
    }

    public int getDetailStar() {
        return this.detailStar;
    }

    public void setDetailStar(int i) {
        this.detailStar = i;
    }

    public String getLike() {
        return this.like;
    }

    public void setLike(String str) {
        this.like = str;
    }

    public String getDislike() {
        return this.dislike;
    }

    public void setDislike(String str) {
        this.dislike = str;
    }

    public String getTip() {
        return this.tip;
    }

    public void setTip(String str) {
        this.tip = str;
    }

    public List<DetailBean> getDetail() {
        return this.detail;
    }

    public void setDetail(List<DetailBean> list) {
        this.detail = list;
    }

    public static class DetailBean {
        private String id;
        private boolean isSelected;
        private String msg;

        public boolean isSelected() {
            return this.isSelected;
        }

        public void setSelected(boolean z) {
            this.isSelected = z;
        }

        public String getId() {
            return this.id;
        }

        public void setId(String str) {
            this.id = str;
        }

        public String getMsg() {
            return this.msg;
        }

        public void setMsg(String str) {
            this.msg = str;
        }
    }
}
