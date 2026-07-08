local SBFGoddessOccuptAddUnders = class("SBFGoddessOccuptAddUnders", cc.Layer)
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

function SBFGoddessOccuptAddUnders:ctor(cityInfo,luaMap )

    registerNodeEventHandler(self)
    self:updateBuildView(luaMap)
end
function getDir(type)

    if  type == "1" then 
        return 2
    elseif type == "2" then
        return 4
    elseif type == "3" then
        return 3
    elseif type == "4" then
        return 1
    end 

    return 1
end 

function SBFGoddessOccuptAddUnders:updateBuildView( luaMap )

    if  tonumber(luaMap["sky_build_state"]) ~=   SkyBattlefieldController.BuildState.destroy then 

        if  self.animationObj  then 
            self.animationObj:removeFromParent()
            self.animationObj = nil 
        end 
        CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
        local utils = cc.FileUtils:getInstance()
        local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
        

        local goddsSpine ,name  =  SkyBattlefieldController:getGoodsSpineAndName(tonumber(luaMap.angelType))
        local json =  dpath.. "sk_"..goddsSpine.."_stand.json"
        local atlas = dpath.."sk_"..goddsSpine.."_stand.atlas"

        if utils:isFileExist(json) and utils:isFileExist(atlas) then
            self.animationObj = IFSkeletonAnimation:call("create", json, atlas)   
            self.animationObj:setAnimation(0, "xx_"..getDir(luaMap.sky_type), true)
            self.animationObj:setPosition(cc.p(0,0))
            self:addChild(self.animationObj)
        end

        if luaMap.sky_can_fight == "0" then 
            local project = SkyBattlefieldController:addProtect(ccp(0,220),9990)
            project:setScale(1.5)
            self:addChild(project)  
        end 
    end 
    
end 

function addSBFGoddessOccuptAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKY_GODDESS_OCCUPT then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    
    if  tonumber(luaMap["sky_build_state"]) ==   SkyBattlefieldController.BuildState.destroy then 
        return nil 
    end 

   
    -- dump(luaMap, "addSBFGoddessAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFGoddessOccuptAddUnders.new(cityInfo,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)
   
    if  tonumber(luaMap["sky_build_state"]) ~=   SkyBattlefieldController.BuildState.destroy then 
     
         
        local  name1 ,name2 = SkyBattlefieldController:getCampName(luaMap.sky_camp_id)
       
        local  name = getLang("52661263",name1,name2)

        --添加文本
        local labelBatch = WorldMapView:call("getUnBatchLabelNode")
        if labelBatch then
            local nameBgPic = "name_bg.png"
            local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
            nameBg:setPosition(cc.p(0, -50))
            nameBg:setScaleX(1.2)
            under:addChild(nameBg)
            -- local nameStr = getLang("650179", luaMap.htname)
            local nameLabel = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))
            nameLabel:setColor(cc.c3b(242, 237, 222))
            nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
            labelBatch:addChild(nameLabel, index)
            nameLabel:setPosition(pos.x, pos.y - 50)
            ret:addObject(nameLabel)
        end
    end 
   
    
    return ret
end

function SBFGoddessOccuptAddUnders:onEnter()

end 

function SBFGoddessOccuptAddUnders:onExit()
    self:stopAllActions()
end 



return SBFGoddessOccuptAddUnders