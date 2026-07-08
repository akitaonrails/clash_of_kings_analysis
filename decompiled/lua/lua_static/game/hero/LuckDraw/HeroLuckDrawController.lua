-- 【英雄抽卡：控制类】
-- 【Awen：2017-12-12】


HeroLuckDrawController = class("HeroLuckDrawController")

function HeroLuckDrawController:ctor()
    self.ITEMID_NORMAL          = 212587    -- 【物品ID】普通招募
    self.ITEMID_SENIOR          = 212588    -- 【物品ID】高级招募

    self.TYPE_HERO              = '1'       -- 【类型】英雄
    self.TYPE_GOODS             = '2'       -- 【类型】物品或碎片
    self.TYPE_NORMAL            = '1'       -- 【类型】普通抽卡
    self.TYPE_SENIOR            = '2'       -- 【类型】高级抽卡
    self.TYPE_ACT_LIMIT         = '1'       -- 【活动类型】限时招募
    self.TYPE_ACT_RATE          = '2'       -- 【活动类型】限时倍率提升
    self.TYPE_ACT_ENTER         = '3'       -- 【活动类型】无特殊，只用于显示，如果有时间就显示下活动持续时间范围
    self.v_curType              = ''        -- 【记录】当前抽卡类型
    self.v_curNum               = 0         -- 【记录】单曲抽卡数量

    self.v_normalTotalCount     = -1        -- 【普通】招募当日总次数，当获取不到时则认为是不限次
    self.v_normalRemainCount    = 0         -- 【普通】招募当日剩余次数
    self.v_normalCurCount       = 0         -- 【普通】招募当日当前次数
    self.v_normalFreeTotalCount = 0         -- 【普通】招募当日免费总次数
    self.v_normalFreeCurCount   = 0         -- 【普通】招募当日免费当前次数
    self.v_normalFreeTotalTime  = 0         -- 【普通】招募倒计时总时间
    self.v_normalFreeTime       = 0         -- 【普通】招募免费倒计时
    self.v_normal1Cost          = 1         -- 【普通】招募1次消耗的卡数
    self.v_normal10Cost         = 10        -- 【普通】招募10次消耗的卡数

    self.v_seniorTotalCount     = -1        -- 【高级】招募当日总次数，当获取不到时则认为是不限次
    self.v_seniorRemainCount    = 0         -- 【高级】招募当日剩余次数
    self.v_seniorCurCount       = 0         -- 【高级】招募当日当前次数
    self.v_seniorFreeTotalCount = 0         -- 【高级】招募当日免费总次数
    self.v_seniorFreeCurCount   = 0         -- 【高级】招募当日免费当前次数
    self.v_seniorFreeTotalTime  = 0         -- 【高级】招募倒计时总时间
    self.v_seniorFreeTime       = 0         -- 【高级】招募免费倒计时
    self.v_senior1Cost          = 1         -- 【高级】招募1次消耗的卡数
    self.v_senior10Cost         = 10        -- 【高级】招募10次消耗的卡数

    self.v_isReqing             = 0         -- 是否正在请求

    self:initData()
end

function HeroLuckDrawController:purge()
end

-- 接收CPP调用
function HeroLuckDrawController:fireCommonEvent(newKey, dict)
    -- Dprint("HeroLuckDrawController:fireCommonEvent", newKey, dict)
    if newKey == "openMainView" then    -- 打开英雄招募主界面
        self:openMainView()
    elseif newKey=='hasFree' then       -- 获取是否有免费次数和活动数据
        local act = self:getActivity(self.TYPE_SENIOR)  -- 优先获取高级招募信息
        if act==nil then
            act = self:getActivity(self.TYPE_NORMAL)
        end
        if act then
            local icon = nil
            if act.type==self.TYPE_HERO then
                icon = CCCommonUtilsForLua:getPropById(act.item_id, "pic")..".png"
            else
                icon = CCCommonUtilsForLua:call("getIcon", tostring(act.item_id))
            end
            dict:setObject(CCString:create(icon), "actIcon")
        end
        
        if self.v_normalFreeCurCount >=  self.v_normalFreeTotalCount then --不能抽了
            dict:setObject(CCString:create("100"), "heroLuck")
            return 
        end
        local now = LuaController:call("getTimeStamp")
        local diffTime = self.v_normalFreeTime - now
        if  diffTime < 0 then --可以免费抽
            dict:setObject(CCString:create("1"), "heroLuck")
            return
        end
        dict:setObject(CCString:create("100"), "heroLuck")
    end
