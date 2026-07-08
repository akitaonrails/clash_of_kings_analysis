-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 入口
local GiantDragonIcon = class("GiantDragonIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function GiantDragonIcon.create(nodeSize, contentSize)
	local view = GiantDragonIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end
end

function GiantDragonIcon:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setVisible(false)
    self:refreshUI(nodeSize)
    self:getMgrIns():reqData()
	return true
end

function GiantDragonIcon:refreshUI(nodeSize)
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
		bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5))
    end
    CCLoadSprite:call("loadDynamicResourceByName", "GiantDragon_face")
    self:refreshIcon(nodeSize)

    self.t_name = cc.LabelTTF:create(getLang("52246971"), "Helvetica", 16)
    self.t_name:setPosition(ccp(nodeSize.width * 0.5, -3))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)

    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(nodeSize.width * 0.5, nodeSize.height * 0.5)) 
			self:addChild(particle)
		end
	end
end

function GiantDragonIcon:refreshIcon(nodeSize)
    nodeSize = nodeSize or cc.size(100, 100)

    local imgPath = self:getMgrIns():checkHightLetter() and "GiantDragon_LetterIconH.png" or "GiantDragon_LetterIconL.png"
    if self:getMgrIns():checkHadAcceptTask() then
        imgPath = 'GiantDragon_enterIcon.png'
    end
    if self.iconSpr then
        local picFrame = utils.getSafeSpriteFrame( imgPath, "ativity_icon_beiyong.png" )
        if picFrame then
            self.iconSpr:setSpriteFrame(picFrame)
        end
    else
        local sf = CCLoadSprite:call("getSF",imgPath)
        if sf == nil then
            CCLoadSprite:call("doResourceByCommonIndex", 506, true)
            self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
        else
            self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
        end	
        if self.iconSpr then
            CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, nodeSize.width, true)
            self.iconSpr:setPosition(cc.p(nodeSize.width * 0.5, nodeSize.height * 0.5))
            self:addChild(self.iconSpr)
        end
    end
    self:checkVisible()
end

function GiantDragonIcon:onEnter( )
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshIcon,self)
    self:updateTimer()
end

function GiantDragonIcon:onExit( )
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshIcon,self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function GiantDragonIcon:touchEvent()
    LogController:sendBiEvent("GiantDragonAct_ClickEnvelope", {type = 2})
    self:getMgrIns():showView()
end

function GiantDragonIcon:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    local endTime = self:getMgrIns():getActivityEndAt()
    self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
                self:checkVisible()
            end
            self.t_name:setString(getLang('52246971'))
        end
    end)
end

--切换场景
function GiantDragonIcon:onSceneChanged(sceneId)
	self:checkVisible()
end

function GiantDragonIcon:checkVisible(  )
	local open = self:getMgrIns():isCanOpenView()
	self:setVisible(open)
end

return GiantDragonIcon
