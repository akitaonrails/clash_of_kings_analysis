local AnswerQuestionRaceStateMachine = Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceStateMachine")
local AnswerQuestionRaceController = class("AnswerQuestionRaceController", AnswerQuestionRaceStateMachine)

local AnswerQuestionRaceCmd = Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceCmd")

local StateTypes = AnswerQuestionRaceController.StateTypes
--------------------

function AnswerQuestionRaceController:ctor(raceId)
    AnswerQuestionRaceStateMachine.ctor(self)
    self.raceId = raceId
end

function AnswerQuestionRaceController:getRaceId()
    return self.raceId
end

function AnswerQuestionRaceController:doReqInfo()
    AnswerQuestionRaceCmd:doReqInfo(
        self:getRaceId(),
        function(data)
            self:onRaceDataRefresh(data)
        end
    )
end

function AnswerQuestionRaceController:doReqMakeChoice(section)
    if self:getCurStateType() ~= StateTypes.choice_begin then
        return
    end
    AnswerQuestionRaceCmd:doReqAnswer(
        self:getRaceId(),
        self:getCurStageNum(),
        section,
        function()
            self.mySection = tonumber(section)
            self:changeStateByType(StateTypes.choice_end)
        end
    )
end

function AnswerQuestionRaceController:getCurQuestionConfig()
    self.questionConfigMap = self.questionConfigMap or {}
    local id = self:getCurQuestionId()
    if not id then
        return
    end
    if not self.questionConfigMap[id] then
        local des = CCCommonUtilsForLua:call("getPropByIdGroup", "k_question", tostring(id), "des")
        local des_choice = CCCommonUtilsForLua:call("getPropByIdGroup", "k_question", tostring(id), "des_choice")
        if not des_choice or #des_choice == 0 then
            return
        end
        local arr = string.split(des_choice, "|")
        if #arr < 2 then
            return
        end
        local sections = {}
        for _, v in pairs(arr) do
            local arr2 = string.split(v, ";")
            if #arr2 < 2 then
                return
            end
            sections[tonumber(arr2[1])] = arr2[2]
        end

        self.questionConfigMap[id] = {
            question = des,
            sections = sections
        }
    end
    return self.questionConfigMap[id]
end

function AnswerQuestionRaceController:checkNextState()
    -- local type = self:getCurStateType()

    -- if self:getIfRaceEnd() then
    --     self:changeStateIfNotIs(StateTypes.report)
    -- else
    --     if self:getCurStageNum() then
    --         if self:getQuestionCorrectAnswer() then
    --             self:changeStateIfNotIs(StateTypes.show_correct)
    --         elseif self:getMySection() then
    --             self:changeStateIfNotIs(StateTypes.choice_end)
    --         else
    --             self:changeStateIfNotIs(StateTypes.choice_begin)
    --         end
    --     else
    --         self:changeStateIfNotIs(StateTypes.prepare)
    --     end
    -- end
    if not self.raceData then
        return
    end
    self:changeStateIfNotIs(self.raceData.state)
end

function AnswerQuestionRaceController:onRaceDataRefresh(data)
    if not data then
        return
    end
    self.raceData = data
    self.mySection = tonumber(self.raceData and self.raceData.stage and self.raceData.stage.selfAnswered)
    self:checkNextState()
end

-- function AnswerQuestionRaceController:getRaceData()
--     return self.raceData
-- end

-- function AnswerQuestionRaceController:getIfRaceEnd()
--     return false
-- end

function AnswerQuestionRaceController:getCurStageNum()
    return tonumber(self.raceData and self.raceData.stage and self.raceData.stage.curStageNum or 0)
end

function AnswerQuestionRaceController:getCurQuestionId()
    return self.raceData and self.raceData.stage and self.raceData.stage.questionId
end

function AnswerQuestionRaceController:getCurStageTimeoutAt()
    return tonumber(self.raceData and self.raceData.stage and self.raceData.stage.timeoutTick or 0) / 1000
end

function AnswerQuestionRaceController:getNextQuestionBeginAt()
    return tonumber(self.raceData and self.raceData.stage and self.raceData.stage.waitingTick or 0) / 1000
end

function AnswerQuestionRaceController:getMySection()
    -- return self.raceData and self.raceData.stage and self.raceData.stage.selfAnswered
    return tonumber(self.mySection)
end

function AnswerQuestionRaceController:getQuestionCorrectAnswer()
    return tonumber(self.raceData and self.raceData.stage and self.raceData.stage.correctAnswer)
end

function AnswerQuestionRaceController:getGoldPoolLast()
    return tonumber(self.raceData and self.raceData.race and self.raceData.race.goldPoolCount or 0)
end

function AnswerQuestionRaceController:getTotalPlayerCount()
    return tonumber(self.raceData and self.raceData.race and self.raceData.race.totalPlayerCount or 0)
end

function AnswerQuestionRaceController:getLastPlayerCount()
    return tonumber(self.raceData and self.raceData.race and self.raceData.race.alivePlayerCount or 0)
end

function AnswerQuestionRaceController:getChoicePlayerCount(type)
    return tonumber(self.raceData and self.raceData.stage and self:getCurStateType() == StateTypes.choice_end and self.raceData.stage.playerAnswer1Count or 0), tonumber(
        self.raceData and self.raceData.stage and self:getCurStateType() == StateTypes.choice_end and self.raceData.stage.playerAnswer2Count or 0
    ) 
end

function AnswerQuestionRaceController:getMyGainGoldCount()
    return tonumber(self.raceData and self.raceData.race and self.raceData.race.selfGainGoldCount or 0)
end

function AnswerQuestionRaceController:getMyRemainLifeTimes()
    return tonumber(self.raceData and self.raceData.race and self.raceData.race.lastLife or 0)
end

function AnswerQuestionRaceController:getRaceStartAt()
    return tonumber(self.raceData and self.raceData.raceStartTick and self.raceData.raceStartTick or 0) / 1000
end

function AnswerQuestionRaceController:getRaceReport()
    if self.raceData and self.raceData.report then
        self.raceData.report.selfGainGoldCount = self:getMyGainGoldCount()
        return self.raceData.report
    end
end

-- function AnswerQuestionRaceController:getNextReqInfoTick()
--     return self.raceData and self.raceData.nextReqInfoTick
-- end

function AnswerQuestionRaceController:doReqMatchesList(callback)
    AnswerQuestionRaceCmd:doReqMatchesList(
        function(data)
            callback(data)
        end
    )
end

return AnswerQuestionRaceController
