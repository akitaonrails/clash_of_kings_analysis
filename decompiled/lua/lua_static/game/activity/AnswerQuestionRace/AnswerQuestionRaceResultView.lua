local AnswerQuestionRaceResultView =
    class(
    "AnswerQuestionRaceResultView",
    function()
        return PopupBaseView:call("create")
    end
)
AnswerQuestionRaceResultView.__index = AnswerQuestionRaceResultView

function AnswerQuestionRaceResultView:create(report)
    local view = AnswerQuestionRaceResultView.new()
    Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceResultView_ui"):create(view, 1)
    if view:initView(report) == false then
        return nil
    end
    return view
end

function AnswerQuestionRaceResultView:initView(report)
    self.report = report

    registerNodeEventHandler(self)

    self.ui.m_correctAnswerCountLabel:setString(report.correctNum)
    -- self.ui.m_goldGainedCountLabel:setString(report.selfGainGoldCount)
    -- self.ui.m_topPercentLabel:setString(getLang("", report.topPercent))
    self.ui.m_topPercentNode:setVisible(false)
    --TODO:

    return true
end

function AnswerQuestionRaceResultView:onCleanup()
end

function AnswerQuestionRaceResultView:onEnter()
end

function AnswerQuestionRaceResultView:onExit()
end

function AnswerQuestionRaceResultView:onClickClose()
    PopupViewController:call("removePopupView", self)
    XEvtTimer:post("AnswerQuestionRaceView:close")
end

return AnswerQuestionRaceResultView
