-- @Author: tangwen
-- @Desc:   丰收礼金管理类
-- @Note:   None

local superClass = require("game.controller.KpiActMgr")
local WindmillMgr = class("WindmillMgr",superClass)

local MergeKeys = {'myScore','speakersArray'}

--[[
	9461305=丰收礼金
	9461306=消耗金币获得积分，使用积分抽取精品奖励
	9461307=尊敬的领主，\n\n您在丰收礼金活动中已获得{0}积分，请及时前往活动，使用积分抽取大奖哦！\n\n<a href="1;57499;hyperJump">前往</a>
	9461308=前往消耗
	9461309=设置抽奖次数
	9461310=我的积分：{0}
	9461311=您的积分不足，无法进行抽奖！
	9461312=抽奖\n{0}
	9461313=消耗{0}金币：{1}积分\n每次抽奖消耗：{2}积分
	9461314=活动说明：\n1、在活动期间内，花费金币可获得活动积分，用于抽奖；\n2、每消耗{0}金币获得{1}积分，每次转动转盘消耗{2}积分；\n3、部分奖励被获得次数有限，全部获得之后将不会再次出现。
]]

local _instance = nil
function WindmillMgr.getInstance()
    if _instance == nil then
        _instance = WindmillMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function WindmillMgr:ctor()
    superClass.ctor(self,"57499","Windmill_face","foison_gift")
end

function WindmillMgr:reset(  )
	superClass.reset(self)
    self.m_curData = nil
end

function WindmillMgr:showMainView(  )
	if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self.m_dynRes) then
            local view = Drequire("game.activity.RandomBuy.RandomBuyView"):create()
    		PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function WindmillMgr:getLotteryEvent(  )
	local lotteryEvent = self.m_lotteryEvent
	if not lotteryEvent then
	    lotteryEvent = utils.getEventClass(  ):create()
	    self.m_lotteryEvent = lotteryEvent
	end
	return lotteryEvent
end

function WindmillMgr:requestInfo(  )
	utils.requestServer( 'foisongift.data', nil, nil, function ( tbl )
		self.m_curData = tbl
		if self:canSingleLottery(self.m_curData) then
			self:showRedDot(true)
		end
		local view = Drequire("game.activity.Windmill.WindmillView"):create(tbl)
		PopupViewController:addPopupInView(view)
	end )
end

function WindmillMgr:requestLoterry( num )
	utils.requestServer( 'foisongift.lottery', {{"useNum",CCInteger:create(num)}}, nil, function ( tbl )
		-- utils.dump( tbl, 'foisongift.lottery,,,' )
		
		for k,v in ipairs(MergeKeys) do
			if tbl[v] then
				if v == "speakersArray" then
					table.append(self.m_curData.speakersArray,tbl.speakersArray)
					tbl.speakersArray = self.m_curData.speakersArray
				else
					self.m_curData[v] = tbl[v]
				end
			end
		end
		if not self:canSingleLottery(self.m_curData) then
			self:showRedDot(false)
		end
		self:getLotteryEvent():emit(tbl)
	end )
end

function WindmillMgr:getLocalData( in_id )
	local localData = self.m_localData
	if not localData then
	    localData = CCCommonUtilsForLua:getGroupByKey("random_market")
	    self.m_localData = localData
	end
	if in_id then
		return localData[in_id]
	else
		return localData
	end
end

function WindmillMgr:parseSpeaker( cur )
	if not cur then
		return ''
	end

	if table.isNilOrEmpty( cur.para ) then
		return ''
	end

	local resId = string.sub(cur.para[2],2,-2)
	local name = CCCommonUtilsForLua:call("getPropById", resId, "name") or ''
	return getLang(cur.dialog,cur.para[1] or '',getLang(name),cur.para[3] or '')
end


function WindmillMgr:getRedDotCount( force_check )
    if not self.m_curData or force_check then
        utils.requestServer("foisongift.data",nil,nil,function ( tbl )
        	self.m_curData = tbl
            if self:canSingleLottery(tbl) then
            	self:showRedDot(true)
            end
        end)
        return 0
    else
        local tn = self:canSingleLottery(self.m_curData) and 1 or 0
        return tn
    end
end

function WindmillMgr:pushToShowRedDot(  )
	self:getRedDotCount(true)
end

function WindmillMgr:canMultiLottery( data )
	if data then
		local p = data.lotteryPrice
		local n = data.myScore
		if p and n then
			return tonumber(n) >= tonumber(p) * 2, math.floor(tonumber(n)/tonumber(p))
		end
	end

	return false
end

function WindmillMgr:canSingleLottery( data )
	if data then
		local p = data.lotteryPrice
		local n = data.myScore
		if p and n then
			return tonumber(n) >= tonumber(p)
		end
	end

	return false
end

function WindmillMgr:showRedDot( isShow )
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

function WindmillMgr:getMaxLotterNumAtOnce(  )
	return 100
end

function WindmillMgr:isTaskTimeEnd()
	if not self.m_curData then
		return false
	end

    local nowtime = utils.timeNow(  )
    local taskEndTime = tonumber(self.m_curData.taskEndTime) / 1000
    return nowtime > taskEndTime
end

function WindmillMgr:gotoConsumeCoin()
	CCCommonUtilsForLua.jumpToTarget(7,"2")
end

return WindmillMgr