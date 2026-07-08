local RamadanLampBoxUnders =class("RamadanLampBoxUnders",function() return cc.Layer:create() end)

function RamadanLampBoxUnders:ctor(cityInfo)
    local dataMap =cityInfo:call('getLuaMap')
    if dataMap == nil then
        return nil
    end

    local node =cc.Node:create()
    self:addChild(node)

    CCLoadSprite:call("loadDynamicResourceByName","RamadanLamp_face")
    local spr = CCLoadSprite:createSprite("zhaiyuedengbg.png")
    spr:setPositionY(-20)
    node:addChild(spr) 

    local rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	self.json = rootPath .. "RamadanLamp.json"
	self.atlas = rootPath .. "sk_RamadanLamp.atlas"
    local level = tonumber(dataMap.level)+1
    --spine 目前只有6个状态，超过第6个状态都用最后一个状态
    level = math.min(level , 6)
    local animation = "deng"..level
    local animation = "SD"..level

    -- isFileExist判断文件是否存在
    if cc.FileUtils:getInstance():isFileExist(self.json) and cc.FileUtils:getInstance():isFileExist(self.atlas) then
        dump("json和atlas文件存在")
        local animationObj =IFSkeletonAnimation:call("create",self.json,self.atlas)
        if animationObj then
            dump("animationObj创建成功")
            --将骨骼（bones）、资源槽（slots）或两者重置为装配动作（setup pose）
            animationObj:setToSetupPose()
            --animationObj:setScale(2)
            animationObj:setPositionY(60)
            animationObj:setAnimation(0,animation,true)
           
            animationObj:setLocalZOrder(5)
            node:addChild(animationObj)
        end
    end
end

function addRamadanLampBoxUnders(index)
    local world = WorldMapView:call('instance')
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call('getCityInfoByIndex',index)
    if nil ==cityInfo then
       return nil 
    end

    local dataMap =cityInfo:call('getLuaMap')
    if dataMap == nil then
        return nil
    end

    if cityInfo:getProperty('luaType') ~= WorldCityType.RAMADANLAMP then
        return nil
    end
    local pos =cityInfo:call('GetPositionInMap')
    local ret =CCArray:create()
    local under =RamadanLampBoxUnders.new(cityInfo)
    under:setTag(index)
    under:setPosition(ccp(pos.x,pos.y))
    ret:addObject(under)
    world:call('getCityBatchNode'):addChild(under, index)
    return ret
end


return RamadanLampBoxUnders