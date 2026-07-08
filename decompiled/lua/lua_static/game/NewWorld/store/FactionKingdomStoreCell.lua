
local FactionKingdomStoreCell = class('FactionKingdomStoreCell', cc.Layer)


function FactionKingdomStoreCell:ctor(viewSize)
   

end

function FactionKingdomStoreCell:create(config)


    local view = FactionKingdomStoreCell.new()
	self.ctl = require("game.NewWorld.store.FactionKingdomStoreCtl").getInstance()
	Drequire("game.NewWorld.store.FactionKingdomStoreCell_ui"):create(view,0)
	if view:initView(config) then 
    	return view 
    end
end



function FactionKingdomStoreCell:onCleanup()
	
end

function FactionKingdomStoreCell:onControlButtonBuy()
	-- body
     
	if tonumber(self.itemdata.alreadyBuyTimes) == tonumber(self.itemdata.buyTimes) then
		self.ui.m_pControlButton8:setEnabled(false)
		return 
	end 
	local comumeItemID = tonumber(self.itemdata.currId)
    local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
    if tinfo == nil then
        return
    end
    local price = tonumber(self.itemdata.price)
    local count = tinfo:call("getCNT")
    local maxBuyMoney = math.max(1, math.floor(count / price))
	
    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId =self.itemdata.itemId
    local maxNum =  (tonumber(self.itemdata.buyTimes) - tonumber(self.itemdata.alreadyBuyTimes))
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
	--onClosed
    params.messagePosted = "FactionKingdomStore_buy"
    params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
    params.id = self.itemdata.targetId
	params.iconNum = self.itemdata.itemNum
	params.ccbi = "game.CommonPopup.FactionKingdomStoreBuyConfirm_ui"
	params.progress2 = "bg_xuetiao_2.png"
	params.progress3 = "bg_xuetiao_di_1.png"
	params.progress1 = "icon_03_1.png"
	params.editImage = "bg_di_02_1.png"
	params.picSize = 84
	params.numNodeX= 10
    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end

function FactionKingdomStoreCell:updateItem(params)
    
	self.itemdata = params
    

	local tbl = {itemId = params.itemId, type = 0, num = 0}
--	CCCommonUtilsForLua:call("createGoodsIcon", reward , iconNode, CCSize(72, 72))
    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_pSpriteItem,84, nil, nil, nil, true)

   -- utils.resetItemIcon(self.ui.m_pSpriteItem,params.itemId)
	
	self.ui.m_ItemValue:setString("x"..params.price)
	local name  =   getLang(CCCommonUtilsForLua:call("getPropById", tostring(params.itemId), "name"))
	self.ui.m_itemName:setString(name)
	self.ui.m_pLabelTTF13:setString(params.itemNum)

	local buyTimes = params.alreadyBuyTimes.."/"..params.buyTimes
	self.ui.m_pLabelTTF12:setString(buyTimes)
     
	local isView = self.ctl:getBuyLimitLevel(params.limitScienceLv)
    
    local scienceName = self.ctl:getScienceLv(params.limitScienceId ,params.limitScienceLv)
	
	self.ui.m_storeLv:setString(getLang("52248082",getLang(scienceName),params.limitScienceLv))
	self.ui.m_storeLv:setVisible(not isView)
	self.ui.m_pScale9SpBg:setVisible(isView)
	if tonumber(params.alreadyBuyTimes) == tonumber(params.buyTimes) or  (not isView) then
	--if tonumber(params.alreadyBuyTimes) == tonumber(params.buyTimes) then
		-- body
		self.ui.m_pControlButton8:setEnabled(false)
	else 
		self.ui.m_pControlButton8:setEnabled(true)
	end
	

	utils.resetItemIcon(self.ui.m_pSpriteItemPrice,params.currId)
	-- body
end
function FactionKingdomStoreCell:initView(config)
	self.itemdata = config
	self:updateItem(self.itemdata)
	return true
end

function FactionKingdomStoreCell:updatebuyTimes(table)

	if self.itemdata.targetId == table.targetId then
		-- body
		-- local buyTimes = table.alreadyBuyTimes.."/"..table.buyTimes
	    --  self.ui.m_pLabelTTF12:setString(buyTimes)

		--  if tonumber(params.alreadyBuyTimes) == tonumber(params.buyTimes) or  (not isView) then
		-- 	--if tonumber(params.alreadyBuyTimes) == tonumber(params.buyTimes) then
		-- 		-- body
		-- 		self.ui.m_pControlButton8:setEnabled(false)
		-- else 
		-- 		self.ui.m_pControlButton8:setEnabled(true)
		-- end
         self:updateItem(table)
	end
end 

function FactionKingdomStoreCell:onEnter()
	-- body
	--Dprint("@@@ThemeGuideMainPage:onEnter")
	gNotifierCenter:listen("FactionKingdomStoreCell_update", self.updatebuyTimes, self)
	
end

function FactionKingdomStoreCell:onExit()
	-- body
	--Dprint("@@@ThemeGuideMainPage:onExit")
	gNotifierCenter:ignore("FactionKingdomStoreCell_update", self.updatebuyTimes, self)
	

end

return FactionKingdomStoreCell