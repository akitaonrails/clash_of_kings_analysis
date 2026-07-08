--[[ 
	建筑升级结果界面
	2019.3.5	Awen
 ]]
local MainCityUpResultView = class("MainCityUpResultView", function() 
	return PopupBaseView:create() 
end)
MainCityUpResultView.__index = MainCityUpResultView
--------------------------------------------------------------------------
--[[ 
	data{
		para: '',
	}
 ]]
function MainCityUpResultView.create(data)
	local view = MainCityUpResultView.new()
	Drequire("game.buildingUpView.MainCityUpResultView_ui"):create(view, 0)
	view:initView(data)
  	return view
end

function MainCityUpResultView:initView(data)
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

	self.ui.m_nodeRoot:setScale(0.2)
	self.ui.m_icon:setOpacity(0)

	local _labelLv = cc.LabelBMFont:create(FunBuildController:call("getMainCityLv"), "pve_fnt_boss.fnt")
	_labelLv:setScale(1.5)
	self.ui.m_nodeLv:addChild(_labelLv)
	
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	self.ui.m_valueExp:setString(_playerInfo:getProperty("exp"))
	self.ui.m_valuePower:setString(_playerInfo:getProperty("battlePower"))
end

function MainCityUpResultView:onEnter(  )
	registerScriptObserver(self, self.anim, 'MainCityUpResultView:anim')
	
	local _scale = cc.ScaleTo:create(0.3, 1)
	local _ease = cc.EaseSineIn:create(_scale) 
	self.ui.m_nodeRoot:runAction(_ease)

	local _delay = cc.DelayTime:create(0.5)
	local _fade = cc.FadeIn:create(0.3)
	local _seq = cc.Sequence:create(_delay, _fade)
	self.ui.m_icon:runAction(_seq)
end

function MainCityUpResultView:onExit(  )
	unregisterScriptObserver(self, 'MainCityUpResultView:anim')
end

-- 章节任务图标飞到左下角
function MainCityUpResultView:anim(  )
	Dprint("MainCityUpResultView:anim")
	self.ui.m_nodeRoot:setVisible(false)
	local _targetNode = UiCompoentControoller.getGuideNodeByKey("LUA_UI_chapter")
    if _targetNode then
        local _targetPos = cc.p(_targetNode:getPosition())
        CCDirector:sharedDirector():convertToGL(_targetPos)
        local _targetPos2 = _targetNode:getParent():convertToWorldSpace(_targetPos);
        local _targetPos3 = self.ui.m_icon:getParent():convertToNodeSpace(_targetPos2)

        local _dealt = 0.5
        local _move = cc.MoveTo:create(_dealt, _targetPos3)
        local _scale = cc.ScaleTo:create(_dealt, 1)
		local _spawn = cc.Spawn:create(_scale, _move)
		local _delay = cc.DelayTime:create(0)
		local function callback()
			CCSafeNotificationCenter:postNotification("UiCompoentLuaLayer:animChapter")
            PopupViewController:call('removePopupView', self)
        end
        local _callback = cc.CallFunc:create(callback)
		self.ui.m_icon:runAction(cc.Sequence:create(_spawn, _delay, _callback))
	else
		CCSafeNotificationCenter:postNotification("UiCompoentLuaLayer:animChapter")
		PopupViewController:call("removePopupView", self)
	end
end

-- 关闭
function MainCityUpResultView:onClickBtn()
	Dprint("MainCityUpResultView:onClickBtn")
	PopupViewController:call("removePopupView", self)
end

function MainCityUpResultView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function MainCityUpResultView:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
        self:onClickBtn()
	end
end

return MainCityUpResultView