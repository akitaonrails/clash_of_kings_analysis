-- @Author: yanwei
-- @Date: 2022-07-12 16:41:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-12 16:41:08
-- 战报最佳、最差兵种 item
local MailExtraArmysItem = class('MailExtraArmysItem', cc.Node)
local MailExtraManager = require('game.Mail.extra.MailExtraManager')

function MailExtraArmysItem:create(mailInfo)
    local item = MailExtraArmysItem.new()
    CCBLoadFile('MailExtraArmysItem', item)
    item:initView(mailInfo)
    return item
end

function MailExtraArmysItem:initView(mailInfo)
    self.control = MailExtraManager:getInstance()
    self.m_mailInfo = mailInfo
    self.m_uid = mailInfo:getProperty('uid')
    self.m_btnRestraint:setSwallowsTouches(false)
end

function MailExtraArmysItem:refreshItem(info, idx, enemyId)
    self.m_info = info
    self.m_idx = idx
    self.m_enemy = enemyId
    self:refreshArmy()
    self.m_lblNum:setString(CC_CMDITOA(info.count))
    --克制
    local armyId = info.army_id
    local res = self.control:getRestraintBySoldierId(enemyId, armyId)
    self.m_restraint = res
    self.m_sprRestraint:setVisible(false)
    if not string.isNilOrEmpty(res) then
        self.m_sprRestraint:setVisible(true)
        local img = 'mailextra_icon_02'
        if res == '1' then
            img = 'mailextra_icon_01'
        end
        self.m_sprRestraint:setSpriteFrame(CCLoadSprite:loadResource(img..'.png'))
    end
    local arm = CCCommonUtilsForLua:getPropByIdGroup('arms', armyId, "arm")
    local icon = self.control:getArmyIconByType(arm)
    self.m_sprArmyType:setSpriteFrame(CCLoadSprite:loadResource(icon..'.png'))
end

function MailExtraArmysItem:refreshArmy()
    --最佳兵种
    local userInfo = self.control:getUserInfoByUid(self.m_uid, self.m_info.uid)
    local race = userInfo and atoi(userInfo.race) or 1 --文明
    local armyId = self.m_info.army_id
    local armName = ArmyController:call("getArmyNameById", armyId, race)
    local armIcon = ArmyController:call("getArmyIconById", armyId, race)
    local armLevel = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"level")
    local armIcon1 = string.format("Roman_%s.png", armLevel)
    local star = tonumber(self.m_info.army_star) or ArmyController:call('getStarlvById', armyId)
    local iconNode = SoldierIconCell:call("create", armIcon, 70, armyId, true, star)
    self.m_armyIcon:removeAllChildren()
    self.m_armyIcon:addChild(iconNode)
    -- 等级
    if string.isNilOrEmpty(armIcon1) then
        self.m_armyName:setString(armName)
    else
        local spr = CCLoadSprite:createSprite(armIcon1)
        spr:setPositionY(-30)
        self.m_bgArmyName:setVisible(false)
        self.m_armyIcon:addChild(spr)
    end
end

function MailExtraArmysItem:onClickRestraint()
    local res = self.m_restraint
    if string.isNilOrEmpty(res) then
        return
    end
    local dialog = ""--getLang('52441233') --52441233=无克制
    if not string.isNilOrEmpty(res) then
        if res == '1' then
            dialog = getLang('52441231')--52441231=克制
        else
            dialog = getLang('52441232')--52441232=被克制
        end
    end
    CCCommonUtilsForLua:call("flyHint", "", "", dialog)
end

return MailExtraArmysItem