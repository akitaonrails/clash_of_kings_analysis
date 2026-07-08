--[[
	文明堡垒解锁地块和放置对话框
	2018.11.21	Awen
]]

local CivFortress2UnlockDialog = class("CivFortress2UnlockDialog", function()
    return PopupBaseView:create()
end)
CivFortress2UnlockDialog.__index = CivFortress2UnlockDialog

--[[ 
	type：unlock-解锁地块	place-放置文明堡垒
	id：		地块id			 文明堡垒等级
 ]]
function CivFortress2UnlockDialog.create( type, id )
	local view = CivFortress2UnlockDialog.new()
	Drequire("game.CivFortress2.CivFortress2UnlockDialog_ui"):create(view, 0)

	if view:initView( type, id ) == false then
		return nil
	end
  	return view
end

function CivFortress2UnlockDialog:initView( type, id )
	Dprint("CivFortress2UnlockDialog:initView", type, id)
	self.v_type = type
	self.v_id = id
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
	touchNode:call("setSwallowsTouches" , true)

	local _scrollView = cc.ScrollView:create()
    local _viewSize = self.ui.m_listNode:getContentSize()
    _scrollView:setViewSize(_viewSize)
    _scrollView:setScale(1.0)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setDirection(1)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
	self.ui.m_listNode:addChild(_scrollView)
	
	local _height = 0

	if self.v_type=='unlock' then
		-- 标题
		self.ui.m_labelTitle:setString(getLang('165135'))	--165135=未解锁
		-- 描述
		self.ui.m_labelDes:setString(getLang('102112'))		--102112=领主大人，花费一定资源即可解锁该区域，以便建造更多的建筑！
		-- 按钮
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUnlock, getLang("102113")) --102113=解锁
		
		--
		local _foodNeed = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "position_unlock_2nd", id, "food")) or 0
		local _woodNeed = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "position_unlock_2nd", id, "wood")) or 0
		local _ironNeed = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "position_unlock_2nd", id, "iron")) or 0
		local _stoneNeed = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "position_unlock_2nd", id, "stone")) or 0
		Dprint("CivFortress2UnlockDialog:initView _foodNeed", _foodNeed, _woodNeed, _ironNeed, _stoneNeed)
		
		if _stoneNeed > 0 then
			local _item = Drequire('game.CivFortress2.CivFortress2ResCell'):create({parent=self, itemId=WorldResourceType.Stone, needValue=_stoneNeed})
			_item:setPosition(cc.p(0, _height))
			_height = _height + _item:getContentSize().height
			_scrollView:addChild(_item)
		end
		if _ironNeed > 0 then
			local _item = Drequire('game.CivFortress2.CivFortress2ResCell'):create({parent=self, itemId=WorldResourceType.Iron, needValue=_ironNeed})
			_item:setPosition(cc.p(0, _height))
			_height = _height + _item:getContentSize().height
			_scrollView:addChild(_item)
		end
		if _woodNeed > 0 then
			local _item = Drequire('game.CivFortress2.CivFortress2ResCell'):create({parent=self, itemId=WorldResourceType.Wood, needValue=_woodNeed})
			_item:setPosition(cc.p(0, _height))
			_height = _height + _item:getContentSize().height
			_scrollView:addChild(_item)
		end
		if _foodNeed > 0 then
			local _item = Drequire('game.CivFortress2.CivFortress2ResCell'):create({parent=self, itemId=WorldResourceType.Food, needValue=_foodNeed})
			_item:setPosition(cc.p(0, _height))
			_height = _height + _item:getContentSize().height
			_scrollView:addChild(_item)
		end
		
	elseif self.v_type=='place' then
		-- 标题
		self.ui.m_labelTitle:setString(getLang('310228'))	--310228=放置条件
		-- 描述
		self.ui.m_labelDes:setString(getLang('310229'))		--310229=领主大人，花费以下资源即可在世界地图上放置文明堡垒
		-- 按钮
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUnlock, getLang("111525")) --111525=放置

		local data = CivFortressController:getCivFortressXmlData()[self.v_id]
		if data.wood > 0 then
			local _item = Drequire('game.CivFortress2.CivFortress2ResCell'):create({parent=self, itemId=WorldResourceType.Wood, needValue=data.wood})
			_item:setPosition(cc.p(0, _height))
			_height = _height + _item:getContentSize().height
			_scrollView:addChild(_item)
		end

		if data.iron > 0 then
			local _item = Drequire('game.CivFortress2.CivFortress2ResCell'):create({parent=self, itemId=WorldResourceType.Iron, needValue=data.iron})
			_item:setPosition(cc.p(0, _height))
			_height = _height + _item:getContentSize().height
			_scrollView:addChild(_item)
		end

		if data.integral > 0 then
			local _item = Drequire('game.CivFortress2.CivFortress2ResCell'):create({parent=self, itemId=-1, needValue=data.integral})
			_item:setPosition(cc.p(0, _height))
			_height = _height + _item:getContentSize().height
			_scrollView:addChild(_item)
		end

	end

	_scrollView:setContentSize(cc.size(_viewSize.width, _height))
    _scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
end

-- 点击关闭
function CivFortress2UnlockDialog:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

-- 点击解锁/放置
function CivFortress2UnlockDialog:onClickBtnUnlock(  )
	self:onClickBtnClose()
	if self.v_type=='unlock' then
		FunBuildController:call("startOpenTile", atoi(self.v_id))
	elseif self.v_type=='place' then
		CivFortressController:fireCommonEvent("placeCivFortress")
	end
end

function CivFortress2UnlockDialog:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function CivFortress2UnlockDialog:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
        self:onClickBtnClose()
	end
end

return CivFortress2UnlockDialog    