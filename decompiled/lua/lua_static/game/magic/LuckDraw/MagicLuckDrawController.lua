local MagicManager = require("game.magic.MagicManager")
MagicLuckDrawController = class("MagicLuckDrawController")

--抽取记忆
local MagicLuckDrawMemoryNormal = "MagicLuckDrawMemoryNormal"
local MagicLuckDrawMemorySenior = "MagicLuckDrawMemorySenior"

function MagicLuckDrawController:ctor()
    self.ITEMID_NORMAL          = 213918    -- 【物品ID】普通招募
    self.ITEMID_SENIOR          = 213919    -- 【物品ID】高级招募

    self.TYPE_HERO              = '1'       -- 【类型】魔法
    self.TYPE_GOODS             = '2'       -- 【类型】物品或碎片
    self.TYPE_NORMAL            = '1'       -- 【类型】普通抽卡
    self.TYPE_SENIOR            = '2'       -- 【类型】高级抽卡
    self.TYPE_ACT_LIMIT         = '1'       -- 【活动类型】限时招募
    self.TYPE_ACT_RATE          = '2'       -- 【活动类型】限时倍率提升
    self.v_curType              = ''        -- 【记录】当前抽卡类型
    self.v_curNum               = 0         -- 【记录】单曲抽卡数量
    self.v_curPoolIndex         = 1         --【记录】当前抽卡奖池索引

    self.v_normalTotalCount     = -1        -- 【普通】招募当日总次数，当获取不到时则认为是不限次
    self.v_normalRemainCount    = 0         -- 【普通】招募当日剩余次数
    self.v_normalCurCount       = 0         -- 【普通】招募当日当前次数
    self.v_normalFreeTotalCount = 0         -- 【普通】招募当日免费总次数
    self.v_normalFreeCurCount   = 0         -- 【普通】招募当日免费当前次数
    self.v_normalFreeTotalTime  = 0         -- 【普通】招募倒计时总时间
    self.v_normalFreeTime       = 0         -- 【普通】招募免费倒计时
    self.v_normal1Cost          = 1         -- 【普通】招募1次消耗的卡数
    self.v_normal10Cost         = 10        -- 【普通】招募10次消耗的卡数
    self.v_normalPoolSize       = 0         -- 【普通】招募奖池个数

    self.v_seniorTotalCount     = -1        -- 【高级】招募当日总次数，当获取不到时则认为是不限次
    self.v_seniorRemainCount    = 0         -- 【高级】招募当日剩余次数
    self.v_seniorCurCount       = 0         -- 【高级】招募当日当前次数
    self.v_seniorFreeTotalCount = 0         -- 【高级】招募当日免费总次数
    self.v_seniorFreeCurCount   = 0         -- 【高级】招募当日免费当前次数
    self.v_seniorFreeTotalTime  = 0         -- 【高级】招募倒计时总时间
    self.v_seniorFreeTime       = 0         -- 【高级】招募免费倒计时
    self.v_senior1Cost          = 1         -- 【高级】招募1次消耗的卡数
    self.v_senior10Cost         = 10        -- 【高级】招募10次消耗的卡数
    self.v_seniorPoolSize       = 0         -- 【高级】招募奖池个数

    self.v_isReqing             = 0         -- 是否正在请求
    self.m_uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")

    self:initData()
end

function MagicLuckDrawController:purge()
end

-- 读取本地数据
function MagicLuckDrawController:initData(  )
    -- local xmlData = CCCommonUtilsForLua:getGroupByKey("magic_draw")
    local xmlData = {}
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
    -- dump(self._dataActivity, 'MagicLuckDrawController:initData _dataActivity')
    -- dump(self._dataUiShow, 'MagicLuckDrawController:initData _dataUiShow')

    local poolXMLData = CCCommonUtilsForLua:getGroupByKey("magic_skill")
    self.v_normalPoolSize = 0
    self.v_seniorPoolSize = 0
    for k,v in pairs(poolXMLData or {}) do
        local card = tonumber(v.card) or 0
        local group_type = tonumber(v.group_type) or 0
        if card == 1 then
            if self.v_normalPoolSize < group_type then
                self.v_normalPoolSize = group_type
            end
        elseif card == 2 then
            if self.v_seniorPoolSize < group_type then
                self.v_seniorPoolSize = group_type
            end
        end
    end
end

-- 根据类型获取活动内容
function MagicLuckDrawController:getActivity( type )
    Dprint('MagicLuckDrawController:getActivity',type)
    if self._dataActivity then
        local now = GlobalData:call("getTimeStamp")
        for i,v in ipairs(self._dataActivity) do
            if v.library==tostring(type) and v.activity_type then
                local startTime = tonumber(v.start_time) / 1000
                local endTime = tonumber(v.end_time) / 1000
                if now>=startTime and now<endTime then
                    return v
                end
            end
        end
    end
    return nil
end

-- 获取活动标题
function MagicLuckDrawController:getActivityLabel( data )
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
function MagicLuckDrawController:getUiShowData( type )
    Dprint('MagicLuckDrawController:getUiShowData',type)
    if self._dataUiShow then
        return self._dataUiShow[type]
    end
    return nil
