local DetailConfigCell = class("DetailConfigCell", cc.Layer)

local extraAddHeight = 60
local defaultShow = 4

function DetailConfigCell:create(data, attack)
    local cell = DetailConfigCell.new(data, attack)
    Drequire("game.Mail.DetailConfigCell_ui"):create(cell, 0)
    cell:initCell()
    return cell
end

function DetailConfigCell:ctor(data, attack)
    self.m_data = data
    self.attack = attack
end

function DetailConfigCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    local configId = self.m_data.id
    local nums = self.m_data.num
    
    local extraHeight = 0
    if #nums - defaultShow > 0 then extraHeight = math.ceil((#nums - defaultShow) / 2) * extraAddHeight end
    self.ui.m_titleNode:setPositionY(extraHeight)

    local size = self.ui.m_contentNode:getContentSize()
    self.ui.m_contentNode:setContentSize(size.width, size.height + extraHeight)

    local dyRes = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "dyRes")
    CCLoadSprite:call("loadDynamicResourceByName", dyRes)
    
    local mainIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "type_Icon")
    local mainTitle = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "type_Dialog")
    local descSwitch = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "des_switch")
    local icons = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "Icon")
    self.configType = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "type")
    
    local icon = CCLoadSprite:createSprite(mainIcon .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 88, true)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)
    self.ui.m_mainTitlle:setString(getLang(mainTitle))
    self.ui.m_info:setVisible(descSwitch == "1")

    self:addContent(nums, splitString(icons, "|"))
end

function DetailConfigCell:addContent(nums, icons)
    local count = #nums
    for index, num in ipairs(nums) do
        local icon = icons[index] or ""
        local iconSp = CCLoadSprite:createSprite(icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:setSpriteMaxSize(iconSp, 48)
        local x = (index % 2) == 1 and 0 or 210
        local y = 0
        if count > 2 then
            y = math.ceil((count - index + 1) / 2) * extraAddHeight - extraAddHeight / 2
        else
            y = 60
        end
        iconSp:setPosition(x, y)
        self.ui.m_contentNode:addChild(iconSp)

        local numTxt = cc.Label:createWithSystemFont(CC_CMDITOA(atoi(num)), "Helvetica", 22, cc.size(0.0,0))
        numTxt:setPosition(x + 40, y)
        numTxt:setAnchorPoint(ccp(0, 0.5))
        numTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        numTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
        if self.attack then
            numTxt:setColor(cc.c3b(112, 0, 0))
        else
            numTxt:setColor(cc.c3b(0, 0, 105))
        end
        self.ui.m_contentNode:addChild(numTxt)
    end
end

function DetailConfigCell:onEnter()

end

function DetailConfigCell:onExit()

end

function DetailConfigCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_info, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function DetailConfigCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    local view = Drequire("game.Mail.DetailDescView"):create(self.configType)
    PopupViewController:addPopupView(view)
end

return DetailConfigCell