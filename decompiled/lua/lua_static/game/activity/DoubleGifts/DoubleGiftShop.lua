-- @Author: tangwen
-- @Date:   2019-06-06 16:52:56
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-19 18:03:38

local DoubleGiftShop = class("DoubleGiftShop", PopupBaseView)

function DoubleGiftShop:ctor()
end
   

function DoubleGiftShop:create(data,initIdx)
    local view = DoubleGiftShop.new()
    Drequire("game.activity.DoubleGifts.DoubleGiftShop_ui"):create(view, 0)
    if view:initView(data,initIdx) then return view end
end

function DoubleGiftShop:onEnter()

end

function DoubleGiftShop:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DoubleGiftShop:onExit()

end

function DoubleGiftShop:onCleanup()
	DataController.DoubleGiftMgrInst:getInfoEvent():remove(self.onInfoResp,self)
end

function DoubleGiftShop:attachSelfOnData( data )
	local r = {}
	for i,v in ipairs(data) do
		local tv = clone(v)
		tv.parentIns = self
		table.insert(r,tv)
	end
	return r
end

function DoubleGiftShop:initView(data,initIdx)
	data = self:attachSelfOnData(data)
	self.m_data = data

	require("Editor.CustomUtility"):DoRes(513, true)
	self.ui.m_titleLabel:setString(getLang("9461105"))
	self.m_tipTxt = utils.getExtendClass("adaptLabelTTF").create(getLang("9461107"),
		cc.size(525,126),{cc.c3b(198,117,68),20})
	local tt = self.ui.m_tipsLabel
	local tx,ty = tt:getPosition()
	local pa = tt:getParent()
	pa:addChild(self.m_tipTxt)
	self.m_tipTxt:setPosition(cc.p(tx,ty))


	-- self:setTipStr(getLang("9461107") .. getLang("9461107"))
	self:offset_y(80)

	self.ui:setTableViewDataSource("m_contentTable", data)
	self:registerTouchFuncs()
	DataController.DoubleGiftMgrInst:getInfoEvent():add(self.onInfoResp,self)
	self:highLight(initIdx or 1)
    return true
end

function DoubleGiftShop:onInfoResp( res )
	local shop_libao = DataController.DoubleGiftMgrInst:getSpecificLibao()
	if not table.isNilOrEmpty(shop_libao) then
		shop_libao = self:attachSelfOnData(shop_libao)
		self.m_data = shop_libao
		self.ui:setTableViewDataSource("m_contentTable", shop_libao)
	end
end

function DoubleGiftShop:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function DoubleGiftShop:onTouchMoved(x, y)

end

function DoubleGiftShop:onTouchEnded( x,y )
	if x < 1 and y < 1 then
		return
	end
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function DoubleGiftShop:onInfoClick(pSender, event)
	self:closeSelf()
	DataController.DoubleGiftMgrInst:showIntroduce(true)
end

function DoubleGiftShop:offset_y( dy )
	if dy == 0 then
		return
	end
	local t_arr = {
		self.ui.m_bg,
		self.ui.m_pScale9Sprite7,
	}

	for _,v in ipairs(t_arr) do
		v:setContentSize(cc.size(v:getContentSize().width,v:getContentSize().height + dy))
	end

	local ts = self.ui.m_tipsLabel:getDimensions()
	self.ui.m_tipsLabel:setDimensions(ts.width,ts.height + dy)

	local hua_arr = {
		self.ui.m_hua1,
		self.ui.m_hua2,
	}
	for _,v in ipairs(hua_arr) do
		v:setPositionY(v:getPositionY() - dy)
	end
end

function DoubleGiftShop:highLight( idx )
	for i,v in ipairs(self.m_data) do
		local cell = self.ui.m_contentTable:cellAtIndex(i - 1)
		if cell and tolua.cast(cell,"cc.Node") then
			cell:setHighLight(i == idx)
		end
	end
end

return DoubleGiftShop