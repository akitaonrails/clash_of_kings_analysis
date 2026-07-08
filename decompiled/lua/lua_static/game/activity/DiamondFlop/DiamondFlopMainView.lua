
--钻石翻牌活动
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DiamondFlopMainView = class("DiamondFlopMainView", function()
        return PopupBaseView:create()
    end)

function DiamondFlopMainView:ctor()
     self.ctrl = require("game.activity.DiamondFlop.DiamondFlopCtr"):getInstance()
     self.curIdx = 1
    
end


function DiamondFlopMainView:create(data)
    local view = DiamondFlopMainView.new()
     CCLoadSprite:call("loadDynamicResourceByName", "DiamondFlop_face")
     Drequire("game.activity.DiamondFlop.DiamondFlopMainView_ui"):create(view, 1)
    if view:initView(data) then return view end
end
function DiamondFlopMainView:initView(data)
    self.ui.m_TVCards:registerScriptHandler(function(tab, cell) self:tableCellCardsTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.ui.m_titleTxt:setString(getLang("52132111"))
    self.ctrl:reqData()
    self.ui.m_TVCards:setDelegate()
    self.oneItemWidth = 151
    utils.attachBackFrom(self, self.ctrl.m_actId)
    return true
end
function DiamondFlopMainView:scrollViewDidScroll(tab)
    local offset = self.ui.m_TVCards:getContentOffset()
    local contentSize = self.ui.m_TVCards:getContentSize()
    local viewSize = self.ui.m_TVCards:getViewSize()
    self.ui.m_arrowLeftSpr:setVisible( offset.x < 0 )
    self.ui.m_arrowRightSpr:setVisible(viewSize.width - contentSize.width < offset.x)
end
function DiamondFlopMainView:onBtnRight()
    local offset = self.ui.m_TVCards:getContentOffset()
    local contentSize = self.ui.m_TVCards:getContentSize()
    local viewSize = self.ui.m_TVCards:getViewSize()
    local x = offset.x - self.oneItemWidth
    local newx = x < viewSize.width - contentSize.width and viewSize.width - contentSize.width or x
    self.ui.m_TVCards:setContentOffset(cc.p(newx,offset.y))
    self.ui.m_arrowLeftSpr:setVisible(newx < 0 )
    self.ui.m_arrowRightSpr:setVisible(viewSize.width - contentSize.width < newx)

   
end
function DiamondFlopMainView:onBtnLeft()
    local offset = self.ui.m_TVCards:getContentOffset()
    local contentSize = self.ui.m_TVCards:getContentSize()
    local viewSize = self.ui.m_TVCards:getViewSize()
    local x = offset.x + self.oneItemWidth
    local newx = x >= 0 and 0 or x
    self.ui.m_TVCards:setContentOffset(cc.p(newx,offset.y))
    self.ui.m_arrowLeftSpr:setVisible( newx < 0 )
    self.ui.m_arrowRightSpr:setVisible(viewSize.width - contentSize.width < newx)
end
    
function DiamondFlopMainView:refreshUI()
    local myDiamond = PlayerInfoController:getCrystalGold()
     self.ui.m_lbDiamond:setString(myDiamond)
     self.ui.m_flopMain:setVisible(self.ctrl.chooseTreasureId == 0 )
     self.ui.m_lbLeftTimes:setString(getLang("52132121",self.ctrl.leftIdentifyTimes))
    
    if self.ctrl.chooseTreasureId == 0  then
        local curInfo = self.ctrl.treasureInfo[self.curIdx]
        self.rewardId = curInfo.rareReward or ""
        self:getRewardBack()
       
        curInfo.isSelect = true
        local offest = self.ui.m_TVCards:getContentOffset()
        self.ui:setTableViewDataSource("m_TVCards", self.ctrl.treasureInfo)
        if offest.x <= 0 then
            self.ui.m_TVCards:setContentOffset(cc.p(offest.x,0))
         end
        self.ui.m_btnIdentify:setEnabled(self.ctrl.leftIdentifyTimes > 0 )
       
    else
        if  self.diamondFlopView then
            self.diamondFlopView:removeFromParent()
            self.diamondFlopView = nil
        end
        self.diamondFlopView = Drequire("game.activity.DiamondFlop.DiamondFlopView"):create()
        if self.diamondFlopView then
            self:addChild(self.diamondFlopView )
            self.diamondFlopView:refreshUI()
        end
         
         
    
       
    end
 
end

function DiamondFlopMainView:getRewardBack(ref)
	if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
	else
		
        local rewardData = arrayToLuaTable(reward)
        for i, v in ipairs(rewardData) do
            v.value.num =  v.value.num * 2
        end
       
		if not table.isNilOrEmpty(rewardData) then
          
           self.ui:setTableViewDataSource("m_listTableView",rewardData)
        end
    end
end

---活动倒计时
function DiamondFlopMainView:updateTime(dt)
	if not self.ctrl.endTime then return end
	 local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
	
end
function DiamondFlopMainView:onClickDiamond()
    LogController:postEventLog("log_DiamondFlopAct", {tag = "ClickDiamond",uid = PlayerInfoController:getUid(), time=getTimeStamp()})
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
    PopupViewController:call("addPopupView", view)
end

function DiamondFlopMainView:payFinished()
   self.ctrl:reqData()
end

function DiamondFlopMainView:onClickHelp()
    LogController:postEventLog("log_DiamondFlopAct", {tag = "ClickHelp",uid = PlayerInfoController:getUid(), time=getTimeStamp()})
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52132129"))
	PopupViewController:addPopupView(view)
end

function DiamondFlopMainView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DiamondFlopMainView:onExit()
    unregisterScriptObserver(self, "MSG_REFRESH_CRYSTAL")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "DiamondFlop_refresh")
    self:getScheduler():unscheduleScriptEntry(self.entry)
 
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function DiamondFlopMainView:onEnter()
    local function updateDiamond()
        local myDiamond = PlayerInfoController:getCrystalGold()
        self.ui.m_lbDiamond:setString(myDiamond)
    end

    registerScriptObserver(self, updateDiamond, "MSG_REFRESH_CRYSTAL")
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "DiamondFlop_refresh")
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:updateTime(dt)
           end, 1, false))
    self:updateTime(0)
end
function DiamondFlopMainView:tableCellCardsTouched(tab, cell)
    if cell then
        local idx = cell:getIdx() + 1
        if idx == self.curIdx then return end
        local lastInfo = self.ctrl.treasureInfo[self.curIdx]
        lastInfo.isSelect = false
        self.curIdx = idx
        self:refreshUI()
    end
end
function DiamondFlopMainView:onClickBtnReward()
    local data = {title = "52132122",rewards = self.ctrl.allRewards}
    local view = Drequire("game.activity.DiamondFlop.DiamondFlopRewardView"):create(data)
    PopupViewController:addPopupView(view)
end

function DiamondFlopMainView:onClickBtnIdentify()
    if self.curIdx == 0 then return end
    local id = self.ctrl.treasureInfo[self.curIdx].id
    if not id then return end
    self.ui.m_btnIdentify:setEnabled(false)
    self.ctrl:reqIdentify(id)

end


return DiamondFlopMainView
  