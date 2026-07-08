-- @Author: yanwei
-- @Date: 2022-03-03 14:27:43
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-03 14:27:43
-- 结算界面 胜利、失败
local ThemeGuideFightResultView = class('ThemeGuideFightResultView', PopupBaseView)
local DungeonBase = Drequire('game.dungeon.DungeonBase')
local Utils = Drequire('game.formationTrain.utils.Utils')

function ThemeGuideFightResultView:create()
    local view = ThemeGuideFightResultView.new()
    Drequire("game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightResultView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function ThemeGuideFightResultView:initView()
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.configModel = self.control:getConfigModel()
    self.m_fightData = self.dungeonModel:getFightData()
    self.mainCfg = self.configModel:getDungeonMainById(self.m_fightData.mainId)
    self.monsterCfg = self.configModel:getDungeonMonsterById(self.mainCfg.monster)
    local success = self.m_fightData.success == 1
    self.m_success = success
    self:initRole()
    self.ui.m_nodeWin:setVisible(success)
    self.ui.m_nodeLost:setVisible(not success)
    self:playStart()
    if success then
        self:initSuccess()
    else
        self:initFailure()
    end
    DungeonBase:setThemeBackGround(self.ui.m_sprBg, self.m_fightData.groupId)
    return true
end

function ThemeGuideFightResultView:playStart()
    -- 开始动画
    local node = self.ui.m_nodeWin
    if not self.m_success then
        node = self.ui.m_nodeLost
    end
    node:setVisible(false)
    --[[
    node:setCascadeOpacityEnabled(true)
    node:setOpacity(0)
    node:setScale(0)
    local fadeIn = cc.FadeIn:create(0.3)
    local scaleTo = cc.ScaleTo:create(0.3, 1)
    local spawn = cc.Spawn:create(fadeIn, scaleTo)
    node:runAction(spawn)
    ]]

    local json = 'Spine/Dungeon/pve_win_face'
    local atlas = 'Dungeon_face/sk_pve_win_face'
    if not self.m_success then
        json = 'Spine/Dungeon/pve_lost_face'
        atlas = 'Dungeon_face/sk_pve_lost_face'
    end
    local spine = Utils.createSpineLocal(json, nil, atlas)
    if spine then
        self.ui.m_effectNode:addChild(spine)
        spine:setAnimation(0, 'animation', false)
    end

end

function ThemeGuideFightResultView:initSuccess()
    -- body
    self:showServerRewards()
    self.m_nextMainId = self.dungeonModel:getNextDot(self.m_fightData.groupId, self.m_fightData.mainId)
    local haveNext = not not self.m_nextMainId
    local canGuide = self.dungeonModel:canGuide(self.mainCfg.guideid)
    haveNext = haveNext and (not canGuide)
    self.ui.m_btnFight:setVisible(haveNext)
    if not haveNext then
        self.ui.m_btnBack:setPositionX(0)
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFight, getLang('52441248'))--下一关
end

function ThemeGuideFightResultView:initFailure()
    -- body
    self.ui.m_reward:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFight, getLang('52441250'))--再试一次
    self.ui.m_lblFail:setString(getLang('52441249'))
end

function ThemeGuideFightResultView:initRole()
    -- 初始化角色
    local success = self.m_fightData.success == 1
    local node = nil
    if success then
        node = DungeonBase:createThemeRole()
        node:playSuccess()
    else
        node = DungeonBase:createThemeMonster(self.mainCfg.monster)
    end
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_nodeIcon:addChild(node)
end

