-- @Author:fenghaibin 
-- @Date: 2021-09-03
-- @Description: 魔宠排行榜 信息管理类

local superClass = require("game.controller.KpiActMgr")
local NCPetRankMgr = class("NCPetRankMgr",superClass)

local _instance = nil
function NCPetRankMgr.getInstance()
    if _instance == nil then
        _instance = NCPetRankMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NCPetRankMgr:ctor()
    superClass.ctor(self,"57640","","magic_pet_activity_rank")
end

function NCPetRankMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function NCPetRankMgr:reqData( )
    utils.requestServer("magicPetRank.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function NCPetRankMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function NCPetRankMgr:showView(  )
    if not self:isCanOpenView() then
		return
	end
    local view = Drequire("game.activity.NCPetRank.NCPetRankView"):create()
    PopupViewController:addPopupInView(view)
end

function NCPetRankMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function NCPetRankMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        utils.requestServer("magicPetRank.acceptboxreward",
        {{"boxIndex",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            if tbl.infoDic and tbl.infoDic.boxIndex then
                self.m_curData = self.m_curData or {}
                if string.isNilOrEmpty(self.m_curData.processBoxStr) then
                    self.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
                else
                    self.m_curData.processBoxStr = string.format("%s;%s",self.m_curData.processBoxStr,tbl.infoDic.boxIndex)
                end
            end
            createTableFlyReward(tbl.rewardArray)
        end)
    end,"index2Score","index2Reward","processBoxStr",nil,{disable_number_unit=true})
end

function NCPetRankMgr:isCanOpenView()
    return self:isOpen() and ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
        and NCPetController:getInstance():isOpen() and NCPetController:getInstance():isOpenByLevel()
end

function NCPetRankMgr:getIconConfig()
    return {iconName = "game.activity.NCPetRank.NCPetRankIcon", iconType = 6, order = 3}
end

function NCPetRankMgr:tryCreateIcon()
    if not self:isCanOpenView() then
        return
    end
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function NCPetRankMgr:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function NCPetRankMgr:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function NCPetRankMgr:checkRankEndTime()
    if table.isNilOrEmpty(self.m_curData) or string.isNilOrEmpty(self.m_curData.dataEndTime) then
        return false, 0
    end
    local randEndTime = atoi(self.m_curData.dataEndTime)/1000
    local curTime = getTimeStamp()
    return curTime > randEndTime, randEndTime - curTime
end

return NCPetRankMgr
