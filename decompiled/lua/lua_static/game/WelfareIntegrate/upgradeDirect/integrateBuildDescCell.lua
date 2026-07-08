local integrateBuildDescCell = class("integrateBuildDescCell", cc.Layer)

local s_line_tag = 666

function integrateBuildDescCell:ctor(info, idx)
    self.freeLabel1 = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0, 0))
    self.freeLabel2 = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0, 0))
    self.freeLabel3 = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0, 0))
    self:addChild(self.freeLabel1)
    self:addChild(self.freeLabel2)
    self:addChild(self.freeLabel3)

    self:refreshCell(info, idx)
end

function integrateBuildDescCell:refreshCell(info, idx)
    self.info = info
    self:removeChildByTag(s_line_tag)

    if info.desc then
        self:refreshDesc()
    elseif info.title then
        self:refreshTitle()
    else
        self:refreshBuilding()
    end
end

function integrateBuildDescCell:refreshDesc()
    self.freeLabel1:setVisible(true)
    self.freeLabel2:setVisible(false)
    self.freeLabel3:setVisible(false)
    self.freeLabel1:setPosition(20, 18)
    self.freeLabel1:setAnchorPoint(ccp(0, 0))
    self.freeLabel1:setSystemFontSize(18)
    self.freeLabel1:setDimensions(560, self.info.height)
    self.freeLabel1:setString(self.info.desc)
    self.freeLabel1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.freeLabel1:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
end

function integrateBuildDescCell:refreshTitle()
    self.freeLabel1:setVisible(true)
    self.freeLabel2:setVisible(true)
    self.freeLabel3:setVisible(true)

    self.freeLabel1:setDimensions(0, 0)
    self.freeLabel2:setDimensions(0, 0)
    self.freeLabel3:setDimensions(0, 0)
    self.freeLabel1:setAnchorPoint(ccp(0.5, 0.5))

    self.freeLabel1:setSystemFontSize(20)
    self.freeLabel2:setSystemFontSize(20)
    self.freeLabel3:setSystemFontSize(20)

    self.freeLabel1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    self.freeLabel1:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)

    self.freeLabel1:setPosition(128, 19)
    self.freeLabel2:setPosition(300, 19)
    self.freeLabel3:setPosition(472, 19)
    self.freeLabel1:setColor(cc.c3b(236, 220, 170))
    self.freeLabel2:setColor(cc.c3b(236, 220, 170))
    self.freeLabel3:setColor(cc.c3b(236, 220, 170))

    self.freeLabel1:setString(getLang(self.info.title[1]))
    self.freeLabel2:setString(getLang(self.info.title[2]))
    self.freeLabel3:setString(getLang(self.info.title[3]))

    local line = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png")
    line:setPreferredSize(cc.size(600, 4))
    line:setAnchorPoint(ccp(0, 0.5))
    line:setPositionY(38)
    line:setTag(s_line_tag)
    self:addChild(line)
end

function integrateBuildDescCell:refreshBuilding()
    self.freeLabel1:setVisible(true)
    self.freeLabel2:setVisible(true)
    self.freeLabel3:setVisible(true)

    self.freeLabel1:setDimensions(0, 0)
    self.freeLabel2:setDimensions(0, 0)
    self.freeLabel3:setDimensions(0, 0)
    self.freeLabel1:setAnchorPoint(ccp(0.5, 0.5))

    self.freeLabel1:setSystemFontSize(18)
    self.freeLabel2:setSystemFontSize(18)
    self.freeLabel3:setSystemFontSize(18)

    self.freeLabel1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    self.freeLabel1:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)

    self.freeLabel1:setPosition(128, 19)
    self.freeLabel2:setPosition(300, 19)
    self.freeLabel3:setPosition(472, 19)

    self.freeLabel1:setColor(cc.c3b(255, 255, 255))
    self.freeLabel2:setColor(cc.c3b(255, 255, 255))
    self.freeLabel3:setColor(cc.c3b(255, 255, 255))

    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "building", self.info.building, "name")
    self.freeLabel1:setString(getLang(name))

    local level = atoi(self.info.level)
    if level > 30 then
        local str = string.join("", getLang("160001"), tostring(level - 30))
        local pro = atoi(self.info.pro)
        if pro > 0 then
            str = string.join("", str, " (", string.format("%d%%", pro), ")")
        end
        self.freeLabel2:setString(str)
    else
        self.freeLabel2:setString(self.info.level)
    end

    self.freeLabel3:setString(self.info.num)
end

return integrateBuildDescCell