end

-- 获取提示数据
function HeroLuckDrawController:getHintData()
    local _data = {freeLuck = 0}

    local act = self:getActivity(self.TYPE_SENIOR)  -- 优先获取高级招募信息
    if act==nil then
        act = self:getActivity(self.TYPE_NORMAL)
    end
    if act then
        local icon = nil
        if act.type==self.TYPE_HERO then
            icon = CCCommonUtilsForLua:getPropById(act.item_id, "pic")..".png"
        else
            icon = CCCommonUtilsForLua:call("getIcon", tostring(act.item_id))
        end
        _data.actIcon = icon
    end
    
    if self.v_normalFreeCurCount < self.v_normalFreeTotalCount then --不能抽了
        if self.v_normalFreeTime - getTimeStamp() < 0 then --可以免费抽
            _data.freeLuck = 1
        end
    end

    return _data
end

-- 读取本地数据
function HeroLuckDrawController:initData(  )
    local xmlData = CCCommonUtilsForLua:getGroupByKey("general_draw")
    self._dataActivity = {}
    self._dataUiShow = {}
    for k,v in pairs(xmlData) do
        if v.activity_type then
            table.insert(self._dataActivity, v)
        end
        if v.is_UI_show then
            if self._dataUiShow[v.library]==nil then
                self._dataUiShow[v.library] = {}
            end
            table.insert(self._dataUiShow[v.library], v)
        end
    end
    table.sort(self._dataActivity, function ( a,b )
        local aid = tonumber(a.id) or 0
        local bid = tonumber(b.id) or 0
        return aid<bid
    end)

    -- 层级越小越上，排序时按从大到小
    for k,v in pairs(self._dataUiShow) do
        table.sort(v, function ( a,b )
            local adiv = tonumber(a.div_level) or 0
            local bdiv = tonumber(b.div_level) or 0
            return adiv>bdiv
        end)
    end
end

-- 根据类型获取活动内容
function HeroLuckDrawController:getActivity( type )
    -- Dprint('HeroLuckDrawController:getActivity',type)
    if self._dataActivity then
        local now = GlobalData:call("getTimeStamp")
        for i,v in ipairs(self._dataActivity) do
            if v.library==tostring(type) and v.activity_type then
                local startTime = atoi(v.start_time) / 1000
                local endTime = atoi(v.end_time) / 1000
                if now>=startTime and now<endTime then
                    return v
                end
            end
        end
    end
    return nil
end

-- 获取活动日期
function HeroLuckDrawController:getActivityDate( data )
    if data then
        local startDate = CCCommonUtilsForLua:call("timeStampToMD", atoi(data.start_time) / 1000)
        local endDate = CCCommonUtilsForLua:call("timeStampToMD", atoi(data.end_time) / 1000)
        return getLang('169891',startDate,endDate)     --169891=活动时限：{0} ~ {1}
    end
    return ''
end

-- 获取活动标题
function HeroLuckDrawController:getActivityLabel( data )
    if data then
        local now = GlobalData:call("getTimeStamp")
        local startTime = tonumber(data.start_time) / 1000
        local endTime = tonumber(data.end_time) / 1000
        if now>=startTime and now<endTime then
            if data.activity_type==self.TYPE_ACT_LIMIT then
                local offsetSecond = endTime - now
                if offsetSecond>86400 then  --24*60*60=86400
                    return math.floor(offsetSecond/86400)..'d'
                elseif offsetSecond>3600 then   --60*60=3600
                    return math.floor(offsetSecond/3600)..'h'
                elseif offsetSecond>60 then
                    return math.floor(offsetSecond/60)..'m'
                end
            elseif data.activity_type==self.TYPE_ACT_RATE then
                return getLang('169890',data.para1)  --169890={0}X 概率
            end
        end
    end
    return ''
