
local KingReturnRechargeView = class("KingReturnRechargeView", function()
    return cc.Layer:create()
end)

function KingReturnRechargeView:create (viewSize)
    local view = KingReturnRechargeView.new()
    Drequire("game.activity.toNewServer.KingReturnRechargeView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnRechargeView:ctor ()
	MyPrint('KingReturnRechargeView:ctor')
	self.ctl = ToNewServerController.getInstance()
	self.rechargeCtl = self.ctl.rechargeCtl
	ToNewServerController.getInstance():sendGetRewardDetail()
end

function KingReturnRechargeView:initView ()
    --dump("KingReturnRechargeView:initView+++")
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
    
    self.ui.m_labelDesc:setString(_lang_1('176208', self.ctl.returnGold))

    return true
end

function KingReturnRechargeView:cellSizeForTable (table, index)
    -- dump("KingReturnRechargeView:cellSizeForTable+++ "..index)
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

function KingReturnRechargeView:onEnter ()
    registerScriptObserver(self, self.getDataBack, 'ToNewServerController:refreshFromData')
end

function KingReturnRechargeView:onExit ()
    unregisterScriptObserver(self, 'ToNewServerController:refreshFromData')
end

function KingReturnRechargeView:onBuyButtonClick ()
    -- dump("KingReturnRechargeView:onGetButtonClick() ~~~~~~~")
    self.ui.m_buyButton:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_exchangeId)
end

function KingReturnRechargeView:pushUpdateTipCountMsg ()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnRecharge"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 界面初始化数据
function KingReturnRechargeView:getDataBack ()
    -- dump(self.class, "KingReturnRechargeView:getDataBack()")
    self:initData()
end

function KingReturnRechargeView:initData ()
    local showData = self.rechargeCtl:getData()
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

function KingReturnRechargeView:initRewardList ()
    -- dump(self.m_showData, "show data++",10)
    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
    self:pushUpdateTipCountMsg()
end

return KingReturnRechargeView

