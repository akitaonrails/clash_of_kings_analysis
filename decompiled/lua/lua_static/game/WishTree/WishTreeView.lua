--许愿树界面
local WishTreeView = class("WishTreeView",  function()
    return PopupBaseView:create()
end)

function WishTreeView:create()
    local view = WishTreeView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "HeroBP_face")

    local winSize =  GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.WishTree.WishTreeView_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_RootNode")

   -- Drequire("game.WishTree.WishTreeView_ui"):create(view, 0)
    if view:initView() then return view end
end

function WishTreeView:ctor()
    self.ctrl = require("game.WishTree.WishTreeController").getInstance()
  
end

function WishTreeView:initView()
    self.ctrl:reqData()
    return true
end
function WishTreeView:onCleanup()
   
end 
function WishTreeView:refreshUI()
   --任务
   local offest = self.ui.m_tbTask:getContentOffset()
    self.ui:setTableViewDataSource("m_tbTask", self.ctrl.taskData)
    if offest.y <= 0 then
        self.ui.m_tbTask:setContentOffset(cc.p(0,offest.y))
    end
    if self.ctrl.todayItemId ~= "" then
        self.ui.m_lbTodayItem:setString(getLang("380202"))
        self.ui.m_nodeItem:removeAllChildren()
        local itemData = {itemId = self.ctrl.todayItemId,type = 0}
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeItem, 64, nil, nil, nil, true)
        self.ui.m_nodeItem:setPosition(cc.p( self.ui.m_lbTodayItem:getPositionX() + self.ui.m_lbTodayItem:getContentSize().width +40,self.ui.m_lbTodayItem:getPositionY()))
    else
        self.ui.m_lbTodayItem:setString(getLang("380202")..getLang("600115"))
    end
    self.ui.m_lbTodayUse:setString(getLang("380203")..self.ctrl.todayUse)
    --倒计时
    if self.ctrl.todayEndTime > getTimeStamp() then
        if not self.entry then
            self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:updateTime(dt)
                    end, 1, false))
             self:updateTime(0)
        end
    end
  
end
function WishTreeView:onEnter()
    self:setTitleName(getLang("380200"))
    self.ui.m_labelTitle:setString(getLang("380200"))
    registerScriptObserver(self, self.refreshUI, "WishTree_refresh")
end
function WishTreeView:onClickRewardBtn()
    -- local view = Drequire("game.WishTree.WishTreeTipView"):create()
    local view = Drequire('game.WishTree.WishTreeRewardView'):create()
    PopupViewController:addPopupView(view)
end
function WishTreeView:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
   
    unregisterScriptObserver(self, "WishTree_refresh")
end

---活动倒计时
function WishTreeView:updateTime(dt)
    local leftTime = self.ctrl.todayEndTime -  getTimeStamp()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("150889", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("150889"))
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
	end
	
end


return WishTreeView