end

-- 打开抽卡奖励界面
function MagicLuckDrawController:openReward( dict,isAssist )
    Dprint("MagicLuckDrawController:openReward",isAssist)
    local view = Drequire("game.magic.LuckDraw.MagicLuckDrawRewardView").create(dict,isAssist)
    PopupViewController:call("addPopupView", view)
end

-- 打开奖池界面
function MagicLuckDrawController:openRewardPool( _type,groupIndex)
    Dprint("MagicLuckDrawController:openRewardPool")
    local view = Drequire("game.magic.LuckDraw.MagicLuckDrawRewardPoolView").create(_type,groupIndex)
    PopupViewController:call("addPopupView", view)
end

-- 刷新数据
function MagicLuckDrawController:refreshData( dict )
    Dprint("MagicLuckDrawController:refreshData")
    if dict then
        local dictType = type(dict)
        if dictType == "number" then
            return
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
        -- "generalFreeTimes"    = "2;1533896409163_2"      【1普通招募  1513672188386倒计时间   count已使用免费次数】
        local generalFreeTimes = dict:objectForKey("generalFreeTimes")
        if generalFreeTimes then
            generalFreeTimes = dict:objectForKey("generalFreeTimes"):getCString()
            if generalFreeTimes then
                local list = string.split(tostring(generalFreeTimes), "|")
                dump(list, "listlistlist")
                if list then
                    for i=1,#list do
                        local item = string.split(list[i], ";")
                        if item and #item >= 2 then
                            Dprint("TYPE_NORMAL 1")
                            if item[1]==self.TYPE_NORMAL then
                            Dprint("TYPE_NORMAL 2")
                                local freeItem = string.split(item[2], '_')
                                if freeItem then
                            Dprint("TYPE_NORMAL 3 ", self.v_normalFreeTime)
                                    self.v_normalFreeTime = tonumber(freeItem[1]) / 1000 + self.v_normalFreeTotalTime + 2       -- 普通招募免费倒计时
                                    if #freeItem > 1 then
                            Dprint("TYPE_NORMAL 4")
                                        self.v_normalFreeCurCount = tonumber(freeItem[2])         -- 普通招募当前免费次数
                                    end
                                end
                            elseif item[1]==self.TYPE_SENIOR then
                                local freeItem = string.split(item[2], '_')
                                if freeItem then
                                    self.v_seniorFreeTime = tonumber(freeItem[2]) / 1000 + self.v_seniorFreeTotalTime + 2            -- 高级招募免费倒计时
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

        Dprint("MagicLuckDrawController:refreshData [normal]totalcount="..self.v_normalTotalCount.." remain="..self.v_normalRemainCount.." cur="..self.v_normalCurCount.." freetotal="..self.v_normalFreeTotalCount.." freecount="..self.v_normalFreeCurCount..' freetotaltime='..self.v_normalFreeTotalTime.." freetime="..self.v_normalFreeTime)
        Dprint("MagicLuckDrawController:refreshData [senior]totalcount="..self.v_seniorTotalCount.." remain="..self.v_seniorRemainCount.." cur="..self.v_seniorCurCount.." freetotal="..self.v_seniorFreeTotalCount.." freecount="..self.v_seniorFreeCurCount..' freetotaltime='..self.v_seniorFreeTotalTime.." freetime="..self.v_seniorFreeTime)

        CCSafeNotificationCenter:postNotification("magic.luckdraw.refresh")
    else
        --读取配置表
        if MagicManager.m_magic_skill then
            local magic_drawTbl = MagicManager.m_magic_skill
            -- 当日总次数
            -- k1="1;5000|2;5000"    【1普通招募每日限次，2高级招募每日限次】
            if magic_drawTbl.k1 then
                local list = string.split(tostring(magic_drawTbl.k1), "|")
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

            -- 招募倒计时总时间
            -- k2="1;300|2;0"     【1普通招募倒计时总时间，2高级招募倒计时总时间】
            if magic_drawTbl.k2 then
                local list = string.split(tostring(magic_drawTbl.k2), '|')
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

            -- 当日免费总次数
            -- k3="1;5|2;1"        【1普通招募   5每日5次】
            if magic_drawTbl.k3 then
                local list = string.split(tostring(magic_drawTbl.k3), "|")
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

--[[ 
    请求抽卡
    isAssist：是否领主辅助一键抽卡
 ]]
function MagicLuckDrawController:reqLuckDraw( itemId, num, groupType, isAssist)
    Dprint("MagicLuckDrawController:reqLuckDraw itemId="..itemId.."  num="..num.." groupType="..groupType, isAssist)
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
    if groupType ~= self.v_curPoolIndex then
        self.v_curPoolIndex = groupType
    end
    local cmd = MagicLuckDrawCmd.create(self.v_curType, num, groupType, nil, isAssist)
    cmd:send()


    if self.v_curType == self.TYPE_NORMAL then
        self:setNormalMemory(groupType)
    elseif self.v_curType == self.TYPE_SENIOR then
        self:setSeniorMemory(groupType)
    end
end

