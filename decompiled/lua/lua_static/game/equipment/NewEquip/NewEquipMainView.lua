
NewEquipMainView = class("NewEquipMainView", function() return PopupBaseView:call("create") end)
NewEquipMainView.__index = NewEquipMainView

function NewEquipMainView:create()
    local ret = NewEquipMainView.new()
    Drequire("game.equipment.NewEquip.NewEquipMainView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function NewEquipMainView:initView()
	if FunOpenController:isUnlock("fun_forging", true) == false then
		return false
	end
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    CCLoadSprite:call("loadDynamicResourceByName", "medal") 
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)

    self.ui.m_barNode:setVisible(false)
    self.ui.m_equip6Label:setString(getLang("161026"))
    self.ui.m_equip5Label:setString(getLang("119019"))
    self.ui.m_equip4Label:setString(getLang("119018"))
    self.ui.m_equip3Label:setString(getLang("119017"))
    self.ui.m_equip2Label:setString(getLang("119016"))
    self.ui.m_equip1Label:setString(getLang("119015"))
    self.ui.m_equip0Label:setString(getLang("119014"))
    self.ui.m_recastLabel:setString(getLang("221037"))
    self.ui.m_titleTxt:setString(getLang("119027"))
    self.ui.m_aniNode:setVisible(false)
    self.ui.m_msgLabel:setString(getLang("119010"))
    -- self.ui.m_site6Node:CCLoadSprite:call("createSprite", tostring("medal_20.png"))
    local bgIcon = CCLoadSprite:call("createSprite", "medal_20.png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    if not CCCommonUtilsForLua:isFunOpenByKey("equipment_reforge") and FunOpenController:isShow("fun_reforge") then 
        self.ui.m_recastSprite:setVisible(false)
        self.ui.m_recastLabel:setVisible(false)
        -- CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_recastSprite, true)
    end
    -- local bgIcon = CCLoadSprite:call("createSprite", tostring("medal_20.png"))
    
    if CCCommonUtilsForLua:isFunOpenByKey("equipment_transfer_strgth") and FunOpenController:isShow("fun_enhanceTran") then
        self.ui.m_DMSprite:setVisible(true)
        self.ui.m_DMLabel:setVisible(true)
        self.ui.m_DMLabel:setString(getLang("10200262"))  -- 10200262=强化转移
    else
        self.ui.m_DMSprite:setVisible(false)
        self.ui.m_DMLabel:setVisible(false)
    end

    if CCCommonUtilsForLua:isFunOpenByKey("equipment_smelt") and FunOpenController:isShow("fun_meltingFurnace") then
        -- 增加红点
        local hasOpened = cc.UserDefault:getInstance():getBoolForKey("EquipmentSmeltView_Open", false)
        self.ui.m_smeltRedSprite:setVisible(not hasOpened)
        self.ui.m_smeltSprite:setVisible(true)
        self.ui.m_smeltLabel:setVisible(true)
    else
        self.ui.m_smeltSprite:setVisible(false)
        self.ui.m_smeltLabel:setVisible(false)
        self.ui.m_smeltRedSprite:setVisible(false)
    end

    self.ui.m_pNode6:addChild(bgIcon)

    if not GlobalDataCtr.checkIsGreenServer() then
        -- 黑曜石入口
        self.ui.m_nodeStone:setVisible(true)
        local frame = CCLoadSprite:call("loadResource", "retrofit_stone_10.png")
        if frame then
            self.ui.m_stoneSprite:setSpriteFrame(frame)
        end
    end
    return true;
end


function NewEquipMainView:onTouchBegan(x, y)
    -- local tbl = {1,1,1,1,1,1}
    -- local view = Drequire("game.equipment.NewEquip.NewEquipDrawView"):create(tbl)
    -- PopupViewController:addPopupView(view)

    return true
