
local KingReturnConsumeView = class("KingReturnConsumeView", function()
    return cc.Layer:create()
end)

function KingReturnConsumeView:create (viewSize)
    local view = KingReturnConsumeView.new()
    Drequire("game.activity.toNewServer.KingReturnConsumeView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnConsumeView:ctor ()
	MyPrint('KingReturnConsumeView:ctor')
	self.ctl = ToNewServerController.getInstance()
	self.consumeCtl = self.ctl.consumeCtl
	ToNewServerController.getInstance():sendGetRewardDetail()
end

function KingReturnConsumeView:initView ()
    --dump("KingReturnConsumeView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    local spr = nil
    local icon = CCLoadSprite:call("getSF", "UserDragonReward.png")
    if icon ~= nil then
        spr = CCLoadSprite:call("createSprite", "UserDragonReward.png")
    else
        dump("error:dragon gift bg icon is not found+++")
        spr = CCLoadSprite:call("createSprite", "banner.png")
        self.ui.m_pNodePic:setScale(1)
    end
    -- self.ui.m_pNodePic:addChild(spr)

    self:initData()
    
    self.ui.m_labelDesc:setString(_lang_1('176205', self.ctl.returnGold))

    return true
end

function KingReturnConsumeView:cellSizeForTable (table, index)
    -- dump("KingReturnConsumeView:cellSizeForTable+++ "..index)
    if not self.m_showData[index+1] then
        return 640,150
    end
    local rewardNum = #self.m_showData[index+1].rewards
    local width = 640
    local height = 150
    if rewardNum > 1 then
        height = 150 + math.floor((rewardNum-1)/5) * 84
    end
    return width, height
end

function KingReturnConsumeView:onEnter ()
    registerScriptObserver(self, self.getDataBack, 'ToNewServerController:refreshFromData')
end

function KingReturnConsumeView:onExit ()
    unregisterScriptObserver(self, 'ToNewServerController:refreshFromData')
end

function KingReturnConsumeView:onBuyButtonClick ()
    -- dump("KingReturnConsumeView:onGetButtonClick() ~~~~~~~")
    self.ui.m_buyButton:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_exchangeId)
end

function KingReturnConsumeView:pushUpdateTipCountMsg ()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnConsume"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 界面初始化数据
function KingReturnConsumeView:getDataBack ()
    -- dump(self.class, "KingReturnConsumeView:getDataBack()")
    self:initData()
end

function KingReturnConsumeView:initData ()
    local showData = self.consumeCtl:getData()
    if not showData then return end
    showData = showData.tasks
    self.m_curDay = 1

    self.m_showData = {}
    for k,v in pairs(showData) do
    	local data = v
        local rwd = GlobalData:call("getCachedRewardData", data.rewardId)
        data.rewards = arrayToLuaTable(rwd)
        data.flag = 0 -- 是否已领取
        data.currentDay = self.m_curDay
        data.myDay = day
        data.isBuy = false
        table.insert(self.m_showData, data)
    end

    self:initRewardList()
end

function KingReturnConsumeView:initRewardList ()
    -- dump(self.m_showData, "show data++",10)
    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
    self:pushUpdateTipCountMsg()
end

return KingReturnConsumeView

