-- 新海域buff cell
local SW_KingTaskBuffCell = class("SW_KingTaskBuffCell", function() return cc.Layer:create() end)

function SW_KingTaskBuffCell:create()
    local view = SW_KingTaskBuffCell.new()
    Drequire("game.seaWar.SW_KingTaskBuffCell_ui"):create(view)
    view:initCell()
    return view
end

function SW_KingTaskBuffCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SW_KingTaskBuffCell:refreshCell( data, idx )
    self.data = data
    self.type = data.type
    if data.type == 1 then
        self:setVisible(false)
        return 
    end
    self:setVisible(true)
    self.parent = data.parent
    local icon = data.icon .. ".png"
    local sf = utils.getSafeSpriteFrame(icon,"blankFrame.png")
    self.ui.m_boxClose:setSpriteFrame(sf)
    self.ui.m_topLabel:setString(CC_ITOA_K(atoi(data.target)))
    if atoi(data.curPro) >= atoi(data.target) then
        self.ui.m_bar:setScaleX(1)
    elseif atoi(data.curPro) < atoi(data.bottom) then
        self.ui.m_bar:setScaleX(0)
    else
        local percent = (atoi(data.curPro) - atoi(data.bottom)) / (atoi(data.target) - atoi(data.bottom))
        self.ui.m_bar:setScaleX(percent)
    end

    local str = ""
	if data.buff_type == "1" then
		str = str .. getLang(data.buff_dialog, string.format("%s%%", data.buff_num))
	else
		str = str .. getLang(data.buff_dialog, data.buff_num)
	end
    self.buffDes = str
end

function SW_KingTaskBuffCell:createDesNode(des)
    local node = cc.Node:create()
    node:setContentSize(cc.size(200, 100))

    local sprBg = CCLoadSprite:call("createScale9Sprite","Items_tips2.png");
    sprBg:setInsetBottom(10);
    sprBg:setInsetLeft(10);
    sprBg:setInsetRight(10);
    sprBg:setInsetTop(10);
    sprBg:setAnchorPoint(ccp(0.5,0.5));
    sprBg:setPosition(ccp(0, 0));
    sprBg:setContentSize(cc.size(200,100));
    node:addChild(sprBg)

    local lbl = cc.Label:createWithSystemFont(des, "Helvetica", 20, cc.size(0.0,0))
    lbl:setColor(cc.c3b(234,207,164))
    lbl:setDimensions(170, 0)
    lbl:setPosition(cc.p(5, 0))
    node:addChild(lbl)
    
    return node 
end

function SW_KingTaskBuffCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.type ~= 1 
    and (isTouchInsideVis(self.ui.m_touchNode, x, y)) then
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            if self.m_descNode then
                self.m_descNode:removeFromParent()
                self.m_descNode=nil 
            end
            -- self.m_descNode = CommonItemDescNode:call("create", "", "", false)
            self.m_descNode = self:createDesNode(self.buffDes)
            curView:addChild(self.m_descNode)
            local newPos = curView:convertToNodeSpace(cc.p(x, y))
            local winsize = cc.Director:getInstance():getIFWinSize()
            local contentSize = self.m_descNode:getContentSize()
            local posX = newPos.x
            local posY = newPos.y + contentSize.height * 0.5 + 10
            if posX < contentSize.width * 0.5 + 10 then
                posX = contentSize.width * 0.5 + 10
            elseif posX > winsize.width - (contentSize.width * 0.5 + 10) then
                posX = winsize.width - (contentSize.width * 0.5 + 10)
            end
            if posY > winsize.height - (contentSize.height * 0.5 + 10) then
                posY = winsize.height - (contentSize.height * 0.5 + 10)
            end
            -- self.m_descNode:call("setItemNameAndContent", "", self.desc)
            self.m_descNode:setPosition(posX, posY)
            self.m_descNode:setVisible(true)
        end
        return true
    end
    return false
end

function SW_KingTaskBuffCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
            if self.m_descNode then
                self.m_descNode:setVisible(false)
            end
        end
    end
end

function SW_KingTaskBuffCell:onTouchEnded(x, y)
    if self.touchMoved then
        return 
    end
    if self.m_descNode then
        self.m_descNode:setVisible(false)
    end
end

return SW_KingTaskBuffCell