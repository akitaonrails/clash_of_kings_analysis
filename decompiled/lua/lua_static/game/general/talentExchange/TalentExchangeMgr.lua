local TalentExchangeMgr = class("TalentExchangeMgr")

local s_intance = nil
function TalentExchangeMgr.getInstance()
    if not s_intance then
        s_intance = TalentExchangeMgr.new()
    end

    return s_intance
end

function TalentExchangeMgr:ctor()
    self.curNum = 0
    self.needNum = 0
    self.remainExchange = 0
end

local SAVE_SKILL_SUCCESS = "saveSkillSuccess"
function TalentExchangeMgr:parseData(data)
    if data.curNum then
        self.curNum = atoi(data.curNum)
    end

    if data.needNum then
        self.needNum = atoi(data.needNum)
    end

    if data.remainExchange then
        self.remainExchange = atoi(data.remainExchange)
    end

    if data.skillPoint then
        local playerInfo = GlobalData:call("getPlayerInfo")
        playerInfo:setProperty("skillPoint", atoi(data.skillPoint))

        CCSafeNotificationCenter:postNotification(SAVE_SKILL_SUCCESS)
    end

    CCSafeNotificationCenter:postNotification("TalentExchangeView:refreshView")
end

function TalentExchangeMgr:reqData()
    utils.requestServer("talentExchange.data",  
    nil, nil,function ( tbl )
        -- dump(tbl, "talentExchange.data")
        self:parseData(tbl)        
    end)
end

function TalentExchangeMgr:store(itemId, num)
    local info = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
    if info then
        local uuid = info:getProperty("uuid")
        utils.requestServer("talentExchange.store",  
        {
            {"uuid", CCString:create(uuid)}, 
            {"num", CCInteger:create(num)}
        }, nil,function ( tbl )
            self:parseData(tbl)
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("9201316"))    
        end)
    end
end

function TalentExchangeMgr:exchange()
    utils.requestServer("talentExchange.exchange",  
    nil, nil,function ( tbl )
        self:parseData(tbl)
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("80000054"))  
    end)
end

return TalentExchangeMgr