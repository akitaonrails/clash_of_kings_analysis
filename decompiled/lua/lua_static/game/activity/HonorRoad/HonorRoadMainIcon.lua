----荣耀之路入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local HonorRoadMainIcon = class("HonorRoadMainIcon",superClass)
local HonorRoadController = require("game.activity.HonorRoad.HonorRoadController"):getInstance()
function HonorRoadMainIcon.create(iconSize, contentSize)
    local view = HonorRoadMainIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function HonorRoadMainIcon:initView(iconSize, contentSize)
	self.m_iconSize = CCSize(80,80)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end

function HonorRoadMainIcon:refreshUI()
	
    CCLoadSprite:call("loadDynamicResourceByName", "RunningRing_face")
	local icon = getSafeSprite("honor_road_icon.png", "ativity_icon_beiyong.png")
	
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    self:addChild(icon)

	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	local timeBg = getSafeSprite("technology_11.png")
    timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 1))
	timeBg:setScaleX(0.8)
	timeBg:setScaleY(1)
    self:addChild(timeBg)
	
    local nameStr = getLang("571019")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    self:setVisible(true)
end
function HonorRoadMainIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function HonorRoadMainIcon:touchEvent()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	LogController:sendBiEvent("UserBehavior", {type = "HONOR_WAY", btn = "entry"})
	HonorRoadController:showPopView()
end

function HonorRoadMainIcon:refreshRed(data)
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
	-- 更新任务状态
	if data and data:objectForKey("state") then
        local _taskId = data:valueForKey("taskId"):getCString()
        local _state = data:valueForKey("state"):intValue()
        Dprint("hxqq HonorRoadMainLayer:updateTapTip", _taskId, _state)
        HonorRoadController:setTaskState(_taskId, _state)      
    end
	local redNum = HonorRoadController:getTipsCount()
	local isShow = redNum > 0 and true or false
    self.redSpr:setVisible(isShow)
end

function HonorRoadMainIcon:updateRedDot(dict)
	local data = dictToLuaTable(dict)
	if data.finishTaskNum then
		self.redSpr:setVisible(tonumber(data.finishTaskNum)> 0)
	end
end

function HonorRoadMainIcon:onEnter()
	HonorRoadController:reqData()
	--请求数据返回刷新
    registerScriptObserver(self, self.refreshRed, "HonorRoadMainView:update")
	--刷新任务状态
    registerScriptObserver(self, self.refreshRed, "msg.commonTaskView.finish")
	--刷新红点
	registerScriptObserver(self, self.updateRedDot, "HonorRoadMainIconRedDot_refresh")
end
function HonorRoadMainIcon:onExit()
	unregisterScriptObserver(self,"HonorRoadMainView:update")
	unregisterScriptObserver(self,"msg.commonTaskView.finish")
	unregisterScriptObserver(self,"HonorRoadMainIconRedDot_refresh")
end

return HonorRoadMainIcon
