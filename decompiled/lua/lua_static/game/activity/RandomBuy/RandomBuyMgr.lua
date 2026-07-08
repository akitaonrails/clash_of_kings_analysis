-- @Author: tangwen
-- @Desc:   随选商城管理类
-- @Note:   None

local superClass = require("game.controller.KpiActMgr")

local RandomBuyMgr = class("RandomBuyMgr",superClass)

local _instance = nil
function RandomBuyMgr.getInstance()
    if _instance == nil then
        _instance = RandomBuyMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function RandomBuyMgr:ctor()
    superClass.ctor(self,"57492","RanBuy_face","random_discount_market")
end

function RandomBuyMgr:reset(  )
	superClass.reset(self)
    self.m_curData = nil
end

function RandomBuyMgr:showMainView(  )
	if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self.m_dynRes) then
            local view = Drequire("game.activity.RandomBuy.RandomBuyView"):create()
    		PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function RandomBuyMgr:getInfoEvent(  )
	local infoEvent = self.m_infoEvent
	if not infoEvent then
	    infoEvent = utils.getEventClass(  ):create()
	    self.m_infoEvent = infoEvent
	end
	return infoEvent
end

function RandomBuyMgr:getRefreshCurrencyComp(  )
	local refreshCurrComp = self.m_refreshCurrComp
	if not refreshCurrComp then
	    refreshCurrComp = utils.getExtendClass( "currencyComponent" ):create()
	    self.m_refreshCurrComp = refreshCurrComp
	end
	return refreshCurrComp
end

function RandomBuyMgr:requestInfo(  )
	utils.requestServer( 'randomdiscountmarket.data', nil, nil, function ( tbl )
		-- utils.dump( tbl, 'randomdiscountmarket.data,,,' )
		self:getRefreshCurrencyComp():setCurrency(tbl.refreshCurrType,tbl.refreshCurrId)
		self.m_curData = tbl
		self:getInfoEvent():emit(tbl)
	end )
end

function RandomBuyMgr:getRefreshPrice(  )
	return self.m_curData and tonumber(self.m_curData.refreshPrice) or 0
end

function RandomBuyMgr:requestRefresh( adType )
	local rp = self:getRefreshPrice()

	if rp > 0 and not self:getRefreshCurrencyComp():hasEnoughCurrency(rp) then
		-- utils.flyHint( 'no enough diamond' )
		self:showGetMethodView()
		return
	end

	if rp == 0 then
		require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self:getActControlType()):removeDot(self:getActId())
	end

	self:getSetRequestEvent():emit()
	utils.requestServer( 'randomdiscountmarket.refresh', 
		adType and {{"videoType",CCInteger:create(adType)}} or nil, 
		nil, function ( tbl )
		-- utils.dump( tbl, 'randomdiscountmarket.refresh,,,' )
		self.m_curData = self.m_curData or {}
		table.merge( self.m_curData, tbl )
		self:getInfoEvent():emit(self.m_curData,'refresh')
		if adType then
			require("game.controller.LuaAdController").getInstance():setData(tbl)
		end
	end )
end

function RandomBuyMgr:getSetRequestEvent(  )
	local setRequest = self.m_setRequest
	if not setRequest then
	    setRequest = utils.getEventClass(  ):create()
	    self.m_setRequest = setRequest
	end
	return setRequest
end

function RandomBuyMgr:requestBuy( targetId,num )
	local rp = self:getRefreshPrice()

	self:getDoStartBuyingEvent():emit()
	utils.requestServer( 'randomdiscountmarket.buy', {{"num",CCInteger:create(num)},
		{"targetId",CCString:create(targetId)}}, nil, function ( tbl )
		-- utils.dump( tbl, 'randomdiscountmarket.buy,,,' )
		if self:updateInfoData(tbl) then
			self:getBuyEvent():emit(tbl)
		end
	end )
end

function RandomBuyMgr:updateInfoData( tbl )
	local goodsArray = self.m_curData and self.m_curData.goodsArray
	local tbl_targetId = tbl.infoDic.targetId
	if not table.isNilOrEmpty( goodsArray ) then
		local findInfo = table.find( goodsArray, function ( cur )
			return cur.targetId == tbl_targetId
		end )

		if findInfo then
			findInfo.alreadyBuyTimes = tbl.alreadyBuyTimes
			if utils.tellLimitTimes( findInfo.allBuyTimes ) then
				findInfo.canBuyTimes = tostring(tonumber(findInfo.allBuyTimes) - tonumber(tbl.alreadyBuyTimes))
			end

			return true
		end
	end
end

function RandomBuyMgr:getBuyEvent(  )
	local buyEvent = self.m_buyEvent
	if not buyEvent then
	    buyEvent = utils.getEventClass(  ):create()
	    self.m_buyEvent = buyEvent
	end
	return buyEvent
end

function RandomBuyMgr:getDoStartBuyingEvent(  )
	local do_startBuying = self.m_do_startBuying
	if not do_startBuying then
	    do_startBuying = utils.getEventClass(  ):create()
	    self.m_do_startBuying = do_startBuying
	end
	return do_startBuying
end

function RandomBuyMgr:showGetMethodView(  )
	if self:getRefreshCurrencyComp():getShortName() == 'diamond' then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
		PopupViewController:call("addPopupView", view)
	end
end

function RandomBuyMgr:getLocalData( in_id )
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

function RandomBuyMgr:applySortRule( in_tbl )
	if table.isNilOrEmpty( in_tbl ) then
		return
	end

	local ld = self:getLocalData()
	table.sort( in_tbl, function ( f,s )
		return tonumber(ld[f.targetId] and ld[f.targetId].index or '1000') < tonumber(ld[s.targetId] and ld[s.targetId].index or '1000')
	end )
end

function RandomBuyMgr:getTodayNoticeName(  )
	return 'ranbuy_ch'
end

function RandomBuyMgr:getTodayNotice(  )
	local todayCheckFlag = self.m_todayCheckFlag
	if not todayCheckFlag then
	    todayCheckFlag = utils.getExtendClass( 'localOneTimeFlag' ):create(self:getTodayNoticeName())
	    self.m_todayCheckFlag = todayCheckFlag
	end
	return todayCheckFlag
end

function RandomBuyMgr:hasFreeReward( data )
	data = data or self.m_curData
    return data and data.refreshPrice == '0'
end

function RandomBuyMgr:getRedDotCount(  )
    if not self.m_curData then
        utils.requestServer("randomdiscountmarket.data",nil,nil,function ( tbl )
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

function RandomBuyMgr:getRedDotCountForShow(  )
	return self:getRedDotCount()
end

return RandomBuyMgr