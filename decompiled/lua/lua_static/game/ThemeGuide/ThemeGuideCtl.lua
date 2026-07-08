--主题导航 敦煌
local ThemeGuideCtl = class("ThemeGuideCtl")
local _ThemeGuideInstance = nil
local LOCAL_THEME_GUIDE_FINISH = "themeGuideFinish"--剧情是否播放完成
local LOCAL_THEME_ZHIXIAN_RED = "themeGuideZhixianRed"--支线本地小红点
local LOCAL_KING_JOURNEY_RED = "themeKingJourneyRed"--列王之旅本地小红点
local LOCAL_PLOD_JUMP_STAR = "plodJumpSatr"
local LOCAL_PLOD_JUMP_END = "plodJumpEnd"

ThemeGuideCtl.MainId = {
    ytlds           = "40970103",       -- 亚特兰蒂斯
	zhaiyue         = "40970104",       -- 斋月
	dunhuang2       = "40970105",       -- 敦煌2 
    anniversary     = "40970106",       -- 周年庆
}

ThemeGuideCtl.FOGS_TOUCH_SIZE = {

    ["theme_cover_big"] = {300,200},
    ["theme_cover_mid"] = {250,150},
    ["theme_cover_small"] = {200,150},
}

   
ThemeGuideCtl.ICON_TYPE ={
	chufa = "0",--触发
	zhuxian = "1",--主线
	zhixian = "2",--支线
    kuang = "3", -- 矿
    sjAndg = "4", --升级或者打怪
    spine = "5",  --备用

}

ThemeGuideCtl.GO_TYPE = {
	GO_TYPE_1  =  "1" ,  --主线剧情跳转
	GO_TYPE_117 = "117", --目前没用到 目测为日常活动跳转  gotype_para：活动tCollector
	GO_TYPE_131 = "131" ,-- 真假神鹿跳转 （亚特兰蒂斯废弃）
	GO_TYPE_132 = "132", --罗空跳转 （亚特兰蒂斯废弃）
	GO_TYPE_139 = "139", -- pve 资源矿活跳转 gotype_para 1，2，3
	GO_TYPE_140 = "140", -- pve 升级
	GO_TYPE_141 = "141", -- pve 打怪
    GO_TYPE_142 =  "142",-- 亚特兰蒂斯之王
	GO_TYPE_200 =  "200" -- （142 - 199为其他活动预留，也可走200，需要与气前段沟通）gotype_para ：事件名称

}

ThemeGuideCtl.StorageType = {
    ResOpne = "ResOpne", -- 资源点开启引导
    FirstCultivate = "FirstCultivate", --进入战舰升级引导
}

function ThemeGuideCtl.getInstance()
    if not _ThemeGuideInstance then
        _ThemeGuideInstance = ThemeGuideCtl.new()
    end
    return _ThemeGuideInstance
end
function ThemeGuideCtl:ctor()
    self.zhuxianSign = {}--主线是否签到打卡数据
    self.cardsCollect = {}--列王之旅卡片收藏状态
    self.m_FogData = {}
    self.m_ThemeId  = "57691"
    self.m_ThemePower = -1
    self.m_themeAddPower = -1 --pve增加的战力
    self.storyid = 0 
    self.canTouch = true  
    self.isAction = false 
    self.chckSignRead = false  
end

function ThemeGuideCtl:dailyCheckInData(mianid)

    local _mainId = mianid
    utils.requestServer( 'theme_activity.dailySign', 
    {{"id",CCString:create(_mainId)}}, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        self:dailyCheckIn(_mainId)
end ,nil)
end 

function ThemeGuideCtl:dailyCheckIn(mianid)

    local _mainId = mianid
    utils.requestServer( 'theme_activity.signData', 
        {{"id",CCString:create(_mainId)}}, nil, function ( tbl )
             
            if  tbl.hasSign == "1" then 
                self.chckSignRead = false
            else 
                self.chckSignRead = true 
            end 
            self:getEvent('ThemeGuideCtl_refresh'):emit()
            gNotifierCenter:trigger("MSG_UPDATE_DAILY_SIGN",tbl)
    end ,nil)
