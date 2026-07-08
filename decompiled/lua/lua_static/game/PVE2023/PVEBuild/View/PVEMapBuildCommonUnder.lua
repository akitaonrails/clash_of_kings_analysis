

--pve通用建筑点
local PVEMapBuildCommonUnder = class("PVEMapBuildCommonUnder", cc.Layer)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
function PVEMapBuildCommonUnder:create(cityInfo, pointType)
    local node = PVEMapBuildCommonUnder.new()
    if node:initNode(cityInfo, pointType) then
        return node
    end
end

function PVEMapBuildCommonUnder:initNode(cityInfo, pointType)
    registerNodeEventHandler(self)
    local luaMap = cityInfo:call("getLuaMap")
    self.luaMap = luaMap
    local carrierId = luaMap.carrierConfigId
    if string.isNilOrEmpty(carrierId) then
        return true
    end
    self.pointType = pointType
    local carrierConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(carrierId)
   
    if not carrierConfig then
        return true
    end
    local buildState = luaMap.buildState 
    local buildModuleId = luaMap.buildModuleId 
    local moduelConfig = PVEMapCtl:getPVEConfig():getCarrierModuleConfig(buildModuleId)
    self.buildSize = carrierConfig.size
    self.moduleType = atoi(luaMap.moduleType)
    local posunstr = (buildState ==  PVEMapConst.BUILD_STATE.DONATE 
                and self.moduleType ~= PVEMapConst.BUILD_MOEULE_TYPE.MODULE_TYPE_3_FIGHT) and "_posun" or ""
    local pic = CCLoadSprite:createSprite((carrierConfig.pic or "1706")..posunstr..".png")
    pic:setAnchorPoint(0.5,0.5)
    self:addChild(pic)
    self:addAni()
    
    self.index =  cityInfo:getProperty("cityIndex")
    -- 攻打模块，有怪物
    if self.moduleType == PVEMapConst.BUILD_MOEULE_TYPE.MODULE_TYPE_3_FIGHT then
       local monsterId = moduelConfig.para1
       self:addMonster(monsterId)
    end
   
    self:addName(carrierConfig,cityInfo:call("getRangeGrid"))

    self:addFlyNode(cityInfo, self.index, cityInfo:call("getRangeGrid"))
   
    return true
end

function PVEMapBuildCommonUnder:addFlyNode(cityInfo, cityIndex, size)
    local instance =  PVEMapController:call("getInstance")
    local flyData = dictToLuaTable(cityInfo:call("getFlyDict"))
    if not table.isNilOrEmpty(flyData) then
        local parent = instance:call("getMapLayerPlayerPoint")
        local pos = instance:call("getViewPtByIndex",cityIndex)   
        local x = (size.width-1)* PVEMapConst.TILE_SIZE.height/2 
        local y = - size.height * PVEMapConst.TILE_SIZE.height/2 
        for i,v in ipairs(flyData.flyData) do
            if v.uid == PVEMapBuildCtl:getPuid() then
                if parent:getChildByTag(cityIndex) then
                    parent:removeChildByTag(cityIndex)
                end
                local flyNode = Drequire("game.PVE2023.PVEMapPoint.PVEMarchNode"):create(v)
                flyNode:setTag(cityIndex)
                parent:addChild(flyNode)
                flyNode:setPosition(ccp(pos.x+x,pos.y+y))
            end
        end
    end
end

function PVEMapBuildCommonUnder:addName(carrierConfig,size)
  
    local y = - (size.height -0.5) * PVEMapConst.TILE_SIZE.height/2 
    local nameBg = CCLoadSprite:call("createSprite", "PVE_9_bg_03.png")
    nameBg:setScale(1.2,0.5)
    self:addChild(nameBg)
    nameBg:setPosition(ccp(0,y))
    local isLvVisible = not string.isNilOrEmpty(carrierConfig.level)
    if  isLvVisible  then
        local lvSpr,width = self:getLvNumber(carrierConfig.level)
        self:addChild(lvSpr)
        lvSpr:setPosition(ccp(- width/2,y))
    end
   
    local str = getLang(carrierConfig.name)
    local nameLb = cc.LabelTTF:create(str, "Helvetica", 20)
    self:addChild(nameLb)
    local posX= isLvVisible and nameLb:getContentSize().width/2 or 0
    nameLb:setPosition(ccp(posX,y))