end
function NewEquipMainView:onTouchEnded(x, y)
    CCSafeNotificationCenter:postNotification("guide_index_change", CCString:create("FR1_1"))
    if self.ui.m_recastSprite:isVisible(true) and isTouchInside(self.ui.m_recastSprite, x, y) and FunOpenController:isUnlock("fun_reforge", true) then
        if CCCommonUtilsForLua:isFunOpenByKey("equipment_reforge") then 
            local dict1 = CCDictionary:create()
            dict1:setObject(CCString:create("EquipmentBagView"), "name")
            dict1:setObject(CCBool:create(true), "isFromWorkshop")
            LuaController:call("openPopViewInLua", dict1)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        end
    elseif self.ui.m_DMSprite:isVisible(true) and isTouchInside(self.ui.m_DMSprite, x, y) then
        self:onClickDetailMove()
    elseif self.ui.m_smeltSprite:isVisible() and isTouchInside(self.ui.m_smeltSprite, x, y) then
        self:onClickSmeltMove()
    elseif self.ui.m_nodeStone:isVisible() and isTouchInside(self.ui.m_stoneSprite, x, y) then
        self:onClickStone()
    end
end

function NewEquipMainView:onClickStone()
    -- 黑曜石
    local view = Drequire("game.equipment.SuitStoneView_v2021"):create(itemId)
    PopupViewController:addPopupInView(view)
end

function NewEquipMainView:onClickDetailMove()
    if isCrossServerNow() then
		LuaController:flyHint("", "", getLang("115869"))   --115869=跨服战场中无法使用此功能
		return
    end
    
    local view = Drequire('game.equipment.EquipmentDetailMove.EquipmentDetailMove'):create()
    PopupViewController:addPopupInView(view)
end

function NewEquipMainView:onClickSmeltMove()
    if isCrossServerNow() then
		LuaController:flyHint("", "", getLang("115869"))   --115869=跨服战场中无法使用此功能
		return
    end
    
    local hasOpened = cc.UserDefault:getInstance():getBoolForKey("EquipmentSmeltView_Open", false)
    if not hasOpened then
        cc.UserDefault:getInstance():setBoolForKey("EquipmentSmeltView_Open", true)
    end
    -- 新增装备熔炼
    local view = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltView"):create()
    PopupViewController:addPopupInView(view)
end

function NewEquipMainView:onEnter()
    UIComponent:call("showPopupView", 1)
    if CCCommonUtilsForLua:isFunOpenByKey("equipment_smelt") then
        local hasOpened = cc.UserDefault:getInstance():getBoolForKey("EquipmentSmeltView_Open", false)
        self.ui.m_smeltRedSprite:setVisible(not hasOpened)
    end
end

function NewEquipMainView:onExit()
end

function NewEquipMainView:getGuideNode( _key )
    return self.ui.m_guideNode
end

function NewEquipMainView:onClickSite0Btn(  )
    self:onClickSiteBtn(equipBuildType.EquipSingleWeapon)
end

function NewEquipMainView:onClickSite1Btn(  )
    self:onClickSiteBtn(equipBuildType.EquipSingleHelmet)
end

function NewEquipMainView:onClickSite2Btn(  )
    self:onClickSiteBtn(equipBuildType.EquipSingleCloth)
end

function NewEquipMainView:onClickSite3Btn(  )
    self:onClickSiteBtn(equipBuildType.EquipSingleTrousers)
end

function NewEquipMainView:onClickSite4Btn(  )
    self:onClickSiteBtn(equipBuildType.EquipSingleShoes)
end

function NewEquipMainView:onClickSite5Btn(  )
    self:onClickSiteBtn(equipBuildType.EquipSingleRing)
end

function NewEquipMainView:onClickSite6Btn(  )
    self:onClickSiteBtn(equipBuildType.EquipSuitReform)
end

function NewEquipMainView:onClickSiteBtn( equipType )
    if tonumber(equipType) >= 0 and tonumber(equipType) <= 5 then
        local view = Drequire("game.equipment.NewEquip.NewEquipListView"):create(equipType)
        PopupViewController:addPopupInView(view)
    else
        if isFunOpenByKey("EquipmentAndObsidian_v2021") then
            local view = Drequire("game.equipment.NewEquip.NewSuitListView_v2021"):create()
            PopupViewController:addPopupInView(view)
        else
            local view = Drequire("game.equipment.NewEquip.NewSuitListView"):create()
            PopupViewController:addPopupInView(view)
        end
    end
end

function NewEquipMainView:onInfoClick()
    LuaController:call("showFAQ","45282")
end

function NewEquipMainView:refreshView(  )
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    self.ui.m_resNumLabel:setString(CC_ITOA_K(resourceInfo:getProperty("lMoney")))
end

return NewEquipMainView