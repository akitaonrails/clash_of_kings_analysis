-- @Author:fenghaibin 
-- @Date: 2019-12-6
-- @Description: 圣诞祝福控制类

local superClass = require("game.controller.KpiActMgr")
local ChristmasWishesController = class("ChristmasWishesController", superClass)

_LOTERRY_TYPE_FREE = 1
_LOTERRY_TYPE_RECHARGE = 2

local _instance = nil
function ChristmasWishesController.getInstance()
    if _instance == nil then
        _instance = ChristmasWishesController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ChristmasWishesController:ctor()
    superClass.ctor(self,"57476","ChristmasWishes_face","lottery_task")
    self.m_infoEvent = utils.getEventClass():new()
    self.m_openPreviewEvent = utils.getEventClass():new()

	self.m_infoEvent:add(self.onInfoResp,self)
end

function ChristmasWishesController:purge()
    superClass.purge(self)
	self.m_data = nil
    self.isViewOpen = nil
end

function ChristmasWishesController:getInfoEvent(  )
	return self.m_infoEvent
end

---------------------------------Command start------------------------------------

local GetActivityInfoCmd = class("GetActivityInfoCmd", LuaCommandBase)
function GetActivityInfoCmd.create(activityId)
    local ret = GetActivityInfoCmd.new()
    ret:initWithName("festivalview.data")
    ret:putParam("activityId",CCString:create(activityId))
    return ret
end

function GetActivityInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasWishesController GetActivityInfoCmd:handle error+++")
        return tbl
    end
    -- utils.dump(tbl,"ChristmasWishes GetActivityInfoCmd.handleReceive()")
    ChristmasWishesController.getInstance().m_data = tbl
    ChristmasWishesController.getInstance().m_infoEvent:emit(tbl)
    return true
end

local ChristmasWishesLotteryCmd = class("ChristmasWishesLotteryCmd", LuaCommandBase)
function ChristmasWishesLotteryCmd.create(activityId, useItemId, numLottery)
    local ret = ChristmasWishesLotteryCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId",CCString:create(activityId))
    ret:putParam("useItemId",CCString:create(useItemId))
    ret:putParam("useNum",CCInteger:create(numLottery))
    return ret
end

function ChristmasWishesLotteryCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ChristmasWishesLotteryCmd:handle error+++")
        return tbl
    end

    local rewardArray = self:mergeRwdArray(tbl)
    -- utils.dump(tbl,"ChristmasWishes ChristmasWishesLotteryCmd.handleReceive()")
    -- utils.dump(rewardArray,"ChristmasWishes ChristmasWishesLotteryCmd.handleReceive()")
    createTableFlyReward(rewardArray)
    CCSafeNotificationCenter:postNotification("ChristmasWishesLottery_refresh")
    return true
end

function ChristmasWishesLotteryCmd:mergeRwdArray(tbl)
    local rewardArray = {}
    if not table.isNilOrEmpty( tbl.itemArray) then
        for _,v in ipairs(tbl.itemArray) do
            local t = {}
            t.type = "7" -- R_GOODS
            t.value = v
            t.value.rewardAdd = v.addCount
            table.insert(rewardArray,t)
        end
    end
    if not table.isNilOrEmpty( tbl.skillArray) then
        for _,v in ipairs(tbl.skillArray) do
            local t = {}
            t.type = "37"   -- R_DRAGON_SKILL_ID
            t.value = v
            t.value.id = v.skillId
            table.insert(rewardArray,t)
        end
    end
    if not table.isNilOrEmpty( tbl.equipArray) then
        for _,v in ipairs(tbl.equipArray) do
            local t = {}
            t.type = "14"   -- R_EQUIP
            t.value = v
            t.rewardAdd = v.num
            table.insert(rewardArray,t)
        end
    end

    return rewardArray
end
---------------------------------Command end------------------------------------

function ChristmasWishesController:requestInfo( )
	GetActivityInfoCmd.create(self.m_actId):send()
end

function ChristmasWishesController:reqLottery( itemId, num )
    ChristmasWishesLotteryCmd.create(self.m_actId, itemId, num):send()
end

function ChristmasWishesController:isTicketOpen(  )
    local shopMallCtrl = require("game.shop.ShopMallController")
    return shopMallCtrl.isTicketOpen()
end

function ChristmasWishesController:reqRewards()
    if table.isNilOrEmpty(self.m_data) or table.isNilOrEmpty(self.m_data.taskDataArray) then
        return
    end
    local rewardIdList = {}
    for k,v in ipairs(self.m_data.taskDataArray) do
        table.insert(rewardIdList,v.taskReward)
    end
    -- utils.dump(rewardIdList, "ChristmasWishesController:reqRewards")
    if rewardIdList and self:getRewardRequester() then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function ChristmasWishesController:getRewardRequester()
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function ChristmasWishesController:onGetRewardDetailBack(data,fromType)
    -- utils.dump(data, "ChristmasWishesController:onGetRewardDetailBack", 10)
    self.rewardList = data
    self:showView()
end

function ChristmasWishesController:getRewards( index )
    if index and self.rewardList then 
        return table.find(self.rewardList,function ( cur )
            if cur.id == index then
                --utils.dump(cur.data, "ChristmasWishesController:getRewards") 
                return cur.data
            end
        end)
    elseif not index then
        return self.m_data and self.m_data.gambleGoodsArray
    else
        return nil
    end
end

function ChristmasWishesController:tempEntry(  )
	self:requestInfo()
end

function ChristmasWishesController:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", "ChristmasWishes_face") then
            view = Drequire("game.activity.ChristmasWishes.ChristmasWishesView"):create(self.m_data)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function ChristmasWishesController:onInfoResp( tbl )
    if not self.isViewOpen then
        self.isViewOpen = true
        if not self.rewardList then 
            self:reqRewards()
        else
            self:showView()
        end
    else
        CCSafeNotificationCenter:postNotification("ChristmasWishesTask_refresh")
        self.m_openPreviewEvent:emit()
    end
end

function ChristmasWishesController:getCurrentData(  )
    return self.m_data
end

function ChristmasWishesController:getCurGoodsId( type )
    local rewardTbl = string.split(self.m_data.itemIdsStr,";")
    return rewardTbl and rewardTbl[type] or ""
end

function ChristmasWishesController:getIsOnRewardPool()
    return true
end

function ChristmasWishesController:isTaskTimeEnd()
    if not self.m_data then
        return false
    end
    local nowtime = tonumber(getTimeStamp())
    local taskEndTime = tonumber(self.m_data.taskEndTime) / 1000
    return nowtime > taskEndTime
end

return ChristmasWishesController