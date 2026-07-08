NewSuitListView = class("NewSuitListView", function() return PopupBaseView:call("create") end)
NewSuitListView.__index = NewSuitListView

-- 0 = 武器
-- 1 = 头盔
-- 2 = 衣服（万能装备）
-- 3 = 裤子
-- 4 = 鞋子
-- 5 = 戒指
-- 6 = 套装（龙晶）
suitPageState = 
{
    SuitPageNomal = 0, -- 锻造
    SuitPageReForm = 1, -- 改造
    SuitPageStone = 2, -- 黑曜石
}
local pagePosX = 99999

function NewSuitListView:create(page)
    local ret = NewSuitListView.new()
    Drequire("game.equipment.NewEquip.NewSuitListView_ui"):create(ret, 1)
    if ret:initView(page) == false then
        return nil
    end
    return ret
end

function NewSuitListView:initView(page)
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

    --stone page
    require("game.equipment.SuitStoneView")
    local height = self.ui.node_stone:getContentSize().height
    local view = SuitStoneView.create(height)
    if nil ~= view then
        self.ui.node_stone:addChild(view)
    end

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
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_stoneBtn, getLang("190217"))
    self.ui.m_titleLabel:setString(getLang("161026"))
    return true;
end

function NewSuitListView:onTouchBegan(x, y)
    -- if touchInside(self.ui.node_title, x, y) then
    --     return false
    -- end
    return true
end
function NewSuitListView:onTouchEnded(x, y)
end

function NewSuitListView:onEnter()
    self:setTouchEnabled(true)
    self.ui.m_listTableView:setTouchEnabled(true)
    -- registerScriptObserver(self, self.getDataBack, "Civilization_Info_Refresh")
    UIComponent:call("showPopupView", 1)
end

function NewSuitListView:onExit()
    self:setTouchEnabled(false)
    self.ui.m_listTableView:setTouchEnabled(false)
    -- unregisterScriptObserver(self, "Civilization_Info_Refresh")
end

function NewSuitListView:onClickStonBtn(  )
	if FunOpenController:isUnlock("fun_obsidian", true) then
        self:setPageState(suitPageState.SuitPageStone)
    end
end

function NewSuitListView:onClickRemouldSuitBtn(  )
	if FunOpenController:isUnlock("fun_reform", true) then
        self:setPageState(suitPageState.SuitPageReForm)
    end
end

function NewSuitListView:onClickSuitBtn(  )
   self:setPageState(suitPageState.SuitPageNomal) 
end

function NewSuitListView:setPageState( pageIndex )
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
    elseif pageIndex == suitPageState.SuitPageStone then
        self.ui.node_stone:setVisible(true)
        self.ui.m_listTableView:setVisible(false)
        self.ui.node_stone:setPositionX(0)
        self.ui.m_listTableView:setPositionX(pagePosX)
        self.ui.m_suitBtn:setEnabled(true)
        self.ui.m_remouldSuitBtn:setEnabled(true)
        self.ui.m_stoneBtn:setEnabled(false)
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


function NewSuitListView:getEquipLevelBySuitId( suitId )
    -- body
end


function NewSuitListView:onHelpBtnClick(  )
    LuaController:call("showFAQ","45282")
end
return NewSuitListView