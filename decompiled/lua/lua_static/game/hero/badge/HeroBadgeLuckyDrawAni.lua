-- @Author: yanwei
-- @Date: 2021-05-21 15:35:14
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-21 15:35:14
-- 抽卡的动画界面
local HeroBadgeLuckyDrawAni = class('HeroBadgeLuckyDrawAni', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local AniState = {
    Loop = 'Loop', -- 循环
    Playing = 'Playing', -- 抽卡动画
    Result = 'Result', -- 展示结果
}

local ColorToAniName = {
    [0] = 'white',
    [1] = 'green',
    [2] = 'blue',
    [3] = 'purple',
    [4] = 'orange',
    [5] = 'yellow',
}

local PlayOrangeColor = 4 -- 播放橙色动画的最低颜色

function HeroBadgeLuckyDrawAni:create(dataList, panelId)
    local view = HeroBadgeLuckyDrawAni.new()
    CCBLoadFile('HeroBadgeLuckyDrawAni', view)
    if view:initView(dataList, panelId) then
        return view
    end
end

function HeroBadgeLuckyDrawAni:initView(dataList, panelId)
    if not self:init(true, 1) then
        return nil
    end
    registerTouchHandler(self)
    registerNodeEventHandler(self)
    self.m_dataList = dataList
    self.m_panelId = panelId

    self.m_aniState = AniState.Loop -- 当前阵法播放状态
    self.m_dealIdx = 0 -- 当前展示的阵法下标
    local spinName = 'sk_keepsake_blue'
    local maxColor = self:checkMaxColor()
    if maxColor>=PlayOrangeColor then
        spinName = 'sk_keepsake_orange'
    end
    self:createAni(spinName)

    self.m_lblJump:setString(getLang('176871')) --176871=跳过动画
    return true
end

function HeroBadgeLuckyDrawAni:checkMaxColor()
    -- 检查最好的品质
    local maxColor = 0
    for i,v in ipairs(self.m_dataList) do
        local color = tonumber(v.baseConfig.color)
        maxColor = math.max(maxColor, color)
    end
    return maxColor
end

function HeroBadgeLuckyDrawAni:createAni(name)
    -- 创建动画
    self.m_spine = Utils.createSpine(name, 'loop',name)
	if self.m_spine then
        self.m_nodeAni:addChild(self.m_spine)
	end
end

function HeroBadgeLuckyDrawAni:playAni(name, endCall)
    -- 播放动画
	local function spineEventComplete(event)
		self.m_spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        if endCall then
            endCall()
        end
	end
    -- self.m_spine:setToSetupPose()
    self.m_spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
	self.m_spine:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
	self.m_spine:setAnimation(0, name, false)
end

function HeroBadgeLuckyDrawAni:createResultParticle()
    -- 结果的粒子
    local badgeObj = self.m_dataList[self.m_dealIdx]
    local color = badgeObj.baseConfig.color
    color = tonumber(color)
    self.m_nodePar:removeAllChildren()
    local particleNames = {
        ColorToAniName[color]..'_guang',
        ColorToAniName[color]..'_liangdian',
        ColorToAniName[color]..'_shine',
    }
    for i,v in ipairs(particleNames) do
        local particle = Utils.createParticle(v)
        if particle then
            self.m_nodePar:addChild(particle)
        end
    end
end

function HeroBadgeLuckyDrawAni:showResult()
    -- 展示结果
    self.m_nodeResult:removeAllChildren()
    self:createResultParticle()
    local badgeObj = self.m_dataList[self.m_dealIdx]
    -- local rewardCell = Drequire('game.hero.badge.HeroBadgeLuckyDrawRewardCell'):create(badgeObj)
    -- rewardCell:showResult()
    -- rewardCell:setRootCenter()
    -- 只展示Icon
    local rewardCell = CCLoadSprite:createSprite(badgeObj.baseConfig.icon..'.png')
    rewardCell:setScale(1.2)
    self.m_nodeResult:addChild(rewardCell)

    -- self:runAction(cc.Sequence:create(cc.DelayTime:create(0.1), cc.CallFunc:create(function ()
    -- end)))
end

function HeroBadgeLuckyDrawAni:resetNode()
    -- 重置一些播放之前的节点
    self.m_nodeResult:removeAllChildren()
    self.m_nodePar:removeAllChildren()
end

function HeroBadgeLuckyDrawAni:showTotalLayer()
    -- 总的奖励展示layer
    local view = Drequire('game.hero.badge.HeroBadgeLuckyDrawReward'):create(self.m_dataList, self.m_panelId)
    PopupViewController:addPopupView(view)

    self:call('closeSelf')
end

function HeroBadgeLuckyDrawAni:onTouchBegan(x, y)
    if not self.m_spine then
        return false
    end
    if self.m_aniState == AniState.Playing then
        return false
    end
    if self.m_dealIdx>=#self.m_dataList then
        self:showTotalLayer()
        return false
    end
    return true
end

function HeroBadgeLuckyDrawAni:onTouchMoved(x, y)
    -- body
end

function HeroBadgeLuckyDrawAni:onTouchEnded(x, y)
    -- body
    self:resetNode()
    self.m_dealIdx = self.m_dealIdx+1
    self.m_aniState = AniState.Playing
    local badgeObj = self.m_dataList[self.m_dealIdx]
    local color = badgeObj.baseConfig.color
    local name = ColorToAniName[tonumber(color)]
    
    self.m_aniState = AniState.Result
    if self.m_dealIdx == 1 then
        self:playAni('lightning', function ()
            self:playAni(name, function ()
                self:showResult()
            end)
        end)
    else
        self:playAni(name, function ()
            self:showResult()
        end)
    end
end

function HeroBadgeLuckyDrawAni:onClickJump()
    -- 跳过
    self:showTotalLayer()
end

function HeroBadgeLuckyDrawAni:onEnter()
    if not self.m_spine then
        self:showTotalLayer()
    end
end

return HeroBadgeLuckyDrawAni