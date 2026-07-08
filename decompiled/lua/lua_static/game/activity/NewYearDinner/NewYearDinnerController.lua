--年夜饭控制类
local NewYearDinnerController = class('NewYearDinnerController')
local instance = nil

local DishQuality2Color = {
    [0] = cc.c3b(255, 255, 255),
	[1] = cc.c3b(132, 233, 170),
	[2] = cc.c3b(61, 164, 198),
	[3] = cc.c3b(156, 100, 174),
    [4] = cc.c3b(208, 124, 68),
    [5] = cc.c3b(237, 213, 56)
}

local DinnerType = {
    newyear        = 1, -- 饭
    bake           = 2, -- 烘焙
}

local NewYearDinnerKeyGuide = 'NewYearDinnerKeyGuide'

function NewYearDinnerController:getInstance()
    if not instance then
        instance = NewYearDinnerController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
    end
    return instance
end

function NewYearDinnerController:purge()
    instance = nil
end

function NewYearDinnerController:ctor()
    self.m_dinnerData = nil --年夜饭数据
    self.m_activityId = '57694'
    self.m_loadData = false
    self.m_guideNum = 0
    self.m_guideNumMax = 5
    -- 配置
    self.m_activity_panel = nil
    self.m_score_quality_cfg = nil
    self.m_dinner_cfg = nil
    self.m_dinner_cfg_item = nil
    
end

function NewYearDinnerController:isLoadData()
    return self.m_loadData
end

function NewYearDinnerController:getActivityId()
    return self.m_activityId
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function NewYearDinnerController:checkOpen()
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        return false
    end

   
    if not isCrossServerNow() and self:isActFunOpen() 
    and ActivityController.getInstance():isActivityOpenWithTime(self:getActId()) then 
        self:isResReady() 
        if not self.m_hasInitData then
            self.m_hasInitData = true
            self:reqData()
        end
        if ActivityConditionSystem.getInstance():checkOpen("BPScore",self.m_activityId) then
            return true
        else
           return false 
        end
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function NewYearDinnerController:getTipsCount()
    return self.m_redDotCount or 0
end

-- 必须实现的函数，创建对应页面
function NewYearDinnerController:createView(viewSize)
    local view = Drequire("game.activity.NewYearDinner.NewYearDinnerMain"):create(viewSize)
    return view
end

-- 必须实现的函数
function NewYearDinnerController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "52512545"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function NewYearDinnerController:getObjIcon()
    local pic = "icon_yearDinner.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    tpic:setScale(0.8)
    -- if  isdef then
    --     tpic:setScale(0.8)
    --   --  tpic:setPosition(0,0)
    -- end
    return tpic
end

function NewYearDinnerController:getActId(  )
    return "57694"
end

function NewYearDinnerController:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("NewYearDinner_face"))
    -- return true
end

function NewYearDinnerController:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('new_year_dinner_open')
end

function NewYearDinnerController:getViewKey()
    return 'integrateNewYearDinner'
end

---------- 配置表
function NewYearDinnerController:initActivityPanel()
    if self.m_activity_panel then
        return self.m_activity_panel
    end
    self.m_activity_panel = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.m_activityId)
end

function NewYearDinnerController:getActivityPanelByProp(propName)
    -- 取activity_panel 配置的属性
    self:initActivityPanel()
    local name = self.m_activity_panel[propName]
    return name
end


function NewYearDinnerController:getScoreQualityConfig()
    -- 积分对应的品质表
    if not self.m_score_quality_cfg then
        local cfg = luaXmlController:getGroupByKey('luaxml_new_year_dinner_score_quality')
        self.m_score_quality_cfg = cfg
    end
    return self.m_score_quality_cfg
end


function NewYearDinnerController:getRewardTime()
    local act = ActivityController:call("getActObj", tostring(self:getActId()))
    if not act then
        return
    end 
    local endTime  = act:getProperty("endTime")

    local day =  tonumber(self:getActivityPanelByProp("para4") or  0)

    local  rewardTime = endTime - day * 24 * 3600
  --  GlobalData:call("getTimeStamp")
    return rewardTime
