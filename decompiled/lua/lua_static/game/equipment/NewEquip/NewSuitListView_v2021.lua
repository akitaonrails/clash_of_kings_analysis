--[[
    NewSuitListView_v2021
    套装界面
]]
local NewSuitListView_v2021 = class("NewSuitListView_v2021", function() return PopupBaseView:call("create") end)

-- 0 = 武器
-- 1 = 头盔
-- 2 = 衣服（万能装备）
-- 3 = 裤子
-- 4 = 鞋子
-- 5 = 戒指
-- 6 = 套装（龙晶）
local suitPageState = 
{
    SuitPageNomal = 0, -- 锻造
    SuitPageReForm = 1, -- 改造
    SuitPageRetrofit = 2, -- 特殊改造
}
local pagePosX = 99999

function NewSuitListView_v2021:create(page)
    local ret = NewSuitListView_v2021.new()
    Drequire("game.equipment.NewEquip.NewSuitListView_v2021_ui"):create(ret, 1)
    if ret:initView(page) == false then
        return nil
    end
    return ret
end

function NewSuitListView_v2021:initView(page)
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

    CCLoadSprite:call("doResourceByCommonIndex", 209, true)

    -- 怀旧服屏蔽黑曜石和改造
    if GlobalDataCtr.checkIsGreenServer() then
        self.ui.m_suitBtn:setVisible(false)
        self.ui.m_stoneBtn:setVisible(false)
        self.ui.m_remouldSuitBtn:setVisible(false)
        local size = self.ui.m_listTableView:getViewSize()
        self.ui.m_listTableView:setViewSize(CCSize(size.width, size.height+80))
    else
        --判断有无改造装备，没有就不显示改造按钮
        local hasReMouldSuit = EquipmentController:getSuitXmlDataByType(suitBuildType.SuitReform)
        if not next(hasReMouldSuit) then
            self.ui.m_remouldSuitBtn:setVisible(false)
            self.ui.m_suitBtn:setAnchorPoint(ccp(0,0.5))
            self.ui.m_suitBtn:setPosition(ccp(-320,305))
            self.ui.m_suitBtn:setPreferredSize(cc.size(320,80))
            self.ui.m_stoneBtn:setAnchorPoint(ccp(1,0.5))
            self.ui.m_stoneBtn:setPosition(ccp(320,305))
            self.ui.m_stoneBtn:setPreferredSize(cc.size(320,80))
            page = (page and page == suitPageState.SuitPageReForm) and suitPageState.SuitPageNomal or page
        end
    end

    page = page or suitPageState.SuitPageNomal
    self:setPageState(page)
    self.m_nowPageIndex = page

    --UI
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_suitBtn, getLang("190003"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_remouldSuitBtn, getLang("190310"))
    self.ui.m_titleLabel:setString(getLang("161026"))
    if EquipRetrofitController:getInstance():isOpenRetrofit() then
        -- 特殊改造
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_stoneBtn, getLang("52376250"))--52376250=特殊改造
        --self.ui.m_stoneBtn:setEnabled(true)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_stoneBtn, getLang("146337"))
        --self.ui.m_stoneBtn:setEnabled(false)
    end
    return true
end

function NewSuitListView_v2021:onTouchBegan(x, y)
    -- if touchInside(self.ui.node_title, x, y) then
    --     return false
    -- end
    return true
end
function NewSuitListView_v2021:onTouchEnded(x, y)
end

function NewSuitListView_v2021:onEnter()
    self:setTouchEnabled(true)
    self.ui.m_listTableView:setTouchEnabled(true)
    -- registerScriptObserver(self, self.getDataBack, "Civilization_Info_Refresh")
    UIComponent:call("showPopupView", 1)
end

function NewSuitListView_v2021:onExit()
    self:setTouchEnabled(false)
    self.ui.m_listTableView:setTouchEnabled(false)
    -- unregisterScriptObserver(self, "Civilization_Info_Refresh")
end

function NewSuitListView_v2021:onClickStonBtn(  )
    -- if FunOpenController:isUnlock("fun_obsidian", true) then
    --     self:setPageState(suitPageState.SuitPageRetrofit)
    -- end
    -- local view = Drequire("game.equipment.SuitStoneView_v2021"):create()
    -- PopupViewController:addPopupInView(view)
    self:setPageState(suitPageState.SuitPageRetrofit)
end

