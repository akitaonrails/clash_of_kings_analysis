

local SkyCityShopView = class("SkyCityShopView", 
function() 
    return cc.Layer:create()
end
)


function SkyCityShopView:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_clubshop_face")
    local view = SkyCityShopView.new()
    Drequire("game.SkyCity.Shop.SkyCityShopView_ui"):create(view, 0, viewSize)
	if view:initView(viewSize) == false then
		return nil
	end
  	return view
end

function SkyCityShopView:initView(viewSize)
    self.ctl = Drequire("game.SkyCity.Shop.SkyCityShopController").getInstance()
    -- self.openTabIndex = openTabIndex
    -- self:setTitle(getLang("672501"))
    -- CCCommonUtilsForLua:setButtonTitle( self.ui.m_applyTab, getLang("672501"))
    -- CCCommonUtilsForLua:setButtonTitle( self.ui.m_integralTab, getLang("672502"))

    -- local viewSize = self:getContentSize()
    viewSize.height = viewSize.height -- - 330
    self.ui.m_integralList:setViewSize(viewSize)

    viewSize = self:getContentSize()
    viewSize.width = 620
    viewSize.height = viewSize.height - 50
    self.ui.m_clubList:setViewSize(viewSize)

    return true
end

function SkyCityShopView:switchTab(tabIndex)
    self.ui.m_applyTab:setEnabled( tabIndex ~= "1" )
    self.ui.m_integralTab:setEnabled( tabIndex ~= "2" )
    self.ui.m_applyNode:setVisible( tabIndex == "1" )
    self.ui.m_integralNode:setVisible( tabIndex == "2" )
    self.ui.m_ingTitleNode:setVisible( tabIndex == "2" )

    if tabIndex == "1" then 
        self:showApplyShop()
    end

    if tabIndex == "2" then 
        self:showIntegralShop()
    end
end

-- function SkyCityShopView:onApplyTabCick()
--     self:switchTab("1")
-- end

-- function SkyCityShopView:onIntegralTabCick()
--     self:switchTab("2")
-- end

function SkyCityShopView:showApplyShop()
    self:getClubData()
end

function SkyCityShopView:showIntegralShop()
    if self.integralData == nil then 
        self:getIntegralData()
    end
end

function SkyCityShopView:getClubData()
    self.ctl:reqClubData()
end

function SkyCityShopView:refreshClubList()
    self.shopclub = self.ctl.m_rel
    if self.shopclub then
        self.ui:setTableViewDataSource("m_clubList", self.shopclub)
    end
end

function SkyCityShopView:getIntegralData()
    local getDataCallback = function(tbl)
        --将网络数据整理后存入到self.integralData中
        self.integralData = {}
        for _, v in pairs(tbl.products) do
            table.insert(self.integralData, v)
        end

        self.leftTime = tonumber(tbl.refreshTime)/1000 - getTimeStamp()
        self:startUpdateLeftTime()
        self.ui:setTableViewDataSource("m_integralList", self.integralData)
    end
    self.ctl:reqIntegralMallData(getDataCallback)
end

function SkyCityShopView:integralBuySucc(product, buyNum)
    if product ~= nil and self.integralData~=nil then 
        for i, v in ipairs(self.integralData) do
            if v.productId == product.productId then 
                self.integralData[i] = product
                self.ui:setTableViewDataSource("m_integralList", self.integralData)
                return
            end
        end
    end
end

function SkyCityShopView:startUpdateLeftTime()
    if self.leftTime==nil or self.leftTime<=0 then return end
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    self.ui.m_resetTimeLabel:setString( CC_SECTOA(self.leftTime) )
end

function SkyCityShopView:stopUpdateLeftTime()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SkyCityShopView:updateLeftTime()
    if self.leftTime ~= nil and self.leftTime <= 0 and self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
        self:getIntegralData()
        return
    end
    self.ui.m_resetTimeLabel:setString( CC_SECTOA(self.leftTime) )
    self.leftTime = self.leftTime - 1
end

function SkyCityShopView:SkyCityRefAllClubData(tbl)
    self.shopclub = tbl
    self.ui:setTableViewDataSource("m_clubList", self.shopclub)
end

function SkyCityShopView:onEnter()
    -- dump("打开SkyCityShopView")
    self:switchTab("1")
    gNotifierCenter:listen("SkyCityIntegralBuySucc", self.integralBuySucc, self)
    gNotifierCenter:listen("SkyCityRefAllClubData", self.SkyCityRefAllClubData, self)
    registerScriptObserver(self, self.refreshClubList, "SkyCityShopView:refreshClubList")
end

function SkyCityShopView:onExit()
    -- dump("关闭SkyCityShopView")
    self:stopUpdateLeftTime()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "SkyCityShopView:refreshClubList")
end

function SkyCityShopView:onCleanup()
    self:stopUpdateLeftTime()
end

return SkyCityShopView