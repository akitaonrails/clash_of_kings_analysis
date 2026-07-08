-- @Author: tangwen
-- @Desc:   购买确认界面
-- @Note:   None

local superClass = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
local RandomBuyConfirm = class("RandomBuyConfirm", superClass)

function RandomBuyConfirm:create(currencyComp, itemData, real_price)
    local ret = RandomBuyConfirm.new()
    ret.m_currencyComp = currencyComp
    ret.m_itemData = itemData
    local mygold = currencyComp:getNum()
    local min_price = real_price or tonumber(itemData.price)
    local maxBuyNum = math.min(math.floor(mygold/min_price),tonumber(itemData.canBuyTimes))
    -- cclog("cal maxBuyNum ,,, %s,%s,%s",mygold,min_price,itemData.canBuyTimes)
    local params = {
		itemId = itemData.itemId,
		maxNum = maxBuyNum,
		messagePost = "RandomBuyConfirm_ev",
		singlePoint = tonumber(min_price),
		moneyIcon = "diamond.png",
		id = "202001071516",
		hasNum = mygold,
	}


    utils.getExtendClass( 'Template_ui' ):create(ret,"RandomBuyConfirm.ccbi",1,nil,true,
    	{"onCloseButtonClick","onUseClick","onClickCancel","onSubClick","onAddClick"})

    -- utils.dump( params, 'params hre,,,,' )

    ret:initView(params)
    return ret
end

function RandomBuyConfirm:initView( params )
	local oriPx = self.ui.m_numNode:getPositionX(  )
	superClass.initView(self,params)

	self.ui.m_nodeIcon:setScale( 0.7 )

	self.ui.m_numNode:setPositionX( oriPx )

	self.m_priceComp = utils.getExtendClass( "arrangeHorrizenCenter" ).create(self.ui.m_priceRoot1,nil,388,1)
	self.m_totalCoinComp = utils.getExtendClass( "arrangeHorrizenCenter" ).create(self.ui.m_totalPrice1,nil,300,3)

	local staticTextArr = {
		{self.ui.m_singlePriceLabel,getLang( '9461296' ) },
		{self.ui.m_totalPriceLabel,getLang( '9461297' ) },
		{self.ui.m_singlePriceTxt,CC_CMDITOA(self.m_singlePoint) },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	self.m_priceComp:refreshLayout()
	self.m_totalCoinComp:refreshLayout()

	self.ui.m_titleLabel:setString(self.ui.m_lblTitle:getString())
	self.ui.m_lblTitle:setString(getLang( '9461298' ))

	local btns = {
		{self.ui.m_cancelBtn,getLang( "168035" ) },
		{self.ui.m_useBtn,getLang( "180065",'' ) },
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end

	self.ui.m_maxNumLb1:setString( '/' ..  self.m_maxNum )
	self.ui.m_iconNumLabel:setString( 'x' .. self.m_itemData.itemNum )

	local cur_icon = self.m_currencyComp:getIcon()
	local coins = {self.ui.m_coin1,self.ui.m_coin2}
	for _,v in ipairs(coins) do
		v:setSpriteFrame(utils.getSafeSpriteFrame( cur_icon, 'blankFrame.png' ))
	end

	if not utils.tellLimitTimes( self.m_itemData.canBuyTimes ) then
		self.ui.m_maxNumLb1:setString( getLang( '173264' ) )
	end


end

function RandomBuyConfirm:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.RandomBuy.RandomBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function RandomBuyConfirm:onCloseButtonClick( ... )
	self.m_editBox:unregisterScriptEditBoxHandler()
	PopupViewController:call("removePopupView", self)
end

function RandomBuyConfirm:onUseClick()
	if self.m_curNum < 1 then
		return
	end

	self:getMgrIns():requestBuy(self.m_itemData.targetId,self.m_curNum)
	self.m_editBox:unregisterScriptEditBoxHandler()
	self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")
end

function RandomBuyConfirm:changeTitle( num )
	superClass.changeTitle(self,num)
	if self.m_totalCoinComp then
		self.m_totalCoinComp:refreshLayout()
	end
end

function RandomBuyConfirm:onClickCancel( pSender )
	self:onCloseButtonClick()
end

return RandomBuyConfirm