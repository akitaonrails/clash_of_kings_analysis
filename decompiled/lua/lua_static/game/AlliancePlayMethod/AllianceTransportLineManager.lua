--联盟运输线管理类，主要管理大地图运输线
local AllianceTransportLineManager = class('AllianceTransportLineManager')


local instance


function AllianceTransportLineManager.getInstance()
    if not instance then 
        instance = AllianceTransportLineManager.new() 
    end
    return instance
end

function AllianceTransportLineManager:ctor() -- 这里需要读取表
    
    --
    self.m_TLineArr = {} 
end

function AllianceTransportLineManager:pushCollect(dict) -- 这里需要读取表
     
  

     if dict.type == "0" then --修改或者新政
        self:addMarchLine(dict)
     elseif dict.type == "1" then --删除
        self:deleteMarchLine(dict)
     end 
 
end

function AllianceTransportLineManager:deleteMarchLine(data)
    local key = self:getLineTags(data.startPoint,data.endPoint)
    if self.m_TLineArr[key] then 
        self:clearMarch(self.m_TLineArr[key].marchTag)
        self.m_TLineArr[key] = nil 
    end 
end 
function AllianceTransportLineManager:addMarchLine(data)

    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")

    local key = self:getLineTags(data.startPoint,data.endPoint)

    if not self.m_TLineArr[key] then 
        local marchTag =  WorldController:call("getMarchTag") 
        self.m_TLineArr[key] = {}
        self.m_TLineArr[key].marchTag = marchTag
        self.m_TLineArr[key].lineNode = self:intCollectLine(data,marchTag)
        self.m_TLineArr[key].data = data
    end 
end 
function AllianceTransportLineManager:cleanAndCreateLine(dict) --连线重新绘制，这里主要是移动地图后 world.get

     self:cleanLine()
    
    for _,v in pairs(dict) do 
        
       local key = self:getLineTags(v.startPoint,v.endPoint)
       local marchTag =  WorldController:call("getMarchTag")
        self.m_TLineArr[key] = {}
        self.m_TLineArr[key].marchTag = marchTag
        self.m_TLineArr[key].lineNode = self:intCollectLine(v,marchTag)
        self.m_TLineArr[key].data = v

    end 

    
end

function AllianceTransportLineManager:clearMarch(marchTag)
    local world = WorldMapView:call("instance")
    if not world then return end
    
    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag(marchTag)
    end

end

function AllianceTransportLineManager:cleanLine() 
    --需要根据联盟id 不同颜色 
    
    for _,v in pairs(self.m_TLineArr) do 
        self:clearMarch(v.marchTag)
    end 
    self.m_TLineArr = {}
end 
function AllianceTransportLineManager:getLineTags(startPos,endPos)
    
    return startPos.."_"..endPos
end 
function AllianceTransportLineManager:intCollectLine(data,marchTag) 
      
    local startTileP = WorldController:call("getPointByIndex", tonumber(data.startPoint))
    local endTileP = WorldController:call("getPointByIndex", tonumber(data.endPoint))
    local dst = WorldController:call("getViewPointByTilePoint", endTileP)
    local src = WorldController:call("getViewPointByTilePoint", startTileP)
    
    src.y = src.y + 64
     --需要根据联盟id 不同颜色 
      local marchLine = WorldMapView:call("getMarchLineByTag", marchTag)
    if not marchLine then  --运输线方向需要反过来
        marchLine = CCLineBatchedSprite:call("createForLua", "apm_foot64.png", dst, src, 20, 80)
      --  marchLine:setColor(cc.c3b(0, 255, 0))
    
        marchLine:setTag(marchTag)
        WorldMapView:call("addMarchLine", marchLine)
    else 

        marchLine:call("updateStartAndEnd", dst, src)
    end

    return marchLine
end 
---------------cmd-------------------------

return AllianceTransportLineManager