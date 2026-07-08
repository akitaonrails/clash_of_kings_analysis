local WomensDayCakeStoreView = class("WomensDayCakeStoreView", function()
	return cc.Layer:create()
end)

WomensDayCakeStoreView.__index = WomensDayCakeStoreView
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
 
function WomensDayCakeStoreView:create(parent)
	local view = WomensDayCakeStoreView.new()
	Drequire("game.activity.WomensDay.WomensDayCakeStoreView_ui"):create(view, 0)
	if view:initView(parent) then
		return view
	end
end

function WomensDayCakeStoreView:initView(parent)
	self.tblIndex = 1
	return true
end

function WomensDayCakeStoreView:updateView()
	dump("WomensDayCakeStoreView:updateView+++")
	self:changeData(self.tblIndex)
end

function WomensDayCakeStoreView:changeData(index)
	self.tblIndex = index
	local data = MakeController:getData(actId_MakeCakesOnWomensDay)
	local tblData = data.tblMyCakes
	self.ui.m_selectSpL:setVisible(false)
	self.ui.m_selectSpR:setVisible(false)
	self.ui.m_labelNoCakeTip:setVisible(false)
	if index == 2 then 
		tblData = data.tblRcvCakes
		self.ui.m_selectSpR:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSend, getLang("500054")) 
	else
		self.ui.m_selectSpL:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSend, getLang("500043")) 
	end
	self.ui.m_tipL:setString(getLang("500036", data.todayUseCnt, data.todayUseCntLimit))
	self.ui.m_tipR:setString(getLang("500037", data.todayUseRcvCnt, data.todayUseRcvCntLimit))
	-- dump(tblData,"tblData+++")
	local hasCake = #tblData > 0
	self.ui.m_btnSend:setEnabled(hasCake)
	self.ui.m_btnEat:setEnabled(hasCake)
	if not hasCake then 
		tblData = index==1 and {"emptyL"} or {"emptyR"}
		MakeController.selectedCakeInfo = nil
		self.ui.m_labelNoCakeTip:setVisible(index==1)
	else
		MakeController.selectedCakeInfo = tblData[1][1]
	end
	self.ui:setTableViewDataSource("m_listTableView", tblData)
    CCSafeNotificationCenter:postNotification(MSG_CAKE_STORE_CELL_TOUCH_CHANGED)
end

function WomensDayCakeStoreView:onMyCakeClick()
	self:changeData(1)
end

function WomensDayCakeStoreView:onMyRcvCakeClick()
	self:changeData(2)
end

function WomensDayCakeStoreView:onEatBtnClick()
	if MakeController.selectedCakeInfo then
		 MakeController:reqEatCake(actId_MakeCakesOnWomensDay)
	end
end

function WomensDayCakeStoreView:onSendBtnClick()
	if not MakeController.selectedCakeInfo then
		dump("hxq 1")
		return
	end
	local data = MakeController:getData(actId_MakeCakesOnWomensDay)
	if data.myCakeCnt < 1 then
		CCCommonUtilsForLua:call("flyHint","","",getLang("500038"))--500038=当前没有任何自制蛋糕，快去制作一个吧~
		return
	end
	if self.tblIndex == 2 then 
		if data.rcvCakeCnt < 1 then
			return
		end 
	end
    PopupViewController:call("removeAllPopupView")
	-- dump(MakeController.selectedCakeInfo, "WomensDayCakeStoreView:onSendBtnClick+++",10)
	MakeController:reqSendCake(actId_MakeCakesOnWomensDay)
end

function WomensDayCakeStoreView:onReqHelpMakexxx()
	MakeController:reqHelpMakexxx({goodsId=MakeController.curReqGoodsId, dialog1="110246", dialog2="500042"})
end

function WomensDayCakeStoreView:onUpdateCakeInStore()
	local function func()
		MakeController:reqCakeInStore(actId_MakeCakesOnWomensDay)
	end
	local callFunc = cc.CallFunc:create(func)
	self:runAction(cc.Sequence:create(cc.DelayTime:create(0.5), callFunc))
end

function WomensDayCakeStoreView:onEnter()
    registerScriptObserver(self, self.updateView, MakeController.CakeInStoreMsg)
    registerScriptObserver(self, self.onUpdateCakeInStore, MakeController.EatCakeMsg)
    registerScriptObserver(self, self.onUpdateCakeInStore, MakeController.SendFestivalGiftMsg)
   	registerScriptObserver(self, self.onReqHelpMakexxx, MSG_MAKE_XXX_REQ_HELP)
    MakeController:reqCakeInStore(actId_MakeCakesOnWomensDay)
end

function WomensDayCakeStoreView:onExit()
   	unregisterScriptObserver(self, MSG_MAKE_XXX_REQ_HELP)
    unregisterScriptObserver(self, MakeController.CakeInStoreMsg)
    unregisterScriptObserver(self, MakeController.SendFestivalGiftMsg)
    unregisterScriptObserver(self, MakeController.EatCakeMsg)
end

return WomensDayCakeStoreView