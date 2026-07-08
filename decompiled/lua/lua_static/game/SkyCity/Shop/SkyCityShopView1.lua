

local SkyCityShopView1 = class("SkyCityShopView1", 
function() 
    return PopupBaseView:create()
end
)


function SkyCityShopView1:create()
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_clubshop_face")
    
       local view = SkyCityShopView1.new()
    Drequire("game.SkyCity.Shop.SkyCityShopView1_ui"):create(view,1)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityShopView1:initView()
    self.ctl = Drequire("game.SkyCity.Shop.SkyCityShopController").getInstance()
    -- self.openTabIndex = openTabIndex
    -- self:setTitle(getLang("672501"))
    -- CCCommonUtilsForLua:setButtonTitle( self.ui.m_applyTab, getLang("672501"))
    -- CCCommonUtilsForLua:setButtonTitle( self.ui.m_integralTab, getLang("672502"))
   
    local view_size = self:getContentSize()
    local bg_size   = self.ui.m_viewBg_bk:getContentSize()
    self.ui.m_viewBg_bk:setScaleX(view_size.width / bg_size.width)
    self.ui.m_viewBg_bk:setScaleY(view_size.height / bg_size.height)

     local viewSize = self:getContentSize()
    viewSize.height = viewSize.height -- - 330
    self.ui.m_integralList:setViewSize(viewSize)

    viewSize = self:getContentSize()
    viewSize.width = 620
    viewSize.height = viewSize.height - 80
    self.ui.m_clubList:setViewSize(viewSize)
    
        self.ui.m_labelTitle:setString(getLang("672501"))
    return true
end

function SkyCityShopView1:switchTab(tabIndex)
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

-- function SkyCityShopView1:onApplyTabCick()
--     self:switchTab("1")
-- end

-- function SkyCityShopView1:onIntegralTabCick()
--     self:switchTab("2")
-- end


function SkyCityShopView1:onClickBtnBack()
 --   PopupViewController:call("goBackPopupView")
   -- self:call("goBackPopupView")
   self:call("closeSelf")
end

function SkyCityShopView1:showApplyShop()
    self:getClubData()
end

function SkyCityShopView1:showIntegralShop()
    if self.integralData == nil then 
        self:getIntegralData()
    end
end

function SkyCityShopView1:getClubData()
    self.ctl:reqClubData()
end

function SkyCityShopView1:refreshClubList()
    self.shopclub = self.ctl.m_rel
    if self.shopclub then
        self.ui:setTableViewDataSource("m_clubList", self.shopclub)
    end
end

function SkyCityShopView1:getIntegralData()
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

function SkyCityShopView1:integralBuySucc(product, buyNum)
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

function SkyCityShopView1:startUpdateLeftTime()
    if self.leftTime==nil or self.leftTime<=0 then return end
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    self.ui.m_resetTimeLabel:setString( CC_SECTOA(self.leftTime) )
end

function SkyCityShopView1:stopUpdateLeftTime()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SkyCityShopView1:updateLeftTime()
    if self.leftTime ~= nil and self.leftTime <= 0 and self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
        self:getIntegralData()
        return
    end
    self.ui.m_resetTimeLabel:setString( CC_SECTOA(self.leftTime) )
    self.leftTime = self.leftTime - 1
end

function SkyCityShopView1:SkyCityRefAllClubData(tbl)
    self.shopclub = tbl
    self.ui:setTableViewDataSource("m_clubList", self.shopclub)
end

function SkyCityShopView1:onEnter()
    -- dump("打开SkyCityShopView1")
    self:switchTab("1")
    gNotifierCenter:listen("SkyCityIntegralBuySucc", self.integralBuySucc, self)
    gNotifierCenter:listen("SkyCityRefAllClubData", self.SkyCityRefAllClubData, self)
    registerScriptObserver(self, self.refreshClubList, "SkyCityShopView:refreshClubList")
      
end

function SkyCityShopView1:onExit()
    -- dump("关闭SkyCityShopView1")
    self:stopUpdateLeftTime()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "SkyCityShopView:refreshClubList")
end

function SkyCityShopView1:onCleanup()
    self:stopUpdateLeftTime()
end

return SkyCityShopView1