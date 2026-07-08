local DragonInfoCell_New = class("DragonInfoCell_New", function()
        return cc.Layer:create()
    end
)
DragonInfoCell_New.__index = DragonInfoCell_New

local Drequire = Drequire
------------------------------------------ DragonInfoCell_New Start --------------------------------------------

function DragonInfoCell_New:create(idx)
	local view = DragonInfoCell_New.new()
    Drequire("game.NewDragon.DragonInfoCell_New_ui"):create(view)
  	return view
end

function DragonInfoCell_New:refreshCell(info, idx)
    MyPrint("DragonInfoCell_New:refreshCell")
    local dragonInfo = DragonController:call("getDragonInfoByUuid", info.uuid)
    if dragonInfo == nil then
        return
    end
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_upgrade_interface_switch") then
        self.ui.m_nameLabel:setColor(cc.c3b(147, 147, 147))
        self.ui.m_valueLabel:setColor(cc.c3b(147, 147, 147))
        self.ui.m_needValueLabel:setColor(cc.c3b(147, 147, 147))
        self.ui.m_reductRate:setColor(cc.c3b(124, 187, 148))
    end




    self.info = info
    self.idx = idx
    local dragonExp = dragonInfo:call("getExp")
    self.ui.m_getBtn:setVisible(false)
    local curValue = 0
    local needValue = info.value
    self.ui.m_reductRate:setVisible(false)
    if info.itemType == 0 then --经验
        local spr = CCLoadSprite:call("createSprite", "icon_exp.png")
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 44)
        self.ui.m_picNode:removeAllChildren()
        self.ui.m_picNode:addChild(spr)

        self.ui.m_nameLabel:setString("EXP")
        curValue = dragonExp
        local strV = "/" .. CC_ITOA_K(needValue)
        self.ui.m_needValueLabel:setString(strV)

    elseif info.itemType == 1 then --道具
        local toolInfo = ToolController:call("getToolInfoByIdForLua", info.itemId)
        if toolInfo == nil then
            return
        end
        self.itemId = info.itemId
        self.ui.m_nameLabel:setString(toolInfo:call("getName"))
        curValue = toolInfo:call("getCNT")

        self.ui.m_picNode:removeAllChildren()
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(info.itemId), self.ui.m_picNode, CCSize(44, 44))

        local effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 2381)
        if effectNum > 0 then
            needValue = math.floor(needValue * (100 - effectNum)/100)
        end
        local beEnough = true
        if curValue < needValue then
            self.ui.m_getBtn:setVisible(true)
            beEnough = false
        end

        if effectNum > 0 then
            local strV = "/" .. CC_ITOA_K(info.value)
            self.ui.m_needValueLabel:setString(strV)
            setLabelReduce(self.ui.m_needValueLabel, 2, needValue, beEnough, true)
            self.ui.m_reductRate:setVisible(true)
            local lblSize = self.ui.m_needValueLabel:getContentSize()
            self.ui.m_reductRate:setPositionX(self.ui.m_needValueLabel:getPositionX() + lblSize.width + 10)
            self.ui.m_reductRate:setString("-"..effectNum.."%")
        else
            local strV = "/" .. CC_ITOA_K(needValue)
            self.ui.m_needValueLabel:setString(strV)
        end
        
    end

    -- local str = CC_ITOA_K(curValue).."/"..CC_ITOA_K(needValue)
    local str = CC_ITOA_K(curValue)
    self.ui.m_valueLabel:setString(str)
    if curValue < needValue then
        self.ui.m_nameLabel:setColor(cc.c3b(215, 0, 0))
        self.ui.m_valueLabel:setColor(cc.c3b(215, 0, 0))
        self.ui.m_noSprite:setVisible(true)
        self.ui.m_yesSprite:setVisible(false)
        -- self.ui.m_needValueLabel:setColor(cc.c3b(215, 0, 0))
    else

        if CCCommonUtilsForLua:isFunOpenByKey("dragon_upgrade_interface_switch") then
            self.ui.m_nameLabel:setColor(cc.c3b(147, 147, 147))
            self.ui.m_valueLabel:setColor(cc.c3b(147, 147, 147))
            self.ui.m_reductRate:setColor(cc.c3b(124, 187, 148))
        else
             self.ui.m_nameLabel:setColor(cc.c3b(233, 194, 126))
            -- self.ui.m_valueLabel:setColor(cc.c3b(233, 194, 126))
            self.ui.m_valueLabel:setColor(cc.c3b(0, 215, 0))
            -- self.ui.m_needValueLabel:setColor(cc.c3b(0, 215, 0))
            
        end
        self.ui.m_noSprite:setVisible(false)
        self.ui.m_yesSprite:setVisible(true)
    end
end

function DragonInfoCell_New:onClickGet()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.itemId, nil, "DragonInfo_New")
    PopupViewController:call("addPopupView", view)
end

function DragonInfoCell_New:onEnter()
    if self.info and self.idx then
        self:refreshCell(self.info, self.idx)
    end
end

function DragonInfoCell_New:onExit()
end

return DragonInfoCell_New







