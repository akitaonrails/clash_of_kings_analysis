-------------------------------------------- NewSuitListCell Start --------------------------------------------
local NewSuitListCell = class("NewSuitListCell", function()
    return cc.Layer:create()
end)

function NewSuitListCell:create(idx)
    local ret = NewSuitListCell.new()
    Drequire("game.equipment.NewEquip.NewSuitListCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function NewSuitListCell:initView(idx )
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function NewSuitListCell:refreshCell(info , idx)
	self.m_data = info
    self.touchType = 0
    if self.m_data and self.m_data.suit_num1 then
        --icon
        local suitIcon = CCLoadSprite:call("createSprite", self.m_data.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        self.ui.m_iconNode:removeAllChildren()
        if suitIcon then
    	    self.ui.m_iconNode:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
        end
        --title
        self.ui.m_nameLabel:setString(getLang(self.m_data.group_name))
        self.ui.m_typeLabel:setString(getLang(self.m_data.group_type))
        self.ui.m_lvLabel:setString(getLang("102272" , self.m_data.equipLevel))
        --content
        self.ui.m_tipLabel1:setString(getLang("190002") .. "(2)" .. ":")
        self.ui.m_tipLabel2:setString(getLang("190002") .. "(4)" .. ":")
        self.ui.m_tipLabel3:setString(getLang("190002") .. "(6)" .. ":")
        self.ui.m_effectLabel1:setString(getLang(self.m_data.suit_show1))
        self.ui.m_effectLabel2:setString(getLang(self.m_data.suit_show2))
        self.ui.m_effectLabel3:setString(getLang(self.m_data.suit_show3))
        
        local para = string.split(self.m_data.suit_para1 , "|")
        if para and para[1] then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
            local effectNum = format1 .. self.m_data.suit_num1 .. format2
            self.ui.m_effNumLabel1:setString(effectNum)
        end
        para = string.split(self.m_data.suit_para2 , "|")
        if para and para[1] then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
            local effectNum = format1 .. self.m_data.suit_num2 .. format2
            self.ui.m_effNumLabel2:setString(effectNum)
        end
        para = string.split(self.m_data.suit_para3 , "|")
        if para and para[1] then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
            local effectNum = format1 .. self.m_data.suit_num3 .. format2
            self.ui.m_effNumLabel3:setString(effectNum)
        end
    end
    
    -- 增加英雄专属显示
    local exclusiveHero = atoi(self.m_data.exclusive_hero) ~= 0
    self.ui.m_pSuperiorLabel:setDimensions(110,0)
    self.ui.m_pSuperiorLabel:setSystemFontSize(10)
    self.ui.m_pSuperiorLabel:setLineBreakWithoutSpace(true)
    if tonumber(self.m_data.superior) == 0 or nil == self.m_data.superior then
        if exclusiveHero then
            self.ui.m_pSprite20:setVisible(true)
            self.ui.m_pSuperiorLabel:setVisible(true)
            self.ui.m_pSuperiorLabel:setString(string.format("(%s)", getLang("10200369")))
        else
            self.ui.m_pSprite20:setVisible(false)
            self.ui.m_pSuperiorLabel:setVisible(false)
        end
    else
        self.ui.m_pSprite20:setVisible(true)
        self.ui.m_pSuperiorLabel:setVisible(true)
        if exclusiveHero then
            self.ui.m_pSuperiorLabel:setString(string.format("%s(%s)", getLang("221029"), getLang("10200369")))
        else
            self.ui.m_pSuperiorLabel:setString(getLang("221029"))
        end
    end
end

function NewSuitListCell:onEnter()
end

function NewSuitListCell:onExit()
end

function NewSuitListCell:onTouchBegan(x, y)
    self.touchType = 0
    if (isTouchInside(self.ui.m_touchNode, x, y)) and self.m_data.node then
        local touchPos = self:getParent():getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_data.node:getBoundingBox()
        if cc.rectContainsPoint(rect, touchPos) == true then 
            self.m_startTouchPt = cc.p(x, y)
            self.touchType = 1
           return true
        end
    end
    return false
end

function NewSuitListCell:onTouchMoved(x, y)    
    if self.touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > 100 then
            self.touchType = 0
        end
    end
end

function NewSuitListCell:onTouchEnded(x, y)
    if self.touchType ~= 1 then
        return
    end
    local view = Drequire("game.equipment.NewEquip.NewSuitListView2"):create(self.m_data)
    PopupViewController:addPopupInView(view)
end

-------------------------------------------- NewSuitListCell End --------------------------------------------

return NewSuitListCell
