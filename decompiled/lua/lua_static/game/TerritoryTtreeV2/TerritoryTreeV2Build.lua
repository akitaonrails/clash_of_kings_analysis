--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local TerritoryTreeV2Build = class('TerritoryTreeV2Build',cc.Node)
local treeCtr = require("game.TerritoryTtreeV2.TerritoryTreeV2Ctl").getInstance()
function TerritoryTreeV2Build:ctor() -- 这里需要读取表
 
end


function TerritoryTreeV2Build:create(cityInfo,cityIndex) -- 这里可以夹在ccb 

	loadCommonResource(504, true) 
    local view = TerritoryTreeV2Build.new()

	 if view:initNode(cityInfo,cityIndex) then 
        return view 
          
     end

     return nil 
end


function TerritoryTreeV2Build:getBuildingCapacityNodeName(buildingCapacity,buildingCapacityMax)
    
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

function TerritoryTreeV2Build:initNode(cityInfo,cityIndex) 
    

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
	-- local config = buildCtr:getBuildingConfig(dataMap.buildingId)
	-- if config == nil then
	-- 	return false 
	-- end

	local allianceId = cityInfo:getProperty("m_aArea_id")
    local selfTerritoryId = utils.getTerritoryId()
	local color =   cc.c3b(255,255,255)
	if  allianceId == selfTerritoryId then 
		color = cc.c3b(9,184,182)
	end 
    local  str =  getLang("137693") 
	-- if allianceId ~= "" then 
	-- 	local asn = cityInfo:getProperty("m_aArea_simpleName")
	-- 	str = "("..asn..")"..str
	-- end 
    
   local treeLv = cityInfo:getProperty("alTreeLv")
   local treeSt = cityInfo:getProperty("alTreeSt")
	-- treeLv = AllianceManager:call("getInstance"):getProperty("allianceTreeLevel")
	-- treeSt = AllianceManager:call("getInstance"):getProperty("allianceTreeState")
	-- if statStr ~= "" then 
	-- 	str = str.."("..getLang(statStr)..")"
	-- end 
	
	--local pic = config.skinName..".png"

	-- 坐标偏移
	local posyEx = tonumber(0)
	local posyEy = tonumber(128)

    local spr    =   treeCtr:getTreePic(tonumber(treeLv),tonumber(treeSt))
	-- self:getTreeSpine(treeLv,treeSt)
--	spr:setScale(       s                    )
    spr:setAnchorPoint( cc.p(0.5 , 0.5)      )
	spr:setPosition(    cc.p(posyEx, posyEy) )
	self:addChild(      spr                  )

	-- if capactitPic ~= nil then 
	-- 	local sprCapacity    = CCLoadSprite:call("createSprite",capactitPic)
	-- 	self:addChild(sprCapacity)
	-- 	sprCapacity:setScale(       s        * 0.5            )
	-- 	sprCapacity:setAnchorPoint( cc.p(0.5 , 0.5)      )
	-- 	sprCapacity:setPosition(    cc.p(posyEx + 10 , posyEy - 45) )
	--  end 

	-- 名称背景
    local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
    nameBg:setPositionY(0)
    self:addChild(nameBg,30)

	-- 名称
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
 --   nameLabel:setString(    getLang(config.name) )
    nameLabel:setString(  str )
    nameLabel:setColor(     color  )
    nameLabel:setPositionY(  0               )
    self:addChild(nameLabel,40)

    self:setLocalZOrder(cityIndex)
	self:setPosition(cc.p(x, y))
	self:setTag(cityIndex)
	batchNode:addChild(self)
    return true 
end 

function TerritoryTreeV2Build:getTreeSpine(level,stats)

	local localPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonPath = localPath.."al_tree.json"
	local atlasPath = localPath.."alliance_tree.atlas"
	if (not cc.FileUtils:getInstance():isFileExist(jsonPath)) or (not cc.FileUtils:getInstance():isFileExist(atlasPath)) then 
		jsonPath = "Spine/World/al_tree.json";
		atlasPath = "World/World_5.atlas";
	end 

	local animationObj = IFSkeletonAnimation:call("create", jsonPath, atlasPath)	
	if animationObj then 
		animationObj:setToSetupPose()
		local animotion = "tree_"..level.."_"..stats
		animationObj:setAnimation(0, animotion, true)   
		animationObj:setPositionY(-50)
	end 

	return animationObj

end 

return TerritoryTreeV2Build
