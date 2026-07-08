local ActivityMapleStoryConfig = class("ActivityMapleStoryConfig")

local _ActivityMapleStoryConfigInstance = nil

function ActivityMapleStoryConfig.getInstance()
    if not _ActivityMapleStoryConfigInstance then
        _ActivityMapleStoryConfigInstance = ActivityMapleStoryConfig.new()
    end
    return _ActivityMapleStoryConfigInstance
end

function ActivityMapleStoryConfig:tblToArray(tblEffect)
    local data = {}
    if not table.isNilOrEmpty(tblEffect) then
        for k,v in pairs(tblEffect) do
            local tempData = {}
            tempData[k] = v
            table.insert(data, tempData)
        end
    end
    return data
end

--宝藏入口map列表
function ActivityMapleStoryConfig:getMapConfig(mId)
    if not self.maple_story_map then
        self.maple_story_map = CCCommonUtilsForLua:getGroupByKey("maple_story_map")
    end
    if mId == "" then
        return self.maple_story_map or {}
    else
        return self.maple_story_map[mId] or {}
    end
end

function ActivityMapleStoryConfig:getTreasureConfigByLv(baseid, lv)
    local next_id = ""
    if not self.maple_story_treasure then
        self.maple_story_treasure = CCCommonUtilsForLua:getGroupByKey("maple_story_treasure") or {}
    end

    for k, v in pairs(self.maple_story_treasure) do
		if baseid == v.base_id and v.level == tostring(lv) then
			next_id = k;
            break;
		end
	end
    return next_id
end

--宝藏开启等级配置
function ActivityMapleStoryConfig:getCfgOpenLevel()
    local LvLimit = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","maple_story_castle_level","k1"))
    return LvLimit
end

--宝藏配置列表
function ActivityMapleStoryConfig:getTreasureConfig(tId)

    if not self.maple_story_treasure then
        self.maple_story_treasure = CCCommonUtilsForLua:getGroupByKey("maple_story_treasure")
    end 
    return self.maple_story_treasure[tId] or {}
end

--宝藏坐标&宽高配置
function ActivityMapleStoryConfig:getTreasurePosWHConfig(tId)
    
    if not self.maple_story_location then
        self.maple_story_location = CCCommonUtilsForLua:getGroupByKey("maple_story_location")
    end 
    return self.maple_story_location[tId] or {}
end

--事件配表
function ActivityMapleStoryConfig:getEventConfig(eId)
    if not self.maple_story_event then
        self.maple_story_event = CCCommonUtilsForLua:getGroupByKey("maple_story_event")
    end
    return self.maple_story_event[eId] or {}
end

--精通配表
function ActivityMapleStoryConfig:getCardConfig(tId)
    if not self.maple_story_card then
        self.maple_story_card = CCCommonUtilsForLua:getGroupByKey("maple_story_card")
    end
    return self.maple_story_card[tId] or {}
end

--图鉴配表
function ActivityMapleStoryConfig:getBooksConfig(mapId)
    if not self.maple_story_illustrated then
        self.maple_story_illustrated = CCCommonUtilsForLua:getGroupByKey("maple_story_illustrated")
    end
    if mapId == "" then
        return self.maple_story_illustrated or {}
    else
        return self.maple_story_illustrated[mapId] or {}
    end
end

--探险等级表格，线放这里制作下
function ActivityMapleStoryConfig:getAdventureConfig()

    if not self.adventureConfig then 
        self.adventureConfig = {}
        
        
        local xmlData = CCCommonUtilsForLua:getGroupByKey("maple_story_level")
        local  maxLevel = {}
        local tmpConfig = {}
        for k,v in pairs(xmlData) do 
           
            if  not tmpConfig[v.level_group] then 
                tmpConfig[v.level_group] = {}
                self.adventureConfig[v.level_group] = {}
            end 
            
            local data = {}
            
            if v.effect and v.effect  ~= "" then 
                local tmpEffectTypeArr = string.split(v.effect,"|")
                local tmpEffectNumArr = string.split(v.effect_num,"|")
                for index = 1,#tmpEffectTypeArr do
                    data[tmpEffectTypeArr[index]] = tonumber(tmpEffectNumArr[index])
                end
            end 
            
            tmpConfig[v.level_group][v.current_level] =  data
            if maxLevel[v.level_group] == nil or maxLevel[v.level_group] <  tonumber(v.current_level) then 
               maxLevel[v.level_group] = tonumber(v.current_level)
            end 
        end  
         
        for k,v in pairs(tmpConfig) do
             for index = 0,maxLevel[k] do
                local  data = v[tostring(index)]
                local  nextData = v[tostring(index+1)]
                if nextData then --有下一级 就入库 没有就
                    local  upData = {}
                    for key,value  in pairs(nextData) do
                        
                        if not data[key] then
                            upData[key] = value
                        else 
                            if value - data[key] > 0 then 
                                upData[key] = value - data[key]
                            end 
                        end     
                    end 
                    self.adventureConfig[k][tostring(index+1)] = upData
                end  
             end 
        end 
        Dprint("")
    end 
   
    return self.adventureConfig
end

return ActivityMapleStoryConfig