end

-- 
function HeroLuckDrawController:getUiShowData( type )
    Dprint('HeroLuckDrawController:getUiShowData',type)
    if self._dataUiShow then
        return self._dataUiShow[type]
    end
    return nil
end

-- 打开抽卡主界面
function HeroLuckDrawController:openMainView( )
    local view = Drequire("game.hero.LuckDraw.HeroLuckDrawView").create()
    PopupViewController:call("addPopupInView", view)

    self.v_isReqing = 0
end

-- 打开抽卡奖励界面
function HeroLuckDrawController:openReward( dict, isAssist )
    Dprint("HeroLuckDrawController:openReward")
    local view = Drequire("game.hero.LuckDraw.HeroLuckDrawRewardView").create(dict, isAssist)
    PopupViewController:call("addPopupView", view)
end

-- 打开奖池界面
function HeroLuckDrawController:openRewardPool( _type )
    Dprint("HeroLuckDrawController:openRewardPool")
    local view = Drequire("game.hero.LuckDraw.HeroLuckDrawRewardPoolView").create(_type)
    PopupViewController:call("addPopupView", view)
end

-- 打开奖励英雄界面
function HeroLuckDrawController:openRewardHero( heroid, isNewHero )
    Dprint("HeroLuckDrawController:openRewardHero")
    local view = Drequire("game.hero.LuckDraw.HeroLuckDrawRewardHeroView").create(heroid, isNewHero)
    PopupViewController:call("addPopupView", view)
end

