-- @Author: yanwei
-- @Date: 2022-02-22 17:41:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-22 17:41:40
-- 点的详情
local ThemeGuideDotDetail = class('ThemeGuideDotDetail', PopupBaseView)
local DungeonBase = Drequire('game.dungeon.DungeonBase')

function ThemeGuideDotDetail:create(mainId, groupId, callback)
    local view = ThemeGuideDotDetail.new()
    Drequire("game.ThemeGuide.ThemeGuideBattle.ThemeGuideDotDetail_ui"):create(view, 1)
    if view:initView(mainId, groupId, callback) then
        return view
    end
end

function ThemeGuideDotDetail:initView(mainId, groupId, callback)
    self.control = DungeonController:getInstance()
    self.dungeonModel = self.control:getDungeonModel()
    self.configModel = self.control:getConfigModel()
    self.m_groupId = groupId
    self.m_mainid = mainId
    self.m_callback = callback --点击战斗的回调 可以不传
    self.dotInfo = self.dungeonModel:getDotInfo(groupId, mainId)
    self.m_groupId = groupId
    self.ui.m_lblText:setString(getLang(self.dotInfo.config.name))
    self.m_soldierType = self.dungeonModel:getCurSoldier()
    
    self:updateView()

    DungeonBase:setThemeBackGround(self.ui.m_sprBg, groupId)
    return true
end

function ThemeGuideDotDetail:updateView()
    self:updateRole()
    self:updateRestraint()
    self:getReward()
end

function ThemeGuideDotDetail:updateRole()
    -- 人物信息
    -- local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	-- local pic = playerInfo:getProperty("pic")
    -- local node = CCCommonUtilsForLua:makeRolePortrait(pic)
    local node = DungeonBase:createThemeRole()
    self.ui.m_nodeIcon1:removeAllChildren()
    self.ui.m_nodeIcon1:addChild(node)
    
    node = DungeonBase:createThemeMonster(self.dotInfo.config.monster)
    self.ui.m_nodeIcon2:removeAllChildren()
    self.ui.m_nodeIcon2:addChild(node)
end

function ThemeGuideDotDetail:updateRestraint()
    -- 克制
    local infos = {}
    local info = self.configModel:getSoldierCfgByType(self.m_soldierType)
    table.insert(infos, info)
    local monster = self.dotInfo.monster_config
    info = self.configModel:getSoldierCfgByType(monster.armtype)
    table.insert(infos, info)

    -- 战力、名字
    local curPower = self.dungeonModel:getThemePower()
    self.ui.m_lblFight1:setString(utils.splitNum(curPower))
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.ui.m_lblName1:setString(playerInfo:getProperty('name'))

    local monsterPower = self.dotInfo.config.power
    self.ui.m_lblFight2:setString(utils.splitNum(monsterPower))
    local name = monster.name
    self.ui.m_lblName2:setString(getLang(name))
    self.ui.m_sprFight2:setSpriteFrame(CCLoadSprite:call("loadResource", monster.army_icon..".png"))
    
    for i,v in ipairs(infos) do
        local m_sprFight = self.ui['m_sprFight'..i]
        local m_lblFight = self.ui['m_lblFight'..i]
        m_sprFight:setPositionX(m_lblFight:getPositionX()-m_lblFight:getContentSize().width/2-m_sprFight:getContentSize().width/2)
        local m_sprArrow = self.ui['m_sprArrow'..i]
        if m_sprArrow then
            m_sprArrow:setPositionX(m_lblFight:getPositionX()+m_lblFight:getContentSize().width/2+m_sprArrow:getBoundingBox().width/2)
        end
    end
    --头像
    if not string.isNilOrEmpty(monster.army_icon) then
        self.ui.m_sprSoldier2:setSpriteFrame(CCLoadSprite:call("loadResource", monster.army_icon..".png"))
        CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_sprSoldier2, 128, false)
    end

    --des
    local multi = tonumber(curPower)/tonumber(monsterPower)
    local desc = '52441228'
    if multi>=2 then
        desc = '52441228'
    elseif multi<0.8 then
        desc = '52441230'
    else
        desc = '52441229'
    end
    self.ui.m_lblFight:setString(getLang(desc))
end

function ThemeGuideDotDetail:getReward()
    -- 获取奖励
    self.ui.m_nodeRwd:removeAllChildren()
    local mainId = self.dotInfo.config.id
    local isNew = self.dungeonModel:checkNewDot(self.m_groupId , mainId)
    if not isNew then
        self.ui.m_lblRwd2:setVisible(true)
        return
    end
    self.m_rewards = {self.dotInfo.config.reward}
    XEvtTimer:getMultiReward(self.m_rewards, function()
        self:showRewards()
    end)
end

function ThemeGuideDotDetail:showRewards()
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

