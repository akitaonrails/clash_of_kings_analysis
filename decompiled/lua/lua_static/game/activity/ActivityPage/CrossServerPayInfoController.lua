local CrossServerPayInfoController = class("CrossServerPayInfoController")

-------------------------------------- 消息逻辑部分 ended --------------------------------------
local CrossServerInfoCmd = class("CrossServerInfoCmd", LuaCommandBase)
function CrossServerInfoCmd.create(callBack)
    local ret = CrossServerInfoCmd.new()
    ret:initWithName("crosspay.data")
    ret.callBack = callBack
    return ret
end

function CrossServerInfoCmd:handleReceive(dict)
    -- dump(" CrossServerInfoCmd.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callBack then
        self.callBack(tbl)
    end

    return true
end

-------------------------------------- 消息逻辑部分 ended --------------------------------------

-------------------------------------- 活动页具体内容部分 ended --------------------------------------
function CrossServerPayInfoController:ctor()
    
end

function CrossServerPayInfoController:requestData()
    CrossServerInfoCmd.create(function(data)
        self.payData = data
        XEvtTimer:post("CrossServerPayInfoView:onDataReceived")
    end):send()
end

function CrossServerPayInfoController:getPayData()
    return self.payData
end



return CrossServerPayInfoController