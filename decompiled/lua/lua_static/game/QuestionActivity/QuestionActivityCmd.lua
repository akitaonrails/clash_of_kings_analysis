
QUESTION_CMD = 'questionCompetition.activity.panel'
QUESTION_CMD_INFO = 'questionCompetition.info'
QUESTION_CMD_CLAIM = 54

--server 请求数据命令
local QuestionCmd = class("QuestionCmd", LuaCommandBase)
function QuestionCmd:ctor ()
	self.super.ctor(self, QUESTION_CMD)
	MyPrint("QuestionCmd new")
end

function QuestionCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= QUESTION_CMD then
		return false
	end
	local rawData = dictToLuaTable(dict)
	dump(rawData, 'QuestionCmd:handleReceive')
	GameController:call("getInstance"):call("removeWaitInterface")
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: QuestionCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: QuestionCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
    CCSafeNotificationCenter:postNotification("question_answer_detail", params)
	return true
end

-------------

QuestionInfoCmd = class("QuestionInfoCmd", LuaCommandBase)

function QuestionInfoCmd:ctor ()
    MyPrint("QuestionInfoCmd new")
    self.super.ctor(self, QUESTION_CMD_INFO)
end

function QuestionInfoCmd:handleReceive (dict)
    local flag, params = self:parseMsg(dict)

    Dprint("QuestionInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("question_answer_init", params)
    return true
end

-----------------

local QuestionAnswerCmd = class("QuestionAnswerCmd", LuaCommandBase)
function QuestionAnswerCmd.create (questionId, answer, index)
    MyPrint("QuestionAnswerCmd.create", questionId, answer, index)
    local ret = QuestionAnswerCmd.new()
    ret:initWithName("questionCompetition.judge")
    ret:putParam("questionId",CCString:create(questionId))
    ret:putParam("answer",CCString:create(answer))
    ret:putParam("index",CCInteger:create(index))
    return ret
end

function QuestionAnswerCmd:handleReceive (dict)
    local flag, params = self:parseMsg(dict)
    Dprint("QuestionAnswerCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("question_answer_refresh", params)
    return true
end

----------------

local QuestionHelpCmd = class("QuestionHelpCmd", LuaCommandBase)
function QuestionHelpCmd.create (questionId, index)
    MyPrint("QuestionHelpCmd.create", questionId)
    local ret = QuestionHelpCmd.new()
    ret:initWithName("questionCompetition.help")
    ret:putParam("questionId",CCString:create(questionId))
    ret:putParam("index", CCInteger:create(index))
    return ret
end

function QuestionHelpCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("QuestionHelpCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("question_help_refresh", params)
    return true
end

-----------------------

local QuestionRewardCmd = class("QuestionRewardCmd", LuaCommandBase)
function QuestionRewardCmd.create()
    MyPrint("QuestionRewardCmd.create")
    local ret = QuestionRewardCmd.new()
    ret:initWithName("questionCompetition.getReward")
    return ret
end

function QuestionRewardCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("QuestionRewardCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("question_reward_refresh", params)
    return true
end

--------------------

function createCmd (type, param1, param2, param3)
	if type == 'cmd' then
		return QuestionCmd.new()
	elseif type == 'info' then
		return QuestionInfoCmd.new()
	elseif type == 'answer' then
		return QuestionAnswerCmd.create(param1, param2, param3)
	elseif type == 'help' then
		return QuestionHelpCmd.create(param1, param2)
	elseif type == 'reward' then
		return QuestionRewardCmd.create()
	else
		MyPrint('createCmd Error: not cmdType', type)
	end
end

return createCmd

