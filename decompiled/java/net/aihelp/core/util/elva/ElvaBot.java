package net.aihelp.core.util.elva;

import net.aihelp.core.util.elva.aiml.Category;
import net.aihelp.core.util.elva.text.Request;
import net.aihelp.core.util.elva.text.Response;
import net.aihelp.core.util.elva.text.Sentence;
import net.aihelp.core.util.elva.text.Transformations;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes6.dex */
public class ElvaBot {
    private Context context;
    private Graphmaster graphmaster;

    public ElvaBot() {
    }

    public ElvaBot(Graphmaster graphmaster) {
        setContext(new Context());
        setGraphmaster(graphmaster);
    }

    public ElvaBot(Context context, Graphmaster graphmaster) {
        setContext(context);
        setGraphmaster(graphmaster);
    }

    private void respond(Sentence sentence, Sentence sentence2, Sentence sentence3, Response response) {
        Match match;
        Category categoryMatch;
        if (sentence.length() <= 0 || (categoryMatch = this.graphmaster.match((match = new Match(this, sentence, sentence2, sentence3)))) == null) {
            return;
        }
        response.append(categoryMatch.process(match));
        if (categoryMatch.getUrl() != null) {
            response.url = categoryMatch.getUrl();
        }
        if (categoryMatch.getUrl2() != null) {
            response.url2 = categoryMatch.getUrl2();
        }
        if (categoryMatch.getAlicekm() != null) {
            response.alicekm = categoryMatch.getAlicekm();
        }
        response.pattern = categoryMatch.getPattern();
        response.Actions = categoryMatch.getActions();
        response.tags = categoryMatch.getTags();
    }

    public Response respond(Request request) {
        String original = request.getOriginal();
        if (original == null || "".equals(original.trim())) {
            return new Response("");
        }
        Sentence that = this.context.getThat();
        Sentence topic = this.context.getTopic();
        transformations().normalization(request);
        this.context.appendRequest(request);
        Response response = new Response();
        for (Sentence sentence : request.getSentences()) {
            respond(sentence, that, topic, response);
        }
        this.context.appendResponse(response);
        return response;
    }

    public String respond(String str) {
        return respond(new Request(str)).trimOriginal();
    }

    public Response response(String str) {
        return respond(new Request(str));
    }

    public String respondXml(String str) {
        Response responseRespond = respond(new Request(str));
        String strTrimOriginal = responseRespond.trimOriginal();
        StringBuilder sb = new StringBuilder("<msgs><msg>");
        sb.append(strTrimOriginal.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"));
        sb.append("</msg>");
        if (responseRespond.url != null) {
            sb.append(responseRespond.url.process(null));
        }
        if (responseRespond.url2 != null) {
            sb.append(responseRespond.url2.process(null));
        }
        if (responseRespond.alicekm != null) {
            sb.append(responseRespond.alicekm.process(null));
        }
        if (responseRespond.Actions != null && responseRespond.Actions.size() > 0) {
            sb.append("<actions>");
            for (int i = 0; i < responseRespond.Actions.size(); i++) {
                sb.append("<action>");
                sb.append(responseRespond.Actions.get(i).process(null));
                sb.append("</action>");
            }
            if (responseRespond.Actions.size() == 1) {
                sb.append("<action\n\t\t\tname=\"\"\n\t\t\treply=\"\"></action>");
            }
            sb.append("</actions>");
        }
        if (responseRespond.tags != null && responseRespond.tags.size() > 0) {
            sb.append("<tags>");
            for (int i2 = 0; i2 < responseRespond.tags.size(); i2++) {
                sb.append("<tag>");
                sb.append(responseRespond.tags.get(i2).process(null));
                sb.append("</tag>");
            }
            if (responseRespond.tags.size() == 1) {
                sb.append("<tag\n\t\t\tname=\"\"\n\t\t\tid=\"\"></tag>");
            }
            sb.append("</tags>");
        }
        sb.append("</msgs>");
        return sb.toString();
    }

    public Transformations transformations() {
        return this.context.getTransformations();
    }

    public Context getContext() {
        return this.context;
    }

    public void setContext(Context context) {
        this.context = context;
    }

    public Graphmaster getGraphmaster() {
        return this.graphmaster;
    }

    public void setGraphmaster(Graphmaster graphmaster) {
        this.graphmaster = graphmaster;
    }
}