end

function ThemeGuideCtl:udpateData(tbl)
    -- body
    if tbl.signArr then
       self.zhuxianSign = {}
       for i,v in ipairs(tbl.signArr) do
           self.zhuxianSign[v.mainId] = v.hasSign == "1"
       end
   end
   if tbl.cardArr then
       self.cardsCollect = {}
       for i,v in ipairs(tbl.cardArr) do
           self.cardsCollect[v.cardId] = v.hasCollect == "1"
       end
   end
 --  self:getEvent('ThemeGuideCtl_refresh'):emit()
end
--请求打卡数据
function ThemeGuideCtl:reqData()
    utils.requestServer( 'theme_activity.data', 
        {}, nil, function ( tbl )
       
        if tbl.signArr then
            self.zhuxianSign = {}
            for i,v in ipairs(tbl.signArr) do
                self.zhuxianSign[v.mainId] = v.hasSign == "1"
            end
        end
        if tbl.cardArr then
            self.cardsCollect = {}
            for i,v in ipairs(tbl.cardArr) do
                self.cardsCollect[v.cardId] = v.hasCollect == "1"
            end
        end
        self:getEvent('ThemeGuideCtl_refresh'):emit()
        
    end ,nil)
    if  CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
        local startPageIds = ThemeGuideCtl:getStartPageIds()
        local mainConfig = ThemeGuideCtl:getMainConfig()
        self:dailyCheckIn(mainConfig[startPageIds[1]].id)
    end 
	
end
--签到领奖
function ThemeGuideCtl:reqSign(id)
    utils.requestServer( 'theme_activity.sign', 
    {{"id",CCString:create(id)}}, nil, function ( tbl )
    if not table.isNilOrEmpty(tbl.rewardArr) then
        createTableFlyReward(tbl.rewardArr)
    end 
    self.zhuxianSign[id] = true
    self:getEvent('ThemeGuideCtl_refresh'):emit()
    end ,nil)
end
--列王之旅收藏
function ThemeGuideCtl:reqCollect(id)
    utils.requestServer( 'theme_activity.collect', 
    {{"cardId",CCString:create(id)}}, nil, function ( tbl )
   
    self.cardsCollect[id] = true
    self:getEvent('msg_themeGuideCtl_collect'):emit()
    end ,nil)
end

function ThemeGuideCtl:getZhuxianSign()
    return  self.zhuxianSign
end
function ThemeGuideCtl:getCardsCollect()
    return  self.cardsCollect
end
function ThemeGuideCtl:getMainConfig()
    if self.mainConfig then
        return self.mainConfig
    end
    self.mainConfig = {}
    --页表
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_main")
    for k,v in pairs(_xmlData or {}) do
        if v.show == "1" then
            --local page = tonumber(v.page)
            --self.mainConfig[page] = v
            self.mainConfig[v.id] = v
        end
    end
    return self.mainConfig 
end
function ThemeGuideCtl:getSubConfig()
    if self.subConfigs then
        return self.subConfigs
    end
    self.subConfigs = {}
    local mainConfig = self:getMainConfig()
    --子活动表
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_sub")
   
    for k,v in pairs(_xmlData or {}) do
        if mainConfig[v.main] then
            if not self.subConfigs[v.main] then
                self.subConfigs[v.main] = {}
            end
            self.subConfigs[v.main][v.id] = v
        end
    end
    return self.subConfigs
end
function ThemeGuideCtl:getSubConfigById(id)
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_sub")
    return  _xmlData[id]
end
--列王之旅表
function ThemeGuideCtl:isKingsJourneyShowTime(show_time)

    if show_time and self:getTime(show_time) > getTimeStamp()  then
        -- body
        return false
    end

    return true 
end 

