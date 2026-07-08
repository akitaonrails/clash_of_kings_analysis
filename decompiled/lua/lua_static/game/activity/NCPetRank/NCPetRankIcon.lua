-- @Author:fenghaibin 
-- @Date: 2021-09-03
-- @Description: 魔宠排行榜 入口
local NCPetRankIcon = class("NCPetRankIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function NCPetRankIcon.create(nodeSize, contentSize)
	local view = NCPetRankIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end
end

function NCPetRankIcon:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.NCPetRank.NCPetRankMgr").getInstance()
    end
    return self.m_mgrIns
end

function NCPetRankIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setVisible(false)
    self:refreshUI(nodeSize)
	return true
end

function NCPetRankIcon:refreshUI(nodeSize)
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

    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    local imgPath = 'icon_ncpet_rank.png'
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

    self.t_name = cc.LabelTTF:create(getLang("52237380"), "Helvetica", 16)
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

	self:checkVisible()
end

function NCPetRankIcon:onEnter( )
    self:updateTimer()
    if self:getMgrIns():isCanOpenView() then
        self:getMgrIns():reqData()
    end
end

function NCPetRankIcon:onExit( )
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function NCPetRankIcon:touchEvent()
    self:getMgrIns():showView()
end

function NCPetRankIcon:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end

    local endTime = self:getMgrIns():getActivityEndAt()
    -- local endTime = getTimeStamp() + 120
    self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
                self:checkVisible()
            end
            self.t_name:setString('')
        else
            local rankEnd,rankLastTime = self:getMgrIns():checkRankEndTime()
            if rankEnd then
                self.t_name:setString(getLang('52237517'))
            else
                local strShow = table.concat({format_time(rankLastTime)})
                self.t_name:setString(strShow)
            end
        end
    end)
end

function NCPetRankIcon:onSceneChanged(sceneId)
	--切换场景
	self:checkVisible()
end

function NCPetRankIcon:checkVisible(  )
	local open = self:getMgrIns():isCanOpenView()
	self:setVisible(open)
end

return NCPetRankIcon
