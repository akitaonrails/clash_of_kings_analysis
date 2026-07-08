local AnswerQuestionRaceStateMachine = class("AnswerQuestionRaceStateMachine")
local AnswerQuestionRaceBaseState = class("AnswerQuestionRaceBaseState")

local AnswerQuestionRaceWatingState = class("AnswerQuestionRaceWatingState", AnswerQuestionRaceBaseState)
local AnswerQuestionRaceStartInRoomState = class("AnswerQuestionRaceStartInRoomState", AnswerQuestionRaceBaseState)
local AnswerQuestionRaceChoiceBeginState = class("AnswerQuestionRaceChoiceBeginState", AnswerQuestionRaceBaseState)
local AnswerQuestionRaceChoiceEndState = class("AnswerQuestionRaceChoiceEndState", AnswerQuestionRaceBaseState)
local AnswerQuestionRaceShowCorrectState = class("AnswerQuestionRaceShowCorrectState", AnswerQuestionRaceBaseState)
local AnswerQuestionRaceResultState = class("AnswerQuestionRaceResultState", AnswerQuestionRaceBaseState)

local StateTypes = {
    start_in_room = "start_in_room",
    prepare = "prepare",
    choice_begin = "choice_begin",
    choice_end = "choice_end",
    show_correct = "show_correct",
    report = "report"
}
----------------------------------------------------------------------

function AnswerQuestionRaceBaseState:ctor(type)
    self.type = type
end

function AnswerQuestionRaceBaseState:getType()
    return self.type
end

function AnswerQuestionRaceBaseState:getData()
    return self.data
end

function AnswerQuestionRaceBaseState:setData(data)
    self.data = data
end

function AnswerQuestionRaceBaseState:onEnter()
    Dprint("AnswerQuestionRaceBaseState:onEnter:" .. self.type)
    XEvtTimer:post(
        "AnswerQuestionRaceBaseState:onEnter",
        {
            type = self.type,
            data = self:getData()
        }
    )
end

function AnswerQuestionRaceBaseState:onExit()
    Dprint("AnswerQuestionRaceBaseState:onExit:" .. self.type)
    XEvtTimer:post(
        "AnswerQuestionRaceBaseState:onExit",
        {
            type = self.type,
            data = self:getData()
        }
    )
end

----------------------------------------------------------------------

function AnswerQuestionRaceStartInRoomState:ctor()
    AnswerQuestionRaceBaseState.ctor(self, StateTypes.start_in_room)
end

----------------------------------------------------------------------

function AnswerQuestionRaceWatingState:ctor()
    AnswerQuestionRaceBaseState.ctor(self, StateTypes.prepare)
end
----------------------------------------------------------------------

function AnswerQuestionRaceChoiceBeginState:ctor()
    AnswerQuestionRaceBaseState.ctor(self, StateTypes.choice_begin)
end

----------------------------------------------------------------------

function AnswerQuestionRaceChoiceEndState:ctor()
    AnswerQuestionRaceBaseState.ctor(self, StateTypes.choice_end)
end

----------------------------------------------------------------------

function AnswerQuestionRaceShowCorrectState:ctor()
    AnswerQuestionRaceBaseState.ctor(self, StateTypes.show_correct)
end

----------------------------------------------------------------------

function AnswerQuestionRaceResultState:ctor()
    AnswerQuestionRaceBaseState.ctor(self, StateTypes.report)
end

----------------------------------------------------------------------
AnswerQuestionRaceStateMachine.StateTypes = StateTypes

function AnswerQuestionRaceStateMachine:ctor()
end

function AnswerQuestionRaceStateMachine:createState(type)
    if type == self.StateTypes.start_in_room then
        return AnswerQuestionRaceStartInRoomState.new()
    elseif type == self.StateTypes.prepare then
        return AnswerQuestionRaceWatingState.new()
    elseif type == self.StateTypes.choice_begin then
        return AnswerQuestionRaceChoiceBeginState.new()
    elseif type == self.StateTypes.choice_end then
        return AnswerQuestionRaceChoiceEndState.new()
    elseif type == self.StateTypes.show_correct then
        return AnswerQuestionRaceShowCorrectState.new()
    elseif type == self.StateTypes.report then
        return AnswerQuestionRaceResultState.new()
    end
end

function AnswerQuestionRaceStateMachine:getCurState()
    return self.curState
end

function AnswerQuestionRaceStateMachine:getCurStateType()
    if self:getCurState() then
        return self:getCurState():getType()
    end
end

function AnswerQuestionRaceStateMachine:changeState(state)
    if self:getCurState() then
        self:getCurState():onExit()
    end
    self.curState = state
    if self:getCurState() then
        self:getCurState():onEnter()
    end
    return self.curState
end

function AnswerQuestionRaceStateMachine:changeStateByType(type)
    local newState = self:createState(type)
    if newState then
        return self:changeState(newState)
    end
end

function AnswerQuestionRaceStateMachine:changeStateIfNotIs(type)
    if not (self:getCurState() and self:getCurState():getType() == type) then
        self:changeStateByType(type)
    end
end

----------------------------------------------------------------------

return AnswerQuestionRaceStateMachine
