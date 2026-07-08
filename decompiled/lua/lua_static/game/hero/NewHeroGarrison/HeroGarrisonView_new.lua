local HeroManager = require("game.hero.HeroManager")
HeroGarrisonView_new = class("HeroGarrisonView_new", function() return PopupBaseView:call("create") end)
HeroGarrisonView_new.__index = HeroGarrisonView_new
---------------------------信息 Start ---------------------------
HeroOfficeCmd = class("HeroOfficeCmd", LuaCommandBase)
function HeroOfficeCmd.create()
    local ret = HeroOfficeCmd.new()
    ret:initWithName("heroOffice.info")
    return ret
end

function HeroOfficeCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("HeroOfficeCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    local dict = dictToLuaTable(params)
    if dict == nil then
        return
    end
    CCSafeNotificationCenter:postNotification("HeroOffice_Info_Refresh",params)
    return true
end
--------------------------- 信息 End ---------------------------
local cellBaseHeight = 77
function HeroGarrisonView_new:create()

    -- local xmlData = CCCommonUtilsForLua:getGroupByKey("general_official")
    -- dump(xmlData, 'general_official')
    local ret = HeroGarrisonView_new.new()
    Drequire("game.hero.NewHeroGarrison.HeroGarrisonView_new_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function HeroGarrisonView_new:initView()
	if FunOpenController:isUnlock("fun_heroOfficer", true) == false then
		return false
	end
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

    CCLoadSprite:call("loadDynamicResourceByName", "HeroRecruit3_face")

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_topNode:setPositionY(Cocos_iPhoneXBottomSpace)
        local size = self.ui.m_topNode:getContentSize()
        local newSize = CCSize(size.width, size.height - Cocos_iPhoneXBottomSpace)
        self.ui.m_listNode:setViewSize(newSize)
	end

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
    self.ui.m_titleTxt:setString(getLang("169903"))
    HeroManager:updateOfficeUnlockPosNum()
    local cmd = HeroOfficeCmd.create()
    cmd:send()
    return true;
end

function HeroGarrisonView_new:onTouchBegan(x, y)

    return true
end
function HeroGarrisonView_new:onTouchEnded(x, y)

end

function HeroGarrisonView_new:getInfoBack(ref )
    local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    self.m_data = {}
    local heroOfficeData = HeroManager:refreshOfficeInfo(dict.heroOffice) or {}
    for k,v in pairs(heroOfficeData) do
        v.isTouchedCell = 0
        v.isTouchedMore = 1
        table.insert(self.m_data , v)
    end
    self.ui:setTableViewDataSource("m_listNode", self.m_data)
end

function HeroGarrisonView_new:refreshView(  )
    if self.m_data and #self.m_data > 0 then
        local tempData = {}
        local heroOfficeData = HeroManager:getHeroOfficeInfo() or {}
        for k,v in pairs(heroOfficeData) do
            for b,d in pairs(self.m_data) do
                if tonumber(v.id) == tonumber(d.id) then
                    v.isTouchedCell = d.isTouchedCell
                    v.isTouchedMore = d.isTouchedMore
                    table.insert(tempData,v)
                end
            end
        end
        self.m_data = {}
        for k,v in pairs(tempData) do
            table.insert(self.m_data , v)
        end
        self.ui:setTableViewDataSource("m_listNode", self.m_data)
    end
end

function HeroGarrisonView_new:getHeadTouchedBack( ref )
    local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    if dict.id and dict.officeLevel then
        for k,v in pairs(self.m_data) do
            if tonumber(v.id) == tonumber(dict.id) and dict.officeLevel then
                v.isSelected = tonumber(dict.officeLevel)
                local view = Drequire("game.hero.NewHeroGarrison.HeroGarrisonEnterView"):create(v)
                PopupViewController:addPopupInView(view)
            end
        end
    end
end

function HeroGarrisonView_new:getCellTouchedBack(ref )
    local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    local index = -1
    if dict.id then
        for k,v in pairs(self.m_data) do
            if dict.isTouchedMore then
                if tonumber(v.id) == tonumber(dict.id) then
                    if dict.isTouchedMore == 1 then
                        v.isTouchedMore = 1
                    else
                        v.isTouchedMore = 0
                    end
                end
            end
            if dict.isTouchedCell then
                v.isTouchedCell = 0
                v.isTouchedMore = 1
                if tonumber(v.id) == tonumber(dict.id) then
                    if dict.isTouchedCell == 1 then
                        v.isTouchedCell = 1
                    end
                    index = k
                end
            end
        end
    end

    local newOffsetY
    local viewSize= self.ui.m_listNode:getViewSize()
    local offset = self.ui.m_listNode:getContentOffset()
    local oldContentSize = self.ui.m_listNode:getContentSize()
    self.ui:setTableViewDataSource("m_listNode", self.m_data)
    local newContentSize = self.ui.m_listNode:getContentSize()
    if index >= 0 then
        local cellOffset = (index-1) * cellBaseHeight
        newOffsetY = viewSize.height - newContentSize.height + cellOffset
    else
        newOffsetY = offset.y
        self.ui:setTableViewDataSource("m_listNode", self.m_data)
        newOffsetY = offset.y + oldContentSize.height - newContentSize.height
    end

    if newOffsetY > 0 then
        newOffsetY = 0
    elseif newOffsetY < viewSize.height - newContentSize.height then
        newOffsetY = viewSize.height - newContentSize.height
    end
    self.ui.m_listNode:setContentOffset(cc.p(0, newOffsetY))
end
function HeroGarrisonView_new:onEnter()
    registerScriptObserver(self, self.getCellTouchedBack, "heroGarrison_Cell_Touched")
    registerScriptObserver(self, self.getInfoBack, "HeroOffice_Info_Refresh")
    registerScriptObserver(self, self.getHeadTouchedBack, "heroGarrison_Head_Touched_showAll")
    UIComponent:call("showPopupView", 1)
    self.ui.m_listNode:setTouchEnabled(false)
    self.ui.m_listNode:setTouchEnabled(true)

    self:refreshView()
    if self.lasetOffset and self.lasetOffset.x <= 0 then
        self.ui.m_listNode:setContentOffset(self.lasetOffset)
    end
end

function HeroGarrisonView_new:onExit()
    unregisterScriptObserver(self, "heroGarrison_Cell_Touched")
    unregisterScriptObserver(self, "HeroOffice_Info_Refresh")
    unregisterScriptObserver(self, "heroGarrison_Head_Touched_showAll")
    if self.ui.m_listNode then
        self.lasetOffset = self.ui.m_listNode:getContentOffset()
    end
end

function HeroGarrisonView_new:cellSizeForTable(tab, idx)
    if self.m_data and self.m_data[idx + 1] then
        local infoData = self.m_data[idx + 1]
        if tonumber(infoData.isTouchedCell) == 1 then
            if tonumber(infoData.isTouchedMore) == 1 then
                local height = 487 + HeroManager:getLabelHeightByOfficeId(infoData)
                return 640, height
            end
            return 640, 487 
        end
    end
    return 640, cellBaseHeight 
end

function HeroGarrisonView_new:onHelpBtnClick(  )
    FaqHelper:call("showSingleFAQ", "45275")
end

-- 获取引导结点
function HeroGarrisonView_new:getGuideNode( key )
    if key == "LUA_HG_cell" then
        return nil
    elseif key == "LUA_HG_head" then
        return nil
    elseif key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end

return HeroGarrisonView_new