function ThemeGuideFightResultView:showServerRewards()
    -- 服务端结果
    local result = self.m_fightData.result or {}
    local rewards = result.rewards or {}
    if table.isNilOrEmpty(rewards) then
        self.ui.m_lblRwd2:setVisible(true)
    end
     -- 展示奖励
     local cellWidth = 75
     local space = 4
     local ui_cfg = {"icon_kuang.png",
         60,1,{cc.c3b(255, 255, 255),16} }
    local width = #rewards*cellWidth
    if #rewards>0 then
        width = width + (#rewards-1)*space
    end
    local start = -width/2+cellWidth/2
    for _, item in ipairs(rewards) do
        local value = item.value
        if type(value) == 'table' then
            value.count = value.rewardAdd
        end
        local rwdNode = utils.makeGoodsIcon(item, nil, nil, ui_cfg)
        self.ui.m_nodeRwd:addChild(rwdNode)
        rwdNode:setPositionX(start)
        start = start + cellWidth+ space
    end
end

function ThemeGuideFightResultView:getReward()
    -- 获取奖励
    self.ui.m_nodeRwd:removeAllChildren()
    self.m_rewards = {self.mainCfg.reward}
    XEvtTimer:getMultiReward(self.m_rewards, function()
        self:showRewards()
    end)
end

function ThemeGuideFightResultView:showRewards()
    -- 展示奖励
    local cellWidth = 75
    local space = 4
    local ui_cfg = {"icon_kuang.png",
        60,1,{cc.c3b(255, 255, 255),16} }
    for i,v in ipairs(self.m_rewards) do
        XEvtTimer:getRewardById(self.m_rewards[i], function(rwdData)
            local width = #rwdData*cellWidth
            if #rwdData>0 then
                width = width + (#rwdData-1)*space
            end
            local start = -width/2+cellWidth/2
            for _, item in ipairs(rwdData) do
                local rwdNode = utils.makeGoodsIcon(item, nil, nil, ui_cfg)
                self.ui.m_nodeRwd:addChild(rwdNode)
                rwdNode:setPositionX(start)
                start = start + cellWidth+ space
            end
        end)
    end
end

function ThemeGuideFightResultView:onClickBack()
    -- 返回
    self:call('closeSelf')
    PopupViewController:call("goBackPopupView")
end

function ThemeGuideFightResultView:onClickFight()
    
    -- 点击战斗
    Utils.delayBtnEnable(self.ui.m_btnFight, 1)
    local mainId = self.m_fightData.mainId
    if self.m_fightData.success == 1 then
        mainId = self.m_nextMainId
    end
    local groupId = self.m_fightData.groupId
    local view = Drequire('game.ThemeGuide.ThemeGuideBattle.ThemeGuideDotDetail'):create(mainId, groupId, function ()

        self:onFight()
    end)
    PopupViewController:addPopupView(view)
end

function ThemeGuideFightResultView:onFight()
    -- 开始战斗
    self:call('closeSelf')
    PopupViewController:call('removeLastPopupView')
    local view = Drequire('game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightView'):create()
    PopupViewController:addPopupInView(view)
end

function ThemeGuideFightResultView:onEnter()
    -- gNotifierCenter:listen(Events.DungeonOnFight, self.onFight, self)
    self:initJuQing()
end

function ThemeGuideFightResultView:onExit()
    -- gNotifierCenter:ignoreScope(self)
    Utils.removeDelayBtn(self.ui.m_btnFight)
end

function ThemeGuideFightResultView:initJuQing()
    -- 显示剧情
    if self.m_success then
        local guideId = self.mainCfg.end_guide_win
        if self.dungeonModel:canGuide(guideId) then
            self.m_juqing = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self:getContentSize())
            self.ui.m_nodeAni:addChild(self.m_juqing)
            self.m_juqing:setPlayAni({startGuideID = guideId, endCallBack = function ()
                self.dungeonModel:setGuide(guideId)
            end})
        end
    else
        self.dungeonModel:addFailNum()
        local groupId = self.m_fightData.groupId
        local groupCfg = self.configModel:getDungeonGroupById(groupId)
        local guideIds = groupCfg.end_guide_lose
        local guideId = self.dungeonModel:canShowJuqingFail(guideIds)
        if not string.isNilOrEmpty(guideId) then
            self.m_juqing = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self:getContentSize())
            self.ui.m_nodeAni:addChild(self.m_juqing)
            self.m_juqing:setPlayAni({startGuideID = guideId})
        end
    end
end

-- 获取引导结点
function ThemeGuideFightResultView:getGuideNode( key )
	if key == 'LUA_DR_next' then
        return self.ui.m_btnFight
	elseif key == 'LUA_DR_back' then
		return self.ui.m_btnBack
	end
end

return ThemeGuideFightResultView