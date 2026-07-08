local MailBattleReportBossNode = class("MailBattleReportBossNode", cc.Layer)

function MailBattleReportBossNode:ctor(bossId)
    --技能名字
    self.sName = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", bossId, "sName")
    --技能图标
    self.sIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", bossId, "sIcon")
    --技能描述
    self.sDesc = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", bossId, "sDesc")
    
    self.width = 640
    self.height = 0

    self:generateNode()
end

function MailBattleReportBossNode:generateNode()
    local nameSlot = splitString(self.sName, "|")
    local iconSlot = splitString(self.sIcon, "|")
    local descSlot = splitString(self.sDesc, "|")

    if #nameSlot ~= #iconSlot then return end
    if #iconSlot ~= #descSlot then return end

    local count = #nameSlot
    local showData = {}

    for index = 1, count do
        if nameSlot[index] ~= "" then
            table.insert(showData, {
                name = nameSlot[index],
                icon = iconSlot[index],
                desc = descSlot[index],
            })
        end
    end
    
    for index = #showData, 1, -1 do
        local cell = Drequire("game.Mail.MailBattleReportBossCell").new(showData[index])
        cell:setPosition(0, self.height)
        self:addChild(cell)

        self.height = self.height + cell:getContentSize().height
    end

    self.height = self.height + 25

    local titleBg = CCLoadSprite:call("createScale9Sprite", "Mail_frame.png")
    titleBg:setPreferredSize(cc.size(640, 38))
    titleBg:setPositionY(self.height)
    titleBg:setAnchorPoint(ccp(0, 0.5))
    self:addChild(titleBg)

    local title = cc.Label:createWithSystemFont(getLang("52045511"), "Helvetica", 22, cc.size(0.0,0))
    title:setPosition(320, self.height)
    self:addChild(title)

    self.height = self.height + 8

    self:setContentSize(cc.size(self.width, self.height))
end

return MailBattleReportBossNode