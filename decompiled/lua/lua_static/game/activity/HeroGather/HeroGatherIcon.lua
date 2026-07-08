local HeroGatherIcon = class("HeroGatherIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function HeroGatherIcon.create(nodeSize, contentSize)
	local view = HeroGatherIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end
end

function HeroGatherIcon:initView(nodeSize, contentSize)
	nodeSize = nodeSize or cc.size(100, 100)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(nodeSize)
    -- bg
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
	if bg then 
		self:addChild(bg)
		bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5-15))
    end

    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/HeroGather_face.plist')
    local imgPath = 'icon_HeroGather.png'
	local sf = CCLoadSprite:call("getSF",imgPath)
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
        self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, nodeSize.width, true)
		self.iconSpr:setPosition(cc.p(nodeSize.width * 0.5, nodeSize.height * 0.5-15))
		self.iconSpr:setScale(0.9)
		self:addChild(self.iconSpr)
	end
	self.ctrl =require("game.activity.HeroGather.HeroGatherController").getInstance()
	self.ctrl:reqData()
	self:setVisible(false)
	self.t_name = cc.LabelTTF:create(getLang("683861"), "Helvetica", 16)
	self.t_name:setPosition(ccp(nodeSize.width * 0.5, -10))
    self.t_name:setAnchorPoint(ccp(0.5, 0))
	self:addChild(self.t_name, 2)
    --utils.attachBgToLabel(self.t_name)
	self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, -3)
    self:addChild(self.m_labelBg)

	self.particle =cc.Node:create()
	self:addChild(self.particle)

	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(50, 20)) 
			self.particle:addChild(particle)
		end
	end
	self.particle:setVisible(false)



	return true
end

function HeroGatherIcon:onEnter()
	registerScriptObserver(self,self.refreshUI,"HeroGather_refreshUI")
end

function HeroGatherIcon:onExit()
	unregisterScriptObserver(self,"HeroGather_refreshUI")
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

function HeroGatherIcon:refreshUI(nodeSize)

	if self.ctrl.m_time then
		if not self.v_scheduleId and self.ctrl.m_time > getTimeStamp() then
			self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
			self:updateStamp( )
		end

		local _stamp = getTimeStamp()
    	local _time =  self.ctrl.m_time - _stamp
		if _time<=0 then
			self.particle:setVisible(true)
		end
	end
	self:checkVisible()
end

-- 更新剩余时间
function HeroGatherIcon:updateStamp()
	local _stamp = getTimeStamp()
    local _time =  self.ctrl.m_time - _stamp
    if _time >= 0 then
        self.t_name:setString(format_time(_time))
    else
		self.t_name:setString(getLang("683861"))
		self.particle:setVisible(true)
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_scheduleId = nil
        end
    end
end


function HeroGatherIcon:touchEvent()
	self.ctrl:showView()
end

function HeroGatherIcon:onSceneChanged(sceneId)
	--切换场景
	local open = self.ctrl:isCanOpenView()
	self:setVisible(open)
end


function HeroGatherIcon:checkVisible()
	local open =self.ctrl:isCanOpenView()
	self:setVisible(open)
end


return HeroGatherIcon