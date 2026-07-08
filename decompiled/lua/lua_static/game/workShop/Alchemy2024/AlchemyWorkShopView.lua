
local AlchemyWorkShopView = class("AlchemyWorkShopView", function()
        return PopupBaseView:create()
    end
)

function AlchemyWorkShopView:create(showIndex)
    local view = AlchemyWorkShopView.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopView_ui"):create(view, 1)
	if view:initView(showIndex) == false then
		return nil
	end
  	return view
end

function AlchemyWorkShopView:initView(showIndex, onSelectCallback)
    CCLoadSprite:call("loadDynamicResourceByName", "alchemyHouse_face")

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_produceBtn, getLang("672597"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_illustratedBtn, getLang("672598"))

    self:switchGroup(showIndex)
    return true
end

function AlchemyWorkShopView:onProduceBtnClick()
    self:switchGroup(1)
end

function AlchemyWorkShopView:onIllustratedBtnClick()
    self:switchGroup(2)
end

function AlchemyWorkShopView:switchGroup(showIndex)
    if showIndex == nil then 
        showIndex = 1
    end
    if self.curShowIndex ~= nil and self.curShowIndex == showIndex then 
        return
    end

    self.curShowIndex = showIndex
    self.ui.m_produceNode:setVisible(false)
    self.ui.m_illustratedNode:setVisible(false)
    if showIndex == 1 then 
        self.ui.m_produceBtn:setEnabled(false)
        self.ui.m_illustratedBtn:setEnabled(true)
        self:showProduce()
    else
        self.ui.m_produceBtn:setEnabled(true)
        self.ui.m_illustratedBtn:setEnabled(false)
        self:showIllustrated()
    end
end

function AlchemyWorkShopView:showProduce()
    self.ui.m_produceNode:setVisible(true)
    if self.m_produceNode == nil then 
        local v_s = self.ui.m_produceNode:getContentSize()
        self.m_produceNode = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopProduceView"):create(v_s)
        self.ui.m_produceNode:addChild(self.m_produceNode)
    end
end

function AlchemyWorkShopView:showIllustrated()
    self.ui.m_illustratedNode:setVisible(true)
    if self.m_illustratedNode == nil then 
        local v_s = self.ui.m_illustratedNode:getContentSize()
        self.m_illustratedNode = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedView"):create(v_s)
        self.ui.m_illustratedNode:addChild(self.m_illustratedNode)
    end
end

function AlchemyWorkShopView:onTipBtnClick()
    LuaController:call("showFAQ","45339")
end

function AlchemyWorkShopView:onPopupReturnClick()
    self:call("closeSelf")
end

function AlchemyWorkShopView:onExit()
end

function AlchemyWorkShopView:onEnter()
    UIComponent:call("hideReturnBtn")
end

return AlchemyWorkShopView