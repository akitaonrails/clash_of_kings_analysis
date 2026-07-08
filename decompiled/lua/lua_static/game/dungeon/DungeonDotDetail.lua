-- @Author: yanwei
-- @Date: 2022-02-22 17:41:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-22 17:41:40
-- 点的详情
local DungeonDotDetail = class('DungeonDotDetail', PopupBaseView)
local DungeonBase = Drequire('game.dungeon.DungeonBase')

function DungeonDotDetail:create(mainId, groupId, callback)
    local view = DungeonDotDetail.new()
    Drequire("game.dungeon.DungeonDotDetail_ui"):create(view, 1)
    if view:initView(mainId, groupId, callback) then
        return view
    end
end

function DungeonDotDetail:initView(mainId, groupId, callback)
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

    DungeonBase:setBackGround(self.ui.m_sprBg, groupId)
    return true
end

function DungeonDotDetail:updateView()
    self:updateRole()
    self:updateRestraint()
    self:getReward()
end

function DungeonDotDetail:updateRole()
    -- 人物信息
    -- local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	-- local pic = playerInfo:getProperty("pic")
    -- local node = CCCommonUtilsForLua:makeRolePortrait(pic)
    local node = DungeonBase:createRole()
    self.ui.m_nodeIcon1:removeAllChildren()
    self.ui.m_nodeIcon1:addChild(node)
    
    node = DungeonBase:createMonster(self.dotInfo.config.monster)
    self.ui.m_nodeIcon2:removeAllChildren()
    self.ui.m_nodeIcon2:addChild(node)
end

function DungeonDotDetail:updateRestraint()
    -- 克制
    local infos = {}
    local info = self.configModel:getSoldierCfgByType(self.m_soldierType)
    table.insert(infos, info)
    local monster = self.dotInfo.monster_config
    info = self.configModel:getSoldierCfgByType(monster.armtype)
    table.insert(infos, info)

    local des = '52441233' --无克制
    if infos[1].restraint == infos[2].type then
        des = '52441231' --克制
    elseif infos[1].type == infos[2].restraint then
        des = '52441232' --被克制
    end
    self.ui.m_lblRestraint:setString(getLang(des))

    -- 战力、名字
    local color, curPower = DungeonBase:setDisplayPower(infos[1].type, infos[2].type, self.ui.m_lblFight1, self.ui.m_sprArrow1)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.ui.m_lblName1:setString(playerInfo:getProperty('name'))

    local monsterPower = self.dotInfo.config.power
    self.ui.m_lblFight2:setString(utils.splitNum(monsterPower))
    local name = monster.name
    self.ui.m_lblName2:setString(getLang(name))
    
    for i,v in ipairs(infos) do
        local m_sprSoldier = self.ui['m_sprSoldier'..i]
        local m_lblSoldier = self.ui['m_lblSoldier'..i]
        m_sprSoldier:setSpriteFrame(CCLoadSprite:call("loadResource", v.icon..".png"))
        m_lblSoldier:setString(getLang(v.name))
        local m_sprFight = self.ui['m_sprFight'..i]
        local m_lblFight = self.ui['m_lblFight'..i]
        m_sprFight:setPositionX(m_lblFight:getPositionX()-m_lblFight:getContentSize().width/2-m_sprFight:getContentSize().width/2)
        local m_sprArrow = self.ui['m_sprArrow'..i]
        if m_sprArrow then
            m_sprArrow:setPositionX(m_lblFight:getPositionX()+m_lblFight:getContentSize().width/2+m_sprArrow:getBoundingBox().width/2)
        end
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

function DungeonDotDetail:getReward()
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

function DungeonDotDetail:showRewards()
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

function DungeonDotDetail:playFight()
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

function DungeonDotDetail:onClickFight()
    -- 点击战斗
    self.ui.m_btnFight:setEnabled(false)
    self:playFight()

    local cmdManager = self.control:getCmdManager()
    local mainId = self.dotInfo.config.id
    local fightData = self.dungeonModel:calFightData(self.m_groupId, mainId)
    cmdManager:reqFight(self.m_groupId, mainId, fightData.success)
end

function DungeonDotDetail:onClickBack()
    -- 返回
    self:call('closeSelf')
end

function DungeonDotDetail:onClickSoldier()
    -- body
    
    local view = Drequire('game.dungeon.DungeonSoldierSelect'):create(self.m_soldierType)
    PopupViewController:addPopupView(view)
end

function DungeonDotDetail:onSelectSoldier(tpe)
    -- 更换士兵
    self.dungeonModel:setCurSoldier(tpe)
    self.m_soldierType = tpe
    self:updateRole()
    self:updateRestraint()
end

function DungeonDotDetail:onFight()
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
    local view = Drequire('game.dungeon.fight.DungeonFightView'):create()
    PopupViewController:addPopupInView(view)
end

function DungeonDotDetail:gotoFight()
    -- body
end

function DungeonDotDetail:onEnter()
    gNotifierCenter:listen(Events.DungeonSoldierSelect, self.onSelectSoldier, self)
    gNotifierCenter:listen(Events.DungeonOnFight, self.onFight, self)
    self.m_state = 0
end

function DungeonDotDetail:onExit()
    gNotifierCenter:ignoreScope(self)
end

-- 获取引导结点
function DungeonDotDetail:getGuideNode( key )
	if key == 'LUA_DDD_fight' then
        return self.ui.m_btnFight
	elseif key == 'LUA_DDD_back' then
		return self.ui.m_btnBack
    elseif key == 'LUA_DDD_change' then
        return self.ui.m_btnSoldier
	end
end
return DungeonDotDetail