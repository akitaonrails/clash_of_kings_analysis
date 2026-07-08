local ShopItemController = Drequire("game.shop.ShopItemController").new()
local message = "Civilization_ShopBuy_Message"

local AllStoreCivilizationView = class("AllStoreCivilizationView", function()
    return cc.Layer:create()
end)
-- local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function AllStoreCivilizationView:create(viewSize)
 local view = AllStoreCivilizationView.new()
    Drequire("game.shop.civilizationShop.AllStoreCivilizationView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function AllStoreCivilizationView:initView()
	-- self.ui.m_titleTxt:setString(getLang("190368"))
	self.ui.m_numLabel:setString(getLang("5530250" , CC_CMDITOA(CivilizationController:getCivilizationScore())))
	-- local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    -- local civilizationValueLimit = playerInfo:getProperty("civilizationValueLimit")
    -- local civilizationValueLimit = CivilizationController:getCivilizationValueLimit()
	-- self.ui.m_numLimitLabel:setString(getLang("5530228" ,CC_CMDITOA(civilizationValueLimit) , CC_CMDITOA(CivilizationController.m_civilizationScoreLimit * (1  + CCCommonUtilsForLua:call("getEffectValueByNum",2283) / 100) + CCCommonUtilsForLua:call("getEffectValueByNum",2282))))
	--2282：积分上限增加
	--2283：积分上限加成

    return true
end

function AllStoreCivilizationView:onEnter()
	-- 获取数据
	UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, message)
    registerScriptObserver(self, self.getDataBack, ShopItemController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, ShopItemController.m_buyShopItemNotifyKey)
    ShopItemController:getSellItem("20")
end

function AllStoreCivilizationView:onExit()
    unregisterScriptObserver(self, message)
    unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, ShopItemController.m_buyShopItemNotifyKey)
end

function AllStoreCivilizationView:onBuyClicked( dict )
	local tbl = dictToLuaTable(dict)
	if tbl.shopId and tbl.count then
		ShopItemController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
	end
end

function AllStoreCivilizationView:getDataBack( tbl )
    self.ui.m_numLabel:setString(getLang("5530250" , CC_CMDITOA(CivilizationController:getCivilizationScore())))
	local shopTbl = ShopItemController:getShopItemInfo()
    local dataTbl = {}
    if shopTbl then
	    for k,v in pairs(shopTbl) do
	    	if v.m_sale_type and tonumber(v.m_sale_type) == 20 then
	    		table.insert(dataTbl , v)
	    	end
	    end
	    if dataTbl then 
		    table.sort(dataTbl, function(a, b) return a.m_display > b.m_display end)
		    self.ui:setTableViewDataSource("m_listTableView", dataTbl)
		end
	end
end

function AllStoreCivilizationView:onHelpButtonClick()
    LuaController:call("showFAQ","45269")
end
return AllStoreCivilizationView