function ThemeGuideCtl:getKingsJourneyConfig()
    if self.kingsJourneyConfig then
        return self.kingsJourneyConfig
    end
    self.kingsJourneyConfig = {}
    --页表
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_kings_journey")
    for k,v in pairs(_xmlData or {}) do


      
        -- body
        if not self.kingsJourneyConfig[tonumber(v.group)] then
            self.kingsJourneyConfig[tonumber(v.group)] = {group_name = v.group_name,group_icon = v.group_icon,cards ={},
            bg_spine = v.bg_spine,resId = v.resId,isSelect = false}
        
        end

        if  self:isKingsJourneyShowTime(v.show_time)  then --判断打开时间
            table.insert( self.kingsJourneyConfig[tonumber(v.group)].cards,v)
        end
      
    end
    for i,v in ipairs( self.kingsJourneyConfig) do
        table.sort(v.cards,function(a,b)
            return tonumber(a.order) < tonumber(b.order)
        end)
    end
    return self.kingsJourneyConfig 
end
function ThemeGuideCtl:getResConfigById(resId)
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_res")
    return _xmlData[resId]
end
--获得展示的页
function ThemeGuideCtl:getStartPageIds()
    local mainConfig = self:getMainConfig()
    local pageIds = {}
    for k,v in pairs(mainConfig) do
        local state = self:getConfigState(v)
        if state > 0 then
            table.insert(pageIds,k)                 
        end
    end
    table.sort(pageIds,function(a,b)
        return tonumber(mainConfig[a].page) < tonumber(mainConfig[b].page)
    end)

    return pageIds
