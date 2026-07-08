-- @Author: tangwen
-- @Date:   2019-11-22 00:22:27
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-04 10:08:15

local BlackFriday2019HotMgr = class("BlackFriday2019HotMgr")
--[[
]]

local Round_State = {
	Over = '0',
	Opening = '1',
	NotYet = '2',
}

local _instance = nil
function BlackFriday2019HotMgr.getInstance()
    if _instance == nil then
        _instance = BlackFriday2019HotMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function BlackFriday2019HotMgr:purge(  )
	self.m_curData = nil
	self.m_hadReqWhiteList = nil
end

function BlackFriday2019HotMgr:ctor(  )
	
	self.m_infoEvent = utils.getEventClass(  ):create()

	self.m_timeEndEvent = utils.getEventClass(  ):create()
end

function BlackFriday2019HotMgr:getTimeEndEvent(  )
	return self.m_timeEndEvent
end

function BlackFriday2019HotMgr:getInfoEvent(  )
	return self.m_infoEvent
end

function BlackFriday2019HotMgr:requestList(  )
	if not self.m_hadReqWhiteList then
		self.m_hadReqWhiteList = true
		require("game.controller.WhiteListMgr").getInstance():requestList()
	end
end

function BlackFriday2019HotMgr:requestInfo(  )
	utils.requestServer( "discountbuyexchange.data", nil, nil, function ( tbl )
		if not table.isNilOrEmpty( tbl.exchangeArray ) and tbl.exchangeArray[1].index then
			table.sort( tbl.exchangeArray,function ( f,s )
				return (tonumber(f.index) or 100) < (tonumber(s.index) or 100)
			end )
		end

		self.m_curData = tbl

		self.m_infoEvent:emit(tbl)
	end )
end

function BlackFriday2019HotMgr:getCurData(  )
	return self.m_curData
end

function BlackFriday2019HotMgr:getRoundState(  )
	return Round_State
end

function BlackFriday2019HotMgr:tiemNotOpen(  )
	local actId = self:getActId()
	return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

function BlackFriday2019HotMgr:getActId(  )
	return "57470"
end

function BlackFriday2019HotMgr:_isOpen( memKey,serverKey )
    if self[memKey] then
        return self[memKey]
    end

    self[memKey] = CCCommonUtilsForLua:isFunOpenByKey(serverKey)
    return self[memKey]
end

function BlackFriday2019HotMgr:hideHot(  )
	if self:_isOpen("m_openFlag","discount_buy_exchange") then
		if self:_isOpen("m_openFlagWl","discount_buy_exchange_only_wl") then
			return not require("game.controller.WhiteListMgr").getInstance():isUidInList()
		end
		return false
	end
	return true
end

function BlackFriday2019HotMgr:isTimeEnd(  )
	return self:tiemNotOpen() or self:hideHot() or
	(self.m_curData and self.m_curData.endTime and (tonumber(self.m_curData.endTime)/1000) <= utils.timeNow(  ))
end

function BlackFriday2019HotMgr:isWhiteListUid(  )
	local is_white_uid = self.m_isWhiteUid
	if is_white_uid == nil then
		is_white_uid = require("game.controller.WhiteListMgr").getInstance():isUidInList()
		self.m_isWhiteUid = is_white_uid
	end

	return is_white_uid
end

return BlackFriday2019HotMgr