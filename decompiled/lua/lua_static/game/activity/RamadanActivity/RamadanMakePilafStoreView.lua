local RamadanMakePilafStoreView = class("RamadanMakePilafStoreView", function()
	return cc.Layer:create()
end)

RamadanMakePilafStoreView.__index = RamadanMakePilafStoreView
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
local RamadanMakePilafStoreCell = Drequire("game.activity.RamadanActivity.RamadanMakePilafStoreCell")
local RamadanMakePilafRecordCell = Drequire("game.activity.RamadanActivity.RamadanMakePilafRecordCell")
 
function RamadanMakePilafStoreView:create(actId)
	local view = RamadanMakePilafStoreView.new()
	Drequire("game.activity.RamadanActivity.RamadanMakePilafStoreView_ui"):create(view, 0)
	if view:initView(actId) then
		return view
	end
end

function RamadanMakePilafStoreView:initView(actId)
	--  self:call("setModelLayerOpacity", 0)
	self.actId = actId
	self.tblIndex = 1
	self:registerTouch()
	return true
end

function RamadanMakePilafStoreView:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
			if  touchInside(self, x, y) then
				return true
			  end 		
			 return false
        elseif eventType == "ended" then         
        end
     end    
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
     self:setSwallowsTouches(true)  
  end


function RamadanMakePilafStoreView:updateView()
	dump("RamadanMakePilafStoreView:updateView+++")
	self:changeData(self.tblIndex)
end

function RamadanMakePilafStoreView:changeData(index)
	self.tblIndex = index
	local data = MakeController:getData(self.actId)
    self.ui.m_selectSpL:setVisible(false)
    self.ui.m_selectSpM:setVisible(false)
	self.ui.m_selectSpR:setVisible(false)
	self.ui.m_storeBtnNode:setVisible(index == 1)
	self.ui.m_labelNoCakeTip:setVisible(false)
	self.ui:setTableViewDataSource("m_listTableView", {})
	self.ui:setTableViewDataSource("m_listTableView2", {})
	self.ui:setTableViewDataSource("m_listTableView3", {})

	self.ui.m_pLabelTittleL:setColor(cc.c3b(140,147,153))
	self.ui.m_pLabelTittleM:setColor(cc.c3b(140,147,153))
	self.ui.m_pLabelTittleR:setColor(cc.c3b(140,147,153))

    if index == 2 then
		self.ui.m_selectSpM:setVisible(true)
		self.tblData = data.tblReceiveRecords
		self.ui.m_labelNoCakeTip:setVisible(#self.tblData==0)
		self.ui.m_labelNoCakeTip:setString(getLang("650052"))
		self.ui:setTableViewDataSource("m_listTableView2", self.tblData)
		self.ui.m_pLabelTittleM:setColor(cc.c3b(248,235,192))
    elseif index == 3 then
		self.ui.m_selectSpR:setVisible(true)
		self.tblData = data.tblMakingRecords
		self.ui.m_labelNoCakeTip:setVisible(#self.tblData==0)
		self.ui.m_labelNoCakeTip:setString(getLang("650053"))
		self.ui:setTableViewDataSource("m_listTableView3", self.tblData)
		self.ui.m_pLabelTittleR:setColor(cc.c3b(248,235,192))
	else
		
		self.ui.m_selectSpL:setVisible(true)
		self.ui.m_pLabelTittleL:setColor(cc.c3b(248,235,192))
		self.tblData = data.tblAllCakes
		local hasCake =  false
		if #self.tblData > 0 and #self.tblData[1] > 1 then
			hasCake = true
		end
		self.ui.m_btnSend:setEnabled(hasCake)
		self.ui.m_btnEat:setEnabled(hasCake)
		self.ui.m_labelNoCakeTip:setString(getLang("650053"))
		self.ui.m_labelNoCakeTip:setVisible(not hasCake)
		if not hasCake then
			MakeController.selectedCakeInfo = nil
		else
			MakeController.selectedCakeInfo = self.tblData[1][2]
		end
		self.ui:setTableViewDataSource("m_listTableView", self.tblData)
	end
	self.ui.m_tipL:setString(getLang("650051", data.todayUseCnt, data.todayUseCntLimit))
	CCSafeNotificationCenter:postNotification(MSG_CAKE_STORE_CELL_TOUCH_CHANGED)
end

function RamadanMakePilafStoreView:onBtnStoreClick()
	self:changeData(1)
end

function RamadanMakePilafStoreView:onBtnReceiveClick()
	MakeController:reqCakeRecord(self.actId)
end

function RamadanMakePilafStoreView:onBtnRecordClick()
	MakeController:reqCakeRewards(self.actId)
end

function RamadanMakePilafStoreView:onEatBtnClick()
	if MakeController.selectedCakeInfo and MakeController.selectedCakeInfo ~= "+" then
		MakeController:reqEatCake(self.actId)
	end
end

function RamadanMakePilafStoreView:onSendBtnClick()
	if not MakeController.selectedCakeInfo or MakeController.selectedCakeInfo == "+" then
		return
	end
	local data = MakeController:getData(self.actId)
	if data.allCakeCnt < 1 then
		CCCommonUtilsForLua:call("flyHint","","",getLang("650053"))
		return
	end
	-- dump(MakeController.selectedCakeInfo, "RamadanMakePilafStoreView:onSendBtnClick+++",10)
    --PopupViewController:call("removeAllPopupView")
	gNotifierCenter:trigger("close_FestivalActMakeDumplingsStoreView")
	MakeController:reqSendCake(self.actId)
end

function RamadanMakePilafStoreView:onReqHelpMakexxx()
	-- MakeController:reqHelpMakexxx({goodsId=MakeController.curReqGoodsId, dialog1="110246", dialog2="500042"})
	MakeController:reqHelpMakexxx({
                    ["goodsId"] = gtblGoodsId.fakePilaf,
                    ["dialog1"] = "110246",
                    ["dialog2"] = "500042",
                    ["msgKey"] = "reqHelpMakePilaf",
                })
end

function RamadanMakePilafStoreView:onUpdateCakeInStore()
	local function func()
		MakeController:reqCakeInStore(self.actId)
	end
	local callFunc = cc.CallFunc:create(func)
	self:runAction(cc.Sequence:create(cc.DelayTime:create(0.5), callFunc))
end

function RamadanMakePilafStoreView:onEnter()
	local function callback1()
        self:changeData(2)
    end
    local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MakeController.CakeRecordMsg)
	local function callback2()
        self:changeData(3)
    end
    local handler2 = self:registerHandler(callback2)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, MakeController.CakeRewardMsg)
	registerScriptObserver(self, self.updateView, MakeController.CakeInStoreMsg)
    registerScriptObserver(self, self.onUpdateCakeInStore, MakeController.EatCakeMsg)
    registerScriptObserver(self, self.onUpdateCakeInStore, MakeController.SendFestivalGiftMsg)
   	registerScriptObserver(self, self.onReqHelpMakexxx, MSG_MAKE_XXX_REQ_HELP)
    MakeController:reqCakeInStore(self.actId)
end

function RamadanMakePilafStoreView:onExit()
   	unregisterScriptObserver(self, MSG_MAKE_XXX_REQ_HELP)
    unregisterScriptObserver(self, MakeController.CakeInStoreMsg)
    unregisterScriptObserver(self, MakeController.SendFestivalGiftMsg)
    unregisterScriptObserver(self, MakeController.EatCakeMsg)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MakeController.CakeRecordMsg)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MakeController.CakeRewardMsg)
end

return RamadanMakePilafStoreView