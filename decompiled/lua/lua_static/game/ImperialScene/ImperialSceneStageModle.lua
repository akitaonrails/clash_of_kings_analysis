---- 异界传奇
local ImperialSceneStageModle = class("ImperialSceneStageModle")


function ImperialSceneStageModle:ctor()
   
end
--664 * 328
function ImperialSceneStageModle:getCouldConfig() --失败跳转信息
    if  self.could_data  then 
       return  self.could_data  

    end 
    self.could_data = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_NewCity_CloudData") or {}
    for _, v in pairs(subCfg) do 
        local data = {}
        data.pos = v.pos
        data.pic =  v.pic
        data.viewType =  tonumber(v.viewType) 

        local str = string.split(v.size,";")
        data.w = tonumber( str[1]) or 0
        data.h = tonumber( str[2]) or 0

        -- 云消散后解锁的事件点（pos 与事件层 CCB 子节点 tag 一致，多个用 ; 分隔）
        data.linkedEvents = {}
        if v.unlock_events and v.unlock_events ~= "" then
            local parts = string.split(v.unlock_events, ";")
            for _, eid in pairs(parts) do
                if eid and eid ~= "" then
                    data.linkedEvents[#data.linkedEvents + 1] = tostring(eid)
                end
            end
        end

        self.could_data[v.pos] = data
    end
    return self.could_data
end  

--- 事件点配置（luaxml_NewCity_EventData，无表则返回空，逻辑侧按「无阻挡」处理）
function ImperialSceneStageModle:getEventStageConfig()
    if self.event_stage_data then
        return self.event_stage_data
    end
    self.event_stage_data = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_NewCity_EventData") or {}
    for _, v in pairs(subCfg) do
        local pos = tostring(v.pos)
        local hideToxic = {}
        if v.hide_toxic and v.hide_toxic ~= "" then
            for _, tid in pairs(string.split(v.hide_toxic, ";")) do
                if tid and tid ~= "" then
                    hideToxic[#hideToxic + 1] = tostring(tid)
                end
            end
        end
        self.event_stage_data[pos] = {
            pos = pos,
            hideToxic = hideToxic,
            spineSkin = v.spine_skin or "Npc_Citizen_face",
            spineIdleAct = (v.spine_idle and v.spine_idle ~= "") and v.spine_idle or nil,
            moveSecs = tonumber(v.actor_move_secs) or 0.45,
            onceOnly = tonumber(v.once_only or "1") ~= 0,
        }
    end
    return self.event_stage_data
end

--462 * 348
function ImperialSceneStageModle:getToxicBlockConfig() --地图点固定信息
    if  self.toxic_block_data  then 
       return  self.toxic_block_data  
    end 
    
    self.toxic_block_data = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_NewCity_ToxicBlockData") or {}
    for _, v in pairs(subCfg) do 
        local data = {}
        data.pos = v.pos
        data.pic =  v.pic
        data.viewType =  tonumber(v.viewType) 

        local str = string.split(v.size,";")
        data.w = tonumber( str[1]) or 0
        data.h = tonumber( str[2]) or 0

        self.toxic_block_data[v.pos] = data
    end
    return self.toxic_block_data
end  


function ImperialSceneStageModle:getAbyssWarMapConfig() --公共数据 开关

    if  self.abysswar_map  then 
       return  self.abysswar_map  

    end 

    self.abysswar_map = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_abysswar_map") or {}
    for _, v in pairs(subCfg) do 

        local data  = {}
        data.name = v.name
        data.level_group = v.level_group
        data.win_rate = v.win_rate
        data.id = v.id
        data.order = v.order

        data.min_soldier_level = string.split(v.min_soldier_level,";")
        data.icon = v.icon
        data.desc = v.desc
        data.level_type = v.level_type
        data.unlock_soldiers = {}
        data.is_open = tonumber(v.is_open)
        
        data.power_gap = tonumber(v.power_gap)
         
        local arr = string.split(v.unlock_soldiers,"|")
        for   k,v in pairs(arr) do

            local arr1 = string.split(v,",")

            local arr2 = string.split(arr1[2],";")

            for _,a in pairs(arr2) do
                local unlcokData = {}
                unlcokData.soldier = a
                unlcokData.technology = arr1[1]
                table.insert(data.unlock_soldiers,unlcokData)
            end 
            

            
        end 
        self.abysswar_map[tostring(v.level_group)] = data
    end
  
   
    return self.abysswar_map
end  


function ImperialSceneStageModle:getAbyssWarAreaConfig() --公共数据 开关

    if  self.abysswar_area  then 
       return  self.abysswar_area  

    end 

    self.abysswar_area = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_abysswar_area") or {}
    for _, v in pairs(subCfg) do 
         
        local group = tostring(v.group)
        local type = tostring(v.type)
        if  not self.abysswar_area[group]  then
            self.abysswar_area[group] = {}
        end  
        
        if not self.abysswar_area[group][type] then 
            self.abysswar_area[group][type] = {}
        end  
        
         local data = {}
         data.index = tonumber(v.index)
         data.group = tonumber(v.group)
         data.type = tonumber(v.type)
         data.is_boss =  tonumber(v.is_boss)
         data.power =  tonumber(v.power)
         data.first_loot = v.first_loot
         data.loot = v.loot
         data.id = v.id
         data.level_icon = v.level_icon
         data.soldier_weight = {}
         data.weightMax = 0
         data.enemy_name = v.enemy_name
         data.enemy_icon = v.enemy_icon
         local arr = string.split(v.soldier_weight,"|")
         
         for k,v in pairs(arr) do 
            local arr1 = string.split(v,";")
            local arm = {}
            arm.soldier = arr1[1]
            arm.weight = tonumber(arr1[2])
            data.weightMax = data.weightMax+arm.weight
            data.soldier_weight[ #data.soldier_weight + 1] = arm
         end 
         
          self.abysswar_area[group][type][v.index] = data
    end
  
    return self.abysswar_area
end  


return ImperialSceneStageModle
