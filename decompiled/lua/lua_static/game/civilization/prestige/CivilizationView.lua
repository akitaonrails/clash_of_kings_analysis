CivilizationView = class("CivilizationView", function() return PopupBaseView:call("create") end)
CivilizationView.__index = CivilizationView
---------------------------信息 Start ---------------------------
CivilizationCmd = class("CivilizationCmd", LuaCommandBase)
function CivilizationCmd.create()
    local ret = CivilizationCmd.new()
    ret:initWithName("civilization.prestige.info")
    return ret
end

function CivilizationCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("Civilization_Info_Refresh",params)
    return true
end
--------------------------- 信息 End ---------------------------

function CivilizationView:create()
    local ret = CivilizationView.new()
    Drequire("game.civilization.prestige.CivilizationView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function CivilizationView:initView()
	if FunOpenController:isUnlock("fun_popularity", true) == false then
		return false
	end
    CCLoadSprite:call("doResourceByCommonIndex",105, true);
    CCLoadSprite:call("doResourceByCommonIndex",520, true);
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_shopButton, getLang("190368"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_donateButton, getLang("190369"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_detailButton, getLang("190366"))
    self.ui.m_shopButton:setEnabled(false)
    self.ui.m_donateButton:setEnabled(false)
    self.ui.m_detailButton:setEnabled(false)
    self.ui.m_titleTxt:setString(getLang("190405"))
    local cmd = CivilizationCmd.create()
    cmd:send()
    self.ui.m_listTableView:setBounceable(false)

    self.guideKey = ""
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    return true;
end

function CivilizationView:getGuideNode(key)
    if key == "Civilization_guide1" or key == "Civilization_guide2" or key == "Civilization_guide3" then
        local civilCell = self.ui.m_listTableView:cellAtIndex(0)
        if civilCell and  civilCell.getGuideNode then
            return civilCell:getGuideNode(key)
        end
        return nil
    elseif key == "Civilization_guide4" then
        self.guideKey = key
        if CCCommonUtilsForLua:isIosAndroidPad() then
            return self.ui.m_guideNode44
        else
            return self.ui.m_guideNode4
        end
    end
    return nil
end

function CivilizationView:onTouchBegan(x, y)
    if self.guideKey ~= "" then
        if CCCommonUtilsForLua:isIosAndroidPad() then
            if touchInside(self.ui.m_guideNode44, x, y) then
                return true
            end
        else
            if touchInside(self.ui.m_guideNode4, x, y) then
                return true
            end
        end
    end
    return true
end
function CivilizationView:onTouchEnded(x, y)
    if self.guideKey ~= "" then
        if touchInside(self.ui.m_guideNode44, x, y) then
            CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create(self.guideKey))
            return
        end
    end
end

function CivilizationView:getDataBack( ref )
    local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    if dict.civilizationValueLimit then
        CivilizationController:setCivilizationValueLimit(tonumber(dict.civilizationValueLimit))
    end
    if dict.civilization_score and dict.civilization_score ~= "" then
        CivilizationController:setCivilizationScore(tonumber(dict.civilization_score))
    end
    self.m_data = {}
    table.insert(self.m_data , 0)
    local curType = CivilizationController:getCivilizationType()
    for k,v in pairs(dict.prestiges) do
        local civType = tonumber(v.civilization_type)
        if civType ~= curType 
            and (civType ~= 4 or CCCommonUtilsForLua:isFunOpenByKey("china_civilization"))
            then
            table.insert(self.m_data , v)
        end
    end
    self.ui:setTableViewDataSource("m_listTableView", self.m_data)
    self.ui.m_shopButton:setEnabled(true)
    self.ui.m_donateButton:setEnabled(true)
    self.ui.m_detailButton:setEnabled(true)
    
end
function CivilizationView:onEnter()
    registerScriptObserver(self, self.getDataBack, "Civilization_Info_Refresh")
    UIComponent:call("showPopupView", 1)
end

function CivilizationView:onExit()
    unregisterScriptObserver(self, "Civilization_Info_Refresh")
end

function CivilizationView:onShopButtonClick(  )
    if self.guideKey ~= "" then
        CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create(self.guideKey))
        self.guideKey = ""
        return
    end
    
    local view = Drequire("game.civilization.prestige.CivilizationShopView").create()
    PopupViewController:addPopupInView(view)
end

function CivilizationView:onDonateButtonClick(  )
    if self.guideKey ~= "" then
        CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create(self.guideKey))
        self.guideKey = ""
        return
    end

    local CivilizationDonateView = Drequire("game.civilization.prestige.CivilizationDonateView")
    local view = CivilizationDonateView:create()
    PopupViewController:addPopupInView(view, true)
end

function CivilizationView:onDetailButtonClick(  )
    if self.guideKey ~= "" then
        CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create(self.guideKey))
        self.guideKey = ""
        return
    end

    local CivilizationDetailView = Drequire("game.civilization.prestige.CivilizationDetailView")
    local view = CivilizationDetailView:create()
    PopupViewController:addPopupInView(view, true)
end

function CivilizationView:onHelpButtonClick()
    LuaController:call("showFAQ","45269")
end

function CivilizationView:cellSizeForTable(tab, idx)
    if idx == 0 then
        return 640, 490 
    else
        return 640, 150 
    end
end
return CivilizationView