-- 设置普通抽卡记忆
function MagicLuckDrawController:setNormalMemory(poolIndex)
    CCUserDefault:sharedUserDefault():setIntegerForKey(MagicLuckDrawMemoryNormal .. self.m_uid, poolIndex)
    CCUserDefault:sharedUserDefault():flush()
end

-- 设置高级抽卡记忆
function MagicLuckDrawController:setSeniorMemory(poolIndex)
    CCUserDefault:sharedUserDefault():setIntegerForKey(MagicLuckDrawMemorySenior .. self.m_uid, poolIndex)
    CCUserDefault:sharedUserDefault():flush()
end 

-- 获取普通抽卡记忆
function MagicLuckDrawController:getNormalMemory()
    return CCUserDefault:sharedUserDefault():getIntegerForKey(MagicLuckDrawMemoryNormal .. self.m_uid, 1)
end

--获取高级抽卡记忆
function MagicLuckDrawController:getSeniorMemory()
    return CCUserDefault:sharedUserDefault():getIntegerForKey(MagicLuckDrawMemorySenior .. self.m_uid, 1)
end

-- 解析抽卡数据
function MagicLuckDrawController:ackLuckDraw( dict,isAssist )
    Dprint("MagicLuckDrawController:ackLuckDraw",isAssist)
    if dict then
        local params = dict:objectForKey("params")
        if params then
            params = tolua.cast(params, "CCDictionary")
            if params then
                self:refreshData(params)
        
                self:openReward(params, isAssist)
            end
        end   

        checkMagicLuckyDrawTips()
    else
        self.v_isReqing = 0     
    end
end

-- 广告请求抽卡
function MagicLuckDrawController:reqLuckDrawByAd( adType )
    self.v_curNum = 1
    if adType == AD_TYPE.MAGIC_DRAW_NORMAL then
        self.v_curType = self.TYPE_NORMAL    
    elseif adType == AD_TYPE.MAGIC_DRAW_SENIOR then
        self.v_curType = self.TYPE_SENIOR
    end
    local cmd = MagicLuckDrawCmd.create(self.v_curType, self.v_curNum, self.v_curPoolIndex, adType)
    cmd:send()

end

function MagicLuckDrawController:setCurPool( groupType )
    self.v_curPoolIndex = groupType
end
--------------------------- 消息 Start ---------------------------
MagicLuckDrawCmd = class("MagicLuckDrawCmd", LuaCommandBase)
function MagicLuckDrawCmd.create(senior, num, groupType,adType,isAssist)
    Dprint("MagicLuckDrawCmd.create ", senior, num,isAssist)
    local ret = MagicLuckDrawCmd.new()
    ret:initWithName("magic.receive")
    ret:putParam("senior", CCInteger:create(senior))
    ret:putParam("num", CCInteger:create(num))
    ret:putParam("groupType", CCInteger:create(groupType))
    if nil ~= adType then
        ret:putParam("videoType",CCInteger:create(adType))
    end
    ret.isAssist = isAssist
    return ret
end

function MagicLuckDrawCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("MagicLuckDrawCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    dump(flag, "MagicLuckDrawCmd:handleReceive -->")
    require("game.controller.LuaAdController").getInstance():setData(flag)
    MagicLuckDrawController:ackLuckDraw(dict, self.isAssist)
    return true
end
--------------------------- 消息 End ---------------------------

--------------------------- 消息 Start ---------------------------
MagicLuckDrawInfoCmd = class("MagicLuckDrawInfoCmd", LuaCommandBase)
function MagicLuckDrawInfoCmd.create()
    Dprint("MagicLuckDrawInfoCmd.create ")
    local ret = MagicLuckDrawInfoCmd.new()
    ret:initWithName("magic.info")
    return ret
end

function MagicLuckDrawInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("MagicLuckDrawInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    if params then
        params = tolua.cast(params, "CCDictionary")
        params = dictToLuaTable(params)
        if params then
            MagicLuckDrawController.v_normalFreeTime = tonumber(params.lowUpdateTime) / 1000
            MagicLuckDrawController.v_seniorFreeTime = tonumber(params.seniorUpdateTime) / 1000
            MagicLuckDrawController.v_normalFreeCurCount = tonumber(params.lowFreeNum)
            MagicLuckDrawController.v_seniorFreeCurCount = tonumber(params.seniorFreeNum)
            MagicLuckDrawController.v_normalCurCount = tonumber(params.dailyLowNum)
            MagicLuckDrawController.v_seniorCurCount = tonumber(params.dailySeniorNum)
            
            MagicLuckDrawController:refreshData(nil)

            MagicLuckDrawController.v_normalRemainCount = MagicLuckDrawController.v_normalTotalCount - MagicLuckDrawController.v_normalCurCount
            MagicLuckDrawController.v_seniorRemainCount = MagicLuckDrawController.v_seniorTotalCount - MagicLuckDrawController.v_seniorCurCount

            CCSafeNotificationCenter:postNotification("magic.luckdraw.refresh")
        end
    end    
    return true
end
--------------------------- 消息 End ---------------------------

return MagicLuckDrawController