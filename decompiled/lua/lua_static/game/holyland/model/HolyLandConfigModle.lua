---- 圣域之战
local HolyLandConfigModle = class("HolyLandConfigModle")

HolyLandConfigModle.CONFIG_INITED = false

function HolyLandConfigModle:ctor()
   self.tileWidth = 50
   self.m_cityConfig = {}
   self.m_buildingConfig = {}
   self.tiledCityData = {}
   self.m_powerConfig = {}
   self.m_faqConfig = {}
   self.m_SanFaction = {}
   self.taskConfig = {}
   local xmlData = luaXmlController:getGroupByKey("luaxml_sss_map")
   for i, v in pairs(xmlData) do
      if not HolyLandConfigModle.CONFIG_INITED then
         local vec = string.split(v.coord,",")
         local x = tonumber(vec[1])
         local y = tonumber(vec[2])
         v.coord = cc.p(x,y)
         vec = string.split(v.connections, ",")
         for key, value in pairs(vec) do
            vec[key] = tonumber(value)
         end
         v.connections = vec

         v.node = tonumber(v.node)
      end
      self.m_cityConfig[v.node] = v

      local row = math.floor(v.coord.y / self.tileWidth)
      local col = math.floor(v.coord.x / self.tileWidth)
      if not self.tiledCityData[row] then
         self.tiledCityData[row] = {}
      end
      if not self.tiledCityData[row][col] then
         self.tiledCityData[row][col] = {}
      end
      table.insert(self.tiledCityData[row][col], v)
   end

   local xmlData = luaXmlController:getGroupByKey("luaxml_sss_building")
   for i, v in pairs(xmlData) do
      if not HolyLandConfigModle.CONFIG_INITED then
         v.areaType = tonumber(v.areaType)
         v.type = tonumber(v.type)
         v.level = tonumber(v.level)
         if v.weight then
            v.weight = tonumber(v.weight)
         end
         if v.power then
            v.power = tonumber(v.power)
         end
         if v.userMax then
               v.userMax = tonumber(v.userMax)
         end
         if v.flushRule then
            v.flushRule = tonumber(v.flushRule)
         end
         if v.cityDefValue then
            v.cityDefValue = tonumber(v.cityDefValue)
         end
      end
      self.m_buildingConfig[v.id] = v
   end

   local xmlData = luaXmlController:getGroupByKey("luaxml_san_milestone_task")
   self.mileStoneConfig = xmlData

   local xmlData = luaXmlController:getGroupByKey("luaxml_san_power")
   for i, v in pairs(xmlData) do
      self.m_powerConfig[v.powerid] = v
   end
   
   self.tipsData = {}
   local xmlData = luaXmlController:getGroupByKey("luaxml_san_tips")
   for i,v in pairs(xmlData) do
      self.tipsData[tonumber(i)] = {id=tonumber(v.id), dialogID=tonumber(v.dialogID)}
   end


   self.m_npcData = {}
   local xmlData = luaXmlController:getGroupByKey("san_npc")
   for i, v in pairs(xmlData) do
      self.m_npcData[v.id] = v
   end

   self.m_stageTipsData = {}
   local xmlData = luaXmlController:getGroupByKey("luaxml_stageTips")
   for i, v in pairs(xmlData) do
      if table.isNilOrEmpty(self.m_stageTipsData[tonumber(v.Stage)]) then
         self.m_stageTipsData[tonumber(v.Stage)] = {}
         table.insert(self.m_stageTipsData[tonumber(v.Stage)],v)
      else
         table.insert(self.m_stageTipsData[tonumber(v.Stage)],v)
      end
   end

   self.pathData = require("game.holyland.model.HolyLandPathData")
   self:readRespawnConfig()

   HolyLandConfigModle.CONFIG_INITED = true
end

function HolyLandConfigModle:getStageTipsDataByType(stage)
   if self.m_stageTipsData[stage] then
      return self.m_stageTipsData[stage]
   end
   return nil
end

