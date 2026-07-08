--新手引导变强功能 入口
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local GuideGrowIcon = class('GuideGrowIcon', superClass)
local GuideGrowCtl = require("game.GuideGrow.GuideGrowCtl").getInstance()
local CombatPowerVerificationMgrIns = CombatPowerVerificationMgr.getInstance()

function GuideGrowIcon.create( iconSize, contentSize )
	local node = GuideGrowIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function GuideGrowIcon:initView( iconSize, contentSize )
	
    self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "GuideGrow_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	CCCommonUtilsForLua:setSpriteMaxSize(bgSpr, iconSize.width, true)
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "GuideGrowIcon.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)	
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)

	local nameStr = getLang("52381226")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)

    return true
end

function GuideGrowIcon:touchEvent( ... )
	
	--点击
	local rednum = 0
	local mainConfig = GuideGrowCtl:getGuideGrowMainConfig()
	for _, v in pairs(mainConfig) do
		local red = GuideGrowCtl:getMainRed(v.include)
		rednum = rednum + red
	end

	if rednum <= 0 then 
		CCCommonUtilsForLua:call("flyHint", "", "",  getLang("52386422")) --52386422=暂未开启
	elseif CombatPowerVerificationMgrIns:getQuery():checkOpen() then
		CombatPowerVerificationMgrIns:showView()
	else
		local view = Drequire('game.GuideGrow.GuideGrowMainView'):create()
		PopupViewController:addPopupView(view)
	end
end

function GuideGrowIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD or sceneId == SCENE_ID_NIGHTCITY then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function GuideGrowIcon:getGuideNodeByKey(key)
    if key == "LUA_btn_GuideGrowIcon"  then
        return self
    end
end


return GuideGrowIcon