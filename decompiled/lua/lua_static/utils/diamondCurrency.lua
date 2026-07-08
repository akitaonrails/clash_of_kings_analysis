-- @Author: tangwen
-- @Desc:   钻石货币显示在右上角小组件,可刷新数量,点击可进入钻石购买界面
-- @Note:   None

local diamondCurrency = class("diamondCurrency",cc.Node)
utils.diamondCurrency = diamondCurrency

function diamondCurrency:ctor( ev )
    utils.loadCCB( self, "ccbi/DiamondComp.ccbi" )
    self.m_curComp = utils.getExtendClass("currencyComponent"):create(nil,'2')
    local sf = utils.getSafeSprite(self.m_curComp:getIcon(),'blankFrame.png')
    self.m_iconNode:addChild(sf)
    registerScriptObserver(self, self.onPayment, MSG_TOOL_CHANGE)
    self:registerScriptHandler(function ( event )
        if event == "cleanup" then
            unregisterScriptObserver(self, MSG_TOOL_CHANGE)
            if ev then
                ev:remove(self.setNum,self)
            end
        end
    end)

    self:setNum()

    if ev then
        ev:add(self.setNum,self)
    end
end

function diamondCurrency:onClickDiamond( pSender )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
    PopupViewController:call("addPopupView", view)
end

function diamondCurrency:onPayment(  )
    self:runAction(utils.getDelayAction(1,function ( )
        self:setNum()
    end))
end

function diamondCurrency:setNum(  )
    local currNum = self.m_curComp:getNum()
	self.m_numTxt:setString(utils.splitNum( currNum ))
end

return diamondCurrency