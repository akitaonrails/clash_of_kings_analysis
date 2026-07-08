-- 英雄觉醒试炼建筑世界地图点
local HeroAwakenTrialTile = class("HeroAwakenTrialTile", function (  )
    return cc.Layer:create()
end)

function HeroAwakenTrialTile:ctor(index,luaMap,pos)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()

     if CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face") then
        local utils = cc.FileUtils:getInstance()
        local wpath = utils:getWritablePath()
        local dpath = wpath .. "dresource/"
        local json = dpath .. "HAT_building.json"
        local atlas = dpath .. "sk_HAT_building.atlas"

        if cc.FileUtils:getInstance():isFileExist(json) == true 
        and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
            local animationObj = IFSkeletonAnimation:call("create", json, atlas)
            if animationObj then 
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, "animation", true)
                animationObj:setPosition(cc.p(0,60))
                self:addChild(animationObj)
            end
        end
    else
        self.spr = CCLoadSprite:call("createSprite", "1800.png")
        self.spr:setPosition(ccp(0, 140))
        self:addChild(self.spr)
    end

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("name_bg.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(1)
    self.m_labelBg:setPosition(0, - 40)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.m_label:setPosition(0, - 40)
    self:addChild(self.m_label)
    local point = WorldController:call("getPointByIndex", tonumber(index))
    self.m_label:setString(self.hatCtrl:getBuildingNameByPoint(point))
end

function HeroAwakenTrialTile:onEnter()
    
end

function HeroAwakenTrialTile:onExit()
    
end

function addHeroAwakenTrialTile( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.HERO_CHALLENGE_BUILDING then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = HeroAwakenTrialTile.new(index,luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret

end

return HeroAwakenTrialTile