function HolyLandConfigModle:getNpcById(id)
   if self.m_npcData[id] then
      return self.m_npcData[id]
   end
   return nil
end

function HolyLandConfigModle:readRespawnConfig()
   self.respawnNodes = {}
   local config = CCCommonUtilsForLua:getPropByIdGroup("data_config","san_camp_set","k2")
   if not string.isNilOrEmpty(config) then
      local respawnNodes = string.split(config, ";")
      for k,v in pairs(respawnNodes) do
         self.respawnNodes[tonumber(v)] = true
      end
   end
end

function HolyLandConfigModle:isRespawnNode(node)
   return self.respawnNodes and self.respawnNodes[node]
end

function HolyLandConfigModle:findNodeBetween(start, target)
   if not self.sameCampNodes[start] then return end
   if not self.sameCampNodes[target] then return end
   
   local visited = {}
   local prev = {}
   local queue = {}

   table.insert(queue, start)
   visited[start] = true
   prev[start] = nil

   while #queue > 0 do
      local current = table.remove(queue, 1)
      if current == target then
         local path = {}
         while current do
            table.insert(path, 1, current)
            current = prev[current]
         end
         return path
      end

      for _, neighbour in ipairs(self.m_cityConfig[current].connections) do
         if self.sameCampNodes[neighbour] and not visited[neighbour] then
            visited[neighbour] = true
            prev[neighbour] = current
            table.insert(queue, neighbour)
         end
      end
   end
end

