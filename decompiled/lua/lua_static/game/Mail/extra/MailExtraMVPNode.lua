-- @Author: yanwei
-- @Date: 2022-07-08 15:05:13
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2022-07-08 15:09:05
-- mvp node
local MailExtraMVPNode = class("MailExtraMVPNode", cc.Node)
local MailExtraManager = require('game.Mail.extra.MailExtraManager')
function MailExtraMVPNode:create(mailInfo, dictData)
    CCLoadSprite:call("loadDynamicResourceByName", "MailOther_face")
    local node = MailExtraMVPNode.new()
    CCBLoadFile('MailExtraMVPNode', node)
    if node:initNode(mailInfo, dictData) then
        return node
    end
end

function MailExtraMVPNode:initNode(mailInfo, dictData)
    registerNodeEventHandler(self)
    self.control = MailExtraManager:getInstance()
    self.mailInfo = mailInfo
    self.m_uid = mailInfo:getProperty('uid')
    self.data = dictToLuaTable(dictData)
    self.isAtk = tonumber(self.data.isAtk) == 1
    self:setPositionY(tonumber(self.data.totalH))
    self.prosCellH = 30
    local atkMVP = self.mailInfo:getProperty('atkMvp')
    local defMVP = self.mailInfo:getProperty('defMvp')
    atkMVP = dictToLuaTable(atkMVP)
    defMVP = dictToLuaTable(defMVP)
    if string.isNilOrEmpty(atkMVP.armyId) then
        atkMVP = {}
    end
    if string.isNilOrEmpty(defMVP.armyId) then
        defMVP = {}
    end

    if not CCCommonUtilsForLua:isFunOpenByKey("Green_VisualBattleReport_Test") then 
        if table.isNilOrEmpty(atkMVP) and table.isNilOrEmpty(defMVP) then
            return false
        end
    end 
    self.atkMVP = atkMVP
    self.defMVP = defMVP

    --多语言
    self.m_labelTitle1:setString(getLang('6200018'))--6200018=战斗评价
    -- self.m_labelDesc1:setString(getLang('描述'))
    self.m_labelMaxOut1:setString(getLang('6200019'))--6200019=最佳输出兵种：
    self.m_labelMaxValue1:setString(getLang('6200020'))--6200020=最有价值属性：

    self.m_labelTitle2:setString(getLang('6200018'))
    -- self.m_labelDesc2:setString(getLang('描述'))
    self.m_labelMaxOut2:setString(getLang('6200019'))
    self.m_labelMaxValue2:setString(getLang('6200020'))

    self:setContent()

    return true
end

function MailExtraMVPNode:addGraphicNode()
    local node = Drequire('game.Mail.extra.MailExtraGraphic'):create(self.mailInfo, self.isAtk)
    self.m_nodeGraphic:addChild(node)
end

function MailExtraMVPNode:setContent()
    local atkMVP = self.atkMVP
    local defMVP = self.defMVP

    local mvpArray = {atkMVP, defMVP}
    if not self.isAtk then
        mvpArray = {defMVP, atkMVP}
    end
    local attUser = dictToLuaTable(self.mailInfo:getProperty("attUser"))
    local defUser = dictToLuaTable(self.mailInfo:getProperty("defUser"))
    local userArray = {attUser, defUser}
    if not self.isAtk then
        userArray = {defUser, attUser}
    end

    local maxPros = 0
    for i = 1, 2 do
        --设置最佳输出兵种
        local mvpData = mvpArray[i]
        if table.isNilOrEmpty(mvpData) then
          if  not CCCommonUtilsForLua:isFunOpenByKey("Green_VisualBattleReport_Test") then 
            self['m_userNode'..i]:setVisible(false)
          end 
        else
            local userData = userArray[i]
            local race = atoi(userData.race)
            local armyId = mvpData.armyId
            local contentIds = mvpData.contentId
            --最佳兵种
            local armName = ArmyController:call("getArmyNameById", armyId, race)
            local armIcon = ArmyController:call("getArmyIconById", armyId, race)
            local armLevel = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"level")
            local armIcon1 = string.format("Roman_%s.png", armLevel)
            local star = tonumber(mvpData.armyStar) or ArmyController:call('getStarlvById', armyId)
            local iconNode = SoldierIconCell:call("create", armIcon, 70, armyId, true, star)
            self["m_armyIcon" .. i]:addChild(iconNode)
            -- 等级
            if string.isNilOrEmpty(armIcon1) then
                self["m_armyName" .. i]:setString(armName)
            else
                local spr = CCLoadSprite:createSprite(armIcon1)
                spr:setPositionY(-30)
                self["m_bgArmyName" .. i]:setVisible(false)
                self["m_armyIcon" .. i]:addChild(spr)
            end
            --杀伤敌方战力值最高的兵种排序
            local showArmyList = mvpData.showArmyList or {}
            self['m_btnArmyRank'..i].sortArmyParams = {showArmyList = showArmyList, race = race}
            self['m_btnArmyRank'..i]:setTag(i)
            self['m_btnProsRules'..i]:setTag(i)
        end
    end
    local addHeight = math.max(maxPros-1, 0)*30
    self.addHeight = addHeight
