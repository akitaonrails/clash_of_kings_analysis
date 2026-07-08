-- @Author: tangwen
-- @Date:   2019-07-04 16:09:00
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-19 11:25:53
local DoubleGiftMgr = class("DoubleGiftMgr")

local _instance = nil
function DoubleGiftMgr.getInstance()
    if _instance == nil then
        _instance = DoubleGiftMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function DoubleGiftMgr:ctor()
	self.m_actId = "57415"
	self.m_infoEvent = utils.getEventClass():new()
end

function DoubleGiftMgr:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("double_gift")
    return self.m_openFlag
end

function DoubleGiftMgr:purge()
	self.m_activityPage = nil
	self.m_hadLoadedRes = nil
	self.m_openFlag = nil
	-- if self.m_hadReg then
	-- 	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	-- end
 --    _instance = nil
end

function DoubleGiftMgr:getInfoEvent(  )
	return self.m_infoEvent
end

--[[
	req & resp
]]

local GetInfoCmd = class("GetInfoCmd", LuaCommandBase)
function GetInfoCmd.create()
    local ret = GetInfoCmd.new()
    ret:initWithName("doublegift.data")
    -- ret._callBack = callBack
    -- ret:putParam("level", CCInteger:create(level))
    return ret
end

function GetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    DoubleGiftMgr.getInstance().m_data = tbl
    DoubleGiftMgr.getInstance().m_infoEvent:emit(tbl)
    DoubleGiftMgr.getInstance():postRedCount()

    -- if self._callBack then
    --     self._callBack(tbl)
    -- end

    return true
end

--[[
]]

function DoubleGiftMgr:requestInfo(  )
	GetInfoCmd.create():send()
end

function DoubleGiftMgr:tempEntry(  )
	-- self:requestInfo()
	self:showView()
end

function DoubleGiftMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
		view = Drequire("game.activity.DoubleGifts.DoubleGiftsView"):create()
    	PopupViewController:addPopupInView(view)
	end
	return view
end

function DoubleGiftMgr:makeResReadyById( id )
	if string.isNilOrEmpty(id) or not self:isOpen() or self.m_hadLoadedRes then
		return
	end
	local res = self.m_activityPage
	if not res then
		res = CCCommonUtilsForLua:getGroupByKey("activity_page")
		self.m_activityPage = res
	end
	local pageInfo = res[id]
	if not pageInfo then
		return
	end

	local actId = pageInfo.call_activity
	if not string.isNilOrEmpty(actId) and actId == self.m_actId then
		self.m_hadLoadedRes = true
		CCLoadSprite:call("loadDynamicResourceByName", "DoubleGifts_face")
		return true
	end
end

function DoubleGiftMgr:getMaxBuyTime(  )
	local db = self.m_data and self.m_data.doubleGifts
	return db and db[#db] and db[#db].maxProcess or '5'
end

function DoubleGiftMgr:showShopView( initIdx )
	local shop_libao = self:getSpecificLibao()
	if not table.isNilOrEmpty(shop_libao) then
		local view = nil
		if self:isOpen() then
			view = Drequire("game.activity.DoubleGifts.DoubleGiftShop"):create(shop_libao,initIdx)
	    	PopupViewController:addPopupView(view)
		end
		return view
	end
end

--[[
	获取属于双享好礼的礼包
]]
function DoubleGiftMgr:getSpecificLibao(  )
	local all_libao = LiBaoController.getInstance():getGoldExchangeList()
	--utils.dump(all_libao[table.keys(all_libao)[1]],"getSpecificLibao,,,,")
	if not table.isNilOrEmpty(all_libao) then
		local speType = self:getSpecificLibaoShowType()
		local res = table.findAll(all_libao,function ( cur )
			return not string.isNilOrEmpty(cur.show_type) and cur.show_type == speType and
			(self.m_data and self.m_data.doubleGifts and table.find(self.m_data.doubleGifts,function ( cur2 )
				return cur2.productId == cur.product_id
			end))
		end)
		--utils.dump(res,"all getSpecificLibao,,,")

		table.sort(res,function ( f,s )
	        return tonumber(f.dollar) < tonumber(s.dollar)
	    end)
		
		return res
	end
	return nil
end

function DoubleGiftMgr:getSpecificLibaoShowType(  )
	return "248"
end

function DoubleGiftMgr:getLeftDoubleGiftsCount( proId )
	if self.m_data then
		local doubleGifts = self.m_data.doubleGifts
		local specifyLibao = self:getSpecificLibao()
		if not table.isNilOrEmpty(specifyLibao) then
			local r1 = table.find(specifyLibao,function ( cur )
				return cur.product_id == proId
			end)

			local r2 = table.find(doubleGifts,function ( cur )
				return cur.productId == proId
			end)

			if r1 and r2 then
				return tonumber(r2.maxProcess) - tonumber(r2.process)
			end
		end
	end
	return 1
end

function DoubleGiftMgr:showIntroduce( from_shop )
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = from_shop and getLang("9461108") or getLang("9461189")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function DoubleGiftMgr:getRedDotCount()
    local redpot = 0

    if not self:isOpen() then
       return 0
    end

    if table.isNilOrEmpty(self.m_data) then 
        self:requestInfo()
        return 0 
    end

    for i,v in ipairs(self.m_data.doubleGifts) do
    	local itemId = v.itemId
    	local itemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
    	local num = itemInfo:call("getCNT")

	   	if num > 0 then
	        redpot = redpot + num
	    end
    end

    return redpot
end

function DoubleGiftMgr:postRedCount()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):addDot(self:getActId(),true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):removeDot(self:getActId())
    end
end

function DoubleGiftMgr:getActId()
    return "57415"
end

return DoubleGiftMgr