local SBFEMainView = class("SBFEMainView", PopupBaseView)

function SBFEMainView:create(page)
    local view = SBFEMainView.new(page)
    view.isPadScale = 1
    --ipad pro11适配
    local platForm = SysUtiliesInLua:call("getDevicePlatformInfo") 
    if "iPad Pro (11-inch)" == platForm then
        view.isPad = true
    end

    CCLoadSprite:call("loadDynamicResourceByName", "commercial_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_inner_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyCommercial_face")
    Drequire("game.SkyBattlefield.SBFEscort.ui.SBFEMainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SBFEMainView:ctor(page)
    self.m_page = page
end

function SBFEMainView:initView()
    if self.m_page == 1 then
        self:onClickMine()
    else
        self:onClickOther()
    end
    
    return true
end

function SBFEMainView:onEnter()
    registerScriptObserver(self, self.close, "SBFE_COMMERCIAL_RECEIVE")
    registerScriptObserver(self, self.close, "COMMERCIAL_JUMP")
end

function SBFEMainView:onExit()
    unregisterScriptObserver(self, "COMMERCIAL_JUMP")
    unregisterScriptObserver(self, "SBFE_COMMERCIAL_RECEIVE")
end

function SBFEMainView:close()
    self:call("closeSelf")
end

function SBFEMainView:onClickMine()
    self.ui.m_mineBtn:setEnabled(false)
    self.ui.m_otherBtn:setEnabled(true)

    if not self.minePage then
        local parentSize = self.ui.m_listNode:getContentSize()
        self.minePage = Drequire("game.SkyBattlefield.SBFEscort.ui.SBFEMinePage"):create(parentSize)
        self.ui.m_listNode:addChild(self.minePage)
    end

    self.minePage:setVisible(true)
    if self.otherPage then self.otherPage:setVisible(false) end
end

function SBFEMainView:onClickOther()
    -- local isInAlliance = GlobalData:call("getPlayerInfo"):call("isInAlliance")
    -- if not isInAlliance then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("106204"))
    --     self:onClickMine()
    --     return
    -- end

    self.ui.m_mineBtn:setEnabled(true)
    self.ui.m_otherBtn:setEnabled(false)

    if not self.otherPage then
        local parentSize = self.ui.m_listNode:getContentSize()
        self.otherPage = Drequire("game.SkyBattlefield.SBFEscort.ui.SBFEOtherPage"):create(parentSize)
        self.ui.m_listNode:addChild(self.otherPage)
    end

    self.otherPage:setVisible(true)
    if self.minePage then self.minePage:setVisible(false) end
end

function SBFEMainView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45310")
end

function SBFEMainView:getGuideNode(key)
    -- Dprint("SBFEMainView:getGuideNodeByKey", key)
    -- if key == "commercial_pick"     
    --     or key == "commercial_help"
    --     or key == "commercial_bless" 
    --     or key == "commercial_refresh" then
    --     if self.minePage then
    --         return self.minePage:getGuideNode(key)
    --     end
    -- elseif key == "commercial_jump" then
    --     if self.otherPage then
    --         return self.otherPage:getGuideNode(key)
    --     end
    -- end
end

return SBFEMainView