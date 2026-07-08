local BuyMoreGetMoreController = class("BuyMoreGetMoreController")
local BuyMoreGetMoreInstance = nil

local BuyMoreGetMoreInstance = BuyMoreGetMoreInstance or nil
function BuyMoreGetMoreController.getInstance()
	if BuyMoreGetMoreInstance == nil then
		BuyMoreGetMoreInstance = BuyMoreGetMoreController.new()
	end
	return BuyMoreGetMoreInstance
end

function BuyMoreGetMoreController:ctor()
	self.activityId = "57743"
    self.m_currentIndex = -1

    LiBaoController.getInstance():getLibaoPayedOkViewEvent():add(self.onPaymentBack,self)
end

function BuyMoreGetMoreController:onPaymentBack( tbl )
    if not self or not self:checkOpen() then
        return
    end
    self.m_boxCount = nil
end

-- 必须实现的函数，按钮显示
function BuyMoreGetMoreController:checkOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("festival_recharge_a") and ActivityController.getInstance():isActivityOpenWithTime(self.activityId) then
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function BuyMoreGetMoreController:getTipsCount()
    if not self.m_boxCount then
        self.m_boxCount = {
            num = 0
        }
        self:reqActivityInfor()
    end
    return self.m_boxCount.num
end

-- 必须实现的函数，创建对应页面
function BuyMoreGetMoreController:createView(viewSize)
    local view = Drequire("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function BuyMoreGetMoreController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function BuyMoreGetMoreController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11BuyMoreGetMore_face")
    local icon = "anni11NA_buymore_icon.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function BuyMoreGetMoreController:getRedDotNum()
    return 0
end

function BuyMoreGetMoreController:reqActivityInfor()
    utils.requestServer( 'festival_main.data', 
        {{"activityId", CCString:create(self.activityId)},
        }, nil, function ( tbl )
        self.m_activityData = tbl
        self.m_currentIndex = -1
        self:checkRedDot(tbl)
        CCSafeNotificationCenter:postNotification("BuyMoreGetMoreController_reqActivityInfor_callback")
    end )
end

function BuyMoreGetMoreController:checkRedDot(tbl)
    if not tbl or not tbl.rewards then
        return
    end
    if not self.m_boxCount then
        self.m_boxCount = {
            num = 0
        }
    end
    self.m_boxCount.num = 0
    for index, value in ipairs(tbl.rewards) do
        if value.state == "1" then
            self.m_boxCount.num = self.m_boxCount.num + 1
        end
    end
    self:pushUpdateTipCountMsg()
end

function BuyMoreGetMoreController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

function BuyMoreGetMoreController:reqGetReward(index)
    if self.m_inReq then
        return
    end
    self.m_inReq = true
    utils.requestServer( 'festival_main.reward', 
        {{"activityId", CCString:create(self.activityId)}, 
         {"stage", CCInteger:create(tonumber(index))},
         {"isAll",CCBool:create(true)}
        }, nil, function ( tbl )
        self.m_inReq = false
        self.m_activityData = tbl
        self.m_currentIndex = -1
        self:checkRedDot(tbl)
        createTableFlyReward(tbl.rewardArr)
        CCSafeNotificationCenter:postNotification("BuyMoreGetMoreController_reqActivityInfor_callback") --这里全部领取 
       -- CCSafeNotificationCenter:postNotification("BuyMoreGetMoreController_reqGetReward_callback", CCString:create(index))
    end )
end

function BuyMoreGetMoreController:isLastCell(index)
    return index == #self.m_activityData.rewards
end

function BuyMoreGetMoreController:getCurrentIndex()
    if self.m_currentIndex >= 0 then
        return self.m_currentIndex
    end
    self.m_currentIndex = #self.m_activityData.rewards
    for index, value in ipairs(self.m_activityData.rewards) do
        if value.state == "0" then
            self.m_currentIndex = index
            break
        end
    end
    return self.m_currentIndex
end

return BuyMoreGetMoreController