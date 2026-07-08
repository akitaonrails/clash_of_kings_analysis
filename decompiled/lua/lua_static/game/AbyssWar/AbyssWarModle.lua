---- 异界传奇
local AbyssWarModle = class("AbyssWarModle")


function AbyssWarModle:ctor()
   
end

function AbyssWarModle:getAbyssWarJumpConfig() --失败跳转信息
    
    if  self.abysswar_jump  then 
       return  self.abysswar_jump  

    end 

    self.abysswar_jump = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_abysswar_jump") or {}
    for _, v in pairs(subCfg) do 

        if not self.abysswar_jump[v.area] then
           self.abysswar_jump[v.area] = {}
        end
        table.insert(self.abysswar_jump[v.area],v)
    end
  
    return self.abysswar_jump
end  


function AbyssWarModle:getAbyssWarMilestoneConfig() --地图点固定信息
    
    if  self.abysswar_milestone  then 
       return  self.abysswar_milestone  
    end 
    
    self.abysswar_milestone = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_abysswar_milestone") or {}
    for _, v in pairs(subCfg) do 
       self.abysswar_milestone[ #self.abysswar_milestone + 1] = v
    end
     
    table.sort(self.abysswar_milestone,function(a,b)
        return tonumber(a.point) < tonumber(b.point)
    end)
    return self.abysswar_milestone
end  


function AbyssWarModle:getAbyssWarMapConfig() --公共数据 开关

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


function AbyssWarModle:getAbyssWarAreaConfig() --公共数据 开关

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


return AbyssWarModle
