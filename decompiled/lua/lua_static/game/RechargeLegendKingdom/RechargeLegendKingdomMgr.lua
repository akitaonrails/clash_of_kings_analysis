-- @Author: tangwen
-- @Desc:   王国累充红点&免费领取管理类
-- @Note:   None

local superClass = require("game.controller.KpiActMgr")

local RechargeLegendKingdomMgr = class("RechargeLegendKingdomMgr",superClass)

local _instance = nil
function RechargeLegendKingdomMgr.getInstance()
    if _instance == nil then
        _instance = RechargeLegendKingdomMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function RechargeLegendKingdomMgr:ctor()
    superClass.ctor(self,"57225")
end

function RechargeLegendKingdomMgr:hasFreeReward( data )
	data = data or self.m_curData
    return data and data.canFreeReward == '1' and tonumber(data.kingdomCharge or data.kingdomNum) >= tonumber(data.freeRewardGoldLimit)
end

function RechargeLegendKingdomMgr:getRedDotCount(  )
    if not self.m_curData then
        utils.requestServer("kingdom.recharge.getInfo",nil,nil,function ( tbl )
        	self.m_curData = tbl
            if self:hasFreeReward(tbl) then
                require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self:getActControlType()):checkActHasRedDots({self:getActId()})
            end
        end)
        return 0
    else
        local tn = self:hasFreeReward(self.m_curData) and 1 or 0
        return tn
    end
end

function RechargeLegendKingdomMgr:requestFreeReward(  )
	utils.requestServer("paytotalkingdom.freereward",nil,nil,function ( tbl )
    	require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self:getActControlType()):removeDot(self:getActId())
        createTableFlyReward(tbl.rewardArray)
    	self:getFreeRewardEvent():emit(tbl.canFreeReward)
    end)
end

function RechargeLegendKingdomMgr:getFreeRewardEvent(  )
	local freeEv = self.m_freeEv
	if not freeEv then
	    freeEv = utils.getEventClass(  ):create()
	    self.m_freeEv = freeEv
	end
	return freeEv
end

function RechargeLegendKingdomMgr:convertItemStrToRwdTbl(itemStr, neededIds)
    local item_arr =string.splitNSep(itemStr, "|;")
    local res = {}
    local none_pick = {}
    for _,x in ipairs(item_arr) do
        if not neededIds or table.contains(neededIds,x[1]) then
            table.insert(res,{
                type = "7",
                value = {
                    id = x[1],
                    num = x[2]
                }
            })
        else
            table.insert(none_pick,table.concat(x,";"))
        end
    end
    return res, none_pick
end

function RechargeLegendKingdomMgr:getLibaoShowItem( libaoId )
    local localData = self.m_localData
    if not localData then
        localData = CCCommonUtilsForLua:getGroupByKey("KingdomLibaoShowItem")
        -- {
        --     {id="52145611",libaoId="764457",itemId="36005521|214547|200200|200216"}
        -- }
        self.m_localData = localData
    end
    if libaoId then
        local find_one = table.find(localData, function (cur)
            return cur.libaoId == libaoId
        end)
        if find_one then
            return string.split(find_one.itemId, '|')
        end
        return nil
    end
    return localData
end

return RechargeLegendKingdomMgr