end
--获得正在进行的首页
function ThemeGuideCtl:getFirstOnPage()
    local pageIds = self:getStartPageIds()
    local mainConfig = self:getMainConfig()
    for i,id in ipairs(pageIds) do
        local state = self:getConfigState(mainConfig[id]) 
        if state == 1 and self:getMainActityFinish(id) then
            return i,id
        end
    end
    return 1,pageIds[#pageIds]
end

function ThemeGuideCtl:getMainActityFinish(mainId) -- 获得子活动是否全部完成
    -- body
     local  subConfig = self:getSubConfigByMain(mainId)
     for k,v in pairs(subConfig) do
        -- body
         if self:isOpenSubing(v) then
            -- body
            return true 
         end   
     end

     return  false

end
function ThemeGuideCtl:getSubConfigByMain(mainId)
    local subConfig = self:getSubConfig()
    if subConfig[mainId] then
        return subConfig[mainId]
    end
end

 function ThemeGuideCtl:isOpenSubing(sub)
    -- body
    return sub.start and self:getTime(sub.start) < getTimeStamp() 
          and  sub["end"] and self:getTime(sub["end"]) > getTimeStamp()      
 end

function ThemeGuideCtl:getOpenActity() --检测有没有活动打开
    -- body
    local mainConfig = self:getMainConfig() --如果有一个是在时间的就显示
     
    for  k,v  in pairs(mainConfig) do   
        -- body
        if self:isOpenSubing(v) then
            return  true
        end 
    end
    return true 
end
function ThemeGuideCtl:setLocalRecord(zhuxianId,is)
    local key = LOCAL_THEME_GUIDE_FINISH..PlayerInfoController:getUid()..zhuxianId
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if value ~= is then
        cc.UserDefault:getInstance():setBoolForKey(key, is) 
    end
end
function ThemeGuideCtl:getLocalRecord(zhuxianId)
    local key = LOCAL_THEME_GUIDE_FINISH..PlayerInfoController:getUid()..zhuxianId
    return cc.UserDefault:getInstance():getBoolForKey(key, false) 
end
function ThemeGuideCtl:setLocalZhixianRed(id,is)
    local key = LOCAL_THEME_ZHIXIAN_RED..PlayerInfoController:getUid()..id
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if value ~= is then
        cc.UserDefault:getInstance():setBoolForKey(key, is) 
    end
end
function ThemeGuideCtl:getLocalZhixianRed(id)
    local key = LOCAL_THEME_ZHIXIAN_RED..PlayerInfoController:getUid()..id
    return cc.UserDefault:getInstance():getBoolForKey(key, false) 
end
function ThemeGuideCtl:setLocalKingJourneyCnt()
    local cnt = #self:getKingsJourneyConfig()
    local key = LOCAL_KING_JOURNEY_RED..PlayerInfoController:getUid()
    local value = cc.UserDefault:getInstance():getIntegerForKey(key, 0)  
    if value ~= cnt then
        cc.UserDefault:getInstance():setIntegerForKey(key, cnt) 
    end
end
function ThemeGuideCtl:getLocalKingJourneyCnt()
    local key = LOCAL_KING_JOURNEY_RED..PlayerInfoController:getUid()
    return cc.UserDefault:getInstance():getIntegerForKey(key, 0) 
end

----主UI ICON----
--资源下载
function ThemeGuideCtl:checkRes()
   local function downRes(resIdStr)
        if not resIdStr or resIdStr == "" then return end
        local resId = string.split(resIdStr,"|")
        for i,id in ipairs(resId) do
            local config = self:getResConfigById(id)
            if not config then return end
            local md5 = isAndroid() and config.androidmd5 or config.md5
            if DynamicResourceController2:call("checkDynamicResource", config.name) == false then
                DynamicResourceController2:call("initFunPackResource", config.name, md5, tonumber(config.downLevel), 1)
            end
        end
   end
    --通用资源下载
    downRes("40985001")
    --主题资源
    local mainConfig = self:getMainConfig()
    for k,v in pairs(mainConfig) do
        downRes(v.resId)
    end
    --列王之旅资源
    local journeyConfig = self:getKingsJourneyConfig()
    for i,v in ipairs(journeyConfig) do
        downRes(v.resId)
    end
end

function ThemeGuideCtl:getSpecialModel(conifid)
    
    if self.specialMode and next(self.specialMode)  ~= nil  then 
        return self.specialMode[conifid] 
    end 
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("ramadan")
    self.specialMode ={}
    for k,v in pairs(_xmlData or {}) do
        self.specialMode[v.id] = v
    end
    return  self.specialMode[conifid]
end 
--资源加载
function ThemeGuideCtl:loadResById(resId)

    local config = self:getResConfigById(resId)

    
    -- if config.name == "ThemeGuide_Ytlds_face" then --这里为了跳转特殊处理后续可优化掉
    --     -- body
    --     if CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_ytlds_face_0") == false then 
    --         --提示资源下载中
    --         CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
    --         return false 
    --     end
    -- else 
        if  DynamicResourceController2:call("checkDynamicResource", config.name) == false then 
            --提示资源下载中
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
            return false
        end
    -- end
   
    
    if config.res then
        -- body
        local  resArray = string.split(config.res,"|") 
        
        for k ,v in pairs(resArray) do      -- body
            CCLoadSprite:call("loadDynamicResourceByName",v)
        end
    else 
        CCLoadSprite:call("loadDynamicResourceByName", config.name)
    end
   
    return true
end
--type 1 ui 2剧情
function ThemeGuideCtl:loadMainRes(mainid,type)
	local configs = ThemeGuideCtl:getMainConfig()
    local resIdStr = configs[mainid].resId
    local resId = string.split(resIdStr,"|")
	return ThemeGuideCtl:loadResById(resId[type])
end
--type 1 ui 2剧情
function ThemeGuideCtl:loadKingJourneyRes(group,type)
    local configs = ThemeGuideCtl:getKingsJourneyConfig()
    local resIdStr = configs[group].resId
    local resId = string.split(resIdStr,"|")
    return ThemeGuideCtl:loadResById(resId[type])
end
--主线支线小红点
function ThemeGuideCtl:getMainIconRed(subConfig)
    local isVisible = false
	local state,time = self:getConfigState(subConfig)
	if subConfig.type == "1" then
        -- 主线
        isVisible = state == 1 and not self:getZhuxianSign()[subConfig.id]
	elseif subConfig.type == "2" then 
        isVisible = state == 1 and not self:getLocalZhixianRed(subConfig.id)
	end
    return isVisible
end
--列王之旅有新主题上线显示小红点
function ThemeGuideCtl:getKingsJourneyRed()
    local cnt = self:getLocalKingJourneyCnt()
    local journeyConfig = self:getKingsJourneyConfig()
    return #journeyConfig > cnt
end
-- 每日签到
function ThemeGuideCtl:getDailySignRed()
    if CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
        return self.chckSignRead 
    end 
    return false
end
--全部小红点
function ThemeGuideCtl:getAllRed()
    for mainid,subs in pairs( self:getSubConfig()) do
        for k,v in pairs(subs) do
            if self:getMainIconRed(v) then
                return true
            end
        end
    end

   if CCCommonUtilsForLua:isFunOpenByKey("theme_guide_daily_sign_open") then 
       
      return self.chckSignRead 
   end 

   -- return self:getKingsJourneyRed()
   return false
end

function ThemeGuideCtl:checkIcon()
    if self:isOpen() then
       self:checkRes()
       if DynamicResourceController2:call("checkDynamicResource", "ThemeGuide_common_face") == true 
          and self:getOpenActity() 
          then 
          self:tryCreateIcon()
       end
    end
end
function ThemeGuideCtl:isOpen( ... )
    if isCrossServerNow() then return end
    if CCCommonUtilsForLua:isFunOpenByKey("theme_guide_open") == false then return end
    -- 活动结束
    local _,id = self:getFirstOnPage() 
	local mainConfig = self:getMainConfig()
	local curConfig = mainConfig[id]
    if not curConfig or (curConfig and self:getConfigState(curConfig) ~=1) then return end

    return true
end

function ThemeGuideCtl:getScaleByWindos(width) --更具屏幕获得尺寸
    -- body
    local realSize = getWinSize()
    
    if(not self.realScale) then 

        self.realScale = realSize.width/width
    end 
    
    return self.realScale 
end
function ThemeGuideCtl:setScaleBgByWindos(node) --目前这个只是配背景图 
    -- body
    local scale = self:getScaleByWindos(node:getContentSize().width)
    Dprint("setScaleBgByWindos scale = ",scale)
    node:setScale(scale)
end

function ThemeGuideCtl:getIconConfig()
   return { iconName = "game.ThemeGuide.ThemeGuideIcon", iconType = 6, order = 2 }
end
function ThemeGuideCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function ThemeGuideCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----
function ThemeGuideCtl:showPopView()
    if  DynamicResourceController2:call("checkDynamicResource", "ThemeGuide_common_face") == false  then 
        --提示资源下载中
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return
    end
    local view = Drequire("game.ThemeGuide.ThemeGuideMainView"):create()
    PopupViewController:addPopupInView(view)
end

--苹果商店跳转专用,区分于正常进入
function ThemeGuideCtl:showPopViewByShop()
    if CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_common_face") == false then 
        --提示资源下载中
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return
    end
    local view = Drequire("game.ThemeGuide.ThemeGuideMainView"):create()
    PopupViewController:addPopupInView(view)

    self:reqData()

    self:requestThemePveMain()
end


--获得数据状态
function ThemeGuideCtl:getConfigState(config)
    --0 未开始 1 进行中 2 已结束
	local now = getTimeStamp()
	local startTime = self:getTime(config.start)
	local endTime = config["end"] and self:getTime(config["end"])
  
	if now < startTime then
        --没开始
        return 0,startTime
    elseif now < endTime or endTime == nil then
        --1 进行中
        return 1,endTime
    else
        --2 已结束
        return 2
    end
end
function ThemeGuideCtl:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end
function ThemeGuideCtl:showCountDown(data)
    local view = Drequire("game.ThemeGuide.ThemeGuideCountDown"):create(data)
    PopupViewController:addPopupView(view)
end
function ThemeGuideCtl:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end
function ThemeGuideCtl:purge()
    _ThemeGuideInstance = nil
end


function ThemeGuideCtl:isAppVersionBigThan( specifyVer )
    local now_ver = GlobalData:call("shared"):getProperty("version")
    local arr1 = string.split(specifyVer,'.')
    local arr2 = string.split(now_ver,'.')
    local arr1Len = #arr1
    local arr2Len = #arr2
    local minLen = math.min(arr1Len,arr2Len)
    for i=1,minLen do
        if tonumber(arr2[i]) > tonumber(arr1[i]) then
            return true
        end
    end
    return false
end

function ThemeGuideCtl:getBooKView(type)
    -- body

    local bookConfig = CCCommonUtilsForLua:getGroupByKey("kingdom_biography_book")
    
    if not bookConfig then
        -- body
        return nil 
    end

    local reString = nil 
    for k, v in pairs(bookConfig) do
    
       if tonumber(v.type) == type then
        -- body
          reString = v.pic
          break
       end
    end

    return reString
end

function ThemeGuideCtl:chagngePlotJump(configId)   --这里检测是否需要剧情
    -- body

    local subConfig = self:getSubConfigById(configId)
    
    if  (not subConfig.start_story) and (not subConfig.end_story) then
        -- body
        return  false 
    end
    local state,time = self:getConfigState(subConfig)
    
   
    
    if state == 2 then --没进入过直接结束的情况
        -- body
        self:setPlotJump(subConfig.id,1,true)
    end

    if not  subConfig.start_story then
        -- body
        self:setPlotJump(subConfig.id,1,true)
    end
    
    if not  subConfig.end_story then
        -- body
        self:setPlotJump(subConfig.id,2,true)
       
    end


    local condition1 = subConfig.start_story  and (not self:getPlotJump(subConfig.id,1)) and (state == 1)
    local condition2 = subConfig.end_story  and (not self:getPlotJump(subConfig.id,2)) and (state == 2)

    if condition1 or condition2 then
        -- body
         local view = Drequire("game.ThemeGuide.ThemeGuidePlotJumpView"):create(subConfig)
         PopupViewController:addPopupInView(view)
         
         return true
    end 

    return false
end



function ThemeGuideCtl:setStorySign(configId,state)
    -- body
   
    local key = "ThemeGuide_story_"..PlayerInfoController:getUid().."_"..configId
    cc.UserDefault:getInstance():setBoolForKey(key, state) 
    cc.UserDefault:getInstance():flush()
end

function ThemeGuideCtl:getStorySign(configId)
    local key = "ThemeGuide_story_"..PlayerInfoController:getUid().."_"..configId
    return cc.UserDefault:getInstance():getBoolForKey(key, false) 
end 

function ThemeGuideCtl:updateNextStoryCondifig(id)
    
    if not self.storyCofig then 
        self.storyCofig = {}
        local subConfig =  self:getSubConfig()[id]
        for k,v in pairs(subConfig) do  --这里可能不会顺序执行  这里可以检测下开启结束时间 
            
            local special =  ThemeGuideCtl:getSpecialModel(v.sub_info)
            v.story_num = special.story_num
            table.insert(self.storyCofig,v)
            
        end

        table.sort(self.storyCofig, function(a,b) return  tonumber(a.story_num) < tonumber(b.story_num) end)
        -- self.storysCount = 
    end 


    
   --测试用法
        -- self.storyid =  self.storyid  + 1
      
        
        -- if self.storyid <=  #self.storyCofig then  --经过故事展示阶段 
        --     self.canTouch  = false 
        --     gNotifierCenter:trigger("UpdateStory",self.storyCofig[self.storyid].id)
        --     self.isAction = true 
        --     return 
        -- end
        -- self.canTouch  = true 
        -- if  self.isAction then 
        --  gNotifierCenter:trigger("updateStoryEnd")
        -- else 
        --     self.isAction = false 
        --     gNotifierCenter:trigger("viewInfoBox")
        -- end 
    for  index = 1  , #self.storyCofig do 
        local  v = self.storyCofig[index]
        local state,time = self:getConfigState(v)
        
        if not self:getStorySign(v.id) and state == 1 then 
             gNotifierCenter:trigger("UpdateStory",v.id)
               self.canTouch  = false 
               self.isAction = true 
            return
        end 
    end
   

    if self.isAction then  -- 如果有故事展示 需要波结束动画
         self.canTouch  = true 
        gNotifierCenter:trigger("updateStoryEnd")
    else 
        
        self.canTouch  = true 
        gNotifierCenter:trigger("viewInfoBox")
    end 

    self.isAction = false  
end 
function ThemeGuideCtl:setPlotJump(configId,type,state)
    -- body
    local   keyName = self:getLocalDataName(type)
    local key = keyName.."_"..PlayerInfoController:getUid().."_"..configId
    cc.UserDefault:getInstance():setBoolForKey(key, state) 
    cc.UserDefault:getInstance():flush()
end



function ThemeGuideCtl:setCommonStorage(key,id,state)
    local keyName =  PlayerInfoController:getUid().."_"..key.."_"..id
    cc.UserDefault:getInstance():setBoolForKey(keyName, state) 
    cc.UserDefault:getInstance():flush()
end 


function ThemeGuideCtl:getCommonStorage(key,id,state)
    local keyName =  PlayerInfoController:getUid().."_"..key.."_"..id
    return   cc.UserDefault:getInstance():getBoolForKey(keyName, state) 

end 

function ThemeGuideCtl:getLocalDataName(type)
    -- body
    if type == 1 then
        -- body
        return LOCAL_PLOD_JUMP_STAR
    elseif  type == 2 then 
        return LOCAL_PLOD_JUMP_END
    end
end
function ThemeGuideCtl:getPlotJump(configId,type)
    -- body
    local   keyName = self:getLocalDataName(type)
    local key = keyName.."_"..PlayerInfoController:getUid().."_"..configId
    return cc.UserDefault:getInstance():getBoolForKey(key, false) 
end


function ThemeGuideCtl:JumpChangeViewEnd(configId)
    local  subConfig = self:getSubConfigById(configId)

    if not  subConfig  then
        -- body
        return 
    end
    
    if  subConfig.type ~= self.ICON_TYPE.zhixian then
        -- body
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("684122"))
        return 
    end

    if self:chagngePlotJump(configId)  then
        -- body
        return 
    end

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("684122"))
end


