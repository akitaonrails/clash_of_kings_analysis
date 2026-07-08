---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报详情数据视图类
---------------------------------------------------------------------------------------------
local PveBattleReportTextView = class("PveBattleReportTextView", PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
function PveBattleReportTextView:ctor(mailData)
    utils.getExtendClass( "Template_ui" ):create(self,"PveBattleReportTextView.ccbi",0,nil,true,{
        'onClickBtnBack',
    })
	self:initView(mailData)
end

function PveBattleReportTextView:initView(mailData)
    self.m_mailData = mailData
    self.pveReportMgr = PveReportMgr.getInstance()
    self.m_commond = self.pveReportMgr:getBattleReportCommod()
    self.m_query = self.pveReportMgr:getBattleReportQuery()
    local enemyPlayerData, myPlayerData = self.m_query:getEnemyAndMyPlayerData(self.m_mailData)
    self:parseFightInfos(enemyPlayerData.fightInfos, true)
    self:parseFightInfos(myPlayerData.fightInfos, false)
    self.m_enemyPlayerData = enemyPlayerData
    self.m_myPlayerData = myPlayerData
    
    local node = cc.Node:create()
    local viewSize = self.ui.m_baseNode:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	scrollView:setViewSize(viewSize)
    scrollView:setAnchorPoint(ccp(0,0))
    scrollView:addChild(node)
	self.ui.m_baseNode:removeAllChildren()
	self.ui.m_baseNode:addChild(scrollView)

    local offset = 0
    -- 开始阶段
    local startNode, t_offset = self:createStartTxt()
    offset = offset + t_offset
    node:addChild(startNode)
    -- 回合阶段
    local rounds = mailData.rounds
    for _,roundData in ipairs(rounds) do
        local roundNode, t_offset = self:createRoundNode(roundData)
        -- local roundNode, t_offset = self:createRoundNode(rounds[1])
        roundNode:setPositionY(-offset)
        offset = offset + t_offset
        node:addChild(roundNode)
    end
    -- 结束阶段
    local endNode, t_offset = self:createEndTxt()
    endNode:setPositionY(-offset)
    offset = offset + t_offset
    node:addChild(endNode)

    if offset > viewSize.height then
        node:setPositionY(offset)
        scrollView:setContentSize(cc.size(viewSize.width, offset))
    else
        node:setPositionY(viewSize.height)
        scrollView:setContentSize(viewSize)
    end
    Utils.reloadScrollView(scrollView)

    return true
end

function PveBattleReportTextView:parseFightInfos(fightInfos, isEnemy)
    self.m_infoMap = self.m_infoMap or {}
    for _,v in pairs(fightInfos) do
        v.__isEnemy = isEnemy
        self.m_infoMap[tostring(v.id)] = v
    end
end

function PveBattleReportTextView:getRoleInfo(id)
    return self.m_infoMap[tostring(id)]
end

function PveBattleReportTextView:createEndTxt()
    local root = cc.Node:create()
    local title = self:createTitle(getLang('52630133'))
    root:addChild(title)

    local offset = 70
    if self.m_mailData.win == 1 then
        -- 52630136=我方胜利：限定回合内击杀敌人。
        offset = self:createCommonLabel(root, getLang('52630136'), cc.c3b(0,222,0), offset)
    elseif self.m_query:checkEndWithMaxRound(self.m_myPlayerData) then
        -- 52630135=我方失败：回合已达上限。
        offset = self:createCommonLabel(root, getLang('52630135'), cc.c3b(222,0,0), offset)
    else
        -- 52630134=我方失败：无角色可出战。
        offset = self:createCommonLabel(root, getLang('52630134'), cc.c3b(222,0,0), offset)
    end

    offset = offset + 10
    -- 52630137=战斗结束，死兵转伤兵。
    -- 52630138=剩余士兵为0的角色，进入濒死状态。
    offset = self:createCommonLabel(root, getLang('52630137'), cc.c3b(85,62,31), offset)
    -- 52630139={0}，站位{1}，伤兵数{2}，死兵数{3}，剩余士兵{4}
    for _,v in pairs(self.m_myPlayerData.fightInfos) do
        local deathNum = v.maxSoldier - v.soldier - atoi(v.hurtSoldier)
        local labelTxt = getLang('52630139', v.name, self.m_query:getRolePositionTxt(v), v.hurtSoldier, deathNum, v.soldier)
        offset = self:createCommonLabel(root, labelTxt, cc.c3b(85,62,31), offset)
    end
    offset = self:createCommonLabel(root, getLang('52630138'), cc.c3b(85,62,31), offset)
    return root, offset
end

function PveBattleReportTextView:createRoundNode(roundData)
    local root = cc.Node:create()
    local title = self:createTitle(getLang('52630123', roundData.round))
    root:addChild(title)

    local offset = 70
    local c_color = "<s 18><c 553E1FFF>"
    local red_color = "<s 18><c DE0000FF>"
    local blue_color = "<s 18><c 3DA4C6FF>"
    local fightActions = roundData.fightActions
    for k, action in ipairs(fightActions) do
        local attckRole = self:getRoleInfo(action.id)
        if roundData.round == 1 and k == 1 and attckRole.__isEnemy == false then
            offset = self:createCommonLabel(root, getLang('52630124'), cc.c3b(85,62,31), offset)
        end
        -- fightActionType     int 动作类型 1普通攻击 2技能攻击，3反弹攻击 4攻击被闪避 5战斗结束
        if action.fightActionType == 1 then
            -- 52630125=  {0}对{1}发起{2}，{3}士兵-{4}（受到伤害{5}），{6} 
            local attName = ""
            if attckRole then
                local name = attckRole.name
                local attckColor = blue_color
                if attckRole.__isEnemy then
                    attckColor = red_color
                    name = self.m_query:getMonsterName(name)
                end
                attName = string.join('',attckColor,'[',self.m_query:getRolePositionTxt(attckRole),' ', name, ']',c_color)
            end
            for _, target in ipairs(action.targets) do
                local targetRole = self:getRoleInfo(target.id)
                local targetName = ""
                local targetColor = blue_color
                if targetRole then
                    local name = targetRole.name
                    if targetRole.__isEnemy then
                        targetColor = red_color
                        name = self.m_query:getMonsterName(name)
                    end
                    targetName = string.join('',targetColor,'[',self.m_query:getRolePositionTxt(targetRole),' ', name, ']',c_color)
                end
                local remainNum = atoi(target.oldVal) - atoi(target.value)
                local remainTxt = string.join('', red_color, getLang("52630127"))
                if remainNum > 0 then
                    remainTxt = getLang("52630128", remainNum)
                else
                    targetRole.__isDeath = true
                end 

                local skillName = self.m_query:getSkillName(target.skillId)
                local attckTxt = getLang("52630125", attName, targetName, skillName, targetName, target.value, target.hurt, remainTxt)
                -- cclog("attckTxt -----------> " .. attckTxt)
                attckTxt = string.join('', c_color, attckTxt)
                offset = self:createRichLabel(root, attckTxt, offset)
            end
        end
    end

    local enemyNum = 0
    local myNum = 0
    local enemyDeathNum = 0
    local myDeathNum = 0
    for _, roleInfo in pairs(self.m_infoMap) do
        if roleInfo.__isEnemy then
            enemyNum = enemyNum + 1
            if roleInfo.__isDeath then
                enemyDeathNum = enemyDeathNum + 1
            end
        else
            myNum = myNum + 1
            if roleInfo.__isDeath then
                myDeathNum = myDeathNum + 1
            end
        end
    end
    local myRemaidTxt = string.join('', myNum - myDeathNum, '/', myNum)
    local enemyRemaidTxt = string.join('', enemyNum - enemyDeathNum, '/', enemyNum)
    -- 52630132=第{0}回合结束，我方剩余{1}，敌方剩余{2}。
    offset = self:createCommonLabel(root, getLang('52630132', roundData.round, myRemaidTxt, enemyRemaidTxt), cc.c3b(85,62,31), offset)
    return root, offset
end

function PveBattleReportTextView:createStartTxt()
    local root = cc.Node:create()
    local title = self:createTitle(getLang('52630115'))
    root:addChild(title)

    local offset = 70
    -- 52630116=加载数据，加载角色属性。
    offset = self:createCommonLabel(root, getLang('52630116'), cc.c3b(85,62,31), offset)
    -- 52630117=【我方阵容】
    offset = self:createCommonLabel(root, getLang('52630117'), cc.c3b(0,0,222), offset)
    -- 52630118={0}，站位{1}，士兵数{2}
    for _,v in pairs(self.m_myPlayerData.fightInfos) do
        local labelTxt = getLang('52630118', v.name, self.m_query:getRolePositionTxt(v), v.maxSoldier)
        offset = self:createCommonLabel(root, labelTxt, cc.c3b(85,62,31), offset)
    end
    -- 52630119=【敌方阵容】
    offset = self:createCommonLabel(root, getLang('52630119'), cc.c3b(222,0,0), offset)
    -- 52630120={0}，站位{1}，士兵数{2}
    for _,v in pairs(self.m_enemyPlayerData.fightInfos) do
        local labelTxt = getLang('52630120', self.m_query:getMonsterName(v.name), self.m_query:getRolePositionTxt(v), v.maxSoldier)
        offset = self:createCommonLabel(root, labelTxt, cc.c3b(85,62,31), offset)
    end
    return root, offset
end

function PveBattleReportTextView:createTitle(txt)
    -- 背景条
    local baseNode = cc.Node:create()
	local img = CCLoadSprite:call("createScale9Sprite", "BattleReportPVE_bg_06.png")
    img:setPositionY(-30)
    img:setAnchorPoint(ccp(0,0.5))
	img:setContentSize(cc.size(640, 50))
	baseNode:addChild(img)
    local titleTxt = self:createCommonLabel(baseNode, txt, cc.c3b(85,62,31), 20)
    return baseNode
end

function PveBattleReportTextView:createCommonLabel(baseNode, txt, color, offset)
    local label = cc.Label:createWithSystemFont(txt, "Helvetica", 18, cc.size(600,0))
    label:setAnchorPoint(ccp(0,1))
    if offset then
        label:setPosition(ccp(20, -offset))
        offset = offset + label:getContentSize().height + 10
    else
        label:setPositionX(20)
    end
    label:setColor(color)
    baseNode:addChild(label)
    return offset
end

function PveBattleReportTextView:createRichLabel(baseNode, txt, offset)
    local contentLabel = IFHyperlinkText:call("create",txt,cc.size(600,0), false, false)
    contentLabel:setAnchorPoint(ccp(0, 1))
    if offset then
        contentLabel:setPosition(ccp(20, -offset))
        offset = offset + contentLabel:getContentSize().height + 10
    else
        contentLabel:setPositionX(20)
    end
    baseNode:addChild(contentLabel)
    return offset
end

function PveBattleReportTextView:onEnter()
    self.ui.m_labelTitle:setString(getLang('52630110'))
    UIComponent:call("showPopupView", 5)
end

function PveBattleReportTextView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

return PveBattleReportTextView