function ThemeGuideDotDetail:playFight()
    -- test yanwei
    -- if true then
    --     self:onFight()
    --     return
    -- end
    local move = cc.MoveBy:create(0.5, cc.p(0, -220))
    move = cc.EaseBackIn:create(move)
    self.ui.m_role:runAction(move)
    self.ui.m_nodeContent:setVisible(false)
    move = cc.MoveBy:create(0.5, cc.p(0, 300))
    move = cc.EaseBackIn:create(move)
    self.ui.m_nodeTop:runAction(move)
    move = cc.MoveBy:create(0.5, cc.p(0, -300))
    move = cc.EaseBackIn:create(move)
    self.ui.m_nodeBottom:runAction(move)

    self:runAction(cc.Sequence:create(cc.DelayTime:create(0.6), cc.CallFunc:create(function ()
        self:onFight()
    end)))
end

function ThemeGuideDotDetail:onClickFight()
    -- 点击战斗
    self.ui.m_btnFight:setEnabled(false)
    --检查事件
    if isFunOpenByKey('pve_event') then
        local cmdManager = self.control:getCmdManager()
        cmdManager:reqInfoEvent(self.m_mainid)
    else
        self:gotoFight()
    end
    
end

function ThemeGuideDotDetail:checkEvent()
    -- 触发事件播放特效
    local resultEventInfo = self.dungeonModel:getResultEventInfo()
    local eventId = resultEventInfo and resultEventInfo.eventid or '-1'
    if string.isNilOrEmpty(eventId) or eventId == '-1' then
        -- 判断有没有触发事件
        --684396=啊哦，好像什么都没有发生，依靠自己战斗吧
        LuaController:flyHint("","",getLang("684396"))
    elseif resultEventInfo and resultEventInfo.event_type == PveEventType.EventAddPower then
        local eventPower = self.dungeonModel:getThemeEventPower()
        self.ui.m_lblFight1:setString(utils.splitNum(eventPower))
    end
    self:gotoFight()
end

function ThemeGuideDotDetail:gotoFight()
    self:playFight()

    local cmdManager = self.control:getCmdManager()
    local mainId = self.dotInfo.config.id
    local fightData = self.dungeonModel:calThemeFightData(self.m_groupId, mainId)
    local infoEvent = self.dungeonModel:getInfoEvent()
    cmdManager:reqFight(self.m_groupId, mainId, fightData.success, infoEvent.choiceEventId)
end

function ThemeGuideDotDetail:onClickBack()
    -- 返回
    self:call('closeSelf')
end

function ThemeGuideDotDetail:onClickSoldier()
    
    local view = Drequire('game.dungeon.DungeonSoldierSelect'):create(self.m_soldierType)
    PopupViewController:addPopupView(view)
end

function ThemeGuideDotDetail:onSelectSoldier(tpe)
    -- 更换士兵
    self.dungeonModel:setCurSoldier(tpe)
    self.m_soldierType = tpe
    self:updateRole()
    self:updateRestraint()
end

function ThemeGuideDotDetail:onFight()
    -- 开始战斗
    self.m_state = self.m_state+1
    if self.m_state<2 then
        return
    end
    self:onClickBack()
    if self.m_callback then
        self.m_callback()
        return
    end
    local view = Drequire('game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightView'):create()
    PopupViewController:addPopupInView(view)
end

function ThemeGuideDotDetail:onInfoEvent(tbl)
    --播引导
    local event_guide = self.dotInfo.config.event_guide
    local start_guide = self.dotInfo.config.start_guide
    local guideId = nil
    --检查事件
    if not string.isNilOrEmpty(tbl.eventid) and tbl.eventid~="-1" then
        guideId = event_guide
    end
    --检查引导
    if string.isNilOrEmpty(guideId) and not string.isNilOrEmpty(start_guide) and self.dungeonModel:canGuide(start_guide) then
        guideId = start_guide
    end
    if string.isNilOrEmpty(guideId) then
        --没有触发引导
        self:gotoFight()
        return
    end

    self.m_juqing = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self:getContentSize())
    self.ui.m_nodeAni:addChild(self.m_juqing)
    self.m_juqing:setPlayAni({startGuideID = guideId, endCallBack = function (guideIds)
        if guideId == start_guide then
            self.dungeonModel:setGuide(guideId)
        end
        self.dungeonModel:dealSelectGuideIds(guideIds, self.m_mainid)
        -- 结束回调
        self:checkEvent()
    end})
end

function ThemeGuideDotDetail:onEnter()
    gNotifierCenter:listen(Events.DungeonSoldierSelect, self.onSelectSoldier, self)
    gNotifierCenter:listen(Events.ThemeGuideFightOnInfoEvent, self.onInfoEvent, self)
    gNotifierCenter:listen(Events.DungeonOnFight, self.onFight, self)
    self.m_state = 0
end

function ThemeGuideDotDetail:onExit()
    gNotifierCenter:ignoreScope(self)
end

-- 获取引导结点
function ThemeGuideDotDetail:getGuideNode( key )
	if key == 'LUA_DDD_fight' then
        return self.ui.m_btnFight
	elseif key == 'LUA_DDD_back' then
		return self.ui.m_btnBack
	end
end
return ThemeGuideDotDetail