-- 刷新数据
function HeroLuckDrawController:refreshData( dict )
    -- Dprint("HeroLuckDrawController:refreshData")
    if not dict then
        return
    end
    local dictType = type(dict)
    if dictType == "number" then
        return
    end

    -- dump(dictToLuaTable(dict), "HeroLuckDrawController:refreshData -->")

    local general_draw = dict:objectForKey("general_draw")
    if general_draw then
        local general_drawDict = tolua.cast(general_draw, "CCDictionary")
        if general_drawDict then
            -- dump(dictToLuaTable(general_drawDict), "HeroLuckDrawController:refreshData general_drawDict")
            -- 当日总次数
            -- k2=1;2000|2;2000     【1普通招募每日限次，2高级招募每日限次】
            local k2 = general_drawDict:objectForKey("k2")
            if k2 then
                k2 = general_drawDict:objectForKey("k2"):getCString()
                if k2 then
                    local list = string.split(tostring(k2), "|")
                    if list then
                        for i=1,#list do
                            local item = string.split(list[i], ";")
                            if #item >= 2 then
                                if item[1]==self.TYPE_NORMAL then
                                    self.v_normalTotalCount = tonumber(item[2])        -- 普通招募当日总次数
                                elseif item[1]==self.TYPE_SENIOR then
                                    self.v_seniorTotalCount = tonumber(item[2])        -- 高级招募当日总次数
                                end
                            end
                        end
                    end
                end
            end
            -- 招募倒计时总时间
            -- k3=1;2000|2;2000     【1普通招募倒计时总时间，2高级招募倒计时总时间】
            local k3 = general_drawDict:objectForKey('k3')
            if k3 then
                k3 = general_drawDict:objectForKey('k3'):getCString()
                if k3 then
                    local list = string.split(tostring(k3), '|')
                    if list then
                        for i=1,#list do
                            local item = string.split(list[i], ';')                            
                            if #item >= 2 then
                                if item[1]==self.TYPE_NORMAL then
                                    self.v_normalFreeTotalTime = tonumber(item[2])        -- 普通招募倒计时总时间
                                    self.v_normalFreeTime = self.v_normalFreeTime + self.v_normalFreeTotalTime
                                elseif item[1]==self.TYPE_SENIOR then
                                    self.v_seniorFreeTotalTime = tonumber(item[2])        -- 高级招募倒计时总时间
                                    self.v_seniorFreeTime = self.v_seniorFreeTime + self.v_seniorFreeTotalTime
                                end
                            end
                        end
                    end
                end
            end

            -- 当日免费总次数
            -- k4=1;5        【1普通招募   5每日5次】
            local k4 = general_drawDict:objectForKey("k4")
            if k4 then
                k4 = general_drawDict:objectForKey("k4"):getCString()
                if k4 then
                    local list = string.split(tostring(k4), "|")
                    if list then
                        for i=1,#list do
                            local item = string.split(list[i], ";")
                            if #item >= 2 then
                                if item[1]==self.TYPE_NORMAL then
                                    self.v_normalFreeTotalCount = tonumber(item[2])        -- 普通招募当日免费总次数
                                elseif item[1]==self.TYPE_SENIOR then
                                    self.v_seniorFreeTotalCount = tonumber(item[2])        -- 高级招募当日免费总次数
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- 当日当前次数
    local generalDrawDayCount = dict:objectForKey("generalDrawDayCount")
    if generalDrawDayCount then
        generalDrawDayCount = dict:objectForKey("generalDrawDayCount"):getCString()
        if generalDrawDayCount then
            local list = string.split(tostring(generalDrawDayCount), "|")
            if list then
                for i=1,#list do
                    local item = string.split(list[i], ";")
                    if #item >= 2 then
                        if item[1]==self.TYPE_NORMAL then
                            self.v_normalCurCount = tonumber(item[2])      -- 普通招募今日抽卡次数
                        elseif item[1]==self.TYPE_SENIOR then
                            self.v_seniorCurCount = tonumber(item[2])      -- 高级招募今日抽卡次数
                        end
                    end
                end
            end 
        end
    end
    -- 免费倒计时及免费次数
    -- "generalFreeTimes":“1;1513672188386_count"       【1普通招募  1513672188386倒计时间   count当前免费次数】
    local generalFreeTimes = dict:objectForKey("generalFreeTimes")
    if generalFreeTimes then
        generalFreeTimes = dict:objectForKey("generalFreeTimes"):getCString()
        if generalFreeTimes then
            local list = string.split(tostring(generalFreeTimes), "|")
            if list then
                for i=1,#list do
                    local item = string.split(list[i], ";")
                    if item and #item >= 2 then
                        if item[1]==self.TYPE_NORMAL then
                            local freeItem = string.split(item[2], '_')
                            if freeItem then
                                self.v_normalFreeTime = tonumber(freeItem[1]) / 1000 + self.v_normalFreeTotalTime + 2       -- 普通招募免费倒计时
                                if #freeItem > 1 then
                                    self.v_normalFreeCurCount = tonumber(freeItem[2])         -- 普通招募当前免费次数
                                end
                            end
                        elseif item[1]==self.TYPE_SENIOR then
                            local freeItem = string.split(item[2], '_')
                            if freeItem then
                                self.v_seniorFreeTime = tonumber(item[2]) / 1000 + self.v_seniorFreeTotalTime + 2            -- 高级招募免费倒计时
                                if #freeItem > 1 then
                                    self.v_seniorFreeCurCount = tonumber(freeItem[2])         -- 高级招募当前免费次数
                                end
                            end
                        end
                    end
                end
            end 
        end
    end
   
    self.v_normalRemainCount = self.v_normalTotalCount - self.v_normalCurCount
    self.v_seniorRemainCount = self.v_seniorTotalCount - self.v_seniorCurCount

    -- Dprint("HeroLuckDrawController:refreshData [normal]totalcount="..self.v_normalTotalCount.." remain="..self.v_normalRemainCount.." cur="..self.v_normalCurCount.." freetotal="..self.v_normalFreeTotalCount.." freecount="..self.v_normalFreeCurCount..' freetotaltime='..self.v_normalFreeTotalTime.." freetime="..self.v_normalFreeTime)
    -- Dprint("HeroLuckDrawController:refreshData [senior]totalcount="..self.v_seniorTotalCount.." remain="..self.v_seniorRemainCount.." cur="..self.v_seniorCurCount.." freetotal="..self.v_seniorFreeTotalCount.." freecount="..self.v_seniorFreeCurCount..' freetotaltime='..self.v_seniorFreeTotalTime.." freetime="..self.v_seniorFreeTime)

    CCSafeNotificationCenter:postNotification("hero.luckdraw.refresh")
    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
end

