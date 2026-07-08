-------------------------------------------- ConsumeActivityPointCellEx Start --------------------------------------------
local ConsumeActivityPointCellEx = class("ConsumeActivityPointCellEx", function()
    return cc.Layer:create()
end)

function ConsumeActivityPointCellEx:create(idx)
    local ret = ConsumeActivityPointCellEx.new()
    Drequire("game.activity.consumePointEx.ConsumeActivityPointCellEx_ui"):create(ret)
    if ret then 
    	ret:initView()
    end
    return ret
end

function ConsumeActivityPointCellEx:initView()
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
end

function ConsumeActivityPointCellEx:isTouchInsideNode(x, y)
	local touchnode = self.ui.m_touchNode
	local pos = touchnode:convertToNodeSpace(cc.p(x,y))
    local rect = touchnode:getBoundingBox()
    return cc.rectContainsPoint(rect,pos)
end

function ConsumeActivityPointCellEx:onTouchBegan(x, y)
    self.touchMoved = true
    if self.ui.m_touchNode and self:isTouchInsideNode(x,y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        return true
    end
    return false
end

function ConsumeActivityPointCellEx:onTouchMoved(x, y)
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchMoved = true
    end
end

function ConsumeActivityPointCellEx:onTouchEnded(x, y)
    if not self.touchMoved and self.ui.m_touchNode and self:isTouchInsideNode(x,y) then
        CCSafeNotificationCenter:call("postNotification", "ConsumeActivityPointCellEx.reset.point", CCInteger:create(self.myIndex))
    end
end

function ConsumeActivityPointCellEx:addParticle( bAdd )
	self.ui.m_boxParNode:removeAllChildren()
	if not bAdd then 
		return 
	end
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.ui.m_boxParNode:addChild(particle)
	end
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setContentSize(cc.size(1000, 1000))
	particle2:setPositionType(1)
	self.ui.m_boxParNode:addChild(particle2)
	self.ui.m_boxParNode:setScale(0.6)
end

function ConsumeActivityPointCellEx:refreshCell(info , idx)
	self.myIndex = idx
	self.ui.m_curPointLbl:setString(info.rewardMax)
	self.ui.m_progress:setVisible(false)
	self.ui.m_progress:setScaleX(0)
	self.ui.m_curIcon:setVisible(false)
	self:addParticle(false)
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSp, false)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSpBg, false)
	if tonumber(info.costPoint) < tonumber(info.rewardMax) and tonumber(info.costPoint) > tonumber(info.rewardMin) then
		local delta = tonumber(info.costPoint) - tonumber(info.rewardMin)
		local all = tonumber(info.rewardMax) - tonumber(info.rewardMin)
		local scaleX = delta /  all 
		self.ui.m_progress:setScaleX(scaleX)
		self.ui.m_progress:setVisible(true)
		self.ui.m_curIcon:setVisible(true)
		self:addParticle(true)
	elseif tonumber(info.costPoint) >= tonumber(info.rewardMax) then
		self.ui.m_progress:setVisible(true)
		self.ui.m_progress:setScaleX(1)
	else
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSp, true)
    	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rewardSpBg, true)
	end
	if info.isGet then
		self.ui.m_rewardEmptySp:setVisible(true)
		self.ui.m_rewardSp:setVisible(false)
	else
		self.ui.m_rewardEmptySp:setVisible(false)
		self.ui.m_rewardSp:setVisible(true)
	end
end

function ConsumeActivityPointCellEx:onEnter()
end

function ConsumeActivityPointCellEx:onExit()
end

-------------------------------------------- ConsumeActivityPointCellEx End --------------------------------------------

return ConsumeActivityPointCellEx