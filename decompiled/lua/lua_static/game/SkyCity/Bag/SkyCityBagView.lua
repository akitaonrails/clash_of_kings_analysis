
local SkyCityBagView = class("SkyCityBagView",
function()
    return PopupBaseView:create()
end
)

function SkyCityBagView:create(showIndex, onSelectCallback)
    local view = SkyCityBagView.new()
    Drequire("game.SkyCity.Bag.SkyCityBagViewNew_ui"):create(view, 1)
	if view:initView(showIndex, onSelectCallback) == false then
		return nil
	end
  	return view
end

function SkyCityBagView:initView(showIndex, onSelectCallback)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_ornamentBtn, getLang("672478"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goodsBtn, getLang("52512380"))

    if onSelectCallback ~= nil then 
        self.onSelectCallback = function(data)
            PopupViewController:call("goBackPopupView")
            onSelectCallback(data)
        end
    end
    LuaScriptGuideController:getInstance():addUI("SkyHome_Bag_INF_Bauble", self.ui.m_ornamentBtn)
    LuaScriptGuideController:getInstance():addUI("SkyHome_Bag_INF_Item", self.ui.m_goodsBtn)

    registerScriptObserver(self, self.forceUpdate, MSG_REFREASH_TOOL_DATA)
    self:switchGroup(showIndex)
    return true
end

function SkyCityBagView:onOrnamentBtnClick()
    self:switchGroup(1)
end

function SkyCityBagView:onGoodsBtnClick()
    self:switchGroup(2)
end

function SkyCityBagView:switchGroup(showIndex)
    if showIndex == nil then 
        showIndex = 1
    end

    if self.curShowIndex ~= nil and self.curShowIndex == showIndex then 
        return
    end

    self.curShowIndex = showIndex

    self.ui.m_ornamentNode:setVisible(false)
    self.ui.m_goodsNode:setVisible(false)

    if self.ornamentNode ~= nil then 
        self.ornamentNode:setSearchVisible(false)
    end

    if self.bagNode ~= nil then 
        self.bagNode:setSearchVisible(false)
    end

    if showIndex == 1 then 
        self.ui.m_ornamentBtn:setEnabled(false)
        self.ui.m_goodsBtn:setEnabled(true)
        self:showOrnament()
        return
    end

    self.ui.m_ornamentBtn:setEnabled(true)
    self.ui.m_goodsBtn:setEnabled(false)
    self:showGoods()
end

function SkyCityBagView:showOrnament()
    self.ui.m_ornamentNode:setVisible(true)
    if self.ornamentNode == nil then 
        self.ornamentNode = Drequire("game.SkyCity.Bag.SkyCityOrnamentNode"):create(self, self:getContentSize(), self.onSelectCallback)
    else
        self.ornamentNode:reqData()
    end
    self.ornamentNode:setSearchVisible(true)

end

function SkyCityBagView:showGoods()
    self.ui.m_goodsNode:setVisible(true)
    if self.bagNode == nil then 
        self.bagNode = Drequire("game.SkyCity.Bag.SkyCityBagNode"):create(self, self:getContentSize())
    else
        self.bagNode:reqData()
    end
    self.bagNode:setSearchVisible(true)
end

function SkyCityBagView:onShaixuanClick()
    if self.ornamentNode ~= nil then 
        self.ornamentNode:onShaixuanClick()
    end
end

function SkyCityBagView:forceUpdate()
    if self.bagNode ~= nil and self.ui.m_goodsNode:isVisible() then 
        self.bagNode:forceUpdate()
    end
end

function SkyCityBagView:onExit()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    if self.ornamentNode ~= nil then 
        self.ornamentNode:clean()
    end

    if self.bagNode ~= nil then 
        self.bagNode:clean()
    end
    -- dump("关闭SkyCityBagView")
end

function SkyCityBagView:onClickClear()
    if self.ornamentNode ~= nil then 
        self.ornamentNode:onClickClear()
    end
end

function SkyCityBagView:onClickSearch()
    if self.ornamentNode ~= nil then 
        self.ornamentNode:onClickSearch()
    end
end

function SkyCityBagView:onClickBagSearch()
    if self.bagNode ~= nil then 
        self.bagNode:onClickSearch()
    end
end

function SkyCityBagView:onClickBagClear()
    if self.bagNode ~= nil then 
        self.bagNode:onClickClear()
    end
end

function SkyCityBagView:bagItemChanged()
    self.searchText = tolua.cast(self.searchText, "InputFieldMultiLine")
    local text = self.searchText:call("getText")
    self:updateList(text)
end

function SkyCityBagView:onPopupReturnClick()
    self:call("closeSelf")
end

return SkyCityBagView