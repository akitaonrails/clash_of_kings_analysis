--@Description: 答题活动场次列表界面
--@Author: HanXiaoQiang
--@Date: 2019-12-10 17:06:35
local AnswerQuestionRaceListView = class("AnswerQuestionRaceListView",function()
    return PopupBaseView:call("create")
end)

function AnswerQuestionRaceListView:create()
    local view = AnswerQuestionRaceListView.new()
    Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceListView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function AnswerQuestionRaceListView:initView()
    local ctl = Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceController")
    ctl:doReqMatchesList(function (info) self:onGetMatchesList(info) end)
    return true
end

--数据请求返回
function AnswerQuestionRaceListView:onGetMatchesList(tbl)
    -- dump(tbl,"hxq AnswerQuestionRaceListView:onGetMatchesList(tbl) is")
    if tbl and tbl.matches then
        self.ui:setTableViewDataSource("m_pTableView22",tbl.matches)
    end
end

function AnswerQuestionRaceListView:onClickClose()
    self:call("closeSelf")
end

return AnswerQuestionRaceListView