end 


function NewYearDinnerController:isRewardTime()
   local rewardTime = self:getRewardTime()
   if rewardTime then
        local _stamp = LuaController:call("getWorldTime")
        if _stamp >= rewardTime then
            return true
        end
   end
   return false
end 

function NewYearDinnerController:getDinnerConfig()
    -- 菜品表
    if not self.m_dinner_cfg then
        local cfg = luaXmlController:getGroupByKey('luaxml_new_year_dinner_activation')
        self.m_dinner_cfg = cfg
        self.m_dinner_cfg_item = {}
        for k,v in pairs(cfg) do
            self.m_dinner_cfg_item[v.disheId] = v
        end
    end
    return self.m_dinner_cfg
end

--根据道具id查找菜品配置
function NewYearDinnerController:getDinnerConfigByItemId(itemId)
    itemId = tostring(itemId)
    self:getDinnerConfig()
    return self.m_dinner_cfg_item[itemId]
end

function NewYearDinnerController:isOpen(showTip)
    local open = isFunOpenByKey('new_year_dinner_open')
    if not open then
        if showTip then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("168108"))
        end
        return open
    end
    --判断版本号
    open =  utils.isAppVersionBigThan('8.17')
    if not open then
        if isFunOpenByKey('new_year_dinner_version_check') then
            --低版本兼容
            open = true
            return open
        end
        if showTip then
            --52512596=版本过低，请更新至最新版后参与活动
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512596"))
        end
        return open
    end
    
    return open
end

function NewYearDinnerController:isLowVersion()
    -- 是否是低版本
    local isBig =  utils.isAppVersionBigThan('8.17')
    local open = not isBig
    open = open and isFunOpenByKey('new_year_dinner_version_check')
    return open
end

function NewYearDinnerController:openMainView()
    if not self:isOpen(true) then
        return
    end
    -- 判断联盟
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"), 3, 0, true)
        return
    end

    local params = {}
    params.firstViewKey = "integrateNewYearDinner"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

--获取饭类型【1饭;2烘焙】默认是饭
function NewYearDinnerController:getDinnerType()
    local dinnerType = self:getActivityPanelByProp("dinner_type")
    if string.isNilOrEmpty(dinnerType) then
        return DinnerType.newyear
    end
    return atoi(dinnerType) 
end

-- 是否是年夜饭的饭
function NewYearDinnerController:isDinnerNewYear()
    return self:getDinnerType() == DinnerType.newyear
end

