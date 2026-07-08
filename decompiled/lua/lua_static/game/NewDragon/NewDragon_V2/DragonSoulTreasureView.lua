local DragonSoulTreasureView = class("DragonSoulTreasureView", function()
    return PopupBaseView:create() 
end)

DragonSoulTreasureView.__index = DragonSoulTreasureView

function DragonSoulTreasureView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonSoulTreasure_face")
    CCLoadSprite:call("loadDynamicResourceByName", "science")

    Drequire("game.NewDragon.NewDragon_V2.DragonSoulTreasureView_ui"):create(self, 1)
    self.controller =  require("game.NewDragon.NewDragon_V2.DragonSoulTreasureCtr").getInstance()	
end

function DragonSoulTreasureView:create()
	local node = DragonSoulTreasureView.new()
	if node:initNode() then return node end
end

function DragonSoulTreasureView:initNode( )	
    if FunOpenController:isUnlock("fun_dragonSoul", true) == false then
        return false
    end
    self.controller:reqData()
    self.ui.m_titleTxt:setString(getLang("139377"))
	for i=1,self.controller.IETM_NUM do
        local cell = Drequire("game.NewDragon.NewDragon_V2.DragonSoulTreasureViewCell"):create(i)
        self.ui.m_nodeitems:addChild(cell)
        cell:setTag(i)
        local cellSize = cell:getContentSize()
        local x =  cellSize.width * ((i-1)%5)
        local y =   self.ui.m_nodeitems:getContentSize().height - (cellSize.height * math.floor((i-1)/5+1))
        cell:setPosition(cc.p(x,y))
    end
    
    local isPad = CCCommonUtilsForLua:isIosAndroidPad() 
    if isPad then
        self.ui.m_sprBgUp:setVisible(false)
        self.ui.m_nodeBg:setScale(0.82)
        self.ui.m_nodeitems:setScale(0.82)
        self.ui.m_pControlButton3:setPosition(ccp(289,-110))
    end
    if CCCommonUtilsForLua:call("checkBeIphoneX") then 
        self.ui.m_nodeMain:setPositionY(135)  
    end

    if CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face") then
        self.ui.m_marqJump:setString(getLang("9461058"))
        if self:timeNotOpen() then 
            self.ui.m_btnJump:setVisible(false)
            self.ui.m_marqJump:setVisible(false)
        else
            self.ui.m_btnJump:setVisible(true)
            self.ui.m_marqJump:setVisible(true)
        end
    end

	return true
end

function DragonSoulTreasureView:refreshUI( )
    self.ui.m_getFreeButton:setEnabled(true)
    local  costStr =   self.controller.resetCost == 0 and getLang("139381") or self.controller.resetCost
    self.ui.m_lbPay:setString(costStr)
    self.ui.m_lbGragonSoul:setString(self.controller.soulNum)
    self.ui:setTableViewDataSource("m_TableView",  self.controller.skillList)
end

function DragonSoulTreasureView:onClickBtnReset( )
    local function confirmFunc( )
        self.ui.m_getFreeButton:setEnabled(false)
        self.controller:reqResetData()
    end

    local func = cc.CallFunc:create(confirmFunc)
    YesNoDialog:call("showButtonAndGold", getLang("134032"), func, getLang("110031"), self.controller.resetCost)
end

function DragonSoulTreasureView:onClickBuyBtn()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("215607")
    PopupViewController:call("addPopupView", view)
end
---龙技能展示
function DragonSoulTreasureView:onClickBtnReward( ... )
    local view = Drequire("game.NewDragon.NewDragon_V2.DragonSoulTreasureSkillView"):create()
    self:addChild(view) 
end

function DragonSoulTreasureView:onEnter( )
    UIComponent:call("getInstance"):call("showPopupView",8)
    self:setTitleName(getLang("139377"))
    registerScriptObserver(self, self.refreshUI, "DragonSoulTreasureView_refresh")
    registerScriptObserver(self, self.updateSoulNum, PAYMENT_COMMAND_RETURN)
  
end

function DragonSoulTreasureView:onExit( )
    unregisterScriptObserver(self, "DragonSoulTreasureView_refresh")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN) 
end

function DragonSoulTreasureView:updateSoulNum()
    self.controller:updateSoulNum()
    self:refreshUI()
end

function DragonSoulTreasureView:onClickBtnJump()
    local view = Drequire("game.activity.DragonSoulChaser.DragonSoulChaserView"):create()
    PopupViewController:call("addPopupInView", view)
end

function DragonSoulTreasureView:getActId()
    return "57420"
end

function DragonSoulTreasureView:timeNotOpen()
    local actId = self:getActId()
    return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

return DragonSoulTreasureView