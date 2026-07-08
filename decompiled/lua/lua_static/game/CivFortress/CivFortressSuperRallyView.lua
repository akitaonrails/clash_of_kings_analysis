local CivFortressSuperRallyView = class("CivFortressSuperRallyView", function()
    return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()

function CivFortressSuperRallyView:create(cityIndex)
    local view = CivFortressSuperRallyView.new()
    Drequire("game.CivFortress.CivFortressSuperRallyView_ui"):create(view, 0)
    if view:initView(cityIndex) == false then
        return nil
    end
    return view
end

function CivFortressSuperRallyView:initView(cityIndex)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.cityIndex = cityIndex
    self.isPercentRally = cc.UserDefault:getInstance():getIntegerForKey("isPercentRally", 0)

    self:setHDPanelFlag(true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByName", "diy_mass_face");

    self.ui.m_infoTxt:setString(getLang("115132"));
    self.ui.m_descTxt:setString(getLang("650256"))

    self.ui.m_nomalBgNode:setVisible(false)
    self.ui.m_rallyBgNode:setVisible(true)
    self.ui.m_diyRallyNode:setVisible(true)
    self.ui.m_diyHelp:setVisible(true)

    self:refreshView()

    return true
end

function CivFortressSuperRallyView:onEnter()
    
end

function CivFortressSuperRallyView:onExit()
    
end

function CivFortressSuperRallyView:getRallyTime()
    local rallyTimeMinutes = {
        5, 15, 30, 60
    }
    return rallyTimeMinutes
end

function CivFortressSuperRallyView:refreshView()
    local rallyTimeMinutes = self:getRallyTime()

    -- self.ui.m_superRallySp:setSpriteFrame(CCLoadSprite:call("loadResource", "common1_superRally.png"))

    local mul = 1.0 - CCCommonUtilsForLua:call("getEffectValueByNum", 240) / 100
    if mul <= 0 then
        mul = 1
    end
    local sub = CCCommonUtilsForLua:call("getEffectValueByNum", 416)
    for k, v in pairs(rallyTimeMinutes) do
        local timeStr
        if sub and sub ~= 0 then
            timeStr = string.format("%.2f", math.round((v * mul - sub) * 100) / 100)
        else
            timeStr = "" .. v * mul
        end
        timeStr = timeStr..getLang("115133")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btn"..k], timeStr)
    end

    self:onBtnEnable(true)
    -- if self:getToolEnough() and last ~= total then
    --     self:onBtnEnable(true)
    -- else
    --     self:onBtnEnable(false)
    -- end
    self:refreshPercentRallyState()
   
    self:refreshSuperCampDesc()

end
  --6级超级营地 显示消耗次数
function CivFortressSuperRallyView:refreshSuperCampDesc()
    -- body
   local cityInfo = WorldController:call('getCityInfoByIndex',  self.cityIndex)
   if nil == cityInfo then
       return 
   end
   local luamap = cityInfo:call("getLuaMap")
   if not luamap.level then return end
   local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "super_camp_reward", "k2") 
   local isSpecial = luamap.level == k2
   self.ui.m_lbdescSP:setVisible(isSpecial)
   if isSpecial then
     self.ui.m_lbdescSP:setString(getLang("671418",luamap.attack_num or 0))
   end
  
end
function CivFortressSuperRallyView:switchPercentRallyState()
    if self.isPercentRally ~= 0 then
        self.isPercentRally = 0
    else
        self.isPercentRally = 1
    end
    self:refreshPercentRallyState()
    cc.UserDefault:getInstance():setIntegerForKey("isPercentRally", self.isPercentRally)
    cc.UserDefault:getInstance():flush()
end

function CivFortressSuperRallyView:refreshPercentRallyState()
    local frame
    local words
    if self.isPercentRally == 0 then
        frame = CCLoadSprite:call("getSF", "diy_mass_on.png")
        words = getLang("9441275")
    else
        frame = CCLoadSprite:call("getSF", "diy_mass_off.png")
        words = getLang("9441274")
    end

    if frame then
        self.ui.m_diyRallySp:setSpriteFrame(frame)
    end
    self.ui.m_diyRallyLb:setString(words)
end

function CivFortressSuperRallyView:onBtnEnable(able)
    for i = 1, 4 do
        self.ui["m_btn"..i]:setEnabled(able and true or false)
        CCCommonUtilsForLua:call("setButtonSprite", self["btn"..i], able and "but_blue.png" or "Btn_grey.png")
    end
end

function CivFortressSuperRallyView:onTouchBegan(x, y)
    self.touchToRemove = nil
    if not touchInside(self.ui.m_viewBg, x, y) then
        self.touchToRemove = 1
        return true
    elseif touchInside(self.ui.m_percentRallyBg, x, y) then
        return true
    end
end

function CivFortressSuperRallyView:onTouchEnded(x, y)
    if self.touchToRemove == 1 and not touchInside(self.ui.m_viewBg, x, y) then
		PopupViewController:call("removePopupView", self)
    end
    if touchInside(self.ui.m_percentRallyBg, x, y) then
        self:switchPercentRallyState()
    end
end

function CivFortressSuperRallyView:onClickBtn1()
    self:doMarchDeploy(1)
end

function CivFortressSuperRallyView:onClickBtn2()
    self:doMarchDeploy(2)
end

function CivFortressSuperRallyView:onClickBtn3()
    self:doMarchDeploy(3)
end

function CivFortressSuperRallyView:onClickBtn4()
    self:doMarchDeploy(4)
end

function CivFortressSuperRallyView:onClickBtnDiyHelp()
    local view = TipsView:call("create", getLang("9441279"), 0)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function CivFortressSuperRallyView:doMarchDeploy(idx)
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, 4, idx, "", 0, 1.0, 1, false, 0, self.isPercentRally)
    PopupViewController:call("removePopupView", self)
end

-- function CivFortressSuperRallyView:getToolEnough()
--     local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_costItemId))
--     local num = tinfo:call("getCNT")
--     if num > self.m_costItemCount then
--         return true
--     else
--         return false
--     end
    
-- end

return CivFortressSuperRallyView