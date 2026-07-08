--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local KingsJourneyCtl = class('KingsJourneyCtl')

local ccud = cc.UserDefault:getInstance()
local instance

function KingsJourneyCtl.getInstance()
    if not instance then 
        instance = KingsJourneyCtl.new() 
    end
    return instance
end

function KingsJourneyCtl:ctor() -- 这里需要读取表
    self.activityId = "57712"
end

function KingsJourneyCtl:getDataConfig(key)

    return CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.activityId,key)     

end 

--日常奖励入口需要实现方法
function KingsJourneyCtl:getViewKey()
    -- 活动的key
    return "KingsJourneyCtl"
end
function KingsJourneyCtl:isCrossServerNow( )
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross ~= -1 then
        return true
    end
    return false
end


function KingsJourneyCtl:checkOpen()
    if isCrossServerNow() then return false end
	local open = ActivityController.getInstance():isOpenWelfareById(self.activityId, 'king_journey')
    return open
end
-- 必须实现的函数，创建对应页面
function KingsJourneyCtl:createView(viewSize)

    LogController:postEventLog("BI_KJOURNEY_ENTER",{uid = utils.getSelfUid()})
    local view = Drequire("game.KingsJourney.KingsJourneyView"):create(viewSize)
    return view
end

-- 必须实现的函数
function KingsJourneyCtl:getObjName()
    return getLang("52665557")
end

function KingsJourneyCtl:getTipsCount()
    local redNum = 0
    local date = os.date("!%Y-%m-%d",getWorldTime())
    if ccud:getStringForKey("KingsJourneyRedDate","") ~= tostring(date) then --日期不同，更新为可显示
        --当天首次登录
        ccud:setStringForKey("KingsJourneyRedDate",tostring(date))
        ccud:setBoolForKey("KingsJourneyRedView",true)
        ccud:flush()
    end 

    if  ccud:getBoolForKey("KingsJourneyRedView",false) == true then 
        redNum = 1
    else 
        redNum = 0
    end  
        -- print("cjh---------yesdate")
    return redNum
end

function KingsJourneyCtl:getActivityStartAndEndTime()
        local startTime = 0
        local endTime = 0  
		local act = ActivityController:call("getActObj",self.activityId)
		if act then
			startTime = act:getProperty("startTime")
			endTime = act:getProperty("endTime")
			return  startTime,endTime
		end
	return false
end

-- 必须实现的函数
function KingsJourneyCtl:getObjIcon()
  
    CCLoadSprite:call("loadDynamicResourceByName", "KingsJourney_face")
    local pic = "kingJourney_xiangsudaka_richangrukouicon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    tpic:setScale(0.8)
    return tpic
end

function KingsJourneyCtl:reqKingjourneyData()  --当前改名状态
    local params = {}
    utils.requestServer('kingjourney.data', params, nil, function ( tbl )
        gNotifierCenter:trigger("update_kingjourney_view",tbl)
	end )
end

-- 2.kingjourney.lightUp	点亮
-- 请求
-- 	area 	int	区块编号

-- 返回
-- 	retCode	int	 0点亮成功，1已经被锁定，点亮失败,2已经被点亮,3数据未初始化,4其他错误,如不能点亮

function KingsJourneyCtl:reqKingjourneyLightUp(areaId)  --当前改名状态
    local params = {{"area", CCInteger:create(areaId)}}
    utils.requestServer('kingjourney.lightUp', params, nil, function ( tbl )
        gNotifierCenter:trigger("update_kingjourney_LightUp",tbl)
	end )
end

-- 3.kingjourney.reward	领取奖励
-- 返回
-- 	rewardArr	array	标准的奖励array
function KingsJourneyCtl:reqKingjourneySignReward(day)  --当前改名状态
    local params = {{"day", CCInteger:create(day)}}
    utils.requestServer('kingjourney.signReward', params, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        self:reqKingjourneySignInfo()

	end )
end

function KingsJourneyCtl:reqKingjourneySignInfo()  --当前改名状态
    local params = {}
    utils.requestServer('kingjourney.signInfo', params, nil, function ( tbl )
        gNotifierCenter:trigger("update_kingjourney_signInfo",tbl)
	end )
end

function KingsJourneyCtl:reqKingjourneyReward()  --当前改名状态
    local params = {}
    utils.requestServer('kingjourney.reward', params, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
	end )
end


return KingsJourneyCtl