-- 计算间接连通的两点之间的路径,去除了回头路,要求nodeList至少有两个node
function HolyLandConfigModle:calcPathForNodeList(nodeList)
   local nodeA = nodeList[1]
   local nodeB = nodeList[1]
   local pathPoints = {}

   local function isTurnBack(p)
      if #pathPoints < 2 then return false end
      local vec1 = {p[1] - pathPoints[#pathPoints][1], p[2] - pathPoints[#pathPoints][2]}
      if vec1[1] == 0 and vec1[2] == 0 then return true end
      local vec2 = {pathPoints[#pathPoints][1] - pathPoints[#pathPoints-1][1], pathPoints[#pathPoints][2] - pathPoints[#pathPoints-1][2]}
      local dp = dotProduct2(vec1, vec2)
      return dp < 0
   end

   for i=2,#nodeList do
      nodeA = nodeB
      nodeB = nodeList[i]
      if nodeA < nodeB then
         local key = string.format("%d_%d", nodeA, nodeB)
         local points = self.pathData[key].points
         for i=1,#points do
            if isTurnBack(points[i]) then
               table.remove(pathPoints)
            end
            table.insert(pathPoints, points[i])
         end
      else
         local key = string.format("%d_%d", nodeB, nodeA)
         local points = self.pathData[key].points
         for i=#points,1,-1 do
            if isTurnBack(points[i]) then
               table.remove(pathPoints)
            end
            table.insert(pathPoints, points[i])
         end
      end
   end

   local weights = {0}
   local p1 = pathPoints[1]
   for i=2,#pathPoints do
      local deltaX = pathPoints[i][1] - p1[1]
      local deltaY = pathPoints[i][2] - p1[2]
      local dis = math.sqrt(deltaX * deltaX + deltaY * deltaY) + weights[#weights]
      table.insert(weights, dis)
      p1 = pathPoints[i]
   end

   for i=1,#pathPoints do
      weights[i] = weights[i]/weights[#weights]
   end
   
   return pathPoints, weights
end

function HolyLandConfigModle:setSameCampNodes(nodes)
   self.sameCampNodes = {}
   nodes = string.split(nodes, ";")
   for k,v in pairs(nodes) do
      if not string.isNilOrEmpty(v) then
         self.sameCampNodes[tonumber(v)] = true
      end
   end
end

function HolyLandConfigModle:ownNodeChanged(node, owned)
   self.sameCampNodes[node] = owned or nil
end

function HolyLandConfigModle:isOwnNode(node)
   return self.sameCampNodes[node] 
end

-- 检查与node直接相连的城是否有属于本阵营的城
function HolyLandConfigModle:hasMyNodeConnectTo(node)
   for _, neighbour in ipairs(self.m_cityConfig[node].connections) do
      if self.sameCampNodes[neighbour] then
         return true
      end
   end
   return false
end

function HolyLandConfigModle:getTipsData()
   return self.tipsData
end

function HolyLandConfigModle:getTipsDataById(id)
   id = tonumber(id)
   return self.tipsData[id]
end

function HolyLandConfigModle:getTipsDataByIndex(index)
   local tmpIndex = 0
   for k,v in pairs(self.tipsData) do
      if tmpIndex == index then
         return v
      end
      tmpIndex = tmpIndex + 1
   end
end

-- 地图点信息
function HolyLandConfigModle:getLandCityConfig()
   return self.m_cityConfig
end  

function HolyLandConfigModle:getCityConfigByIndex(index)
   local config = self:getLandCityConfig()
   return config[tonumber(index)]
end

-- 获取与nodeId相连的最近的城
function HolyLandConfigModle:getNearestConnectCity(nodeId)
   local nodeConfig = self:getCityConfigByIndex(nodeId)
   local nearestDis = 1000000000
   local nearestNode = 0
   for _,v in pairs(nodeConfig.connections) do
      local thatNodeConfig = self:getCityConfigByIndex(v)
      local dis = ccpDistance(nodeConfig.coord, thatNodeConfig.coord)
      if dis < nearestDis then
         nearestDis = dis
         nearestNode = v
      end
   end
   return nearestNode
end

function HolyLandConfigModle:getAvatarData()
   
end

function HolyLandConfigModle:getBuildingConfigById(id)
   return self.m_buildingConfig[id]
end

function HolyLandConfigModle:getPowerById(id)
   return self.m_powerConfig[id]
end

function HolyLandConfigModle:getSanFaction()
   
   if table.isNilOrEmpty( self.m_SanFaction)  then
      local xmlData = luaXmlController:getGroupByKey("san_faction")
      for k,v in pairs(xmlData) do
         table.insert(self.m_SanFaction,v)
      end
   end
   return self.m_SanFaction
end

function HolyLandConfigModle:getFAQConfig(type)
   if table.isNilOrEmpty( self.m_faqConfig)  then
    local xmlData = luaXmlController:getGroupByKey("san_faq")
         for k,v in pairs(xmlData) do
            if table.isNilOrEmpty(self.m_faqConfig[tonumber(v.type)]) then
               self.m_faqConfig[tonumber(v.type)] = {}
               table.insert(self.m_faqConfig[tonumber(v.type)],v)
            else
               table.insert(self.m_faqConfig[tonumber(v.type)],v)
            end
        end
   end
   if not table.isNilOrEmpty(self.m_faqConfig[type]) then
      return self.m_faqConfig[type]
   end
end

--spring_festival_task表
function HolyLandConfigModle:getTaskConfig(actId)
    if table.isNilOrEmpty(self.taskConfig)  then
        self.taskConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("activity_new_bp_task")
        for k,v in pairs(xmlData) do
            if v.activityId == actId then
                  self.taskConfig[v.id] = v
            end
        end
    end
    return  self.taskConfig[actId] or {}
end

--宝藏开启等级配置
function HolyLandConfigModle:getCfgSanArmy()
    local k1 = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k1"))
    
    return k1
end

function HolyLandConfigModle:getSanReward()
    if table.isNilOrEmpty(self.sanRewardConfig)  then
        self.sanRewardConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("san_faq_reward")
        for k,v in pairs(xmlData) do
            table.insert(self.sanRewardConfig,v)
        end
        table.sort(self.sanRewardConfig, function ( data1, data2 )
            return tonumber(data1.id) < tonumber(data2.id)
        end)
    end
    return  self.sanRewardConfig or {}
end

function HolyLandConfigModle:getMilestoneCfgById(id)
   return self.mileStoneConfig[id]
end

return HolyLandConfigModle

