-- @Author: tangwen
-- @Desc:   随选商城 商品
-- @Note:   None
local RandomBuyItem = class("RandomBuyItem", cc.Node)

function RandomBuyItem:ctor()
	self.m_discountRate = 0

	utils.loadCCB( self, "ccbi/RandomBuyItem" )

	self:setToItemBack(true)

    local priceComp = self.m_priceComp
    if not priceComp then
    	local ac = {}
    	for _,v in ipairs(self.m_priceRoot:getChildren(  )) do
    		if v:getTag() ~= 101 then
    			table.insert(ac,v)
    		end
    	end
        priceComp = utils.getExtendClass( 'arrangeHorrizenCenter' ).create(self.m_priceRoot,6,180,2,function (  )
        	return ac
        end)
        self.m_priceComp = priceComp

        self.m_redLineComp = utils.getExtendClass( 'redLine', true ):create(self.m_redline1,{self.m_coin1,self.m_coinTxt1})
        RandomBuyItem.s_i = (RandomBuyItem.s_i or 0) + 1
    end

    self.m_flopComp = utils.getExtendClass( 'flopNode', true ):create({self.m_backRoot,self.m_frontRoot},0.2)

    self:getMgrIns():getBuyEvent():add(self.onBuyResp,self)
    self:getMgrIns():getDoStartBuyingEvent():add(self.onStartBuy,self)
end

function RandomBuyItem:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.RandomBuy.RandomBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function RandomBuyItem:setCoinIcon( iconName )
	local sf = utils.getSafeSpriteFrame( iconName, 'worldBossMail.png' )
    self.m_coin1:setSpriteFrame(sf)
    local sf = utils.getSafeSpriteFrame( iconName, 'worldBossMail.png' )
    self.m_coin2:setSpriteFrame(sf)
end

-- 设为商品背面
function RandomBuyItem:setToItemBack( isBack )
	if self.m_nowIsBack == isBack then
		return
	end
	self.m_nowIsBack = isBack
	self.m_frontRoot:setVisible( not isBack )
	self.m_backRoot:setVisible( isBack )
end

function RandomBuyItem:animateToFront(  )
	self.m_flopComp:setShow(1)
	self.m_flopComp:animateFlop(function (  )
		-- cclog("after flop,,,,")
	end)

end

function RandomBuyItem:setDiscountRate( tRate )
	self.m_discountRate = math.numInRange( (tonumber(tRate) or 100) * 0.01,0.0000001,1)
end

function RandomBuyItem:noDiscount(  )
	return self.m_discountRate == 0
end

function RandomBuyItem:refreshData( itemData, tRate, waitToFlop )
	self.m_itemData = itemData
	self.m_tRate = tRate
	if tRate then
		self:setDiscountRate(tRate)
	end

	if self:noDiscount() then
		self:setToItemBack(true)
		return
	end

	self:getCurrencyComp():setCurrency(itemData.currType,itemData.currId)

	self:setCoinIcon(self:getCurrencyComp():getIcon())

	if self.m_icon then
		self.m_icon:removeFromParent( true )
		self.m_icon = nil
	end

	local i_num = itemData.itemNum or '1'
	local num_is_one = i_num == '1'
	self.m_icon = utils.makeGoodsIcon(itemData.itemId,i_num,'7',{"icon_kuang.png",
        94,1,{cc.c3b(255, 255, 255),18} })
	self.m_headNode:addChild(self.m_icon)

	self.m_icon.m_nameTxt:setVisible( not num_is_one )
	if not num_is_one then
		utils.attachBgToLabel( self.m_icon.m_nameTxt ,'BG_danse01.png')
	end

	self.m_realPrice = math.floor( tonumber( itemData.price ) * self.m_discountRate)
	self.m_coinTxt1:setString( utils.splitNum( itemData.price )  )
	self.m_coinTxt2:setString( utils.splitNum( self.m_realPrice ) )
	self.m_priceComp:refreshLayout()
	self.m_redLineComp:adapt()

	if self:isLimitItem() then
		self.m_num1:setString( string.format("%s: %s/%s",getLang("350317"),itemData.canBuyTimes,itemData.allBuyTimes) )
		self.m_buyBtn:setEnabled( itemData.canBuyTimes ~= '0' )
	else
		self.m_num1:setString( getLang("173264") )
		self.m_buyBtn:setEnabled( true )
	end

	if not waitToFlop then
		self:setToItemBack(false)
	end
end

function RandomBuyItem:getCurrencyComp(  )
	local currComp = self.m_currComp
	if not currComp then
	    currComp = utils.getExtendClass( 'currencyComponent' ):create()
	    self.m_currComp = currComp
	end
	return currComp
end

function RandomBuyItem:isLimitItem(  )
	return utils.tellLimitTimes( self.m_itemData.allBuyTimes )
end

function RandomBuyItem:onBuyClick( pSender )
	-- cclog("onBuyClick here,,,")
	if self.m_inBuying then
		return
	end

	if utils.delayClickBtn(pSender,2) then
		return
	end

	if table.isNilOrEmpty( self.m_itemData ) then
		return
	end

	local view = Drequire("game.activity.RandomBuy.RandomBuyConfirm"):create(self:getCurrencyComp(),self.m_itemData,self.m_realPrice)
    PopupViewController:addPopupView(view)

	if self:canBuy() then
		-- cclog("canBuy this item,,,,")
	end
end

function RandomBuyItem:canBuy(  )
	if self.m_itemData.canUse == '0' then
		return false
	end

	if self.m_discountRate == 1 then
		return false
	end

	if self:isLimitItem() then
		return tonumber(self.m_itemData.canBuyTimes) > 0
	end

	return true
end

function RandomBuyItem:onBuyResp( tbl )
	local buy_targetId = tbl.infoDic.targetId
	self.m_inBuying = false
	if buy_targetId == self.m_itemData.targetId then

		self:refreshData(self.m_itemData,self.m_tRate)

		local itemArray = {{type='7',value={itemId=self.m_itemData.itemId,rewardAdd=tbl.infoDic.num}}}

        local rwdArr = luaToArray(itemArray)
        PortActController:call("flyReward", rwdArr, true)

        
        local r = {}
        for _,v in ipairs(itemArray) do
        	local add_num = tostring(tonumber(v.value.rewardAdd) * tonumber(self.m_itemData.itemNum or '1'))
            table.insert(r,string.join( ' ', utils.getItemNameByItemId( v.value.itemId ),'+',add_num ))
        end
        CCCommonUtilsForLua:call("flyHint", "", "", table.concat(r,'  '))

	end
end

function RandomBuyItem:onStartBuy(  )
	self.m_inBuying = true
end

function RandomBuyItem:onCleanup(  )
	self:getMgrIns():getBuyEvent():remove(self.onBuyResp,self)
	self:getMgrIns():getDoStartBuyingEvent():remove(self.onStartBuy,self)
end

return RandomBuyItem