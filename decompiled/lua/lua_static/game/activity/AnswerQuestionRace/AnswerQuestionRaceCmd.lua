local BaseCmd = class("AnswerQuestionRaceBaseCmd", LuaCommandBase)
function BaseCmd:ctor(name, callback)
    LuaCommandBase.ctor(self, name)
    self.callback = callback
end
function BaseCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callback then
        self.callback(tbl)
    end
    return true
end

local EnterCmd = class("AnswerQuestionRaceEnterCmd", BaseCmd)
function EnterCmd:ctor(raceId, callback)
    BaseCmd.ctor(self, "guessing.enter", callback)
    self:putParam("raceId", CCString:create(raceId))
end

local InfoCmd = class("AnswerQuestionRaceInfoCmd", BaseCmd)
function InfoCmd:ctor(raceId, callback)
    BaseCmd.ctor(self, "guessing.info", callback)
    self:putParam("raceId", CCString:create(raceId))
end

local AnswerCmd = class("AnswerQuestionRaceAnswerCmd", BaseCmd)
function AnswerCmd:ctor(raceId, stageNum, answer, callback)
    BaseCmd.ctor(self, "guessing.answer", callback)
    self:putParam("raceId", CCString:create(raceId))
    self:putParam("stageNum", CCInteger:create(tonumber(stageNum)))
    self:putParam("answer", CCInteger:create(tonumber(answer)))
end

--获取答题活动接下来场次信息
local MatchesListCmd = class("MatchesListCmd",BaseCmd)
function MatchesListCmd:ctor(callback)
    BaseCmd.ctor(self, "guessing.marches", callback)    
end

local AnswerQuestionRaceCmd = class("AnswerQuestionRaceCmd")

function AnswerQuestionRaceCmd:doReqEnter(raceId, callback)
    EnterCmd.new(
        raceId,
        function(tbl)
            if callback then
                callback(tbl)
            end
            XEvtTimer:post("AnswerQuestionRaceCmd.resp.enter", tbl)
        end
    ):send()
end

function AnswerQuestionRaceCmd:doReqInfo(raceId, callback)
    InfoCmd.new(
        raceId,
        function(tbl)
            if callback then
                callback(tbl)
            end
            XEvtTimer:post("AnswerQuestionRaceCmd.resp.info", tbl)
        end
    ):send()
end

function AnswerQuestionRaceCmd:doReqAnswer(raceId, stageNum, answer, callback)
    AnswerCmd.new(
        raceId,
        stageNum,
        answer,
        function(tbl)
            if callback then
                callback(tbl)
            end
            XEvtTimer:post("AnswerQuestionRaceCmd.resp.answer", tbl)
        end
    ):send()
end

function AnswerQuestionRaceCmd:doReqMatchesList(callback)
    MatchesListCmd.new(
        function ( tbl )
            if callback then
                callback(tbl)
            end
        end
    ):send()
end

return AnswerQuestionRaceCmd
