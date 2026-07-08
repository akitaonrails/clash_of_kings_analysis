--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local allianceNeverlaRanchBuild = class('allianceNeverlaRanchBuild',cc.Node)
local buildCtr =  require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()

local  ATCtl = require("game.AlliancePlayMethod.territoryView.AllianceTransportCtl").getInstance()

function allianceNeverlaRanchBuild:ctor() -- 这里需要读取表
 
end


function allianceNeverlaRanchBuild:create(cityInfo,cityIndex) -- 这里可以夹在ccb 
	loadCommonResource(504, true) 
	CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")
    local view = allianceNeverlaRanchBuild.new()

	 if view:initNode(cityInfo,cityIndex) then 
        return view 
          
     end

     return nil 
end


function allianceNeverlaRanchBuild:getBuildingCapacityNodeName(buildingCapacity,buildingCapacityMax)
    
	local nowPerent = tonumber(buildingCapacity)*100/tonumber(buildingCapacityMax)

  if  nowPerent >= 30 then 
	return "stone_capacity1.png"
  elseif  nowPerent >= 50 then 
	return "stone_capacity2.png"
  elseif  nowPerent >= 70 then 
	return "stone_capacity3.png"
  end 
  
  return nil
end 

function allianceNeverlaRanchBuild:initNode(cityInfo,cityIndex) 
	registerNodeEventHandler(self)
	self.cityIndex = cityIndex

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

    -- 添加图
	local cityLevel = cityInfo:getProperty("level")
    self.cityLevel = cityLevel

	local  pic = "territory_stone.png"

	local color =   cc.c3b(255,255,255)

	local cityLevel = cityInfo:getProperty("level")
	local m_allianceVillageInfo  = cityInfo:getProperty("m_allianceVillageInfo") 
	local state =  m_allianceVillageInfo:getProperty("state")
    local ownerId =  m_allianceVillageInfo:getProperty("ownerId")
    local allianceId = cityInfo:getProperty("m_aArea_id")

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

	local  buildingCapacity =   m_allianceVillageInfo:getProperty("buildingCapacity") or 0 
	local  buildingCapacityMax =   m_allianceVillageInfo:getProperty("buildingCapacityMax") 
     
	local  capactitPic = self:getBuildingCapacityNodeName(tonumber(buildingCapacity),tonumber(buildingCapacityMax))



    local selfTerritoryId = ""
    if playerInfo and playerInfo:call("isInAlliance") then
        selfTerritoryId = playerInfo:call("getAllianceId")
    end
    local selfUid = utils.getSelfUid() 
    

    local str =  getLang("52660662") 
	local  buildAction = ""
	-- 建造中
	local   statStr = ""
	if state == 0 then
		buildAction = "WordBuild" 
		statStr = "115305"
	elseif state == 1 then
		statStr = "115306"
	elseif state == 6 then
        buildAction = "WordRemove" 
		statStr = (allianceId == selfTerritoryId) and  "115311" or "115347"
	elseif state == 5 then 
        buildAction = "WordBuild" 
		statStr = "115310"
	elseif state == 4 then 
		statStr = "115309"
	elseif state == 3 then 
		statStr = "115308"
	end

	if buildAction ~= "" then 
		local build = AAreaBuildCCB:call("create")
		build:call("setCCBName", "WordBuild")
		build:setPosition(cc.p(-30, 30))
		--build:setAnchorPoint( cc.p(0.5 , 0.5)      )
		build:setScale(1.5)
		build:setTag(952)
		self:addChild(build,10)
	end 

	if  allianceId == selfTerritoryId then 
		color = cc.c3b(9,184,182)
	end 

	if allianceId ~= "" then 
		local asn = cityInfo:getProperty("m_aArea_simpleName")
		str = "("..asn..")"..str
	end 

	if statStr ~= "" then 
		str = str.."("..getLang(statStr)..")"
	end 
	
	local pic = "territory_neverland_ranch.png"

	-- 坐标偏移
	local posyEx = tonumber(0)
	local posyEy = tonumber(64)
	local s      = tonumber(config.scaleX)
    local spr    = CCLoadSprite:call("createSprite", pic)
	spr:setScale(       0.5                   )
    spr:setAnchorPoint( cc.p(0.5 , 0.5)      )
	spr:setPosition(    cc.p(posyEx, posyEy) )
	self:addChild(spr)

	if capactitPic ~= nil then 
		local sprCapacity    = CCLoadSprite:call("createSprite",capactitPic)
		self:addChild(sprCapacity)
		sprCapacity:setScale(       s        * 0.5            )
		sprCapacity:setAnchorPoint( cc.p(0.5 , 0.5)      )
		sprCapacity:setPosition(    cc.p(posyEx + 10 , posyEy - 45) )
	 end 

	-- 名称背景
    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPositionY(-50)
    self:addChild(nameBg,30)

	-- 名称
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
 --   nameLabel:setString(    getLang(config.name) )
    nameLabel:setString(  str )
    nameLabel:setColor(     color  )
    nameLabel:setPositionY(  -50                 )
    self:addChild(nameLabel,40)

	-- 阵营图标
	if dataMap.campId ~= nil and dataMap.campId ~= "0" then
		CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
		local cIcon = "blueteamIcon.png"
		if dataMap.campId == "1" then 
			cIcon = "redteamIcon.png"
		end
		local spr = CCLoadSprite:call("createSprite", cIcon)
		spr:setPositionX(   -100           )
		spr:setPositionY(   20             )
		spr:setAnchorPoint( cc.p(0.5, 0.5) )
		self:addChild(      spr            )
	end
    
	local function isViewIcon(buildInfo)

		if  not CCCommonUtilsForLua:isFunOpenByKey("build_capacity_icon_view") then 
			return false
		end 
		
		local  buildingCapacity  =   tonumber(buildInfo:getProperty("buildingCapacity") or 0 ) 
		local  time  =  tonumber(buildInfo:getProperty("collectTime") or 0)  
		local  spd  =   tonumber(buildInfo:getProperty("collectSpd") or 0 ) 
		
		local numArr = buildCtr:getCapacity("268")

		if not numArr then 
			return false 
		end 
		local nowNum = buildingCapacity + (time/1000) * spd
		local  degree = numArr[self.cityLevel] == nil and numArr[1] or numArr[self.cityLevel]
	
		return (nowNum >= tonumber(degree))
	
	end 

	self.iconNode = CCLoadSprite:call("createSprite", "villageicon.png")
	self.iconNode:setPosition( ccp(0,60) )
	self.iconNode:setScale(0.7)
	self.iconNode:setAnchorPoint( cc.p(0.5, 0) )
	self.iconNode:setTag(222)
	self.iconNode:setVisible(isViewIcon(m_allianceVillageInfo))
	self:addChild(self.iconNode)


    self:setLocalZOrder(cityIndex)
	self:setPosition(cc.p(x, y))
	self:setTag(cityIndex)
	batchNode:addChild(self)
    return true 
end 

-- function allianceNeverlaRanchBuild:buildCapacityIcon(tbl)

-- 	local num = buildCtr:getCapacity("268")
-- 	local degree = num[self.cityLevel] == nil and num[1] or num[self.cityLevel]
-- 	local hasCollectVolume = tonumber(tbl.hasCollectVolume)
-- 	self.iconNode:setVisible((hasCollectVolume >=tonumber(degree)))
-- end 

-- function allianceNeverlaRanchBuild:onEnter()
-- 	gNotifierCenter:listen(ATCtl.ATEventKey.BuildInfo, self.buildCapacityIcon, self)
-- 	ATCtl:requestAllianceBuildInfo( self.cityIndex )
-- end 

-- function allianceNeverlaRanchBuild:onExit()
-- 	gNotifierCenter:ignore(ATCtl.ATEventKey.BuildInfo, self.buildCapacityIcon, self)
-- end 


return allianceNeverlaRanchBuild
