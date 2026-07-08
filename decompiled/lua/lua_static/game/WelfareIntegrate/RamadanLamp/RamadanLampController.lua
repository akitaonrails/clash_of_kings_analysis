local RamadanLampController =class("RamadanLampController")

local RamadanLampInstance = nil

function RamadanLampController.getInstance()
	if RamadanLampInstance == nil then
		RamadanLampInstance = RamadanLampController.new()
	end
	return RamadanLampInstance
end


function RamadanLampController:ctor()
   self.activityId ="57666"
end

function RamadanLampController:reqPopData(point,serverId)
    utils.requestServer("world.get.detail",{{"point",CCInteger:create(point)},{"serverId",CCInteger:create(serverId)}},nil,function ( tbl )
        self:parsePopData(tbl)
    end)
end

function RamadanLampController:parsePopData(tbl)
    self.useTimes =tbl.useTimes
    CCSafeNotificationCenter:call("postNotification", "RamadanLampPopView_data")
end


--初始界面数据协议
function RamadanLampController:reqGetAward()
    utils.requestServer("festivalview.data",{{"activityId",CCString:create("57666")}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseGetAward(tbl)
    end)
end

function RamadanLampController:parseGetAward(tbl)
    self.redNum = 0
    self.m_endTime = tonumber(tbl.activityEndTime or 0)/1000
    self.score =tonumber(tbl.score) or 0
    self.dailyLimit =tbl.dailyLimit
    self.useTimes =tbl.useTimes
    self.level =tbl.level
    self.point = tonumber(tbl.pointId) or 0

    local gotReward ={}
    local str =string.split(tbl.gotReward,";")
    for index, value in ipairs(str) do
        gotReward[value] = true
    end
    self.awards ={}
    local str =string.split(tbl.score2box,"|")
    for i=1,#str do
        local item =string.split(str[i],";")
        if #item>1 then
            local data ={}
            data.reward = item[2]
            data.target =item[1]
            if gotReward[item[1]]  then
                data.gained = true
            else
                data.gained = false
            end
            if tonumber(data.target) <= self.score and not data.gained then
                self.redNum = self.redNum + 1
            end
            table.insert(self.awards,data)
        end
    end
    table.sort(self.awards, function (a,b)
        return a.target<b.target
    end)


    local index =1
    for i,v in ipairs(self.awards) do
        v.index =index
        index =index+1
    end

    CCSafeNotificationCenter:call("postNotification", "RamadanLampView:refreshUI")
    self:postRedPoint()
end


--领取宝箱奖励
function RamadanLampController:reqReward(activityId,score,index)
    utils.requestServer("festivalview.reward",{{"activityId",CCString:create(activityId)},{"score",CCInteger:create(score)}},nil,function ( tbl )
        self:parseReward(tbl,index)
    end)
end

function RamadanLampController:parseReward(tbl,index)
    if tbl.rewardArr then
        local allRewards = {}
        for k, v in pairs(tbl.rewardArr) do
           allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards,false)
    end
    if self.awards[index] then
        self.awards[index].gained = true
    end
    self.redNum = self.redNum - 1
    self:postRedPoint()
end
function RamadanLampController:postRedPoint()
    -- body
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RamadanLamp"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end
--出征领奖推送
function RamadanLampController:reqMarch(index,marchType)
    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    utils.requestServer("world.march",{{"point",CCInteger:create(tostring(index))},{"type",CCInteger:create(marchType)},{"marchKey",CCString:create(md5Key)}},nil,function ( tbl )
       
    end)
end

--弹出提示框
function RamadanLampController:popMapRamadanLampPopView(cityIndex)
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return 
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    if cityInfo == nil then        
        return 
    end 
    local dataMap = cityInfo:call("getLuaMap")
    if dataMap == nil then
       return 
    end

    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        return 
    end

       local controller = require("game.WelfareIntegrate.RamadanLamp.RamadanLampController").getInstance()
       CCLoadSprite:call("loadDynamicResourceByName", "RamadanLamp_face")
       CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
       local toolInfo = ToolController:call("getToolInfoForLua",36000476)
       local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
       local data = {}
       data.title = getLang(self:getDialogId(6) or "52247141")
       data.desc2 = getLang(self:getDialogId(8) or "52247146")
       data.btnText = getLang(self:getDialogId(9) or "52247147")
   
       local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para3")
       local picStr = string.split(para3,"|")
       if #picStr > 2 then
            data.pic = picStr[1]
            data.picPos = picStr[2]
            data.picScale = picStr[3]
        end
        data.cityIndex = cityIndex
        data.matchType =  42
        data.btnIsEnabled = true
        data.useTimes =dataMap.useTimes
        data.dailyLimit =dataMap.dailyLimit
        data.itemId = "36000476"

        if self.point == -1 then
            self:reqData(self.activityId)
        end

        local view  = Drequire("game.WelfareIntegrate.RamadanLamp.RamadanLampPopView"):create(data) 
        PopupViewController:addPopupView(view)
end    


function RamadanLampController:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- 必须实现的函数，按钮显示
function RamadanLampController:checkOpen()
    if isCrossServerNow() then
		return false
	end
    if CCCommonUtilsForLua:isFunOpenByKey("ramadan_light") and ActivityController.getInstance():isActivityOpenWithTime("57666") then
        return true
    end

    return false
end


-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function RamadanLampController:getTipsCount()
    if not self.awards and not self.isReqest then
        self:reqGetAward()
        self.isReqest = true
    end
    return self.redNum
end

-- 必须实现的函数，创建对应页面
function RamadanLampController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.RamadanLamp.RamadanLampView"):create( viewSize)
    return view
end

-- 必须实现的函数：名字
function RamadanLampController:getObjName()
    return getLang(self:getDialogId(1) or "52247141")
end
--策划要求这个活动的所有dialog改成配置在activity_panel表 ,para1     2023.11.21
--para1 ="活动名称dialogId|装饰次数描述|前往按钮描述|进度宝箱积分说明|活动说明|大地图圣诞树名称|大地图星级描述|大地图提示信息|装饰按钮描述|今日的装饰次数已满|同时只能有一个队列进行圣诞树装饰！|你不能装饰其他王国的圣诞树!"

function RamadanLampController:getDialogId(index)
    if not self.dialogConfig then
        self.dialogConfig = {}
    end
    if self.dialogConfig[index] then
        return self.dialogConfig[index]
    end
    local para1 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para1")
    if para1 ~= "" then
        local dialog = string.split(para1,"|")
        for i,v in ipairs(dialog) do
            self.dialogConfig[i] = v
        end
    end
    return self.dialogConfig[index]
end
-- 必须实现的函数:图片
function RamadanLampController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "RamadanLamp_face")
    CCLoadSprite:call("loadDynamicResourceByName", "RamadanLamp_face2")
    local icon = "RamdanLamp_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    tpic:setScale(0.9)
    --tpic:setPositionX(-5)
    return tpic
end

function RamadanLampController:getRedDotNum( actId )
    if not self.awards and not self.isReqest then
        self:reqGetAward()
        self.isReqest = true
    end
    return self.redNum
end

return RamadanLampController