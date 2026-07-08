--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归服 回归礼物界面                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerGiftView = class("BackServerGiftView", function( )
    return PopupBaseView:create()
end)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
    local view = BackServerGiftView.new()
	Drequire("game.activity.backserver.gift.BackServerGiftView_ui"):create(view, 5)
	view:initView()
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftView:initView()
    self.ctl = require("game.activity.backserver.gift.BackServerGiftController").getInstance()
    self.actId = self.ctl.actId --回归专服—活动 57704

	local name  = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.actId, "name")
	local desc  = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.actId, "desc")  
	-- local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.actId, "para1")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_getBtn, getLang( "364024" ) )
    self.ui.m_lbTitle:setString(    getLang(name) )
    self.ui.m_pLabelTTF9:setString( getLang(desc) )
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward, getLang("164339")) 

	local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)
   
    --此处处理奖励信息图标
    self.rewardId = self.ctl.rewardId
    if not self.rewardId or self.rewardId == "" then return end

    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rewardData = arrayToLuaTable(reward)
		        if not table.isNilOrEmpty(rewardData) then
                    self.ui:setTableViewDataSource("m_listTableView",rewardData)
                end
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_listTableView",rewardData)
        end
    end

end

 --[[********************************************************************************************
 * onGetClick -- 领奖                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftView:onGetClick()
    utils.requestServer( 'new_bp.receive', 
        {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
        if not table.isNilOrEmpty(tbl.rewards) then
            createTableFlyReward(tbl.rewards)
            --领取按钮灰
            self.ui.m_getBtn:setTouchEnabled(false)
            --入口按钮消失
            local config = self.ctl:getIconConfig()
            UiCompoentControoller.getIconEvent():emit({icon_cfg = config, eventType = "destroy"}) 
            self:onClickClose()
        end
    end ,nil)
end

 --[[********************************************************************************************
 * onClickClose -- 关闭窗口                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function BackServerGiftView:onClickClose()
    self:call("closeSelf")
end

function BackServerGiftView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function BackServerGiftView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

function BackServerGiftView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return BackServerGiftView