function NewSuitListView_v2021:onClickRemouldSuitBtn(  )
    if FunOpenController:isUnlock("fun_reform", true) then
        self:setPageState(suitPageState.SuitPageReForm)
    end
end

function NewSuitListView_v2021:onClickSuitBtn(  )
   self:setPageState(suitPageState.SuitPageNomal) 
end

function NewSuitListView_v2021:setPageState( pageIndex )
    if self.m_nowPageIndex == pageIndex then
        return
    end
    self.m_nowPageIndex = pageIndex
    self.m_data = {}
    self.m_equipData = {}
    if pageIndex == suitPageState.SuitPageNomal then
        self.ui.node_stone:setVisible(false)
        self.ui.m_listTableView:setVisible(true)
        self.ui.node_stone:setPositionX(pagePosX)
        self.ui.m_listTableView:setPositionX(0)
        self.ui.m_suitBtn:setEnabled(false)
        self.ui.m_remouldSuitBtn:setEnabled(true)
        self.ui.m_stoneBtn:setEnabled(true)
        self.m_data = EquipmentController:getSuitXmlDataByType(suitBuildType.SuitNomal)
        self:sortNormalSuit(self.m_data)
        self.m_equipData = EquipmentController:getEquipXmlDataByType( equipBuildType.EquipSuitNomal )
    elseif pageIndex == suitPageState.SuitPageReForm then
        self.ui.node_stone:setVisible(false)
        self.ui.m_listTableView:setVisible(true)
        self.ui.node_stone:setPositionX(pagePosX)
        self.ui.m_listTableView:setPositionX(0)
        self.ui.m_suitBtn:setEnabled(true)
        self.ui.m_remouldSuitBtn:setEnabled(false)
        self.ui.m_stoneBtn:setEnabled(true)
        self.m_data = EquipmentController:getSuitXmlDataByType(suitBuildType.SuitReform)
        self.m_equipData = EquipmentController:getEquipXmlDataByType( equipBuildType.EquipSuitReform )
    elseif pageIndex == suitPageState.SuitPageRetrofit then
        self.ui.node_stone:setVisible(false)
        self.ui.m_listTableView:setVisible(true)
        self.ui.node_stone:setPositionX(pagePosX)
        self.ui.m_listTableView:setPositionX(0)
        self.ui.m_suitBtn:setEnabled(true)
        self.ui.m_remouldSuitBtn:setEnabled(true)
        self.ui.m_stoneBtn:setEnabled(false)
        self.m_data = EquipmentController:getSuitXmlDataByType(suitBuildType.SuitRetrofit)
        self.m_equipData = EquipmentController:getEquipXmlDataByType( equipBuildType.EquipSuitRetrofit )
    end
    if not EquipRetrofitController:getInstance():isOpenRetrofit() then
        self.ui.m_stoneBtn:setEnabled(false)
        CCCommonUtilsForLua:call('setButtonTitleColor', self.ui.m_stoneBtn, ccc3(104, 88, 73))
        self.ui.m_stoneBtn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "btn_qieye 02.png"), CCControlStateDisabled)
    end
    if self.m_data and #self.m_data > 0 and self.m_equipData then
        for k,v in pairs(self.m_data) do
            v.node = self.ui.node_content
            for b,d in pairs(self.m_equipData) do
                if v and v.id and b and tonumber(v.id) == tonumber(b) and d and d[1] and d[1].level then
                    v.equipLevel = d[1].level
                end
            end
        end
        self.ui:setTableViewDataSource("m_listTableView", self.m_data)
    end
end

function NewSuitListView_v2021:sortNormalSuit(suitArr)
    -- 主城等级
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv == 30 then
        mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    end

    for index, value in ipairs(suitArr) do
        value.realOrder2 = 0
        for _, order2Data in pairs(value.order2Arr or {}) do
            if order2Data.level <= mainCityLv then
                value.realOrder2 = order2Data.order2
                break
            end
        end
    end

    table.sort(suitArr, function (a, b)
        if a.realOrder2 == b.realOrder2 then
            return a.order1 > b.order1
        else
            return a.realOrder2 > b.realOrder2
        end
    end)
end

function NewSuitListView_v2021:getEquipLevelBySuitId( suitId )
    -- body
end


function NewSuitListView_v2021:onHelpBtnClick(  )
    LuaController:call("showFAQ","45282")
end
return NewSuitListView_v2021
