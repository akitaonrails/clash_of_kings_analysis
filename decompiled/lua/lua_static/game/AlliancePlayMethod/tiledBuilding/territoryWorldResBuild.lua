--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local territoryWorldResBuild = class('territoryWorldResBuild',cc.Node)
local buildCtr =  require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()

function territoryWorldResBuild:ctor() -- 这里需要读取表
 
end


function territoryWorldResBuild:create(cityInfo,cityIndex) -- 这里可以夹在ccb 
	CCLoadSprite:doResourceByCommonIndex(504, true)
    local view = territoryWorldResBuild.new()
  
	 if view:initNode(cityInfo,cityIndex) then 
        return view 
          
     end

     return nil 
end



function territoryWorldResBuild:initNode(cityInfo,cityIndex) 
    
     
    local batchNode = WorldMapView:call("getCityBatchNode")
	if batchNode == nil then
		return false
	end

	local pos = cityInfo:call("GetPositionInMap")
	if nil == pos then
		return false
	end

	local x = pos.x
	local y = pos.y
	if x == nil or y == nil then
		return false
	end

    local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
		return false
	end

    	--这路需要引入不通的配置 返回相应的node
	local config = buildCtr:getBuildingConfig(dataMap.buildingId)
	if config == nil then
		return false 
	end
     
	local m_allianceResInfo  = cityInfo:getProperty("m_allianceResourceTileInfo")
	local  type = m_allianceResInfo:getProperty("type")
	local  maxProduction = m_allianceResInfo:getProperty("maxProduction")

    local  onwerID =  m_allianceResInfo:getProperty("ownerId")  or ""




    
    -- 添加图
	local pic =  "AllianceResource_"..type..".png"

	-- 坐标偏移



	local posyEx = tonumber(config.offsetX)
	local posyEy = tonumber(config.offsetY)
	local s      = tonumber(config.scaleX)
    local spr    = CCLoadSprite:call("createSprite", pic)
	local picSize = spr:getContentSize()
	spr:setScale(       s                    )
    spr:setAnchorPoint( cc.p(0.5 , 0.5)      )
--spr:setPosition(    cc.p(posyEx, posyEy) )
	spr:setPositionY(64)
	self:addChild(      spr                  )
     
     self:rushCampSign(m_allianceResInfo,spr:getContentSize().height/2)
-- 	-- 名称背景
    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPositionY(-65)
    self:addChild(nameBg)

-- 	-- 名称
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
 --   nameLabel:setString(    getLang(config.name) )
    local name = buildCtr:getResNameByType(tostring(type))
    nameLabel:setString(name)
    nameLabel:setColor(     cc.c3b(255,255,255)  )
    nameLabel:setPositionY(  -65                 )
    self:addChild(          nameLabel            )

	-- 阵营图标
	-- if dataMap.campId ~= nil and dataMap.campId ~= "0" then  -联盟图标
	-- 	CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
	-- 	local cIcon = "blueteamIcon.png"
	-- 	if dataMap.campId == "1" then 
	-- 		cIcon = "redteamIcon.png"
	-- 	end
	-- 	local spr = CCLoadSprite:call("createSprite", cIcon)
	-- 	spr:setPositionX(   -100           )
	-- 	spr:setPositionY(   20             )
	-- 	spr:setAnchorPoint( cc.p(0.5, 0.5) )
	-- 	self:addChild(      spr            )
	-- end

    self:setLocalZOrder(cityIndex)
	self:setPosition(cc.p(x, y))
	self:setTag(cityIndex)
	batchNode:addChild(self)

	
    return true 
end 


function territoryWorldResBuild:rushCampSign(m_allianceResInfo,buildHigt)

	if BeginnerStoryMgr:isInBeginnerStory() then 
		local onwerID =  m_allianceResInfo:getProperty("ownerId")  or ""
		if onwerID == "2" then 
			local _occupyIcon =  CCLoadSprite:call("createSprite", "world_occupy_alliance.png")
			_occupyIcon:setScale(0.8)
			_occupyIcon:setPositionY(buildHigt)
			self:addChild(_occupyIcon)
		end
		return
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local  territoryId =  m_allianceResInfo:getProperty("allianceId")  or ""
    local  selfTerritoryId  = nil 
	local  onwerID =  m_allianceResInfo:getProperty("ownerId")  or ""
    if playerInfo and playerInfo:call("isInAlliance") then
        selfTerritoryId = playerInfo:call("getAllianceId")
    end


    local  selfUid = utils.getSelfUid()
	local _occupyIcon = nil
	if selfUid == onwerID then
		_occupyIcon = CCLoadSprite:call("createSprite", "world_occupy_self.png")
	elseif territoryId ~= "" and selfTerritoryId~= nil and selfTerritoryId == territoryId then
		_occupyIcon = CCLoadSprite:call("createSprite", "world_occupy_alliance.png")
	elseif territoryId ~= "" and selfTerritoryId ~= territoryId then 
		_occupyIcon = CCLoadSprite:call("createSprite", "world_occupy_other.png")
	end
	
	if _occupyIcon then
		_occupyIcon:setScale(0.8)
		_occupyIcon:setPositionY(buildHigt)
		self:addChild(_occupyIcon)
	end
end 
return territoryWorldResBuild