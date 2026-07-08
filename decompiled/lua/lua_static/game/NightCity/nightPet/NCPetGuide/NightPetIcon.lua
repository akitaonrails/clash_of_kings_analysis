--宠物引导领奖icon
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local NightPetIcon = class('NightPetIcon', superClass)

function NightPetIcon.create( iconSize, contentSize )
	local node = NightPetIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function NightPetIcon:initView( iconSize, contentSize )
	iconSize = cc.size(100, 100)
	self.m_iconSize = iconSize
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	

	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	CCLoadSprite:call("loadDynamicResourceByName", "NightPetExt_face")
    local imgPath = "NCPetRewardIcon.png"
	local sf = CCLoadSprite:call("getSF",imgPath)
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
        self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, iconSize.width, true)
		self.iconSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
		self:addChild(self.iconSpr)
	end

	return true
end

function NightPetIcon:touchEvent( ... )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	--点击
	local view = Drequire('game.NightCity.nightPet.NCPetGuide.NightPetIconView'):create()
	PopupViewController:addPopupView(view)
end


function NightPetIcon:getGuideNodeByKey(key)
    if key == "LUA_btn_NightPetIcon"  then
        return self
    end
end

return NightPetIcon