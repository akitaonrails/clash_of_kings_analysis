--十周年斋月主题页前端表
local ACT_ID = "57716"
local RamadanTheme2024Config = class("RamadanTheme2024Config")

function RamadanTheme2024Config:ctor()

end
function RamadanTheme2024Config:getActId()
    return ACT_ID
end
function RamadanTheme2024Config:create()
	local config = RamadanTheme2024Config.new()
	return  config
end

--spring_festival_activity   子活动表
function RamadanTheme2024Config:getActConfigs()
   if table.isNilOrEmpty(self.actConfigs) then
        self.actConfigs = {}
        local xmlData = luaXmlController:getGroupByKey("spring_festival_activity")
        for k,v in pairs(xmlData) do
          if v.show == "1" and v.theme_aid == ACT_ID then
            self.actConfigs[tonumber(v.position)] = v
          end
        end
    end
    return  self.actConfigs or {}
end
function RamadanTheme2024Config:getActConfigByPos(pos)
    pos = tostring(pos)
    local configs = self:getActConfigs()
    return configs[pos]
end   

 --ramadan_theme2024_main_grid地格表
function RamadanTheme2024Config:getGridConfig(pos)
    if table.isNilOrEmpty(self.gridConfig)  then
        self.gridConfig = {}
        local xmlData = luaXmlController:getGroupByKey("ramadan_theme2024_main_grid")
        for k,v in pairs(xmlData) do
            self.gridConfig[tonumber(v.gridId)] = v
        end
    end
    return self.gridConfig[pos] or {}
end

 --spring_festival_main_grid_event表
function RamadanTheme2024Config:getEventConfig(id)
    if table.isNilOrEmpty(self.eventConfig)  then
       self.eventConfig = luaXmlController:getGroupByKey("spring_festival_main_grid_event")
    end
    return  self.eventConfig[id] or {}
end

--spring_festival_task表
function RamadanTheme2024Config:getTaskConfig(id)
    if table.isNilOrEmpty(self.taskConfig)  then
        self.taskConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("activity_new_bp_task")
        for k,v in pairs(xmlData) do
            if v.activityId == ACT_ID then
                self.taskConfig[v.id] = v
            end
        end
    end
    return  self.taskConfig[id] or {}
end

--[[
1.祝福之神将{0}的个人运势祝福为{1}，奖励×{2}!
2.免费刮刮乐{0}次
5.免费开启{0}次龙魂秘宝  

3.献祭转化率提高{0}%  ?
4.今日医院容量增加{0}定值 - 作用号?
]]
function RamadanTheme2024Config:getEventPara(eventConfig)
    if eventConfig.gainType == "4" or eventConfig.gainType == "3"then
        local para = eventConfig.gainVal
        local temp = string.split(para,";")
        if #temp > 1 then
            return CC_ITOA_K(tonumber(temp[2]))
        end
    end
    return eventConfig.gainVal
end

function RamadanTheme2024Config:getActGuideId()
    local para4 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "para4") 
    return  string.split(para4,";")
end
function RamadanTheme2024Config:getActDesc()
     return  getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "desc_info")  )
end
function RamadanTheme2024Config:getActName()
    return  getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "name")  )
end
function RamadanTheme2024Config:getDayMaxDice()
     --每日最大存储上限数量
     local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "para1") 
     para1 = para1 == "" and 20 or tonumber(para1)
     return para1
end
function RamadanTheme2024Config:getRestoreDiceTime()
    --para2自动恢复1个活动道具的时间 秒
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "para2") 
    para2 = para2 == "" and 60*60 or tonumber(para2)
    return para2
end
function RamadanTheme2024Config:getDiceItemId()
    local para3 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "para3") 
    para3 = para3 == "" and "36013026;36013027;36013028;36013029;36013030;36013031" or para3
    return string.split(para3,";")
end
function RamadanTheme2024Config:getRandomItemId()
    local para5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "para5") 
    para5 = para5 == "" and "36013025" or para5
    return  para5
end

function RamadanTheme2024Config:getActExCCBName()
    local ccbName = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "ccbName")
    return ccbName
end

function RamadanTheme2024Config:getStepAction()
    local stepAction = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "stepAction")
    return stepAction
end

function RamadanTheme2024Config:checkUseNewActCfg()
    local ret = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "para6")
    return ret
end

function RamadanTheme2024Config:getCastle_level()
    local ret = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "castle_level")
    local level = 0
    if ret  and ret ~= "" then
        level = tonumber(ret)
    end 
    return level
end

function RamadanTheme2024Config:getSpecialItemId()
    local skipItemId = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", ACT_ID, "para7")
    skipItemId = skipItemId == "" and "36013157" or skipItemId
    return skipItemId
end

return RamadanTheme2024Config
