--@Description: 节日活动宝箱抽奖控制类
--@Author: HanXiaoQiang
--@Date: 2019-12-10 14:01:19
--@LastEditTime: 2019-12-11 10:25:52
--@LastEditors: HanXiaoQiang

local FestivalLuckyDrawController = class("FestivalLuckyDrawController")

local FestivalLuckyDrawInstance = FestivalLuckyDrawInstance or nil
-------------------------------- LuckyDrawCmd begin --------------------------------

local SendLuckyDrawCmd = class("SendLuckyDrawCmd", LuaCommandBase)
function SendLuckyDrawCmd.req(activityId)
	local ret = SendLuckyDrawCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(activityId))
	ret:send()
end

function SendLuckyDrawCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalLuckyDrawController.getInstance():luckyDrawCallBack(tbl,params)
	return true
end

-------------------------------- LuckyDrawCmd end --------------------------------

function FestivalLuckyDrawController.getInstance()
	if FestivalLuckyDrawInstance == nil then
		FestivalLuckyDrawInstance = FestivalLuckyDrawController.new()
	end
	return FestivalLuckyDrawInstance
end

function FestivalLuckyDrawController:ctor()
	self.m_data = {}
	self.activityId = '57534'
end

--@description: 请求活动数据
--@param : actId
--@return: 
function FestivalLuckyDrawController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId), self)
end

--@description: 返回活动数据
--@param : actId
--@return: table
function FestivalLuckyDrawController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return clone(tblData)
	else
		return nil
	end
end


--@description: 小红点逻辑
--@param : actID
--@return: 小红点显示数字
function FestivalLuckyDrawController:getRedDotNum(activityId)		
	return self:getCanDrawTimes(activityId)
end

--@description: 解析服务器返回数据
--@param : table,dictionary
--@return: 
function FestivalLuckyDrawController:parseData(tbl, params)
	-- dump(tbl,"hxq FestivalLuckyDrawController:parseData tbl is")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}
	--freeTimes:免费次数
	tblData["freeTimes"] = atoi(tbl.freeTimes)

	--needItemId:开箱消耗道具
	if tbl.itemId then
		tblData["needItemId"] = tbl.itemId
	end

	--maxOpenTimes:每日最大次数
	tblData["maxOpenTimes"] = atoi(tbl.maxOpenTimes)

	--openTimes:今日已开启次数
	tblData["openTimes"] = atoi(tbl.openTimes)

	--baseRwdId:保底奖励id
	if tbl.mustReward then
		tblData["baseRwdId"] = tbl.mustReward
	end

	--randomRwdId:随机奖励Id
	if tbl.randomReward then
		tblData["randomRwdId"] = tbl.randomReward 
	end

	--开启一次宝箱需要的钥匙数量
	tblData["needNum"] = math.max(atoi(tbl.needNum),1) --至少是1
	
	if tbl.waitEnd then
		tblData.waitEnd = tonumber(tbl.waitEnd)/1000
	  end
	if tbl.status then
		tblData.isWaitOpen = tbl.status == "1"
	end

	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

--@description: 检查能否开启宝箱
--@param : actId
--@return: bool
function FestivalLuckyDrawController:getCanDrawTimes(activityId)
    local data = self:getData(activityId)
    --活动数据？
	if data then		
		--超出限制？
		if data.openTimes >= data.maxOpenTimes then
			return 0
		end
		--道具
		local toolInfo = ToolController:call("getToolInfoForLua",tonumber(data.needItemId))
		local toolNum = toolInfo == nil and 0 or toolInfo:call("getCNT")
		local times = math.floor(toolNum / data.needNum)
		return math.min(data.freeTimes + times, data.maxOpenTimes - data.openTimes)
	end
	
	return 0
end

--发送开启宝箱协议
function FestivalLuckyDrawController:doLuckyDrawAction(activityId)
    SendLuckyDrawCmd.req(activityId)
end

