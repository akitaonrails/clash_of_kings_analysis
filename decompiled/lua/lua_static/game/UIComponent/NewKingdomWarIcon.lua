--[[ 
	王战Icon整理，感觉不会在开启了。
 ]]
local NewKingdomWarIcon = class("NewKingdomWarIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
function NewKingdomWarIcon.create(iconSize, contentSize)
	local view = NewKingdomWarIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function NewKingdomWarIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	local midPos = ccp(iconSize.width * 0.5, iconSize.height * 0.5)
	self:setPosition(contentSize.width * 0.5, contentSize.height - midPos.y - 10)
	self.m_newKingdomWarBg2 = CCLoadSprite:call("createScale9Sprite", "new_iconBg.png")
	self.m_newKingdomWarBg2:setPosition(midPos)
	local path = "World/World_2.plist"
	CCLoadSprite:call("doLoadResource", path, 0)

	local serverType = PlayerInfoController:getServerType()
	local resDown = DynamicResourceController2:call("checkDynamicResource", "crossThrone_face")
	local ctManager = require("game.crossThrone.CrossThroneManager")
	local icon = "icon_216000.png"
	if (serverType == ServerType.SERVER_DESPOT and resDown) then
		icon = ctManager:getThroneTypePic(DESPOT_BATTLE)
		CCLoadSprite:call("loadDynamicResourceByName", "crossThrone_face")
	elseif (serverType == ServerType.SERVER_EMPIRE and resDown) then
		icon = ctManager:getThroneTypePic(EMPIRE_BATTLE)
		CCLoadSprite:call("loadDynamicResourceByName", "crossThrone_face")
	else 
		icon = "icon_216000.png"
	end
	self.m_newKingdomWarBg = CCLoadSprite:createSprite(icon)
	self:addChild(self.m_newKingdomWarBg2)
	self.m_newKingdomWarBg2:setScale(0.7)
	self.m_newKingdomWarBg:setPosition(midPos)
	self:addChild(self.m_newKingdomWarBg)
	self.m_newKingdomWarBg:setScale(0.7)

	self.m_scendId = SceneController:call("getCurrentSceneId")
	self:updateUI()
	return true
end

function NewKingdomWarIcon:onEnter()
	local function callBack()
		self:updateUI()
	end
	-- 5分钟检测1次即可。
	DataController.TimeEventController:addTimeListener({
		key = "checkNewKingdomWarState",
		offTime = 300,
		_callBack = callBack,
		beRepeat = 1,
	})
end

function NewKingdomWarIcon:onExit()
	DataController.TimeEventController:removeTimeListener("checkNewKingdomWarState")
end

function NewKingdomWarIcon:touchEvent()
    local serverType = PlayerInfoController:getServerType()
	if serverType == ServerType.SERVER_DESPOT or serverType == ServerType.SERVER_EMPIRE then
		local view = Drequire("game.crossThrone.v2.CrossThroneRankView").new()
    	PopupViewController:addPopupView(view)
	else
		if CCCommonUtilsForLua:isFunOpenByKey("new_wonder_v2") then 
			local view = Drequire("game.NewKingdomWar.NewKingdomWarView_v2").create()
			PopupViewController:addPopupInView(view)
		else
			local view = Drequire("game.NewKingdomWar.NewKingdomWarView").create()
			PopupViewController:addPopupInView(view)
		end
	end
end

function NewKingdomWarIcon:onSceneChanged(sceneId)
	self.m_scendId = sceneId
	self:updateUI()
end

-- 因为初始创建Icon逻辑已经判断开关和服务器类型，所以此处抛弃了开关之类的判断
function NewKingdomWarIcon:updateUI()
	self:setVisible(false)
	if self.m_scendId ~= SCENE_ID_WORLD then
		return
	end

	local serverType = PlayerInfoController:getServerType()
	if serverType == ServerType.SERVER_DESPOT or serverType == ServerType.SERVER_EMPIRE then
		self:setVisible(true)
	else
		local state = WorldController:call("getInstance"):call("getKingActivityStateByType", 0)
		if state == 3 then
			self:setVisible(true)
		end
	end
end

return NewKingdomWarIcon
