-- @Author:fenghaibin 
-- @Date: 2020-03-04
-- @Description: 幸运轮盘控制类

local superClass = require("game.controller.KpiActMgr")
local LuckyRouletteController = class("LuckyRouletteController",superClass)

local _instance = nil
function LuckyRouletteController.getInstance()
    if _instance == nil then
        _instance = LuckyRouletteController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LuckyRouletteController:ctor()
    superClass.ctor(self,"57515","LuckyRoulette_face","lucky_wheel")
	self.m_refreshViewEvent = utils.getEventClass():new()
	self.m_lotteryEvent = utils.getEventClass():new()
	self.m_refreshSwitchRwdEvent = utils.getEventClass():new()
	self.m_refreshNoticeEvent = utils.getEventClass():new()
end

function LuckyRouletteController:reset(  )
    self.m_curData = nil
end

function LuckyRouletteController:purge()
	superClass.purge(self)
end

function LuckyRouletteController:showView(  )
	if self:isOpen() and not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self.m_dynRes) then
            local view = Drequire("game.activity.LuckyRoulette.LuckyRouletteView"):create()
    		PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function LuckyRouletteController:requestInfo(  )
	utils.requestServer( 'luckywheel.data', nil, nil, function ( tbl )
		self.m_curData = tbl
		self:parseData()
		if self:isCanLottery() then
			self:showRedDot(true)
		end
		self.m_refreshViewEvent:emit(tbl)
	end )
end

function LuckyRouletteController:requestLoterry( num )
	utils.requestServer( 'luckywheel.lottery', {{"useNum",CCInteger:create(num)}}, nil, function ( tbl )
		if not table.isNilOrEmpty( tbl ) and not table.isNilOrEmpty(self.m_curData) then
			self.m_curData.nextFreeTime = tbl.nextFreeTime
			if not self:isCanLottery() then
				self:showRedDot(false)
			end
			self.m_lotteryEvent:emit(tbl)
		end
	end )
end

function LuckyRouletteController:requestSwitchRwd( switchId )
	utils.requestServer( 'luckywheel.switchreward', {{"switchId",CCString:create(switchId)}}, nil, function ( tbl )
		if not table.isNilOrEmpty( tbl ) and not table.isNilOrEmpty(self.m_curData) then
			self.m_curData.switchId = tbl.switchId
			self:parseData()
			self.m_refreshSwitchRwdEvent:emit(self.m_curData)
		end
	end )
end

function LuckyRouletteController:getRedDotCount(  )
    if not self.m_curData then
        self:requestInfo()
        return 0
    else
        local tn = self:isCanLottery() and 1 or 0
        return tn
    end
end

function LuckyRouletteController:isCanLottery()
	if table.isNilOrEmpty(self.m_curData) then
		return false
	end
	if self:canFreeeLottery() then
		return true
	end
	if self:tiemNotOpen() then
		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_curData.luckyIconId))
		if toolInfo then
			local stoneCount = toolInfo:call("getCNT")
			if tonumber(stoneCount) >= tonumber(self.m_curData.lotteryCost) then
				return true
			end
		end
	end
	return false
end

function LuckyRouletteController:canFreeeLottery(  )
	if self.m_curData then
		local curTime = getTimeStamp()
		local nextFreeTime = tonumber(self.m_curData.nextFreeTime) / 1000
		if curTime > nextFreeTime then
			return true
		end
	end
	return false
end

function LuckyRouletteController:showRedDot( isShow )
	if self.m_redDotShow == isShow then
		return
	end

	self.m_redDotShow = isShow
	if isShow then
		self:addDotAfterCheck()
	else
		self:removeDot(true)
	end
end

function LuckyRouletteController:parseData( )
	if self.m_curData and self.m_curData.lotteryConfigArray then
		self.m_curData.switchArray = {}
		self.m_curData.lotteryArray = {}
		self.m_curData.rwdData = {}
		for _,v in ipairs(self.m_curData.lotteryConfigArray) do
			if v.canSwitch == "1" then
				table.insert(self.m_curData.switchArray, v)
				if self:isSwitchId( ) then
					if v.id == self.m_curData.switchId then
						table.insert(self.m_curData.rwdData, v)
					end
				end
			else
				table.insert(self.m_curData.lotteryArray, v)
				if self:isSwitchId( )  then
					table.insert(self.m_curData.rwdData, v)
				end
			end
		end

		if not table.isNilOrEmpty(self.m_curData.rwdData) then
	        local total = 0
	        for _,v in ipairs(self.m_curData.rwdData) do
	            total = total + tonumber(v.power)
	        end        
	        for _,v in ipairs(self.m_curData.rwdData) do
	            v.type = RewardTypeConfig.R_GOODS
	            v.value = {}
	            v.value.rate = string.format("%.2f",tonumber(v.power) / total * 100)
	            v.value.itemId = v.goodsId
	            v.value.num = v.goodsNum
	        end
	    end
	end
end

function LuckyRouletteController:getSwitchRwd( switchId )
	if self.m_curData then
		return table.find( self.m_curData.lotteryConfigArray, function ( cur )
			return cur.id == switchId
		end )
	end
	return nil
end

function LuckyRouletteController:getSwitchArray( )
	return self.m_curData and self.m_curData.switchArray or nil
end

function LuckyRouletteController:isSwitchId( )
	if table.isNilOrEmpty( self.m_curData ) then
		return false
	end
	return not string.isNilOrEmpty( self.m_curData.switchId )
end

function LuckyRouletteController:refreshRedDotCount()
	if self:isCanLottery() then
		self:showRedDot(true)
	end
end

function LuckyRouletteController:tiemNotOpen()
	local actId = self:getActId()
	return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

function LuckyRouletteController:getShowTVNum()
	return self.m_curData.showInfoLimit or '0'
end

function LuckyRouletteController:handlePushedMsg(tbl)
	if table.isNilOrEmpty(tbl) then
		return
	end
	if self.m_curData and self.m_curData.lotteryInfoArray then
		self.m_curData.lotteryInfoArray = tbl.lotteryInfoArray
		self.m_refreshNoticeEvent:emit(tbl.lotteryInfoArray)
	end
end

return LuckyRouletteController