--[[ 
    请求抽卡
    isAssist：是否领主辅助一键抽卡
 ]]
function HeroLuckDrawController:reqLuckDraw( itemId, num, isAssist )
    Dprint("HeroLuckDrawController:reqLuckDraw itemId="..itemId.."  num="..num)
    if self.v_isReqing > 0 then
        return
    end
    self.v_isReqing = 1
    
    self.v_curNum = num
    if itemId == self.ITEMID_NORMAL then
        self.v_curType = self.TYPE_NORMAL
    elseif itemId == self.ITEMID_SENIOR then
        self.v_curType = self.TYPE_SENIOR
    else
        return
    end        

    -- [test start]
    -- local dict = CCDictionary:create()
    -- local params = CCDictionary:create()

    -- -- params:setObject(CCString:create('212038;5'), 'items')
    -- params:setObject(CCString:create('212038;5|212085;10|212085;10|212086;1|212085;10|212085;10|212085;2|212038;5|212085;10'), 'items')
    -- params:setObject(CCString:create('53516'), 'exitGeneralStr')
    -- dict:setObject(params, "params")
    
    -- self:ackLuckDraw(dict)
    -- [test end]
    local cmd = HeroLuckDrawCmd.create(itemId, num, 0, 1, isAssist)
    cmd:send()
end

-- 广告请求抽卡
function HeroLuckDrawController:reqLuckDrawByAd( adType )
    self.v_curNum = 1
    if adType == AD_TYPE.HERO_DRAW_NORMAL then
        self.v_curType = self.TYPE_NORMAL
        local cmd = HeroLuckDrawCmd.create(self.ITEMID_NORMAL, self.v_curNum, 1, adType)
        cmd:send()
    elseif adType == AD_TYPE.HERO_DRAW_SENIOR then
        self.v_curType = self.TYPE_SENIOR
        local cmd = HeroLuckDrawCmd.create(self.ITEMID_SENIOR, self.v_curNum, 1, adType)
        cmd:send()
    end

end

-- 解析抽卡数据
function HeroLuckDrawController:ackLuckDraw( dict, isAssist )
    Dprint("HeroLuckDrawController:ackLuckDraw")
    if dict then
        local params = dict:objectForKey("params")
        if params then
            params = tolua.cast(params, "CCDictionary")
            if params then
                self:refreshData(params)
        
                self:openReward(params, isAssist)
            end
        end   
    else
        self.v_isReqing = 0     
    end
end

--------------------------- 消息 Start ---------------------------
HeroLuckDrawCmd = class("HeroLuckDrawCmd", LuaCommandBase)
--[[ 
客户端多发送参数 
	isVideo|int 0代表非观看视频，1代表观看。
	videoType|int  类型 例如普通抽卡为1 高级招募为2 
新增返回
	videoMaxTimes|int 最大次数
	videoHasWatch|int 已经观看次数
	type|int 与videoType相同 是否可去掉？
 ]]
function HeroLuckDrawCmd.create(itemId, num, isVideo, videoType, isAssist)
    Dprint("HeroLuckDrawCmd.create", itemId, num, isVideo, videoType, isAssist)
    
    -- params : [String]itemId  [int] num
    local ret = HeroLuckDrawCmd.new()
    ret:initWithName("newgeneral.luckdraw")
    ret:putParam("itemId", CCString:create(itemId))
    ret:putParam("num", CCInteger:create(num))
    ret:putParam("isVideo", CCInteger:create(isVideo))
    ret:putParam("videoType", CCInteger:create(videoType))
    ret.isAssist = isAssist
    return ret
end

function HeroLuckDrawCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("HeroLuckDrawCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    dump(flag, "HeroLuckDrawCmd:handleReceive -->")
    -- [String] items  (道具  itemID;num|itemID;num...)
    -- [String] generalStr (generalId;generalId)
    -- [sfsarray] generals [(sfsobj) (general完整信息)]
    -- 更新广告数据
    require("game.controller.LuaAdController").getInstance():setData(flag)
    HeroLuckDrawController:ackLuckDraw(dict, self.isAssist)
    return true
end
--------------------------- 消息 End ---------------------------

return HeroLuckDrawController