--进度数据
function NewYearDinnerController:getProgressData()
    if not self.m_dinnerData then
        return
    end
    assert(self.m_dinnerData.index2Score)
    assert(self.m_dinnerData.index2Reward)
    --宝箱奖励
    return utils.parseBoxProgressData(self.m_dinnerData,self.m_dinnerData.process,function ( boxInfo )
        utils.requestServer("nyd.receiveBox",
        {{"receive",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            self:parseReceive(tbl)
            gNotifierCenter:trigger(Events.NewYearDinnerOnReceiveBox, tbl)
        end)
    end)
end

-- 进度奖励数据
function NewYearDinnerController:parseReceive(tbl)
    self.m_dinnerData.processBoxStr = tbl.processBoxStr
    createTableFlyReward(tbl.rewards)
end

function NewYearDinnerController:parseData(tbl)
    --活动数据
    tbl.dishes = tbl.dishes or {}
    self.m_dinnerData = tbl
    --合并dishes数据
    local dinnerCfg = self:getDinnerConfig()
    local actTbl = {}
    for i,v in ipairs(tbl.dishes) do
        actTbl[v.disheId] = v
    end
    local ret = {}
    for k,v in pairs(dinnerCfg) do
        local disheId = v.disheId
        local data = actTbl[disheId]
        if not data then
            data = {disheId = disheId, disheCount = 0}
        
        end
        table.insert(ret, data)
    end
    tbl.dishes = ret
end

function NewYearDinnerController:getDataByKey(key)
    return self.m_dinnerData and self.m_dinnerData[key] or nil
end
--获取激活的菜品数量
function NewYearDinnerController:getActiveDinnerNum()
    local dishes = self.m_dinnerData.dishes or {}
    local num = 0
    for i,v in ipairs(dishes) do
        local disheId = v.disheId
        local disheCount = v.disheCount
        local dinnerCfg = self:getDinnerConfigByItemId(disheId)
        if tonumber(disheCount)>=tonumber(dinnerCfg.disheCount) then
            num = num+1
        end
    end
    return num
end

-- 根据积分取积分品质表的配置
function NewYearDinnerController:getCurrentScoreQualityConfig()
    local score = tonumber(self.m_dinnerData.score or 0)
    local sumActive = self:getActiveDinnerNum()
    local cfg = self:getScoreQualityConfig()
    local maxCfg = nil
    for k,v in pairs(cfg) do
        local activationNum = tonumber(v.activationNum)
        if sumActive>=activationNum then
            local scores = v.score
            scores = string.split(scores, '|')
            if #scores >= 1 then
                if not string.isNilOrEmpty(scores[1]) then
                    if score>=tonumber(scores[1]) then
                        if not maxCfg then
                            maxCfg = v
                        elseif tonumber(v.quality)>tonumber(maxCfg.quality) then
                            maxCfg = v
                        end
                    end
                end
            end
        end
    end
    return maxCfg
end

--取菜品的颜色
function NewYearDinnerController:getDishColorByQuality(quality)
    quality = tonumber(quality)
    return DishQuality2Color[quality] or DishQuality2Color[0]
end
--取联盟菜品列表
function NewYearDinnerController:getAllianceDishes()
    local dishes = self.m_dinnerData.dishes
    local res = {}
    for i,v in ipairs(dishes) do
        local data = {}
        local cfg = self:getDinnerConfigByItemId(v.disheId)
        data.data = v -- 服务端数据
        data.cfg = cfg -- 菜品配置
        data.active = tonumber(v.disheCount)>=tonumber(cfg.disheCount) --激活
        table.insert(res, data)
    end
    --排序 按激活排序
    table.sort(res, function (a,b)
        if a.active ~= b.active then
            return a.active
        end
        return tonumber(a.cfg.score)>tonumber(b.cfg.score)
    end)
    return res
end

--自己的菜谱
function NewYearDinnerController:getOwnerDishes()
    local allianceDishes = self:getAllianceDishes()
    local res = {}
    for i,v in ipairs(allianceDishes) do
        local cfg = v.cfg
        local data = {}
        data.cfg = cfg
        local itemId = cfg.disheId
        data.itemId = itemId
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
        local count = 0
        if tinfo then
            count = tinfo:call("getCNT")
        end
        data.count = count
        data.current = count --当前选中值
        data.tinfo = tinfo
        table.insert(res, data)
    end
    return res
end
-- 创建建筑
function NewYearDinnerController:createDinnerTable()
    -- LuaController:comFunc("refreshWorldMap")
end

-- 删除建筑
function NewYearDinnerController:cancelDinnerTable(index)
    --刷新副点
    index = tonumber(index)
    local _current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    local index1 = index-1
    local index2 = index-_current_tile_count_x-1
    local index3 = index-_current_tile_count_x
    local points = {index1, index2, index3}
    for i, v in ipairs(points) do
        local cityInfo = WorldController:call("getCityInfoByIndex", v)
        if cityInfo then
            cityInfo:setProperty('cityType', WorldCityType.OriginTile)
            cityInfo:setProperty('parentCityIndex', -1)
        end
    end
    
end

function NewYearDinnerController:checkGuide()
    -- 是否显示引导小手
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = NewYearDinnerKeyGuide..'_'..myUid
    local num = cc.UserDefault:getInstance():getStringForKey(key, "0")
    self.m_guideNum = tonumber(num or 0)
    return self.m_guideNum<self.m_guideNumMax
end

function NewYearDinnerController:saveGuideNum()
    -- 设置引导次数
    local num = self.m_guideNum
    num = num+1
    num = tostring((num))
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = NewYearDinnerKeyGuide..'_'..myUid
    cc.UserDefault:getInstance():setStringForKey(key, num)
end

---------request-------
--[[
    nyd.getData 获取界面
无入参
返回：
allianceName String 联盟名字
dishes JSONArray 贡献菜品集合
score int 当前贡献积分

process int 当前玩家积分
processBoxStr String 玩家领取的索引
index2Score String 为宝箱需要的积分对应配表para2
index2Reward String 宝箱奖励对应para3
index2Icon String 道具iconId对应para4

dishes
{
	disheId String 菜品Id
	disheCount int 菜品数量
}
ranks{

}
]]
function NewYearDinnerController:reqData()
    local params = nil --{{"num",CCInteger:create(1)}, {'actId', CCString:create(1)}}
    utils.requestServer('nyd.getData', params, nil, function ( tbl )
        self:parseData(tbl)
        self.m_loadData = true
        gNotifierCenter:trigger(Events.NewYearDinnerOnData, tbl)
	end )
end

--[[
    放置建筑
    uid 联盟领地uid
    point 坐标
]]
function NewYearDinnerController:reqDinnerTableCreate(idx)
    local params = {{"point", CCInteger:create(idx)}}
    utils.requestServer('territory.dinnertable.create', params, nil, function ( tbl )
        self:createDinnerTable()
	end )
end
-- 拆除
function NewYearDinnerController:reqDinnerTableCancel(idx)
    local params = {{"point", CCInteger:create(idx)}}
    utils.requestServer('territory.dinnertable.cancel', params, nil, function ( tbl )
        -- 在推送中处理吧
        -- self:cancelDinnerTable()
	end )
end
--更新
function NewYearDinnerController:reqDinnerTableUpdate(idx)
    local params = {{"point", CCInteger:create(idx)}}
    utils.requestServer('territory.dinnertable.update', params, nil, function ( tbl )
        self:createDinnerTable()
	end )
end

--push
function NewYearDinnerController:pushDinnerTable(tbl, key)
    if key == 'create' then
        -- 创建
        self:createDinnerTable()
    elseif key == 'update' then
        -- 更新
        self:createDinnerTable()
    elseif key == 'cancel' then
        -- 取消
        self:cancelDinnerTable(tbl.pointId)
    end
end

--[[
    行军
    world.march
]]
function NewYearDinnerController:reqWorldMarch(index, marchType, res)
    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    local params = {
        {'point', CCInteger:create(atoi(index))},
        {'type', CCInteger:create(atoi(marchType))},
        {'marchKey', CCString:create(md5Key)}
    }
    if res then
        table.insert(params, {'res', res})
    end
    utils.requestServer('world.march', params, nil, function ( tbl )
        --deal nothing
	end )
end

--兼容低版本
function NewYearDinnerController:reqDonate(res)
    local params = {
        {'res', res}
    }
    utils.requestServer('nyd.donate', params, nil, function ( tbl )
        --164116=捐献成功！
        LuaController:flyHint("", "", getLang("164116"))
        gNotifierCenter:trigger(Events.NewYearDinnerOnDonate, tbl)
	end )
end
function NewYearDinnerController:reqEatDinner()
    local params = nil
    utils.requestServer('nyd.eatDinner', params, nil, function ( tbl )
        --101275=奖励通过邮件发送
        LuaController:flyHint("", "", getLang("101275"))
        gNotifierCenter:trigger(Events.NewYearDinnerOnEatDinner, tbl)
	end )
end
---------request end-------

return NewYearDinnerController