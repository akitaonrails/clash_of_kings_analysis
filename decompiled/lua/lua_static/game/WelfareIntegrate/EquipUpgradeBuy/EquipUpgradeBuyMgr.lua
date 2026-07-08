-- @Author:fenghaibin 
-- @Date: 2021-04-16
-- @Description: 装备狂欢特惠 信息管理类

local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyMgr")
local EquipUpgradeBuyMgr = class("EquipUpgradeBuyMgr", superClass)

local _instance = nil
function EquipUpgradeBuyMgr.getInstance()
    if not _instance then 
        _instance = EquipUpgradeBuyMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function EquipUpgradeBuyMgr:getActId(  )
    return "57608"
end

function EquipUpgradeBuyMgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('equip_carnival_preference')
end

function EquipUpgradeBuyMgr:getActMakeKey()
    return 'EquipUpgradeBuyClickedMarkTime'
end

-- 请求打开界面数据
function EquipUpgradeBuyMgr:reqData()
    utils.requestServer( 'carnivalPreference.data', 
    {{"activityId", CCString:create(self:getActId())}}, nil, function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:setRedDotCount()
        self:pushUpdateTipCountMsg()
        if self.rewardList then
            self:getRefreshViewEvent():emit(tbl)
        else
            self:reqRewards()
        end
	end )
end

function EquipUpgradeBuyMgr:reqStageGradeReward( stageGrade )
    utils.requestServer("carnivalPreference.getReward",
    {{"stageGrade", CCInteger:create(stageGrade)},
    {"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        local gradeData,cellIdx = table.find(self.m_curData.gradeInfo, function(cur)
            return cur.stageGrade == stageGrade
        end)
        if gradeData then
            gradeData.isReceive = '1'
            if not table.isNilOrEmpty(tbl.rewardArray) then
                if not self:getIsBuyLibao() then
                    createTableFlyReward(tbl.rewardArray)
                else
                    local rwdArr = luaToArray(tbl.rewardArray)    
                    local rwdInfo = RewardController:call("retReward", rwdArr)
                    CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
                end
            end
            self:setRedDotCount()
            self:pushUpdateTipCountMsg()
            self:getUpdateViewEvent():emit(self.m_curData, cellIdx, tbl.rewardArray)
        end
    end)
end

function EquipUpgradeBuyMgr:getControlKey()
    return 'integrateEquipUpgradeBuy'
end

return EquipUpgradeBuyMgr