end

function MailExtraMVPNode:onClickArmyRank(pSender)
    -- 点击输出排行
    local tag = pSender:getTag()
    local isAtk = self.isAtk
    if tonumber(tag) == 2 then
        isAtk = not isAtk
    end
    local view = Drequire('game.Mail.extra.MailExtraArmys'):create(self.mailInfo, isAtk)
    PopupViewController:addPopupView(view)
end

function MailExtraMVPNode:onClickProsRules( pSender )
    -- 最有价值的属性描述
    local tag = pSender:getTag()
    local isAtk = self.isAtk
    if tonumber(tag) == 2 then
        isAtk = not isAtk
    end
    local view = Drequire('game.Mail.extra.MailExtraProps'):create(self.mailInfo, isAtk)
    PopupViewController:addPopupView(view)
end

function MailExtraMVPNode:getHeight()
    return self:getContentSize().height+self.addHeight
end

function MailExtraMVPNode:resetArmy()
    -- 重新设置army
    if self.m_resetArmy then
        return
    end
    self.m_resetArmy = true

    self.control:getExtraKillFirst(self.m_uid, self.isAtk, function (data)
        for i,v in ipairs(data) do
            local info = v
            local userInfo = self.control:getUserInfoByUid(self.m_uid, info.uid)
            local race = userInfo and atoi(userInfo.race) or 1 --文明
            local armyId = info.army_id
            local armName = ArmyController:call("getArmyNameById", armyId, race)
            local armIcon = ArmyController:call("getArmyIconById", armyId, race)
            local armLevel = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"level")
            local armIcon1 = string.format("Roman_%s.png", armLevel)
            local star = tonumber(info.army_star) or ArmyController:call('getStarlvById', armyId)
            local iconNode = SoldierIconCell:call("create", armIcon, 70, armyId, true, star)
            local armyIcon =  self["m_armyIcon" .. i]
            armyIcon:removeAllChildren()
            armyIcon:addChild(iconNode)
            local armyName = self["m_armyName" .. i]
            local bgArmyName = self["m_bgArmyName" .. i]
            -- 等级
            if string.isNilOrEmpty(armIcon1) then
                armyName:setString(armName)
            else
                local spr = CCLoadSprite:createSprite(armIcon1)
                spr:setPositionY(-30)
                bgArmyName:setVisible(false)
                armyIcon:addChild(spr)
            end
        end
    end)
end

function MailExtraMVPNode:onGetExtraInfo(extInfo)
    local uid = extInfo.uid
    if uid ~=self.m_uid then
        return
    end
    self:resetArmy()
end

function MailExtraMVPNode:onEnter()
    gNotifierCenter:listen(Events.MailExtraGetExtraInfo, self.onGetExtraInfo, self)
    self:addGraphicNode()
end

function MailExtraMVPNode:onExit()
    gNotifierCenter:ignore(Events.MailExtraGetExtraInfo, self.onGetExtraInfo, self)
end

return MailExtraMVPNode