local PlotCheckinController = class("PlotCheckinController")
local _PlotCheckinController = nil

function PlotCheckinController:getInstance()
    if _PlotCheckinController == nil then
        _PlotCheckinController = PlotCheckinController.new()
    end
    return _PlotCheckinController
end

-- npctalkview用到的类型 与其它功能无关
PlotCheckinGotoType = 
{
    Default = 0, -- 小公主
	Worker = 1,
	Citizen = 2,
    Head = 3,
    GuideWoman = 4, -- 阿加莎
    Clown = 5, -- 小丑
    MouseMerchant = 6,  --好运街活动的老鼠商人
    OldKing = 7,--剧情打卡活动老国王
}
function PlotCheckinController:ctor()
	self.endTime = 0
    self.activityId = "57727"
    self.rewards = nil
    self.rewardArr = nil
    self.rewardsCfg = {}
    self:getPlotCheckinConfig()
end
---------------Command------------------
-- 获取活动数据
function PlotCheckinController:requestPlotData() 
    local params = {
        {"activityId", CCString:create(self.activityId)}
    }
    utils.requestServer("festival_main.data", params, nil, function ( tbl )
        self.endTime = tonumber(tbl.endTime)
        self.activityId = tbl.activityId
        self.rewards = tbl.rewards
        gNotifierCenter:trigger("PlotCheckin_GetDataBack",true)
	end )
end
-- 领取章节奖励
function PlotCheckinController:requestPlotRewards(stage) 
    local params = {
        {"activityId", CCString:create(self.activityId)},
        {"stage", CCInteger:create(stage)}
    }
    utils.requestServer("festival_main.reward", params, nil, function ( tbl )
        self.rewardArr = tbl.rewardArr
        self.rewards = tbl.rewards
        createTableFlyReward(tbl.rewardArr)
        gNotifierCenter:trigger("PlotCheckin_GetRewardsBack",true)
	end )
end

---------------Command------------------
-- 必须实现的函数，按钮显示
function PlotCheckinController:checkOpen()
    -- if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_dailytask_a") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function PlotCheckinController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function PlotCheckinController:createView(viewSize)
    local view = Drequire("game.anniversary11.PlotCheckin.PlotCheckinMainView"):create(viewSize)
    return view
end

-- 必须实现的函数：名字
function PlotCheckinController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function PlotCheckinController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    local icon = "anni11NA_icon_57727.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
        -- tpic:setPosition(-5,0)
		tpic:setScale(scale)
    end
    return tpic
end
-- 红点显示
function PlotCheckinController:getRedDotNum()
    if not self:checkOpen() or not self.plotCheckinConfig then
        return 0
    end

    if #self.plotCheckinConfig == 0 then
        return 0
    end

    local count = 0
    for i = 1, #self.plotCheckinConfig do
        local _stamp = GlobalData:call("getTimeStamp")
        local _time = (tonumber(self.plotCheckinConfig[i].start) / 1000) - _stamp
        local status = cc.UserDefault:getInstance():getStringForKey("PlotCheckin_showStarAnim_"..i, "")
        if status ~= "1" and _time < 0 then 
            count = count + 1
        end
    end
    return count
end

function PlotCheckinController:isOpen()
    if self.endTime == 0 or GlobalData:call("getTimeStamp") > self.endTime then
        return false
    end
    return true
end

function PlotCheckinController:getPlotCheckinConfig()
    if  self.plotCheckinConfig   then 
        return  self.plotCheckinConfig 
    end 

    local config = luaXmlController:getGroupByKey("festival_story") or nil
    if config == nil then
        return false
    end
    local configArray = {}
    self.plotCheckinConfig = {}

    for _, value in pairs(config) do
        table.insert(configArray, value)
    end
    
    table.sort(configArray,function(a,b)
        return  tonumber(a.page) < tonumber(b.page) 
    end)

    local rewardsCfg = {}
    for index, value in pairs(configArray) do
        local id = value.reward
        XEvtTimer:getRewardById(id, function (rwdData, rewardId)
            if rewardId ~= id then
                return
            end
            rewardsCfg[index] = rwdData
        end)
    end
    self.rewardsCfg = rewardsCfg
    self.activityId = configArray[1].activityId
    self.plotCheckinConfig = configArray
    
    return self.plotCheckinConfig
end 

function PlotCheckinController:checkAndShowGuideView(guideData)
    
	local showStr = guideData.dialog
    local imgType = tonumber(guideData.picture)
	require("game.CommonPopup.LuaNpcTalkView")
	local view = LuaNpcTalkView.create({getLang(showStr)}, imgType)
	if view == nil then
		return
	end
	local callback = function ( )
        Dprint("PlotCheckinMainView:onBtnGetRewards")
        local gotoType = tonumber(guideData.action)
        local activityId = ""
        if gotoType == 1 or gotoType == 2 or gotoType == 3 then
            if gotoType == 1 then
            activityId = "57729" -- 阶段任务
            elseif gotoType == 2 then
                activityId = "57735" -- 演武庆典
            elseif gotoType == 3 then
                activityId = "57739" -- 本期任务
            end
            gNotifierCenter:trigger("PlotCheckin_activity_goto", activityId)
        end
	end
	view.m_btn:setVisible(true)
	CCCommonUtilsForLua:call("setButtonTitle", view.m_btn, getLang("9461628"))
	view:setButtonCallBack(callback)
	PopupViewController:call("addPopupView", view)
end

function PlotCheckinController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

return PlotCheckinController