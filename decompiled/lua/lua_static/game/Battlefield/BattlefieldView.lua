--[[
	战场入口界面
	2018.6.27	Awen
]]

local BattlefieldlView = class("BattlefieldlView", function()
    return PopupBaseView:create()
end)
BattlefieldlView.__index = BattlefieldlView

------------------------------------------ BattlefieldlView：主界面 Start --------------------------------------------
function BattlefieldlView.create(type)
	local view = BattlefieldlView.new()
	Drequire("game.Battlefield.BattlefieldView_ui"):create(view, 5)

	if view:initView(type) == false then
		return nil
	end
  	return view
end

function BattlefieldlView:initView(type)
	Dprint("BattlefieldlView:initView",type)
	if not type then
		type = Battlefield.Ancestral
	end

	self.v_trialOn = CCCommonUtilsForLua:isFunOpenByKey("war_trial_on") and (not CCCommonUtilsForLua:isFunOpenByKey("war_trial_close_for_deploy"))
	self.v_duelOn = CCCommonUtilsForLua:isFunOpenByKey("war_duel_on")
	Dprint("BattlefieldlView:initView",type, tostring(self.v_trialOn), tostring(self.v_duelOn))
	if (type==Battlefield.Ancestral and not self.v_trialOn) or (type==Battlefield.Civilization and not self.v_duelOn) then
		LuaController:flyHint("", "", getLang("E100331"))	--E100331=此战场尚未开启，敬请期待
		return false
	end
	if type == Battlefield.Ancestral then
		local v_mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
		Dprint("BattlefieldlView:initView ",v_mainCityLv,BattlefieldController.getInstance().v_ancestralLimitCityLv)
		if v_mainCityLv < BattlefieldController.getInstance().v_ancestralLimitCityLv then
			LuaController:flyHint("", "", getLang("E100333"))	--E100333=您的城堡等级不足，不能进入战场
			return false
		end
	end

	local _touchLayer = cc.Layer:create()
	self:addChild(_touchLayer,-1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	_touchLayer:registerScriptTouchHandler(touchHandle)
	_touchLayer:setTouchEnabled(true)
	_touchLayer:setSwallowsTouches(true)

	CCLoadSprite:call('loadDynamicResourceByName', 'Battlefield_face')

	self.ui.m_labelTitle:setString(getLang("140318"))	--140318=传送门
	self.ui.m_labelTab1:setString(getLang("3200000"))	--3200000=先祖战场
	self.ui.m_labelTab2:setString(getLang("3200001"))	--3200001=文明争霸	
	self.ui.m_lockSprite1:setVisible(not self.v_trialOn)
	self.ui.m_lockSprite2:setVisible(not self.v_duelOn)
	fitMarqueeStyle(self.ui.m_labelTab1)
	fitMarqueeStyle(self.ui.m_labelTab2)
	if self.v_trialOn then
		self.ui.m_labelTab1:setContentSize(self.ui.m_tagButton1:getContentSize())
	end
	if self.v_duelOn then
		self.ui.m_labelTab2:setContentSize(self.ui.m_tagButton2:getContentSize())
	end

	self.v_scrollView = cc.ScrollView:create()
    self.v_scrollView:setViewSize(self.ui.m_listNode:getContentSize())
    self.v_scrollView:setPosition(CCPoint(0,0))
    self.v_scrollView:setScale(1.0)
    self.v_scrollView:ignoreAnchorPointForPosition(true)
    self.v_scrollView:setDirection(1)
    self.v_scrollView:setClippingToBounds(true)
    self.v_scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(self.v_scrollView)

	self:refresh(type)
	return true
end

function BattlefieldlView:refresh( tabIndex )
	Dprint('BattlefieldlView:refresh',self.v_tabIndex,tabIndex)
	if self.v_tabIndex==tabIndex then
		return
	end

	self.v_tabIndex = tabIndex
	self.v_scrollView:getContainer():removeAllChildren()
	local _view = nil
	if self.v_tabIndex==Battlefield.Ancestral then
		self.ui.m_tagButton1:setEnabled(false)
		self.ui.m_tagButton2:setEnabled(true)
		
		_view = Drequire('game.Battlefield.AncestralTrialView'):create()

	elseif self.v_tabIndex==Battlefield.Civilization then
		self.ui.m_tagButton1:setEnabled(true)
		self.ui.m_tagButton2:setEnabled(false)

		if CCCommonUtilsForLua:isFunOpenByKey("war_trial_test") then
			_view = Drequire('game.Battlefield.AncestralTestView').new()
		end
	end

	if _view then
		_view:setPosition(cc.p(0, 0))
		local _viewSize = self.ui.m_listNode:getContentSize()
		local _height = _view.ui.m_root:getContentSize().height
		self.v_scrollView:addChild(_view)
	    self.v_scrollView:setContentSize(cc.size(_viewSize.width, _height))
	    self.v_scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
	end
end

-- 点击先祖战场
function BattlefieldlView:onTagButton1Click(  )
	if self.v_trialOn then
		self:refresh(Battlefield.Ancestral)
	end
end

-- 点击文明争霸
function BattlefieldlView:onTagButton2Click(  )
	if self.v_duelOn then
		self:refresh(Battlefield.Civilization)
	end
end

-- 关闭获取信息的计时器
function BattlefieldlView:closeGetInfo(  )
	Dprint("BattlefieldlView:closeGetInfo")
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

function BattlefieldlView:onEnter()
	Dprint('BattlefieldlView:onEnter')
	self:call("setModelLayerPosition", cc.p(0,0))
	registerScriptObserver(self, self.closeGetInfo, 'BattlefieldlView:closeGetInfo')

	BattlefieldController.getInstance():reqInfo()
	self.v_getCount = 0
	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) 
		if self.v_getCount < 5 then
			BattlefieldController.getInstance():reqInfo()
			self.v_getCount = self.v_getCount + 1
		else
			self:closeGetInfo()
		end
	end, 1, false)

	local _utils = cc.FileUtils:getInstance()
	local _dpath = _utils:getWritablePath() .. "dresource/"
	local _json = _dpath .. "BattlefieldAnim/open_door.json"
	local _atlas = _dpath .. "sk_BattlefieldOpenDoor_face.atlas"
	if _utils:isFileExist(_json) and _utils:isFileExist(_atlas) then
		local _spineAnim = IFSkeletonAnimation:call("create", _json, _atlas)
		if _spineAnim then
			self.ui.m_nodeContent:setVisible(false)
			self.ui.m_nodeSpine:addChild(_spineAnim)

			local _winSize = cc.Director:getInstance():getIFWinSize()
			local _scale = 1
			local _rate = 1
			-- 适配pad
			if CCCommonUtilsForLua:isIosAndroidPad() then
				_rate = 2.4
			end
			-- 155：脚底到spine底部的高度
			-- 1130：脚底到顶部的有效高度
			local _realHeight = 1130 * _rate
			if _winSize.height > _realHeight then
				_scale = _winSize.height / _realHeight
			end
			_spineAnim:setScale(_scale)
			_spineAnim:setPositionY(-155 * _scale)

			_spineAnim:setAnimation(0, "animation", false)
			_spineAnim:setToSetupPose()
			_spineAnim:setContentSize(cc.size(9999, 9999))

			local function CallBack(event)
				local _fade = cc.FadeOut:create(0.1)
				local _remove = cc.RemoveSelf:create()
				_spineAnim:runAction(cc.Sequence:create(_fade, _remove))

				local _scaleInit = cc.ScaleTo:create(0, 0.8)
				local _delay = cc.DelayTime:create(0.1)
				local _show = cc.Show:create()
				local _scaleTo = cc.ScaleTo:create(0.2, 1)
				local _seq = cc.Sequence:create(_scaleInit, _delay, _show, _scaleTo)
				self.ui.m_nodeContent:runAction(_seq)
			end
			_spineAnim:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
		end
	end
end

function BattlefieldlView:onExit(  )
	Dprint('BattlefieldlView:onExit')
	unregisterScriptObserver(self, 'BattlefieldlView:closeGetInfo')
	self:closeGetInfo()
end

-- 点击返回
function BattlefieldlView:onClickBtnBack()
	PopupViewController:call("goBackPopupView")
end

function BattlefieldlView:onTouchBegan(x, y)
    return true
end

function BattlefieldlView:onTouchMoved(x, y)

end

function BattlefieldlView:onTouchEnded(x, y)
end

return BattlefieldlView
