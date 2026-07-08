------------------------------------------ StoreBuyTicket Start --------------------------------------------
local superClass = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
local StoreBuyTicket = class("StoreBuyTicket", superClass)
StoreBuyTicket.__index = StoreBuyTicket
function StoreBuyTicket:create(params,tbl,needConfirm)
    local ret = StoreBuyTicket.new()
    ret.changeTitle = self.changeTitle
    ret.onEnter = self.onEnter
    ret.onExit = self.onExit
    ret.onUseClick = self.onUseClick
    ret.onTouchEnded = self.onTouchEnded
	ret.m_storeData = tbl
	ret.m_needConfirm = needConfirm
    Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua_ui"):create(ret, 1)
    if ret:initView(params) == false then
        return nil
    end
    return ret
end

function StoreBuyTicket:changeTitle( num )
	self:refreshCutOff()
	superClass.changeTitle(self,num)
	if self.m_maxNum == 0 then
		self.ui.m_costNum:setString(CC_CMDITOA(self.m_hasNum))
	end
end

function StoreBuyTicket:refreshCutOff(  )
	local t_num = self.m_curNum

	local unit_price = self:getUnitPrice(t_num)
	local oriPrice = self:getOriginPrice()

	local isCutOff = unit_price < oriPrice
	self.ui.node_originCost:setVisible(isCutOff)
	self.m_singlePoint = unit_price
	if isCutOff then
		self.ui.m_origonCostNum:setString(CC_CMDITOA(self.m_curNum * oriPrice))
	end

	local py = isCutOff and 9 or 0
	self.ui.m_costNum:setPositionY(py)
end

function StoreBuyTicket:getOriginPrice(  )
	local oriPrice = self.m_originPrice
	if not oriPrice then
		oriPrice = self:getUnitPrice(1)
		self.m_originPrice = oriPrice
	end
	return oriPrice
end

function StoreBuyTicket:getUnitPrice( choseNum )
	local unit_arr = self.m_unitArr
	if not unit_arr then
		unit_arr = {}
		for i,v in ipairs(self.m_storeData.goodsArray) do
			local p_arr = string.splitNSep(v.numPrice,"|;")
			for _,v1 in ipairs(p_arr) do
				local s1 = string.split(v1[1],"-")
				local t = {}
				table.insert(t,tonumber(s1[1]))
				table.insert(t,tonumber(s1[2] or "-1"))

				table.insert(t,tonumber(v1[2]))
				table.insert(unit_arr,t)
			end
		end
		self.m_unitArr = unit_arr
	end

	local info = table.find(unit_arr,function ( cur )
		return choseNum >= cur[1] and (cur[2] == -1 or choseNum <= cur[2])
	end)

	return info and info[3] or (unit_arr and unit_arr[#unit_arr] and unit_arr[#unit_arr][3])
end

function StoreBuyTicket:onEnter()
	superClass.onEnter(self)
end

function StoreBuyTicket:onExit()
	superClass.onExit(self)
end

function StoreBuyTicket:onUseClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.m_needConfirm and self.m_curNum > 1 then
		local name = getLang(CCCommonUtilsForLua:getPropById(self.m_itemId, "name")).."x"..tostring(self.m_curNum)
		text = getLang("104954", name)
		local function fun(  )
			self:sureBuy()
		end
		YesNoDialog:call("show", text, cc.CallFunc:create(fun))
	else
		self:sureBuy()
	end
end

function StoreBuyTicket:sureBuy()
	self.m_buyFlag = true
	local ShopMallController = require("game.shop.ShopMallController")
	ShopMallController.buyShopItem({retGetShopItemInfo=function (  )
		self:showBuyAni()
		self.m_editBox:unregisterScriptEditBoxHandler()
		self = tolua.cast(self, "PopupBaseView")
	    self:call("closeSelf")
		ShopMallController.getAfterBuyTicketEvent():emit()
    	end,m_mallId=ShopMallController.getTicketMallId()},self.m_id,self.m_curNum)
end

function StoreBuyTicket:showBuyAni()
	if self.m_needConfirm then
		local info = ToolController:call("getToolInfoByIdForLua", atoi(self.m_itemId))
		if info then
			local showTip = info:call("getName")
			showTip = showTip .. " x " .. (self.m_curNum or 0)
			CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId)), "", _lang_1("104918", showTip))
		end
	end
end

function StoreBuyTicket:onTouchEnded(x, y)
	if touchInside(self.ui.m_touchNode, x, y) == false and not self.m_buyFlag then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		self.m_editBox:unregisterScriptEditBoxHandler()
		self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")		
	end
end

return StoreBuyTicket