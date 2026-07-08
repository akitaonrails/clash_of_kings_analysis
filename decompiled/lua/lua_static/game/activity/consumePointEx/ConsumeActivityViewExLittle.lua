local superClass = Drequire("game.activity.consumePointEx.ConsumeActivityViewEx")
local ConsumeActivityViewExLittle = class("ConsumeActivityViewExLittle",superClass)

---------------------------信息 Start ---------------------------
local ConsumeActivityInfoCmd = class("ConsumeActivityInfoCmd", LuaCommandBase)
function ConsumeActivityInfoCmd.create()
    local ret = ConsumeActivityInfoCmd.new()
    ret:initWithName("continuedcost.info1")
    return ret
end

function ConsumeActivityInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("consumeActivity_info",params)
    return true
end
--------------------------- 信息 End ---------------------------

function ConsumeActivityViewExLittle:getActId()
    return "57568"
end

function ConsumeActivityViewExLittle:create()
	local view = ConsumeActivityViewExLittle.new()
	Drequire("game.activity.consumePointEx.ConsumeActivityViewEx_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function ConsumeActivityViewExLittle:getInfoCmdClass()
    return ConsumeActivityInfoCmd
end

function ConsumeActivityViewExLittle:getXmlData()
    return CCCommonUtilsForLua:getGroupByKey("new_continued_cost")
end

return ConsumeActivityViewExLittle

