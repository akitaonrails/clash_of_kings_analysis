
local integrateNewPlayerSigninView = class("integrateNewPlayerSigninView", function()
    return cc.Layer:create()
end)

function integrateNewPlayerSigninView:create(viewSize)
    local view = integrateNewPlayerSigninView.new()
    Drequire("game.WelfareIntegrate.newPlayerSignin.integrateNewPlayerSigninView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function integrateNewPlayerSigninView:initView()
    -- dump("integrateNewPlayerSignin:initView+++")
    self:refreshView()
    return true
end

function integrateNewPlayerSigninView:refreshView( )
    self.m_getRewardToday = PortActController:call("getNewHaveGetReward") -- 今天是否领奖 1为领过
    self.m_today = PortActController:call("getNewLoginDay")-- 第几天
    self.m_all7DayReward = {}
    for i=1,7 do 
        local rewardArr = PortActController:call("getNewRewardArray", i)
        if rewardArr ~= nil then
            rewardArr = tolua.cast(rewardArr, "CCArray")
            if rewardArr ~= nil then
                local data = arrayToLuaTable(rewardArr)
                if data ~= nil then
                    self.m_all7DayReward[i] = data
                    self.m_all7DayReward[i].day = i
                    self.m_all7DayReward[i].today = self.m_today+1
                    self.m_all7DayReward[i].getRewardToday = self.m_getRewardToday
                end
            end
        end
    end
    -- dump(self.m_all7DayReward, "all 7 days")
    self.ui:setTableViewDataSource("m_listTableView", self.m_all7DayReward)

    local cell = self.ui.m_listTableView:cellAtIndex(0)
    if cell then
        self.guideNode = cell:getRewardNode()
        self.guideCell = cell
    end
end

function integrateNewPlayerSigninView:onEnter()
    local function onRefresh( ref )
        self:refreshView()
        self:pushUpdateTipCountMsg()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.new.player.rd")
end

function integrateNewPlayerSigninView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.new.player.rd")
end

function integrateNewPlayerSigninView:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateNewPlayerSignin"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateNewPlayerSigninView:onClickTipBtn()
    local tips = getLang("106039").."\n"..getLang("106040").."\n"..getLang("106041").."\n"..getLang("106042").."\n"..getLang("106043")
    if GlobalData:call("isXiaoMiPlatForm") then
        tips = getLang("106039").."\n"..getLang("106040").."\n"..getLang("106041").."\n"..getLang("106042")
    end
    local view = TipsView:call("create", tips, cc.TEXT_ALIGNMENT_LEFT)
    PopupViewController:call("addPopupView", view)
end

function integrateNewPlayerSigninView:getGuideNode(key)
    -- dump(key, "integrateNewPlayerSigninView:getGuideNode 00000000000")
    if key == "LUA_UI_integrate_new_reward_get" and self.guideNode and self.guideCell then
        return self.guideNode
    end
end

return integrateNewPlayerSigninView