function ThemeGuideCtl:setBiData(configId)
   
    
    local playerId =  PlayerInfoController:getUid()
    local time = getTimeStamp()

    LogController:postEventLog("BI_THEMEGUIDE_OPEN_SUB",{UID=playerId,TIME=time,SUBID = configId or "" })
end 
function ThemeGuideCtl:JumpChangeView(configId,isPlotJump)
	
    local  subConfig = self:getSubConfigById(configId)

    if not  subConfig  then
        -- body
        return 
    end
     
   
   -- LogController:postEventLog("BI_DUN_HUANG_CLICK_ICON")
    if subConfig.type == self.ICON_TYPE.zhuxian then  --目前做通用处理

		if  self:loadMainRes(subConfig.main,2) then
            self:setBiData(configId)
			local view = Drequire("game.ThemeGuide.ThemeGuideZhuxianView"):create(subConfig)
			PopupViewController:addPopupInView(view)
		end

	else
        

        if isPlotJump and subConfig.type == self.ICON_TYPE.zhixian and self:chagngePlotJump(configId)  then
            -- body
            return 
        end
        
        self:setBiData(configId)
       -- subConfig.gotype  = self.GO_TYPE.GO_TYPE_142

		self:setLocalZhixianRed(subConfig.id,true)
		if subConfig.gotype == self.GO_TYPE.GO_TYPE_200 then
			-- body
            gNotifierCenter:trigger(subConfig.gotype_para)
		elseif subConfig.gotype == self.GO_TYPE.GO_TYPE_139 then --需要移动地图
           
            local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()
            ThemeGuideResController:openResView({x = 0,y = 0},subConfig.id)

        elseif subConfig.gotype == self.GO_TYPE.GO_TYPE_140 then

            local control = require("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateController"):getInstance()
            control:openView(subConfig.start_story)
          
        elseif subConfig.gotype == self.GO_TYPE.GO_TYPE_141 then
            --pve
            local control = require("game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightController"):getInstance()
            control:openFightView(subConfig.id)
        elseif subConfig.gotype == self.GO_TYPE.GO_TYPE_142 then
            
            if  DynamicResourceController2:call("checkDynamicResource", "ThemeGuideKing_face") == false  then 
                --提示资源下载中
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
                return
            end
            
            local control = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl"):getInstance()
            control:showPopView()

		else 
			CCCommonUtilsForLua.jumpToTarget(subConfig.gotype,subConfig.gotype_para)
		end
		
	end 
	
