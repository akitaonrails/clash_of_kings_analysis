-- @Author:fenghaibin 
-- @Date: 2021-09-23
-- @Description: 城堡等级时间限制礼包 信息管理类
local LevelLibaoTimeLimitMgr = class("LevelLibaoTimeLimitMgr")
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

local _instance = nil
function LevelLibaoTimeLimitMgr.getInstance()
    if not _instance then 
        _instance = LevelLibaoTimeLimitMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LevelLibaoTimeLimitMgr:purge()
    self.m_curData = nil
    self.m_exchangeDataTbl = nil
end

function LevelLibaoTimeLimitMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function LevelLibaoTimeLimitMgr:isOpen()

    if isCrossServerNow() then 
      return false 
    end 
    return CCCommonUtilsForLua:isFunOpenByKey('castle_act')
    -- return true
end

function LevelLibaoTimeLimitMgr:reqData( )
    utils.requestServer("castle.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:getEvent('refreshLevelLibao'):emit(tbl)
    end )
end

function LevelLibaoTimeLimitMgr:parseData()
    local exchangeDataTbl = {}
    if not table.isNilOrEmpty(self.m_curData) and not string.isNilOrEmpty(self.m_curData.giftIds) then
        local giftIdsTbl = string.split(self.m_curData.giftIds, ',')
        for _,v in ipairs(giftIdsTbl) do
            local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(v)
            if not table.isNilOrEmpty(exchangeData) then
                table.insert(exchangeDataTbl, exchangeData)
            end
        end
    end
    self.m_exchangeDataTbl = exchangeDataTbl
end

function LevelLibaoTimeLimitMgr:getCurAllLibaoData()
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local curTime = getTimeStamp() * 1000
    if self.m_curData == nil or curTime > atoi(self.m_curData.time) then
        return
    end
    local curMainLevel = 0
    local buildInfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_MAIN_CITY_ID)
    if buildInfo then
        local buildlevel = buildInfo:getProperty("level")
        local starNum = buildInfo:getProperty("starNum")
        curMainLevel = buildlevel + starNum
    end
    if curMainLevel < atoi(self.m_curData.castleLv) then
        return
    end
    return self.m_exchangeDataTbl
end

function LevelLibaoTimeLimitMgr:handlePushedMsg(tbl)
	if table.isNilOrEmpty(tbl) then
		return
	end
    self.m_curData = tbl
    self:parseData()
    self:getEvent('refreshLevelLibao'):emit(tbl)
end

function LevelLibaoTimeLimitMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function LevelLibaoTimeLimitMgr:getIconConfig()
    return {iconName = "game.LiBao.LevelLibaoTimeLimit.LevelLibaoTimeLimitIcon", iconType = 6, order = 1}
end

function LevelLibaoTimeLimitMgr:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function LevelLibaoTimeLimitMgr:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function LevelLibaoTimeLimitMgr:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

return LevelLibaoTimeLimitMgr