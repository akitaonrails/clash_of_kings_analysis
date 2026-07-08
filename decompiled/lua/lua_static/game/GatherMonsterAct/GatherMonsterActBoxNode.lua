-- 集结打怪 - 宝箱节点
local GatherMonsterActBoxNode = class("GatherMonsterActBoxNode", function()
    return cc.Node:create()
end)
local GatherMonsterActController = require("game.GatherMonsterAct.GatherMonsterActController").getInstance()

local BOXSTATE = {
    NO = 1, -- 不能领
    CANOPEN = 2, -- 可以领
    RECEIVED = 3 -- 以领取 
}

function GatherMonsterActBoxNode:create()
    CCLoadSprite:doResourceByCommonIndex(101, true)
    local cell = GatherMonsterActBoxNode.new()
    Drequire("game.GatherMonsterAct.GatherMonsterActBoxNode_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell	
end

function GatherMonsterActBoxNode:initView()
    return true
end

function GatherMonsterActBoxNode:refresh(count, rewardId, parent)
    if count then
        self.m_count = count
    end
    if rewardId then
        self.m_rewardId = rewardId
    end
    if parent then
        self.m_parent = parent
    end

    self.ui.m_countLabel:setString(tostring(self.m_count))

    local killCount = GatherMonsterActController:getKillCount()
    local receiveRewardMap = GatherMonsterActController:getReveiveRewardMap()

    self.ui.m_particleNode:removeAllChildren()
    self.ui.m_particleNode2:removeAllChildren()

    if receiveRewardMap[self.m_count] then
        -- 已领奖
        self.m_state = BOXSTATE.RECEIVED
        local spIcon = CCLoadSprite:call("getSF", "quest_box.png")
        if spIcon then
            self.ui.m_rewardSp:setSpriteFrame(spIcon)
        end
    elseif killCount < self.m_count then
        -- 不能领
        self.m_state = BOXSTATE.NO
        local spIcon = CCLoadSprite:call("getSF", "item302.png")
        if spIcon then
            self.ui.m_rewardSp:setSpriteFrame(spIcon)
        end
    else
        -- 待领奖
        self.m_state = BOXSTATE.CANOPEN
        local spIcon = CCLoadSprite:call("getSF", "item302.png")
        if spIcon then
            self.ui.m_rewardSp:setSpriteFrame(spIcon)
        end
        self:addParticle()
    end
end


function GatherMonsterActBoxNode:addParticle()
	-- 显示可领取特效
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.ui.m_particleNode:addChild(particle)
	end
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setContentSize(cc.size(1000, 1000))
	particle2:setPositionType(1)
	self.ui.m_particleNode2:addChild(particle2)
end

function GatherMonsterActBoxNode:onClickBox()
    if self.m_state == BOXSTATE.CANOPEN then
        local cmd = Drequire("game.GatherMonsterAct.GatherMonsterActCommand").createReward(self.m_count)
        cmd:send()
        SoundController:call("sharedSound"):call("playEffects", SoundName.push_harbor)
    elseif self.m_state == BOXSTATE.NO then
        if self.m_parent then
            local worldPos = self:convertToWorldSpace(cc.p(0,0))
            self.m_parent:showTipNode(self.m_rewardId, worldPos)
            SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        end
    end
end

return GatherMonsterActBoxNode