end 
--------------------------------------------------------------
--------------------------------------------------------------

function ThemeGuideCtl:requestFogData(m_ThemeId)
    -- body

    self.m_FogData = {}
    self.m_ThemeId = m_ThemeId
   
    utils.requestServer( 'theme_activity.coverData', 
    {{"themeId",CCString:create(self.m_ThemeId)}}, nil, function ( tbl )
        self.m_FogData = tbl.coverDataArr
        gNotifierCenter:trigger("MSG_UPDATE_FOG")
      --  dump(self.m_FogData ,"@@@@requestFogData")
    end)
end


function ThemeGuideCtl:getFogData()
    -- body
     return self.m_FogData or {}
end

function ThemeGuideCtl: requestCoverUnlock(fogId)
    -- body
    local _fogId = fogId
    utils.requestServer( 'theme_activity.coverUnlock', 
    {{"id",CCString:create(fogId)}}, nil, function ( tbl )
        gNotifierCenter:trigger("MSG_FOGS_UNLOCK",_fogId)
        createTableFlyReward(tbl.rewardArr)
      
    end ,nil)
end

function ThemeGuideCtl:getThemePower()
    -- body
    return  self.m_ThemePower 
end

function ThemeGuideCtl:getThemeAddPower()
    return self.m_themeAddPower
