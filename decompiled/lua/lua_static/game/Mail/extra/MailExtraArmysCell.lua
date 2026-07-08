-- @Author: yanwei
-- @Date: 2022-07-12 16:20:21
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-12 16:20:21
-- 战报最佳、最差兵种 cell
local MailExtraArmysCell = class('MailExtraArmysCell', cc.Layer)
local MailExtraManager = require('game.Mail.extra.MailExtraManager')

function MailExtraArmysCell:create(mailInfo)
    local cell = MailExtraArmysCell.new()
    CCBLoadFile('MailExtraArmysCell', cell)
    cell:initView(mailInfo)
    return cell
end

function MailExtraArmysCell:initView(mailInfo)
    self.m_item = nil
    self.m_mailInfo = mailInfo
    self.m_uid = mailInfo:getProperty('uid')
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.control = MailExtraManager:getInstance()
end

function MailExtraArmysCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.m_userInfo = self.control:getUserInfoByUid(self.m_uid, self.m_info.uid)

    self.m_nodeMain:setVisible(true)
    self.m_nodeItems:setVisible(false)
    self:setTouchEnabled(true)
    if not info.rank then
        self:setTouchEnabled(false)
        self.m_nodeMain:setVisible(false)
        self.m_nodeItems:setVisible(true)
        self:updateItems()
        return
    end
    -- cell
    self:refreshArmy()
    self.m_lblUserName:setString(self.m_userInfo and self.m_userInfo.name or '')
    self.m_lblNum:setString(CC_CMDITOA(info.count))

    local open = info.open
    local rotation = 90
    if open then
        rotation = -90
    end
    self.m_sprArrow:setRotation(rotation)
end

function MailExtraArmysCell:refreshArmy()
    --最佳兵种
    local race = self.m_userInfo and atoi(self.m_userInfo.race) or 1 --文明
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
    self.m_lblName:setString(armName)
end

function MailExtraArmysCell:updateItems()
    -- 刷新item
    if not self.m_item then 
        local MailExtraArmysItem = Drequire('game.Mail.extra.MailExtraArmysItem')
        self.m_item = MailExtraArmysItem:create(self.m_mailInfo)
        self.m_nodeItems:addChild(self.m_item)
    end
    self.m_item:refreshItem(self.m_info, self.m_idx, self.m_info.enemyId) 
end

function MailExtraArmysCell:onTouchBegan(x, y)
    if touchInside(self.m_nodeMain, x, y) then
        self.m_beginY = y
        return true
    end
    return false
end

function MailExtraArmysCell:onTouchMoved(x, y)
end

function MailExtraArmysCell:onTouchEnded(x, y)
    if self.m_beginY and math.abs(self.m_beginY-y) >= 30 then
        return
    end
    if touchInside(self.m_nodeMain, x, y) then
        self.m_info.open = not self.m_info.open
        gNotifierCenter:trigger(Events.MailExtraClickArmysItem)
    end
end


return MailExtraArmysCell