end

function PVEMapBuildCommonUnder:getLvNumber(num)
    local node = cc.Node:create()
    num = tonumber(num)
    local numTbl = {}
    while num > 0 do
        local perNum = num % 10
        num = math.floor(num / 10)
        table.insert(numTbl, tostring(perNum))
    end
    if #numTbl > 0 then
        table.insert(numTbl,"lv")
    end
    
    for k=#numTbl, 1, -1 do
        local picName = string.format("PVE_icon_%s.png", numTbl[k])
        local spr = CCLoadSprite:call("createSprite", picName) 
        spr:setScale(0.5)
        spr:setPositionX(((#numTbl+1)/2-k)*20)
        node:addChild(spr)
    end
    return node,20 * #numTbl
end

function PVEMapBuildCommonUnder:addMonster(monsterId)
     --需要攻打的桥桥上有怪
     local under = Drequire("game.PVE2023.PVEMapPoint.PVEMonsterNode"):create(monsterId,{curHp = self.luaMap.monsterHp,index = self.index,pve_special_effect_value = self.luaMap.pve_special_effect_value})
     self:addChild(under)
     if self.buildSize == "6_6" then
        under:setPositionY(-250)
     end
end

function PVEMapBuildCommonUnder:addAni()
    if self.buildSize == "6_6" then
        local ani = utils.createSpine( 'pveTree' )
        if ani then
            ani:setAnimation(0, "animation", true)
            self:addChild(ani)
            ani:setScale(2)
        end
        return
    end
    if  self.hospitalAni then
        self.hospitalAni:removeFromParent()
    end
    if  self.moduleType == PVEMapConst.BUILD_MOEULE_TYPE.MODULE_TYPE_4_HEAL  
    and tonumber(self.luaMap.pveHospitalSize or 0) > 0 then
        local ani = utils.createSpine( 'pveHospital' )
        if ani then
            ani:setAnimation(0, "animation", true)
            self:addChild(ani)
            self.hospitalAni = ani
        end
    end
end

function PVEMapBuildCommonUnder:playBuildFinishAni(tbl)
    if tbl.pointId and self.index ~=  tonumber(tbl.pointId) then
        return
    end
    if tbl.pve_special_effect_type and  tbl.pve_special_effect_type == PVEMapConst.POINT_EFFECT_CHANGE.BUILD_FINISH then
       self:addBuildFinishAni()
    end
end

function PVEMapBuildCommonUnder:addBuildFinishAni()
    local ani = utils.createSpine( 'pveBuildFinish' )
    if ani then
        ani:setAnimation(0, "animation", true)
        self:addChild(ani)
        local function eventCb(event)
            ani:removeFromParent()
        end
        ani:registerSpineEventHandler(eventCb, spEventType.SP_ANIMATION_COMPLETE)
    end
end

function PVEMapBuildCommonUnder:stopExchange(cityIndex)
    local instance =  PVEMapController:call("getInstance")
    local parent = instance:call("getMapLayerPlayerPoint")
    if cityIndex == self.index and parent:getChildByTag(cityIndex) then
        parent:removeChildByTag(cityIndex)
    end
 end

function PVEMapBuildCommonUnder:onEnter()
   gNotifierCenter:listen("MSG_PVE_POINT_SPECIAL", self.playBuildFinishAni, self)
   gNotifierCenter:listen("MsgPVEMapBuildStopExchange", self.stopExchange, self)
end

function PVEMapBuildCommonUnder:onExit()
   gNotifierCenter:ignoreScope(self)
end

function addPVEBuildCommonUnder(index, pointType)
    local instance = PVEMapController:call("getInstance")
    local cityInfo = instance:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local parent = instance:call("getMapLayerCity")

    local pos = instance:call("getRangeViewPtByIndex", index)
    local point = instance:call("getTilePtByIndex", index)
    local ret = CCArray:create()
    Dprint("addPVEBuildCommonUnder-----", point.x, point.y)
    local under = PVEMapBuildCommonUnder:create(cityInfo, pointType)
    parent:addChild(under)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    return ret
end

return PVEMapBuildCommonUnder