end

function ThemeGuideCtl:getThemePVEPower()
    -- 海盗pve的power
    return self.m_ThemePower+self.m_themeAddPower
end

function ThemeGuideCtl:requestThemenPower(m_TheeId) -- 避免发多个的总请求
    -- body

    utils.requestServer( 'theme_pve.power', 
    {}, nil, function ( tbl )
        self.m_ThemePower  = tbl.power and tonumber(tbl.power) or 0
        self.m_themeAddPower = tbl.addPower and tonumber(tbl.addPower) or 0
        gNotifierCenter:trigger(Events.ThemeGuideOnPower)
    end ,nil)
end

function ThemeGuideCtl: requestThemeActivityMain(m_ThemeId) -- 避免发多个的总请求
    -- body

    utils.requestServer( 'theme_activity.view', 
    {{"themeId",CCString:create(m_ThemeId)}}, nil, function ( tbl )
       dump(tbl,"theme_activity.view")

       if tbl.coverData then
        -- body
        self.m_FogData = tbl.coverDataArr
       end

       if tbl.data then
        -- body
         self:udpateData(tbl.data)
       end
      
    end ,nil)
end

function ThemeGuideCtl:getOpenThemePve() --检测pve相关联活动打开
    local _,id = self:getFirstOnPage() 
    local subConfig = self:getSubConfig()[id]
    for k,v in pairs(subConfig or {}) do
        if self:isOpenSubing(v) and v.activity_id == "57691" and (v.gotype==self.GO_TYPE.GO_TYPE_139 or v.gotype==self.GO_TYPE.GO_TYPE_140 or v.gotype==self.GO_TYPE.GO_TYPE_141) then
            return true 
        end   
    end

    return false 
end
function ThemeGuideCtl: requestThemePveMain() -- 避免发多个的总请求
    if not CCCommonUtilsForLua:isFunOpenByKey("activity_theme_pve") then 
        return
    end
    if not self:getOpenThemePve() then 
        return
    end

    -- body
    utils.requestServer( 'theme_pve.view', 
    {}, nil, function ( tbl )
        self.m_ThemePower  = tbl.power.power and tonumber(tbl.power.power) or 0
        if tbl.collect_data then
            -- body
            local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()
            ThemeGuideResController:UpdateCollect(tbl.collect_data.data,tbl.collect_data.canArray)
        end

        if tbl.cultivate_data then
            -- body
            local  ThemeGuideCultivateController = require("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateController").getInstance()
            ThemeGuideCultivateController:updateCultivatedata(tbl.cultivate_data.data)
        end
    end ,nil)
end

return ThemeGuideCtl
