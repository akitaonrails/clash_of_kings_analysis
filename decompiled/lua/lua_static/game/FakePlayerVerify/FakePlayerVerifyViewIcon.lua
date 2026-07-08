-- @Author:fenghaibin 
-- @Date: 2022-02-18
-- @Description: 玩家验证 入口
local FakePlayerVerifyViewIcon = class("FakePlayerVerifyViewIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function FakePlayerVerifyViewIcon.create(nodeSize, contentSize)
	local view = FakePlayerVerifyViewIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end
end

function FakePlayerVerifyViewIcon:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.FakePlayerVerify.FakePlayerVerifyMgr").getInstance()
    end
    return self.m_mgrIns
end

function FakePlayerVerifyViewIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setVisible(false)
    self:refreshUI(nodeSize)
	return true
end

function FakePlayerVerifyViewIcon:refreshUI(nodeSize)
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

    self.t_name = cc.LabelTTF:create('Verify', "Helvetica", 16)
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

function FakePlayerVerifyViewIcon:refreshIcon(nodeSize)
    nodeSize = nodeSize or cc.size(100, 100)

    local imgPath = 'GiantDragon_enterIcon.png'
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

function FakePlayerVerifyViewIcon:onEnter( )
end

function FakePlayerVerifyViewIcon:onExit( )
end

function FakePlayerVerifyViewIcon:touchEvent()
    self:getMgrIns():showView()
end

--切换场景
function FakePlayerVerifyViewIcon:onSceneChanged(sceneId)
	self:checkVisible()
end

function FakePlayerVerifyViewIcon:checkVisible(  )
	local open = self:getMgrIns():isCanShowEnterIcon()
	self:setVisible(open)
end

return FakePlayerVerifyViewIcon