--@description: 处理抽奖结果
--@param : table,dictionary
--@return: 
function FestivalLuckyDrawController:luckyDrawCallBack(tbl,params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
	-- dump(tbl,"hxq FestivalLuckyDrawController:luckyDrawCallBack tbl is ")
	if tbl.mustRewardArray or tbl.randomRewardArray then
		local allRewards = {}
		for k, v in pairs(tbl.mustRewardArray or {}) do
			allRewards[#allRewards + 1] = v
		end
		for k, v in pairs(tbl.randomRewardArray or {}) do
			allRewards[#allRewards + 1] = v
		end
		
		local function callBack()	
			createTableFlyReward(allRewards)
		end
		local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(allRewards, getLang("9200137"))
		if not view then
			callBack() 
			return 
		end
		view:setCalllBack(callBack)
		PopupViewController:call("addPopupView", view)      
	end
	self:parseData(tbl,params)
end

--@description: 获取预览界面中的rewardId
--@param : 活动Id
--@return: table
function FestivalLuckyDrawController:getPreviewRewardIds(activityId)
	local res = {}
	local data = self:getData(activityId)
	if data then
		if data.baseRwdId then			
			table.insert(res,data.baseRwdId)
		end
		if data.randomRwdId then
			local tempArr = string.split(data.randomRwdId,"|")
			local rewardId
			for _, str in pairs(tempArr) do
				rewardId = string.split(str,";")[1]
				if rewardId then
					table.insert(res,rewardId)
				end
			end
		end
	end
	return res
end
--开启宝箱倒计时
function FestivalLuckyDrawController:reqWaitOpen(actId,successCallBack)
    utils.requestServer( 'festivalview.reset', 
            {{"activityId",CCString:create(actId)}}, nil, function ( tbl )
			 self:parseData(tbl)

            end ,nil)

end

-------------入口移植-----------------

--日常奖励入口需要实现方法
function FestivalLuckyDrawController:getViewKey()
    -- 活动的key
    return "festivalLuckyDraw"
end

function FestivalLuckyDrawController:checkOpen()
    local open = isFunOpenByKey('box_festival_ramadan')
    if not open then
        return
    end
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "entrance")
    if entrance ~= '1' then
        return false
    end
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return false end
	local nowtime = tonumber(GlobalData:call("getWorldTime"))  
	local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
    if nowtime >= sT and nowtime < eT then
        self:downLoadRes(self.activityId)
		return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalLuckyDrawController:getTipsCount()
    -- return self:getRedDotNum()
	return 0
end

-- 必须实现的函数，创建对应页面
function FestivalLuckyDrawController:createView(viewSize)
    local view = Drequire("game.FestivalActivities.luckyDraw.WelfareLuckyDrawNode"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数
function FestivalLuckyDrawController:getObjName()
    local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "festival_info"),"|")
    if #festival_info>=3 then
        return getLang(festival_info[3])
    else
        return ''
    end
end

-- 必须实现的函数
function FestivalLuckyDrawController:getObjIcon()
	local obj = ActivityController:call("getActObj", self.activityId)
	if obj then
		obj:loadActivityRes()
	end
    local icon = "activity_57534_icon.png"
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
	tpic:setScale(0.5)
    return tpic
end

-- 下载资源
function FestivalLuckyDrawController:downLoadRes(activityId)
    local v = activityId
    local dynamicMd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicMd5")
    local dynamicAndroidmd5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicAndroidmd5")
    local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "dynamicRes")
    local downLevel = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  v, "down_level")
    local md5 = isAndroid() and dynamicAndroidmd5 or dynamicMd5
    if md5 ~= "" and dynamicRes ~= "" and downLevel ~= "" and not DynamicResourceController2:call("checkDynamicResource", dynamicRes) then
        DynamicResourceController2:call("initFunPackResource", dynamicRes, md5, tonumber(downLevel), 1)
    end
end

return FestivalLuckyDrawController