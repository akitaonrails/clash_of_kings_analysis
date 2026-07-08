local AnswerQuestionRacePrepareView =
    class(
    "AnswerQuestionRacePrepareView",
    function()
        return PopupBaseView:call("create")
    end
)
AnswerQuestionRacePrepareView.__index = AnswerQuestionRacePrepareView

function AnswerQuestionRacePrepareView:create(startAt, goldPoolCount)
    local view = AnswerQuestionRacePrepareView.new()
    Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRacePrepareView_ui"):create(view, 1)
    if view:initView(startAt, goldPoolCount) == false then
        return nil
    end
    return view
end

function AnswerQuestionRacePrepareView:initView(startAt, goldPoolCount)
    registerNodeEventHandler(self)
    self.startAt = startAt
    self.goldPoolCount = goldPoolCount
    self.ui.m_stateLabel:setString(getLang("623458"))
    self.timer1 =
        XEvtTimer:createCounterTimer(
        self.startAt,
        function(last)
            if last < 0 then
                if self.timer1 then
                    XEvtTimer:cancelTimer(self.timer1)
                    self.timer1 = nil
                end
                self.ui.m_raceStartTimerLabel:setString("")
            else
                self.ui.m_raceStartTimerLabel:setString(getLang("650436", format_time(last)))
            end
        end
    )
    self.ui.m_goldPoolCountLabel:setString(self.goldPoolCount or 0)

    return true
end

function AnswerQuestionRacePrepareView:onCleanup()
    if self.timer1 then
        XEvtTimer:cancelTimer(self.timer1)
        self.timer1 = nil
    end
end

function AnswerQuestionRacePrepareView:onEnter()
end

function AnswerQuestionRacePrepareView:onExit()
end

function AnswerQuestionRacePrepareView:onClickClose()
    PopupViewController:call("removePopupView", self)
    XEvtTimer:post("AnswerQuestionRaceView:close")
end

return AnswerQuestionRacePrepareView
