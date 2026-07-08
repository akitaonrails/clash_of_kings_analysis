local MailBattleReportBossCell = class("MailBattleReportBossCell", cc.Layer)

function MailBattleReportBossCell:ctor(data)
    self.name = data.name
    self.icon = data.icon
    self.desc = data.desc

    self:initSelf()
end

function MailBattleReportBossCell:initSelf()
    local bg = CCLoadSprite:call("createScale9Sprite", "Mail_frame17.png")
    bg:setOpacity(128)
    bg:setAnchorPoint(ccp(0, 0.5))
    bg:setPreferredSize(cc.size(640, 38))
    self:addChild(bg)

    local nameText = cc.Label:createWithSystemFont(getLang(self.name), "Helvetica", 22, cc.size(0.0,0))
    nameText:setPositionX(98)
    nameText:setAnchorPoint(ccp(0, 0.5))
    nameText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT )
    nameText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    nameText:setColor(cc.c3b(0, 0, 0))
    self:addChild(nameText)

    local iconBg = CCLoadSprite:call("createSprite", "Common666_new_iconBg_BG.png")
    iconBg:setPositionX(46)
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 88, true)
    self:addChild(iconBg)

    local iconPath = string.format("%s.png", self.icon)
    local icon = CCLoadSprite:call("createSprite", iconPath)
    icon:setPositionX(46)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 66, true)
    self:addChild(icon)

    local height = 5
    local descText = cc.Label:createWithSystemFont(getLang(self.desc), "Helvetica", 22, cc.size(0.0,0))
    descText:setPosition(98, height)
    descText:setAnchorPoint(ccp(0, 0))
    descText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT )
    descText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    descText:setColor(cc.c3b(0, 0, 0))
    self:addChild(descText) 

    height = height + descText:getContentSize().height
    height = height + 22

    bg:setPositionY(height)
    nameText:setPositionY(height)
    icon:setPositionY(height - 13)
    iconBg:setPositionY(height - 13)
    
    height = height + 30

    self:setContentSize(640, height)
end

return MailBattleReportBossCell